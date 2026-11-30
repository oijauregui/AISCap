# IHE AI Service Capabilities (IHEAISCap)

FHIR R6 (`6.0.0-snapshot1`) Implementation Guide, authored in FSH, for **discovering AI services for diagnostic imaging**. Clients can find services by:

* **who** provides them: vendor, product, version, intended use;
* **what data they need**: modality, anatomy, slice thickness, MR sequence, patient age, and rules between them (e.g. *CT ⇒ slice thickness ≤ 5 mm*);
* **what they produce**: DICOM Segmentation, Structured Report (TID 1500), Secondary Capture, and similar objects.

**Scope is discovery only.** Invoking a service, and recording its executions, is out of scope; the services themselves run over DICOM. Deployed instances and their DICOM endpoints can still be described with `Device` → `Endpoint`.

---

## Contents

1. [Approach](#1-approach)
2. [Model](#2-model)
3. [Input requirements](#3-input-requirements)
4. [Output description](#4-output-description)
5. [Discovery queries](#5-discovery-queries)
6. [Relation to the Clinical Reasoning module and CDS Hooks](#6-relation-to-the-clinical-reasoning-module-and-cds-hooks)
7. [Design history](#7-design-history)
8. [Examples](#8-examples)
9. [Building and validating](#9-building-and-validating)
10. [Known issues and open points](#10-known-issues-and-open-points)

---

## 1. Approach

Each AI service is a **`PlanDefinition`** (the Clinical Reasoning "knowledge artifact" resource) stored in a shared FHIR server:

* **`useContext`** (code `focus`) lists the accepted modalities and anatomy. This makes services findable with **standard** search parameters on any FHIR server.
* **`actor.option.typeCanonical`** points to the **`AIScapDeviceDefinition` DeviceDefinition**, the catalog entry with vendor, version, regulatory data and intended use. Deployed instances are `AIScapDevice` (`Device.definition` → `AIScapDeviceDefinition`), which reference their DICOM `Endpoint`s.
* **`action.input.requirement`** (`DataRequirement`) describes the **input data**:
  * `type = ImagingStudy` with `profile` = the service's ImagingStudy profile;
  * `codeFilter` (modality, anatomy) and `valueFilter` (slice thickness), which are searchable and can be turned into queries;
  * optionally `type = Patient` (e.g. adult patients).
* **`action.output.requirement`** describes the **output data**: `ImagingSelection` profiles that fix the DICOM SOP Class, with `codeFilter` on the produced object modality (SEG, SR).

DICOM acquisition attributes that `ImagingStudy` does not carry are added as **series extensions**: slice thickness and MR sequence.

---

## 2. Model

```mermaid
classDiagram
	direction LR

	namespace Service_definition {
		class AIScapPlanDefinition {
			<<PlanDefinition>>
			url, version, title, publisher, description 1..1
			useContext 1..* focus = modality / anatomy
			actor.option.typeCanonical 1..1 AIScapDeviceDefinition
			action.input.requirement 1..* DataRequirement
			action.output.requirement 1..* DataRequirement
			aisp-1 modality in useContext
			action.trigger named-event imaging-study-available
			library 1..1 contained prefetch Library
			aisp-2 ImagingStudy input with modality codes
			aisp-3 library resolves to contained Library
		}
	}

	namespace Input_requirements {
		class AIScapImagingStudy {
			<<ImagingStudy profile>>
			series 1..*
			series.modality CID 29 required
			series.extension[sliceThickness] 0..1 mm
			series.extension[mrSequence] 0..*
		}
		class VendorImagingStudy {
			<<ImagingStudy profile>>
			FHIRPath invariant
			e.g. head series AND CT le 5 mm OR MR with sequence
		}
		class AIScapAdultPatient {
			<<Patient profile>>
			birthDate 1..1
			ais-adult age ge 18
		}
	}

	namespace Output_description {
		class VendorOutputProfile {
			<<ImagingSelection profile>>
			modality e.g. SEG / SR
			instance.sopClass fixed SOP Class UID
		}
	}

	namespace Catalog_and_deployment {
		class AIScapDeviceDefinition {
			<<DeviceDefinition>>
			url, version
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
			property 1..* summary facts
		}
		class AIScapDevice {
			<<Device>>
			definition 1..1 canonical AIScapDeviceDefinition
			extension[endpoint] 1..*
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
		class AIScapInputCode {
			<<SearchParameter>>
			input-code token
		}
		class AIScapOutputCode {
			<<SearchParameter>>
			output-code token
		}
		class AIScapCatalogEntry {
			<<SearchParameter>>
			device-definition reference
		}
		class ImagingStudySliceThickness {
			<<SearchParameter>>
			slice-thickness quantity
		}
		class ImagingStudyMRSequence {
			<<SearchParameter>>
			mr-sequence token
		}
	}

	AIScapPlanDefinition --> AIScapDeviceDefinition : actor.option.typeCanonical
	AIScapPlanDefinition --> VendorImagingStudy : input.requirement.profile
	AIScapPlanDefinition --> AIScapAdultPatient : input.requirement.profile
	AIScapPlanDefinition --> VendorOutputProfile : output.requirement.profile
	AIScapImagingStudy <|-- VendorImagingStudy : derives
	AIScapDevice --> AIScapDeviceDefinition : definition
	AIScapDevice --> DICOMDimseEndpoint : endpoint ext
	AIScapDevice --> DICOMWebEndpoint : endpoint ext
	AIScapInputCode ..> AIScapPlanDefinition : searches
	AIScapOutputCode ..> AIScapPlanDefinition : searches
	AIScapCatalogEntry ..> AIScapPlanDefinition : searches
	ImagingStudySliceThickness ..> AIScapImagingStudy : searches
	ImagingStudyMRSequence ..> AIScapImagingStudy : searches
```

`VendorImagingStudy` and `VendorOutputProfile` stand for the profiles each vendor publishes for its service, e.g. `AcmeHemorrhageImagingStudy` or `AcmeLungNoduleSegmentation`.

| Artifact | File | Role |
|---|---|---|
| `AIScapPlanDefinition` | [discovery.fsh](input/fsh/discovery.fsh) | One discoverable AI service |
| `AIScapImagingStudy` | [discovery.fsh](input/fsh/discovery.fsh) | Base input study profile; services derive from it |
| `AIScapSliceThickness`, `AIScapMRSequence` | [discovery.fsh](input/fsh/discovery.fsh) | `ImagingStudy.series` extensions for DICOM attributes |
| `input-code`, `output-code`, `device-definition` | [discovery.fsh](input/fsh/discovery.fsh) | SearchParameters on `PlanDefinition` |
| `slice-thickness`, `mr-sequence` | [discovery.fsh](input/fsh/discovery.fsh) | SearchParameters on `ImagingStudy` |
| `AIScapAdultPatient` | [discovery-examples.fsh](input/fsh/discovery-examples.fsh) | Reusable patient requirement (age ≥ 18) |
| `AIScapDeviceDefinition` / `AIScapDevice` | [profiles.fsh](input/fsh/profiles.fsh) | Catalog entry / deployed instance |
| `DICOMDimseEndpoint` / `DICOMWebEndpoint` | [profiles.fsh](input/fsh/profiles.fsh) | DICOM endpoints of deployed instances |

---

## 3. Input requirements

### 3.1 `DataRequirement` on `ImagingStudy`

`DataRequirement.profile` is *"the profile of the required data"*, and `type` is *"the type name of a resource. For profiles, this value is set to the type of the base resource of the profile"*. The natural input is therefore a profile on the clinical data itself (`ImagingStudy`, `Patient`), not on `Parameters`.

```
action.input.requirement
  type        = ImagingStudy
  profile     = AcmeHemorrhageImagingStudy     ← full rules (validatable)
  codeFilter  path = modality                  code = DCM#CT, DCM#MR   ← searchable
  codeFilter  path = series.bodySite.concept   code = SCT#69536005     ← searchable
  valueFilter searchParam = slice-thickness  comparator = le  value = 5 mm   (simple ranges)
```

* List modalities as explicit `codeFilter.code`s, not only `valueSet`, so the `input-code` search finds them. Invariant `aisp-2` enforces this.
* `valueFilter.path` may only use plain element names, constant indexes and `.resolve()`, so it can't pick out an extension by URL. Extension-based filters use `valueFilter.searchParam` with the custom `slice-thickness` SearchParameter instead.

### 3.2 DICOM attributes as `ImagingStudy.series` extensions

| Extension | Type | DICOM source |
|---|---|---|
| `aiscap-slice-thickness` | Quantity (UCUM `mm`) | Slice Thickness (0018,0050) |
| `aiscap-mr-sequence` | CodeableConcept (local sequence VS, extensible) | Sequence Name (0018,0024), Scanning Sequence (0018,0020), … |

Add further extensions (kVp, contrast, reconstruction kernel, …) the same way, ideally each with a SearchParameter.

### 3.3 Rules between fields (FHIRPath invariants)

FHIR Patch is not the right tool: it is an operation that modifies resources. Rules are **invariants on the service's ImagingStudy profile**. They are written as "*the study has at least one series that …*", so localizers and other extra series don't make a study fail:

```fsh
Invariant: acme-ich-1
Description: "The study SHALL contain a head series that is either CT with slice thickness ≤ 5 mm, or MR with at least one sequence stated."
Severity: #error
Expression: "series.where(bodySite.concept.coding.where(system = 'http://snomed.info/sct' and code = '69536005').exists()
  and ((modality.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'CT').exists()
        and extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value.where(value <= 5).exists())
    or (modality.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'MR').exists()
        and extension('http://example.org/StructureDefinition/aiscap-mr-sequence').exists()))).exists()"
```

Write a numeric comparison as `….where(value <= 5).exists()` rather than `… .value <= 5`. The second form evaluates to empty when the value is missing, and the rule would then pass silently.

Results from the HL7 validator against `AcmeHemorrhageImagingStudy`:

| Study | Expected | Result |
|---|---|---|
| Head CT, 5 mm | pass | ✅ |
| Head CT, 7 mm | reject | ❌ `acme-ich-1` |
| Head CT, no slice thickness | reject | ❌ `acme-ich-1` |
| Head MR, no sequence | reject | ❌ `acme-ich-1` |
| Head MR with T2 sequence | pass | ✅ |
| Head CT 7 mm + thorax CT 1.25 mm (no qualifying head series) | reject | ❌ `acme-ich-1` |
| Head localizer 10 mm + head CT 5 mm | pass | ✅ |

Also tested: thorax CT at 3 mm is rejected by `acme-lung-1` (max 2.5 mm); a patient born in 2015 is rejected by `ais-adult`.

A consumer can therefore check "is this study suitable for this service?" by validating its `ImagingStudy` (e.g. produced from the DICOM headers) against the service's input profile.

---

## 4. Output description

Outputs are `ImagingSelection` profiles: an ImagingSelection points to DICOM instances and has `modality` and `instance.sopClass`. They are referenced from `action.output.requirement.profile`, with a `codeFilter` on `modality` so the output is searchable:

| Output | `modality` | `instance.sopClass` |
|---|---|---|
| Segmentation | `DCM#SEG` | `1.2.840.10008.5.1.4.1.1.66.4` |
| Comprehensive 3D SR (TID 1500) | `DCM#SR` | `1.2.840.10008.5.1.4.1.1.88.34` |
| Comprehensive SR | `DCM#SR` | `1.2.840.10008.5.1.4.1.1.88.33` |
| Secondary Capture | (source modality / `OT`) | `1.2.840.10008.5.1.4.1.1.7` |

`instance.sopClass` is of type `oid`, so it can't be used in a `codeFilter`. Discovery by output therefore uses `modality`, and the exact SOP Class is in the profile.

---

## 5. Discovery queries

Verified on a local HAPI FHIR JPA server (R5, which has the same `PlanDefinition` input/actor structure) loaded with the examples and custom SearchParameters:

| Question | Query | Result |
|---|---|---|
| Services accepting CT (standard search) | `PlanDefinition?context-type-value=focus$http://dicom.nema.org/resources/ontology/DCM\|CT` | Lung nodule, Hemorrhage |
| Services accepting MR (standard) | `PlanDefinition?context-type-value=focus$…DCM\|MR` | Hemorrhage |
| Services for the head (standard) | `PlanDefinition?context=http://snomed.info/sct\|69536005` | Hemorrhage |
| Input requirement includes CT (custom) | `PlanDefinition?input-code=http://dicom.nema.org/resources/ontology/DCM\|CT` | Lung nodule, Hemorrhage |
| Input requirement includes US | `PlanDefinition?input-code=…DCM\|US` | none |
| Produces a Segmentation (custom) | `PlanDefinition?output-code=…DCM\|SEG` | Lung nodule |
| CT in, SEG out | `PlanDefinition?input-code=…DCM\|CT&output-code=…DCM\|SEG` | Lung nodule |
| By vendor (standard) | `PlanDefinition?publisher=Acme` | both |
| Studies with a series ≤ 2.5 mm (custom) | `ImagingStudy?slice-thickness=le2.5\|http://unitsofmeasure.org\|mm` | Chest CT |
| Service + catalog entry (custom) | `PlanDefinition?input-code=…\|MR&_include=PlanDefinition:device-definition` | see note |

**Notes:**

* All AI service definitions can also be listed with the standard `PlanDefinition?_profile=http://example.org/StructureDefinition/aiscap-plan-definition`, provided instances declare `meta.profile`. This query was not run in the test.
* The `useContext` searches work on any FHIR server without configuration. The `input-code`, `output-code`, `device-definition`, `slice-thickness` and `mr-sequence` searches require loading the custom SearchParameters.
* `_include=PlanDefinition:device-definition` resolves the canonical to the `DeviceDefinition`. That needs `DeviceDefinition.url`, which exists only from R6, so it couldn't be shown on the R5 test server.
* `ImagingStudy` searches don't tie conditions to the same series: `modality=CT&slice-thickness=le5` could match a CT series plus a different thin series. A **composite** SearchParameter on `series` would fix this.

---

## 6. Relation to the Clinical Reasoning module and CDS Hooks

References: [Clinical Reasoning module](https://hl7.org/fhir/clinicalreasoning-module.html), [CDS on FHIR](https://hl7.org/fhir/clinicalreasoning-cds-on-fhir.html), [CDS Hooks](https://cds-hooks.hl7.org/).

**How CDS services are represented:**

* **CDS Hooks** advertises services on a discovery endpoint (`GET {base}/cds-services`). Each entry has:
  * `id`, `title`, `description`;
  * `hook`: the workflow point that triggers it;
  * `prefetch`: the data needed, as FHIR query templates;
  * `usageRequirements`.

  Responses are **cards** (`summary`, `detail`, `indicator`, `source`, `suggestions`, `links`).
* The **Clinical Reasoning module** maps:
  * service → `PlanDefinition` (`url` → `id`, `title`, `description`);
  * hook → `PlanDefinition.action.trigger` (`TriggerDefinition`, `named-event`);
  * prefetch → `DataRequirement`;
  * logic → CQL `Library` / `action.condition`;
  * response → `GuidanceResponse` + `RequestOrchestration` (cards → `RequestOrchestration.action`).

**How data requirements and outputs are expressed:**

* **Inputs:** `DataRequirement` (`type`, `profile`, `codeFilter`, `dateFilter`, `valueFilter`, `sort`, `limit`), mapped one-to-one to prefetch query URLs.
* **Outputs:** `PlanDefinition.action.output.requirement` (also a `DataRequirement`) at design time; cards / `RequestOrchestration` / `GuidanceResponse.result` at run time.

**What this IG reuses:**

| Clinical Reasoning / CDS Hooks | This IG |
|---|---|
| Service = `PlanDefinition` | `AIScapPlanDefinition` |
| Prefetch = `DataRequirement` | `action.input.requirement` on `ImagingStudy` / `Patient`, the `modality` filter repeated in a contained `Library` for CDS Hooks prefetch |
| Output = `action.output` | `action.output.requirement` on `ImagingSelection` profiles |
| `actor` / `participant` | `actor.option.typeCanonical` → `AIScapDeviceDefinition` DeviceDefinition |
| Hook / trigger | `action.trigger` named-event `imaging-study-available` (custom hook, used for CDS Hooks discovery) |
| Cards / `GuidanceResponse` | not used (no runtime) |

R5 core defined `CDSHooksServicePlanDefinition` and related profiles. They are **not** in the R6 `6.0.0-snapshot1` core package; the `cqf-cdsHooksEndpoint` extension is now in the FHIR extensions registry. CDS Hooks has no imaging hook (e.g. "study available") and returns cards rather than DICOM objects, so it doesn't fit imaging AI execution. For discovery, the `PlanDefinition` + `DataRequirement` part of the Clinical Reasoning module is what applies.

### 6.1 Publishing on a CDS Hooks discovery endpoint (HAPI)

A HAPI FHIR JPA server with Clinical Reasoning and CDS Hooks enabled publishes every stored PlanDefinition that has a `named-event` trigger on `GET /cds-services`. The conversion comes from [cqframework/clinical-reasoning](https://github.com/cqframework/clinical-reasoning), `CrDiscoveryElement` / `CrDiscoveryService`:

| CDS Hooks discovery | Taken from |
|---|---|
| `id` | `PlanDefinition.id` |
| `title`, `description` | `PlanDefinition.title`, `.description` |
| `hook` | first `action.trigger` with `type = named-event` → `name` |
| `prefetch` | `dataRequirement` of the Library referenced by `PlanDefinition.library` (or by `crmi-effectiveDataRequirements`); contained Libraries (`#id`) are supported |

To work with this, `AIScapPlanDefinition` requires:
* `action.trigger` (`named-event`, `imaging-study-available`);
* `library` → a contained Library with the `dataRequirement`s (invariant `aisp-3`). HAPI ignores `action.input` for prefetch.

Behaviour found when testing:
* HAPI turns each `codeFilter` into a prefetch query, using `codeFilter.path` with dots replaced by dashes as the search parameter name; `codeFilter.searchParam` is ignored. Only `modality` maps to a valid parameter: `series.bodySite.concept` would become `series-bodysite-concept` and make the client's prefetch fail. The contained Library therefore lists only the `modality` filter. Body site and slice thickness stay in `action.input` and the profile, so prefetch is a coarse pre-selection. (`cqf-fhirQueryPattern` could give an exact query, but as an opaque string; structured filters were preferred.)
* `valueFilter` (slice thickness) is ignored.
* A `Patient` prefetch is always added.
* The response is ISO-8859-1, so `≤` in titles and descriptions becomes `?`. The examples use plain text.

Tested with `hapiproject/hapi:latest` (`hapi.fhir.fhir_version=R5`, `hapi.fhir.cr.enabled=true`, `hapi.fhir.cdshooks.enabled=true`):
* both example services are listed with hook `imaging-study-available`;
* their prefetch queries return the patient and the patient's studies with the listed modalities;
* a PlanDefinition without a trigger is not listed.

See the IG page *CDS Hooks* (`input/pagecontent/cds-hooks.md`) for the full output.

---

## 7. Design history

Earlier iterations, now replaced by the current model:

1. **`DeviceDefinition.property` only.** A flat list: good for simple facts and a shared registry, but it can't express ranges tied to a modality or rules between fields, and has no standard search parameter.
2. **`CapabilityStatement` + `OperationDefinition` with `Parameters` input/output profiles.** Precise and validatable. However:
   * `OperationDefinition.inputProfile` must be a profile on **`Parameters`**: its definition says *"a constraint on the parameters resource as a whole"*, and the validator enforces it, so logical models aren't allowed;
   * discovery needs a known base URL per vendor;
   * the operation is never invoked through FHIR.
3. **`PlanDefinition` + `DataRequirement` on clinical resources (current).**
   * Searchable with standard (`useContext`) and custom (`input-code`, `output-code`) parameters.
   * Inputs are profiles on `ImagingStudy` / `Patient`, so real data can be validated against them.
   * DICOM attributes are added as series extensions.
   * Links to the `DeviceDefinition` catalog via `actor`.

---

## 8. Examples

Vendor **Acme Imaging AI**, in [discovery-examples.fsh](input/fsh/discovery-examples.fsh):

| Example | Type | Content |
|---|---|---|
| `AcmeLungNoduleDetection` | PlanDefinition | CT, thorax, series ≤ 2.5 mm, adult → Segmentation + TID 1500 SR |
| `AcmeHemorrhageDetection` | PlanDefinition | Head CT ≤ 5 mm **or** head MR with sequence, adult → Secondary Capture + Comprehensive SR |
| `AcmeLungNoduleImagingStudy`, `AcmeHemorrhageImagingStudy` | ImagingStudy profiles | Input rules (`acme-lung-1`, `acme-ich-1`) |
| `AcmeLungNoduleSegmentation`, `AcmeLungNoduleReport`, `AcmeHemorrhageOverlay`, `AcmeHemorrhageReport` | ImagingSelection profiles | Output objects (SOP Class fixed) |
| `AIScapAdultPatient` | Patient profile | Age ≥ 18 |
| `AcmeLungNoduleAIService`, `AcmeHemorrhageAIService` | DeviceDefinition (`AIScapDeviceDefinition`) | Catalog entries |
| `AcmeHemorrhageDeviceAtHospital` → `AcmeAIDimseEndpoint` | Device → Endpoint | Deployed instance and its DICOM receiver |
| `ChestCTStudy`, `HeadCTStudy`, `ExampleAdultPatient` | ImagingStudy / Patient | Data that meets the requirements |

---

## 9. Building and validating

```bash
sushi build .                                   # FSH -> FHIR JSON
./_updatePublisher.sh && ./_genonce.sh          # full IG (output/index.html)

# standalone validation (validator_cli.jar from
# https://github.com/hapifhir/org.hl7.fhir.core/releases/latest)
R=fsh-generated/resources
java -jar validator_cli.jar -version 6.0.0-snapshot1 -ig fhir.dicom#2025.3.20250714 -ig $R $R

# is a study suitable for a service?
java -jar validator_cli.jar -version 6.0.0-snapshot1 -ig fhir.dicom#2025.3.20250714 -ig $R \
  my-study.json -profile http://example.org/StructureDefinition/acme-hemorrhage-imaging-study

# try the discovery queries on a local HAPI server (R5)
docker run -d --rm --name hapi -p 8080:8080 -e hapi.fhir.fhir_version=R5 hapiproject/hapi:latest
# PUT the SearchParameter-*.json first, then PlanDefinition-*, DeviceDefinition-*, ImagingStudy-*, Patient-*
```

---

## 10. Known issues and open points

* The IG Publisher reports 2 errors about the `fhir.dicom` dependency: that package is built on FHIR 4.0.1, and its dependency entry doesn't point at an ImplementationGuide URL.
* The standalone validator reports *"Example URLs are not allowed"* for `example.org` identifiers and addresses in the examples. This is expected outside the IG Publisher.
* `AIScapDeviceDefinition` (`DeviceDefinition.property`) still has mandatory input-property slices that duplicate the `PlanDefinition` requirements. Consider relaxing them to `0..*` and keeping only searchable summary facts.
* A composite `ImagingStudy` SearchParameter (series modality + slice thickness) is needed for exact series-level search.
* `_include=PlanDefinition:device-definition` needs an R6 server (canonical `DeviceDefinition.url`).
* The `AISModality` logical model in [modality.fsh](input/fsh/modality.fsh) is unused and could be removed.
