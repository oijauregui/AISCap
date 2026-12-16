#!/usr/bin/env python3
"""Load the AIScap registry into a FHIR server (HAPI FHIR R5 for the demo).

Loads, in this order:
  1. this guide's SearchParameters (input-modality, input-body-site, input-code,
     output-sop-class, device-definition), so the server can search PlanDefinitions
     by their input and output requirements;
  2. the IG examples needed by the services (Organization, Endpoint, DeviceDefinition);
  3. the AI service definitions (PlanDefinition) from the IG and from demo/registry.

Usage: python3 load.py [--fhir http://localhost:18080/fhir]
"""
import argparse
import glob
import json
import os
import sys
import time
import urllib.error
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
GENERATED = os.path.join(REPO, 'fsh-generated', 'resources')
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def put(base, resource):
    # meta.profile points to R6 profiles the R5 demo server does not know; drop it.
    resource.pop('meta', None)
    url = f"{base}/{resource['resourceType']}/{resource['id']}"
    req = urllib.request.Request(url, data=json.dumps(resource).encode(), method='PUT',
                                 headers={'Content-Type': 'application/fhir+json'})
    try:
        with OPENER.open(req) as r:
            print(f"  {r.status} {resource['resourceType']}/{resource['id']}")
    except urllib.error.HTTPError as e:
        print(f"  {e.code} {resource['resourceType']}/{resource['id']}: {e.read()[:300]!r}")
        raise


def load(pattern):
    for path in sorted(glob.glob(pattern)):
        with open(path) as f:
            yield json.load(f)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--fhir', default=os.environ.get('AISCAP_FHIR', 'http://localhost:18080/fhir'))
    args = ap.parse_args()
    if not os.path.isdir(GENERATED):
        sys.exit(f"{GENERATED} not found: run 'sushi build .' in the repository root first")

    print('SearchParameters')
    for r in load(os.path.join(GENERATED, 'SearchParameter-*.json')):
        put(args.fhir, r)
    time.sleep(3)  # let the server register the new search parameters before indexing

    print('Supporting resources')
    for pattern in ('Organization-*.json', 'Endpoint-*.json', 'DeviceDefinition-*.json'):
        for r in load(os.path.join(GENERATED, pattern)):
            put(args.fhir, r)

    print('AI service definitions')
    for r in load(os.path.join(GENERATED, 'PlanDefinition-*.json')):
        put(args.fhir, r)
    for r in load(os.path.join(HERE, 'PlanDefinition-*.json')):
        put(args.fhir, r)


if __name__ == '__main__':
    main()
