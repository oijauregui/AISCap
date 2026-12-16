# IHE AI Service Capabilities (IHEAISCap)

FHIR R6 (`6.0.0-snapshot1`) Implementation Guide, authored in FSH, for **discovering AI services for diagnostic imaging**: who provides them, which data they need, and what they produce.

The AI services are **invoked over DICOM** (DIMSE, DICOMweb, UPS). FHIR is used only to describe and find them. Every requirement is therefore written so that an implementer can evaluate it directly on DICOM attributes, without building FHIR resources from the DICOM data.

The guide's pages explain the model in detail: **Walkthrough** (`input/pagecontent/walkthrough.md`), **Model** and **CDS Hooks**.

---

## 1. Model

```mermaid
classDiagram
	direction LR

	namespace Service_definition {
		class AIScapPlanDefinition {
			<<PlanDefinition>>
			url, title, description 1..1
			publisher 1..1 = vendor
			version 1..1 = AI service version
			usage 1..1 = intended use
			actor.option.typeReference Endpoint
			actor.option.typeCanonical 0..1 DeviceDefinition
			action.trigger 0..1 named-event imaging-study-available
			trigger REQUIRED to be listed in CDS Hooks
			action 1..1, no sub-actions
			action.input.requirement DataRequirement on ImagingStudy
			action.output extension dicomSopClass + requirement ImagingSelection
			rule aisp-2 action lists series.modality codes
			rule aisp-4 actor option references something
		}
		class InputRequirement {
			<<DataRequirement>>
			type = ImagingStudy
			codeFilter series.modality
			codeFilter series.bodySite.concept
			codeFilter series.extension mr-sequence
			valueFilter series.extension slice-thickness
			valueFilter extension patient-age
			same-series rule for series filters
		}
		class Output {
			<<PlanDefinition.action.output>>
			extension dicomSopClass 1..1
			coding format e.g. structured-report, segmentation
			coding sopClassUid optional, urn:oid:...
			requirement.type = ImagingSelection
		}
	}

	namespace DICOM_attribute_extensions {
		class AIScapSliceThickness {
			<<Extension on ImagingStudy.series>>
			valueQuantity mm
			DICOM Slice Thickness 0018,0050
		}
		class AIScapMRSequence {
			<<Extension on ImagingStudy.series>>
			valueCodeableConcept T1 / T2 / FLAIR ...
			DICOM Scanning Sequence 0018,0020 ...
		}
		class AIScapPatientAge {
			<<Extension on ImagingStudy>>
			valueQuantity a
			DICOM Patient's Age 0010,1010
		}
		class AIScapDicomSopClass {
			<<Extension on PlanDefinition.action.output>>
			coding format 1..1 AIScapOutputFormat
			coding sopClassUid 0..n AIScapDicomSopClassVS
			DICOM SOP Class UID 0008,0016
		}
	}

	namespace Catalog_and_deployment {
		class AIScapDeviceDefinition {
			<<DeviceDefinition, optional>>
			url, version
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
		}
		class AIScapDevice {
			<<Device, optional>>
			definition 1..1 canonical AIScapDeviceDefinition
			extension[endpoint] 0..n
		}
		class DICOMDimseEndpoint {
			<<Endpoint>>
			identifier[AETitle] 1..1
			connectionType = dicom-dimse
		}
		class DICOMWebEndpoint {
			<<Endpoint>>
			connectionType QIDO / WADO / STOW
		}
	}

	namespace Search_parameters {
		class AIScapInputModality {
			<<SearchParameter>>
			input-modality token
		}
		class AIScapInputBodySite {
			<<SearchParameter>>
			input-body-site token
		}
		class AIScapInputCode {
			<<SearchParameter>>
			input-code token
		}
		class AIScapOutputSopClassSearch {
			<<SearchParameter>>
			output-sop-class token
		}
		class AIScapCatalogEntry {
			<<SearchParameter>>
			device-definition reference
		}
	}

	namespace Examples {
		class AcmeLungNoduleDetection {
			<<PlanDefinition instance>>
			thorax CT up to 2.5 mm, age 18 or older
			Segmentation + Structured Report
		}
		class AcmeHemorrhageDetection {
			<<PlanDefinition instance>>
			head CT up to 5 mm, age 18 or older
			Secondary Capture + Structured Report
		}
	}

	AcmeLungNoduleDetection ..|> AIScapPlanDefinition : conforms to
	AcmeHemorrhageDetection ..|> AIScapPlanDefinition : conforms to

	AIScapPlanDefinition *-- InputRequirement : action.input
	AIScapPlanDefinition *-- Output : action.output
	AIScapPlanDefinition --> DICOMDimseEndpoint : actor.option.typeReference
	AIScapPlanDefinition --> DICOMWebEndpoint : actor.option.typeReference
	AIScapPlanDefinition ..> AIScapDeviceDefinition : actor.option.typeCanonical optional
	InputRequirement ..> AIScapSliceThickness : filter path
	InputRequirement ..> AIScapMRSequence : filter path
	InputRequirement ..> AIScapPatientAge : filter path
	Output ..> AIScapDicomSopClass : extension dicomSopClass
	AIScapDevice --> AIScapDeviceDefinition : definition
	AIScapInputModality ..> InputRequirement : indexes series.modality codes
	AIScapInputBodySite ..> InputRequirement : indexes series.bodySite codes
	AIScapInputCode ..> InputRequirement : indexes all codeFilter codes
	AIScapOutputSopClassSearch ..> Output : indexes format and SOP Class UID
	AIScapCatalogEntry ..> AIScapPlanDefinition : searches
```

