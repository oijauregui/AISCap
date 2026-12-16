# Repository Guidelines

## Project shape

This repository is a FHIR R6 (`6.0.0-snapshot1`) Implementation Guide for discovering diagnostic-imaging AI services. FSH in `input/fsh/` is the source of truth; SUSHI compiles it into FHIR JSON, and the HL7 IG Publisher builds the published guide. Human-authored guide pages live in `input/pagecontent/`. Project metadata, canonical base, FHIR version, and the `fhir.dicom` dependency are in `sushi-config.yaml`.

The model spans several FHIR resources: `PlanDefinition` describes a discoverable service and its input/output `DataRequirement`s; `DeviceDefinition` is the service catalog entry; `Device` represents a deployment and references its `Endpoint`s. Read `README.md` and the related FSH definitions before changing how these resources fit together.

## Build and validation

Run commands from the repository root:

```bash
sushi build .                         # Compile FSH to fsh-generated/resources/
./_updatePublisher.sh && ./_genonce.sh # Build the full guide to output/index.html
```

SUSHI must be installed. The full guide build also needs Java and the IG Publisher; the update script obtains the publisher when needed. There is no separate unit-test or lint suite. Validate all generated resources or one specific example with the standalone HL7 validator (`validator_cli.jar`):

```bash
R=fsh-generated/resources
java -jar validator_cli.jar -version 6.0.0-snapshot1 \
  -ig fhir.dicom#2025.3.20250714 -ig "$R" \
  "$R/PlanDefinition-AcmeHemorrhageDetection.json" \
  -profile http://example.org/StructureDefinition/aiscap-plan-definition
```

For a focused check, substitute the resource JSON and its profile URL. For the full generated-resource validation, use `"$R"` as the final resource argument instead of an individual JSON file. See [README.md](../README.md) for additional validation and HAPI discovery-query workflows. Generated build output (`fsh-generated/`, `input-cache/`, `output/`, `temp/`, and `template/`) is git-ignored; make source changes in `input/` or the project configuration instead.

## Modeling conventions

- AI services are invoked over DICOM; FHIR only describes and discovers them. Express requirements so implementers can evaluate them on DICOM attributes: as `DataRequirement` filters, not as FHIR-only logic.
- Services are discovered only through this guide's custom SearchParameters on the requirements (`input-modality`, `input-body-site`, `input-code`, `output-sop-class`, `device-definition`); do not duplicate requirements in `useContext`. The single action lists its accepted modalities as explicit codes in a `codeFilter` on `series.modality` (invariant `aisp-2` in `input/fsh/discovery.fsh`).
- A service `PlanDefinition` carries its provenance (`publisher` = vendor, `version`, `usage` = intended use, all required) and its runtime endpoint in `actor.option.typeReference` (`type = device`, DICOM endpoint profiles); `actor.option.typeCanonical` to an `AIScapDeviceDefinition` and `AIScapDevice` deployments are optional (`aisp-4`: each actor option references one of them). Inputs are `action.input.requirement` on `ImagingStudy` (`codeFilter` for codes, `valueFilter` for values); each `action.output` is a returned DICOM object, with its DICOM SOP Class in `extension[dicomSopClass]` (`aiscap-dicom-sop-class`: mandatory `coding[format]` from `AIScapOutputFormat` such as structured-report or segmentation, optional `coding[sopClassUid]` as `urn:ietf:rfc:3986`/`urn:oid:` from `AIScapDicomSopClassVS`) and `requirement.type = ImagingSelection` (required by `pld-1`). Input filter paths are on the reference model `AIScapImagingStudy` (`aiscap-imaging-study`, with DICOM mapping `aiscap-dicom`); `requirement.profile` points to it and is informative only.
- DICOM attributes absent from `ImagingStudy` are extensions (`aiscap-slice-thickness`, `aiscap-mr-sequence` on `series`; `aiscap-patient-age` on the study), each with a DICOM `Mapping`. Filters address them with `extension('url')`, which the restricted "Simple" FHIRPath subset allows. Filters whose path starts with `series.` apply to the same series.
- One AI service = one `PlanDefinition` with exactly one `action` and no sub-actions (`action 1..1`, `action.action 0..0`); a product accepting different kinds of studies is published as separate PlanDefinitions. Outputs and the optional `action.trigger` (`imaging-study-available`, for CDS Hooks discovery) are on that action.
- CDS Hooks discovery entries carry `extension.input.data` (`action.input` verbatim) and `extension.output.format` (per output: `title` + `dicomSopClass`). `demo/` holds a runnable HAPI registry + discovery server + DICOM matching client (`demo/run-demo.sh`); keep it consistent with the FSH model.
- Shared profiles, terminology, extensions, discovery definitions, and examples are separated across the FSH files in `input/fsh/`. Follow their existing `Alias` usage and resource identifiers; when changing canonical URLs or IDs, keep references aligned with `sushi-config.yaml` and the related artifacts.
