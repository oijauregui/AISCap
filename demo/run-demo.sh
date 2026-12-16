#!/usr/bin/env bash
# AIScap demo: registry (HAPI FHIR) -> CDS Hooks discovery -> DICOM study matching.
# Run from anywhere; requires docker, python3, and 'sushi build .' run in the repository root.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
FHIR_PORT="${AISCAP_FHIR_PORT:-18080}"
DISCOVERY_PORT="${AISCAP_DISCOVERY_PORT:-18088}"
export AISCAP_FHIR="http://localhost:${FHIR_PORT}/fhir"
export AISCAP_DISCOVERY="http://localhost:${DISCOVERY_PORT}"
SAMPLE_ZIP="$REPO/dicom_sample/ct-lung-screening-nlst-series.zip"
SAMPLE_DIR="$REPO/dicom_sample/ct-lung-screening-nlst-series"

echo "== 1. Registry: HAPI FHIR R5 on port $FHIR_PORT"
if ! docker ps --format '{{.Names}}' | grep -qx aiscap-demo-hapi; then
  docker run -d --rm --name aiscap-demo-hapi -p "${FHIR_PORT}:8080" \
    -e hapi.fhir.fhir_version=R5 \
    -e hapi.fhir.enforce_referential_integrity_on_write=false \
    hapiproject/hapi:latest >/dev/null
fi
until curl --noproxy '*' -sf -o /dev/null -H 'Accept: application/fhir+json' "$AISCAP_FHIR/metadata"; do sleep 3; done
python3 "$HERE/registry/load.py"

echo "== 2. Python environment for the client"
[ -d "$HERE/.venv" ] || python3 -m venv "$HERE/.venv"
"$HERE/.venv/bin/pip" install -q -r "$HERE/requirements.txt"

echo "== 3. Sample DICOM study"
if [ ! -d "$SAMPLE_DIR" ]; then
  "$HERE/.venv/bin/python" -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$SAMPLE_ZIP" "$SAMPLE_DIR"
fi

echo "== 4. CDS Hooks discovery on port $DISCOVERY_PORT"
python3 "$HERE/cds-discovery/server.py" --port "$DISCOVERY_PORT" &
DISCOVERY_PID=$!
trap 'kill $DISCOVERY_PID 2>/dev/null' EXIT
until curl --noproxy '*' -sf -o /dev/null "$AISCAP_DISCOVERY/cds-services"; do sleep 1; done

echo "== 5. Client: match the study against the advertised services"
cd "$HERE/client"
"$HERE/.venv/bin/python" match.py --dicom "$SAMPLE_DIR" "$@"

echo
echo "The registry keeps running (docker container aiscap-demo-hapi); stop it with: docker stop aiscap-demo-hapi"