| Artifact | File | Role |
|---|---|---|
| `AIScapPlanDefinition` | [discovery.fsh](input/fsh/discovery.fsh) | One AI service: identity, input and output requirements |
| `AIScapSliceThickness`, `AIScapMRSequence`, `AIScapPatientAge`, `AIScapDicomSopClass` | [discovery.fsh](input/fsh/discovery.fsh) | Extensions for DICOM attributes `ImagingStudy` lacks and for the output SOP Class, with DICOM mappings |
| `input-modality`, `input-body-site`, `input-code`, `output-sop-class`, `device-definition` | [discovery.fsh](input/fsh/discovery.fsh) | SearchParameters on `PlanDefinition` |
| `AIScapDeviceDefinition` / `AIScapDevice` | [profiles.fsh](input/fsh/profiles.fsh) | Optional catalog entry / deployed instance |
| `DICOMDimseEndpoint` / `DICOMWebEndpoint` | [profiles.fsh](input/fsh/profiles.fsh) | DICOM endpoints of deployed instances |
| Acme examples | [discovery-examples.fsh](input/fsh/discovery-examples.fsh) | Two services, catalog entries, a deployment |

---

## 2. How an AI service is defined

One `PlanDefinition` (`AIScapPlanDefinition`) per service:

| Part | Element |
|---|---|
| Identity | `url`, `title`, `description` |
| Provenance | `publisher` (vendor), `version` (AI service version), `usage` (intended use), all 1..1 |
| Runtime endpoint | `actor.option.typeReference` → `Endpoint` (`type = device`) |
| Catalog entry (optional) | `actor.option.typeCanonical` → `AIScapDeviceDefinition` |
| Input requirements | `action.input.requirement`: `DataRequirement` on `ImagingStudy` |
| Output description | `action.output`: `extension[dicomSopClass]` + `requirement.type = ImagingSelection` |
| CDS Hooks hook | `action.trigger` (0..1) named-event `imaging-study-available`. **Optional, but required for the service to be listed in CDS Hooks discovery** |

### 2.1 Input requirements: filters

All filters of one requirement must hold (AND):

| Requirement | Filter | Path | DICOM attribute |
|---|---|---|---|
| Modality | `codeFilter` | `series.modality` | Modality (0008,0060) |
| Anatomy | `codeFilter` | `series.bodySite.concept` | Anatomic Region Sequence (0008,2218) / Body Part Examined (0018,0015) via PS3.16 Annex L |
| MR sequence | `codeFilter` | `series.extension('http://example.org/StructureDefinition/aiscap-mr-sequence').value` | Scanning Sequence (0018,0020), Sequence Name (0018,0024), … |
| Slice thickness | `valueFilter` `le` | `series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value` | Slice Thickness (0018,0050) |
| Patient age | `valueFilter` `ge` | `extension('http://example.org/StructureDefinition/aiscap-patient-age').value` | Patient's Age (0010,1010) |

* Filter paths use the restricted "Simple" FHIRPath subset, which allows `.extension("url")`.
* **Same-series rule:** filters whose path starts with `series.` must be satisfied by the same series.
* **One set of requirements per service:** exactly one `action`, no sub-actions. A product that accepts different kinds of studies is published as separate PlanDefinitions.
* Filter paths are expressed against the **reference model** `AIScapImagingStudy` (`aiscap-imaging-study`), an ImagingStudy profile with these extensions and a DICOM mapping (`aiscap-dicom`). Implementers map it to their DICOM data once; `requirement.profile` points to it (informative).

### 2.2 Output description

Each `action.output` is one DICOM object the service returns:

* `extension[dicomSopClass]` (`aiscap-dicom-sop-class`), a CodeableConcept with
  * `coding[format]` (1..1): the generic format / SOP Class family, from the `AIScapOutputFormat` code system (`structured-report`, `presentation-state`, `secondary-capture`, `segmentation`, `parametric-map`, `key-object-selection`, `encapsulated-document`);
  * `coding[sopClassUid]` (0..*): the exact SOP Class UID (`urn:ietf:rfc:3986` / `urn:oid:…`) from `AIScapDicomSopClassVS`. DICOM publishes no FHIR value set of SOP Classes, so this is a local, extensible selection.
