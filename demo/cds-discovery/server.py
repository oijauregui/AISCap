#!/usr/bin/env python3
"""CDS Hooks discovery API for AIScap AI service definitions.

GET /cds-services returns one CDS service per AIScapPlanDefinition in the registry that has an
action.trigger (named-event). Each service entry carries, in the CDS Hooks `extension` object:

  "input.data"     the PlanDefinition's action.input, verbatim (DataRequirements on the AIScap
                   ImagingStudy reference model)
  "output.format"  per action.output: its title and the DICOM SOP Class CodeableConcept

Optional query parameters are forwarded to the registry's search, so clients can narrow the list
server-side with this guide's SearchParameters:
  input-modality, input-body-site, input-code, output-sop-class, publisher
e.g. GET /cds-services?input-modality=http://dicom.nema.org/resources/ontology/DCM|CT

The registry search decides which services are returned. The service content is taken from the
authoritative R6 PlanDefinitions (the IG build output and demo/registry, matched by url|version)
when available: the demo registry is a FHIR R5 server, and R5 DataRequirement.valueFilter cannot
hold a Quantity (e.g. "slice thickness le 2.5 mm"), so the R5 server drops those limits on storage.

This demo implements discovery only; invoking a service (POST /cds-services/{id}) is not supported.

Usage: python3 server.py [--fhir http://localhost:18080/fhir] [--port 18088] [--definitions DIR ...]
"""
import argparse
import glob
import json
import os
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SOP_CLASS_EXT = 'http://example.org/StructureDefinition/aiscap-dicom-sop-class'
FORWARDED_PARAMS = ('input-modality', 'input-body-site', 'input-code', 'output-sop-class', 'publisher')
STANDARD_PREFETCH_PARAMS = {'series.modality': 'modality', 'series.bodySite.concept': 'body-site'}
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))
HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_DEFINITIONS = [os.path.join(HERE, '..', '..', 'fsh-generated', 'resources'), os.path.join(HERE, '..', 'registry')]


def load_definitions(dirs):
    """Authoritative R6 PlanDefinitions by url|version."""
    defs = {}
    for d in dirs:
        for path in glob.glob(os.path.join(d, 'PlanDefinition-*.json')):
            with open(path) as f:
                pd = json.load(f)
            defs[f"{pd.get('url')}|{pd.get('version')}"] = pd
    return defs


def fhir_search(base, params):
    """Return all PlanDefinitions matching params, following paging links."""
    url = f"{base}/PlanDefinition?{urllib.parse.urlencode([('_count', '100')] + params)}"
    found = []
    while url:
        req = urllib.request.Request(url, headers={'Accept': 'application/fhir+json'})
        with OPENER.open(req) as r:
            bundle = json.load(r)
        if bundle.get('resourceType') == 'OperationOutcome':
            raise RuntimeError(json.dumps(bundle))
        found += [e['resource'] for e in bundle.get('entry', []) if e.get('resource', {}).get('resourceType') == 'PlanDefinition']
        url = next((l['url'] for l in bundle.get('link', []) if l.get('relation') == 'next'), None)
    return found


def prefetch_for(action):
    """Prefetch templates from the input filters that have a standard ImagingStudy search parameter."""
    params = []
    for inp in action.get('input', []):
        req = inp.get('requirement', {})
        if req.get('type') != 'ImagingStudy':
            continue
        for cf in req.get('codeFilter', []):
            sp = STANDARD_PREFETCH_PARAMS.get(cf.get('path'))
            if sp and cf.get('code'):
                params.append(f"{sp}=" + ','.join(f"{c.get('system', '')}|{c['code']}" for c in cf['code']))
    prefetch = {'patient': 'Patient/{{context.patientId}}'}
    if params:
        prefetch['studies'] = 'ImagingStudy?patient={{context.patientId}}&' + '&'.join(params)
    return prefetch


def service_entry(pd):
    action = (pd.get('action') or [{}])[0]
    trigger = next((t for t in action.get('trigger', []) if t.get('type') == 'named-event' and t.get('name')), None)
    if not trigger:
        return None  # only PlanDefinitions with a trigger are CDS services
    outputs = []
    for out in action.get('output', []):
        sop = next((e.get('valueCodeableConcept') for e in out.get('extension', []) if e.get('url') == SOP_CLASS_EXT), None)
        outputs.append({k: v for k, v in (('title', out.get('title')), ('dicomSopClass', sop)) if v is not None})
    return {
        'hook': trigger['name'],
        'title': pd.get('title'),
        'description': pd.get('description', ''),
        'id': pd['id'],
        'prefetch': prefetch_for(action),
        'usageRequirements': '; '.join(i['title'] for i in action.get('input', []) if i.get('title')),
        'extension': {
            'input.data': action.get('input', []),
            'output.format': outputs,
        },
    }


class Handler(BaseHTTPRequestHandler):
    fhir_base = None
    definitions = {}

    def _send(self, status, body):
        data = json.dumps(body, indent=2, ensure_ascii=False).encode('utf-8')
        self.send_response(status)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        url = urllib.parse.urlsplit(self.path)
        if url.path.rstrip('/') != '/cds-services':
            return self._send(404, {'error': 'not found; discovery is at /cds-services'})
        query = urllib.parse.parse_qsl(url.query, keep_blank_values=False)
        params = [(k, v) for k, v in query if k in FORWARDED_PARAMS]
        try:
            pds = fhir_search(self.fhir_base, params)
        except Exception as e:  # registry unavailable or rejected the search
            return self._send(502, {'error': f'registry search failed: {e}'})
        resolved = [self.definitions.get(f"{pd.get('url')}|{pd.get('version')}", pd) for pd in pds]
        services = [s for s in (service_entry(pd) for pd in resolved) if s]
        self._send(200, {'services': sorted(services, key=lambda s: s['id'])})

    def do_POST(self):
        self._send(501, {'error': 'this demo implements CDS Hooks discovery only'})

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Authorization')
        self.end_headers()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--fhir', default=os.environ.get('AISCAP_FHIR', 'http://localhost:18080/fhir'))
    ap.add_argument('--port', type=int, default=int(os.environ.get('AISCAP_DISCOVERY_PORT', '18088')))
    ap.add_argument('--definitions', nargs='*', default=DEFAULT_DEFINITIONS,
                    help='folders with the authoritative R6 PlanDefinition JSON files')
    args = ap.parse_args()
    Handler.fhir_base = args.fhir.rstrip('/')
    Handler.definitions = load_definitions(args.definitions)
    print(f'{len(Handler.definitions)} R6 service definitions loaded from {", ".join(os.path.normpath(d) for d in args.definitions)}')
    server = ThreadingHTTPServer(('0.0.0.0', args.port), Handler)
    print(f'CDS Hooks discovery on http://localhost:{args.port}/cds-services (registry: {Handler.fhir_base})', flush=True)
    server.serve_forever()


if __name__ == '__main__':
    main()
