#!/usr/bin/env python3
"""Match DICOM studies against the AI services advertised on a CDS Hooks discovery endpoint.

Steps:
  1. read the DICOM headers of a folder and map them to the AIScap ImagingStudy reference model;
  2. GET /cds-services, narrowed server-side to services that accept the study's modalities
     (input-modality search parameter);
  3. evaluate each service's "input.data" filters on the reference-model study:
       - all filters must hold (AND);
       - filters on series.* must be met by one and the same series;
       - a missing value is "unknown", never "met";
       - a filter path this client has no mapping for is reported as "unmapped";
  4. report MATCH / NO MATCH / INCOMPLETE per service and the DICOM objects it returns ("output.format").

Usage:
  python3 match.py --dicom ../../dicom_sample/ct-lung-screening-nlst-series [--patient-age 62]
                   [--discovery http://localhost:18088] [--all] [--show-study]
"""
import argparse
import json
import os
import re
import sys
import urllib.parse
import urllib.request

from dicom_mapping import SUPPORTED_PATHS, label, read_headers, to_imaging_studies

OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))
DCM = 'http://dicom.nema.org/resources/ontology/DCM'
FORMAT_CS = 'http://example.org/CodeSystem/aiscap-output-format'
MET, UNMET, UNKNOWN, UNMAPPED = 'met', 'not met', 'unknown', 'unmapped'
ICON = {MET: '✅', UNMET: '❌', UNKNOWN: '❔', UNMAPPED: '⚠️ '}
TOKEN = re.compile(r"\.?(?:extension\('([^']+)'\)|([A-Za-z][A-Za-z0-9]*))")


# ---------------------------------------------------------------- restricted ("Simple") FHIRPath
def evaluate(node, path):
    """Evaluate a Simple FHIRPath path (element names, extension('url'), value[x]) on JSON."""
    current = [node]
    for url, name in TOKEN.findall(path):
        nxt = []
        for n in current:
            if not isinstance(n, dict):
                continue
            if url:
                nxt += [e for e in n.get('extension', []) if e.get('url') == url]
            elif name == 'value':
                for k, v in n.items():
                    if k.startswith('value'):
                        nxt += v if isinstance(v, list) else [v]
            elif name in n:
                v = n[name]
                nxt += v if isinstance(v, list) else [v]
        current = nxt
    return current


def codings(values):
    out = []
    for v in values:
        if isinstance(v, dict) and 'coding' in v:
            out += v['coding']
        elif isinstance(v, dict) and 'code' in v:
            out.append(v)
        elif isinstance(v, str):
            out.append({'code': v})
    return out


def check_code(values, codes):
    found = codings(values)
    if not found:
        return UNKNOWN, '–'
    ok = any(c.get('code') == f.get('code') and (not f.get('system') or c.get('system') in (None, f.get('system')))
             for c in found for f in codes)
    return (MET if ok else UNMET), ', '.join(label(c) for c in found)


COMPARE = {'eq': lambda a, b: a == b, 'ne': lambda a, b: a != b, 'gt': lambda a, b: a > b,
           'lt': lambda a, b: a < b, 'ge': lambda a, b: a >= b, 'le': lambda a, b: a <= b}


def check_value(values, vf):
    target = vf.get('valueQuantity')
    if target is None:
        return UNKNOWN, 'unsupported value type'
    quantities = [v for v in values if isinstance(v, dict) and 'value' in v]
    if not quantities:
        return UNKNOWN, '–'
    q = quantities[0]
    shown = f"{q['value']:g} {q.get('code') or q.get('unit', '')}"
    if q.get('code') != target.get('code'):
        return UNKNOWN, f'{shown} (unit differs)'
    op = COMPARE.get(vf.get('comparator', 'eq'))
    return (MET if op and op(q['value'], target['value']) else UNMET), shown


# ---------------------------------------------------------------- requirement evaluation
def describe(f):
    path = f['path']
    label = re.sub(r"extension\('[^']*/aiscap-([a-z-]+)'\)\.value", r'\1', path).replace('series.', '')
    if 'code' in f:
        return label, 'in ' + ', '.join(c.get('display') or c['code'] for c in f['code'])
    q = f.get('valueQuantity', {})
    return label, f"{f.get('comparator', 'eq')} {q.get('value', '?'):g} {q.get('code', '')}"


def check_filter(node, f, relative_path):
    if f['path'] not in SUPPORTED_PATHS:
        return UNMAPPED, 'no mapping for this path'
    values = evaluate(node, relative_path)
    return check_code(values, f['code']) if 'code' in f else check_value(values, f)


def evaluate_requirement(study, requirement):
    """Return (state, rows). rows: (label, required, found, state)."""
    filters = [dict(cf) for cf in requirement.get('codeFilter', [])] + [dict(vf) for vf in requirement.get('valueFilter', [])]
    study_filters = [f for f in filters if not f['path'].startswith('series.')]
    series_filters = [f for f in filters if f['path'].startswith('series.')]
    rows = []
    for f in study_filters:
        state, found = check_filter(study, f, f['path'])
        rows.append((*describe(f), found, state))
    best = None
    for s in study.get('series', []):
        results = [(f, *check_filter(s, f, f['path'][len('series.'):])) for f in series_filters]
        states = [r[1] for r in results]
        rank = 0 if UNMET in states else (1 if (UNKNOWN in states or UNMAPPED in states) else 2)
        if best is None or rank > best[0]:
            best = (rank, s, results)
    if series_filters and best:
        rows.insert(0, ('series', f"#{best[1].get('number', '?')} ({best[1].get('numberOfInstances', '?')} images)", '', 'info'))
        for f, state, found in best[2]:
            rows.insert(len(rows) - len(study_filters), (*describe(f), found, state))
    states = [r[3] for r in rows if r[3] != 'info']
    if series_filters and not study.get('series'):
        states.append(UNMET)
    if UNMET in states:
        return 'NO MATCH', rows
    if UNKNOWN in states or UNMAPPED in states:
        return 'INCOMPLETE', rows
    return 'MATCH', rows