* `requirement.type = ImagingSelection`: FHIR's representation of DICOM SOP instances. It is needed because FHIR requires each output to have a requirement (`pld-1`); no `ImagingSelection` resource is created.

---

## 3. How AI services are discovered

Services are found by searching their requirements with this guide's custom SearchParameters (FHIR has none on `PlanDefinition.action.input/output`; load them on the registry server). `useContext` is not used.

| SearchParameter | Example |
|---|---|
| `input-modality` | `PlanDefinition?input-modality=http://dicom.nema.org/resources/ontology/DCM\|MR` |
| `input-body-site` | `PlanDefinition?input-body-site=http://snomed.info/sct\|69536005` |
| `input-code` (any input code) | `PlanDefinition?input-code=http://example.org/CodeSystem/aiscap-preferred-sequence\|flair` |
| `output-sop-class` | `PlanDefinition?output-sop-class=http://example.org/CodeSystem/aiscap-output-format\|segmentation` |
| `device-definition` | `…&_include=PlanDefinition:device-definition` (R6 server) |

Standard metadata search (`publisher`, `url`, `version`, `_profile`) works as usual. The exact check of a study evaluates the candidate's filters on the study's DICOM attributes. Value limits (slice thickness, age) are not searchable. CDS Hooks discovery lists only services with an `action.trigger`.

The searches were verified on a HAPI FHIR R5 server loaded with the examples and SearchParameters.

---

## 4. Examples (vendor Acme Imaging AI)

| Service | Input | Output |
|---|---|---|
| `AcmeLungNoduleDetection` | Thorax CT series up to 2.5 mm; age 18 or older | Segmentation + Structured Report |
| `AcmeHemorrhageDetection` | Head CT series up to 5 mm; age 18 or older | Secondary Capture + Structured Report |

`NLSTChestCTStudy` is an `AIScapImagingStudy` built from the NLST chest CT sample headers.

Both services reference the endpoint `AcmeAIDimseEndpoint` and the optional catalog entries `AcmeLungNoduleAIService` / `AcmeHemorrhageAIService`; optional deployment `AcmeHemorrhageDeviceAtHospital`.

### Demo: CDS Hooks discovery and study matching

[`demo/`](demo/README.md) runs the whole flow locally: a HAPI FHIR registry with the custom SearchParameters, a CDS Hooks discovery server that adds the `input.data` (action.input verbatim) and `output.format` extensions, and a client that maps DICOM headers to `AIScapImagingStudy` and matches studies against the discovered services.

```bash
sushi build . && demo/run-demo.sh --patient-age 62
```

---

## 5. Design history

1. **`DeviceDefinition.property` only.** Simple, but a flat list: no rules between fields and no standard search.
2. **`CapabilityStatement` + `OperationDefinition` with `Parameters` profiles.** Precise, but `inputProfile` must profile `Parameters`, discovery needs each vendor's base URL, and the operation is never invoked through FHIR.
3. **`PlanDefinition` with `ImagingStudy` profiles and FHIRPath invariants, plus a HAPI prefetch `Library`.** Validatable on FHIR data, but the services receive DICOM: implementers would have to build FHIR resources to use the rules.
4. **`PlanDefinition` with DICOM-mappable filters (current).** Filters on extension paths and the same-series rule are evaluable on DICOM; profiles are optional.

---

## 6. Building and validating

```bash
sushi build .                                   # FSH -> FHIR JSON
./_updatePublisher.sh && ./_genonce.sh          # full IG (output/index.html)

# standalone validation (validator_cli.jar from
# https://github.com/hapifhir/org.hl7.fhir.core/releases/latest)
R=fsh-generated/resources
java -jar validator_cli.jar -version 6.0.0-snapshot1 -ig fhir.dicom#2025.3.20250714 -ig "$R" "$R"

# try the discovery queries on a local HAPI server (R5)
docker run -d --rm --name hapi -p 8080:8080 -e hapi.fhir.fhir_version=R5 hapiproject/hapi:latest
# PUT the SearchParameter-*.json first, then PlanDefinition-* and DeviceDefinition-*
```

---

## 7. Open points

* Not yet covered: prior studies, patient sex, contrast, laterality, reconstruction kernel, kVp. Outputs state only the format, not the SR template.
* Body Part Examined needs the PS3.16 Annex L mapping to SNOMED CT; MR sequence has no standard DICOM code list.
* The same-series rule is a convention of this guide.
* CDS Hooks discovery endpoint to be implemented.
* The unused `AISModality` logical model; the 2 `fhir.dicom` dependency errors in the IG build.
