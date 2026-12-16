# AIScap demo: discovery and study matching

This demo shows how a DICOM-side client (PACS, router, orchestrator) works out which AI services suit a study, using only what the services publish.

```mermaid
flowchart LR
  REG["Registry<br/>HAPI FHIR (R5) :18080<br/>PlanDefinitions + AIScap SearchParameters"]
  CDS["CDS Hooks discovery :18088<br/>GET /cds-services<br/>extension: input.data, output.format"]
  CLI["Client<br/>DICOM headers → AIScapImagingStudy<br/>evaluate input.data"]
  DCM[("DICOM study")]
  CDS -- "PlanDefinition?input-modality=…" --> REG
  CLI -- "GET /cds-services?input-modality=…" --> CDS
  DCM --> CLI
```

| Part | File | What it does |
| --- | --- | --- |
| Registry | [`registry/load.py`](registry/load.py) | Loads into HAPI the guide's SearchParameters, the endpoint, DeviceDefinitions and PlanDefinitions from `fsh-generated/resources`, plus two demo-only services in [`registry/`](registry) (CT emphysema, MR brain volumetry). |
| Discovery | [`cds-discovery/server.py`](cds-discovery/server.py) | `GET /cds-services` forwards the AIScap search parameters (`input-modality`, `input-body-site`, `input-code`, `output-sop-class`, `publisher`) to the registry. It lists each PlanDefinition with a `named-event` trigger as a CDS service, adding `extension.input.data` (`action.input` verbatim) and `extension.output.format` (`title` + `dicomSopClass` for each output). |
| Client: mapping | [`client/dicom_mapping.py`](client/dicom_mapping.py) | Reads the DICOM headers and fills the [AIScap ImagingStudy reference model](../input/fsh/discovery.fsh) (`aiscap-imaging-study`): Modality, Body Part Examined / Anatomic Region Sequence → SNOMED CT (PS3.16 Annex L subset), Slice Thickness, MR sequence, Patient's Age. |
| Client: matching | [`client/match.py`](client/match.py) | Calls discovery, narrowed to the study's modalities, then evaluates each service's `input.data` filters on the study. All filters must hold, filters on `series.*` on the same series, and a missing value counts as *unknown*. Each service is reported as MATCH, NO MATCH or INCOMPLETE, with the DICOM objects it returns. |

## Run

Prerequisites: docker, python3, and the compiled guide (run `sushi build .` in the repository root). The sample `dicom_sample/ct-lung-screening-nlst-series.zip` (NLST chest CT, CC BY 4.0) is not in git; put it there yourself, or point `--dicom` at any folder of DICOM files.

```bash
demo/run-demo.sh                    # patient age unknown → Lung Nodule INCOMPLETE
demo/run-demo.sh --patient-age 62   # age from e.g. the RIS order → Lung Nodule MATCH
demo/run-demo.sh --show-study       # also print the reference-model ImagingStudy JSON
demo/run-demo.sh --all              # do not narrow discovery by modality
```

The script starts HAPI (`aiscap-demo-hapi`), loads the registry, creates `demo/.venv` with `pydicom`, unzips the sample, starts the discovery server for the duration of the run and runs the client. Ports can be changed with `AISCAP_FHIR_PORT` / `AISCAP_DISCOVERY_PORT`. Stop the registry with `docker stop aiscap-demo-hapi`.

You can try discovery directly:

```bash
curl -s 'http://localhost:18088/cds-services?input-modality=http://dicom.nema.org/resources/ontology/DCM|CT'
curl -s 'http://localhost:18088/cds-services?output-sop-class=http://example.org/CodeSystem/aiscap-output-format|parametric-map'
```

## Expected result with the NLST sample

The sample is a CT series #6 of the chest with 2 mm slices and 150 images. It has no Patient's Age or Birth Date (anonymized).

| Service | Result | Why |
| --- | --- | --- |
| Acme Lung Nodule Detection | INCOMPLETE, MATCH with `--patient-age 62` | CT ✅ thorax ✅ ≤ 2.5 mm ✅ age ≥ 18 ❔ |
| Acme Emphysema Quantification | NO MATCH | needs ≤ 1.25 mm |
| Acme Intracranial Hemorrhage Detection | NO MATCH | needs head |
| Acme Brain MR Volumetry | not returned | excluded by the `input-modality=CT` search |

## Notes and limitations

* **New services can bring new filter paths.** The client only evaluates paths it has a mapping for (`SUPPORTED_PATHS` in `dicom_mapping.py`); any other path is reported as *unmapped* and the result is INCOMPLETE. Before routing to a newly listed service, check its `extension('url')` paths and add their DICOM mapping.
* **HAPI is R5, the guide is R6.** R5 `DataRequirement.valueFilter.value[x]` has no `Quantity`, and HAPI drops elements it does not know. For that reason the discovery server uses HAPI only for *searching*. The content of each result (`input.data`) comes from the R6 PlanDefinition JSON with the same `url|version` (`--definitions`, default `fsh-generated/resources` and `demo/registry`).
* Value limits (slice thickness, age) cannot be searched in the registry; they are checked by the client on the study. A search on `input-body-site` leaves out services that have no body-site filter, so the client narrows only by modality.
* `POST /cds-services/{id}` (invocation) is not implemented: the services are invoked over DICOM.