def evaluate_service(study, service):
    inputs = service.get('extension', {}).get('input.data', [])
    overall, details = 'MATCH', []
    for inp in inputs:
        req = inp.get('requirement', {})
        if req.get('type') != 'ImagingStudy':
            details.append((inp.get('title', ''), 'INCOMPLETE', [(req.get('type', '?'), 'not evaluated by this client', '', UNKNOWN)]))
            overall = 'INCOMPLETE' if overall == 'MATCH' else overall
            continue
        state, rows = evaluate_requirement(study, req)
        details.append((inp.get('title', ''), state, rows))
        if state == 'NO MATCH':
            overall = 'NO MATCH'
        elif state == 'INCOMPLETE' and overall == 'MATCH':
            overall = 'INCOMPLETE'
    return overall, details


# ---------------------------------------------------------------- output
def get_json(url):
    with OPENER.open(urllib.request.Request(url, headers={'Accept': 'application/json'})) as r:
        return json.load(r)


def print_study(study):
    print(f"  Study {study['identifier'][0]['value'][8:]}  {study.get('description', '')}")
    age = next((e['valueQuantity'] for e in study.get('extension', []) if e['url'].endswith('aiscap-patient-age')), None)
    age_text = f"{age['value']:g} years" if age else 'unknown (no Patient Age / Birth Date in the headers)'
    print(f"    patient age: {age_text}")
    for s in study['series']:
        mod = ','.join(c['code'] for c in s.get('modality', {}).get('coding', []))
        site = ','.join(label(c) for b in s.get('bodySite', []) for c in b['concept']['coding']) or 'unknown'
        ext = {e['url'].rsplit('aiscap-', 1)[-1]: e for e in s.get('extension', [])}
        thick = f"{ext['slice-thickness']['valueQuantity']['value']:g} mm" if 'slice-thickness' in ext else 'unknown'
        print(f"    series #{s.get('number', '?')}: {mod}, body site {site}, slice thickness {thick}, {s['numberOfInstances']} images")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--dicom', required=True, help='folder with the DICOM files of one or more studies')
    ap.add_argument('--discovery', default=os.environ.get('AISCAP_DISCOVERY', 'http://localhost:18088'))
    ap.add_argument('--patient-age', type=float, help='patient age in years, if not in the DICOM headers (e.g. from the RIS order)')
    ap.add_argument('--all', action='store_true', help='do not narrow the discovery by modality')
    ap.add_argument('--show-study', action='store_true', help='print the reference-model ImagingStudy JSON')
    args = ap.parse_args()

    print('1. DICOM -> AIScap ImagingStudy reference model')
    headers = read_headers(args.dicom)
    if not headers:
        sys.exit(f'   no DICOM files found in {args.dicom}')
    studies = to_imaging_studies(headers, args.patient_age)
    print(f'   {len(headers)} DICOM files, {len(studies)} study(ies)')
    for study in studies:
        print_study(study)
        if args.show_study:
            print(json.dumps(study, indent=2))

    for study in studies:
        modalities = sorted({c['code'] for s in study['series'] for c in s.get('modality', {}).get('coding', [])})
        url = args.discovery.rstrip('/') + '/cds-services'
        if not args.all and modalities:
            url += '?' + urllib.parse.urlencode({'input-modality': ','.join(f'{DCM}|{m}' for m in modalities)})
        print(f"\n2. CDS Hooks discovery: GET {urllib.parse.unquote(url)}")
        services = get_json(url).get('services', [])
        print(f"   {len(services)} service(s): {', '.join(s['id'] for s in services) or '–'}")

        print('\n3. Matching the study against each service\'s input.data')
        summary = []
        for svc in services:
            overall, details = evaluate_service(study, svc)
            summary.append((svc['id'], overall))
            print(f"\n   {svc['title']}  [{svc['id']}]  hook: {svc.get('hook')}")
            for title, state, rows in details:
                print(f'     requirement: {title}')
                for label, required, found, st in rows:
                    if st == 'info':
                        print(f'       using {label} {required}')
                    else:
                        print(f'       {ICON[st]} {label:<16} required {required:<28} found {found}')
            outs = [next((c.get('display') or c['code'] for c in o['dicomSopClass']['coding'] if c.get('system') == FORMAT_CS), '?')
                    for o in svc.get('extension', {}).get('output.format', []) if o.get('dicomSopClass')]
            print(f"     => {overall}" + (f"   returns: {', '.join(outs)}" if outs else ''))

        print('\n4. Summary')
        for sid, overall in summary:
            print(f'   {ICON[MET] if overall == "MATCH" else ICON[UNMET] if overall == "NO MATCH" else ICON[UNKNOWN]} {overall:<11} {sid}')


if __name__ == '__main__':
    main()
