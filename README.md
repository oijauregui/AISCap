# IHE AI Service Capabilities (IHEAISCap)

FHIR R6 (`6.0.0-snapshot1`) Implementation Guide, authored in FSH, for describing **AI services for diagnostic imaging**:

* **who** the service is: vendor, product, version, regulatory/intended use;
* **what data it needs**: modality, anatomy, slice thickness, patient age, MR sequence, and rules between them (e.g. *if CT then slice thickness ≤ 5 mm*);
* **what it produces**: DICOM Segmentation, Structured Report (TID 1500), Secondary Capture, and similar objects;
* **where it runs**: the runtime endpoints (DICOM DIMSE, DICOMweb, base URL).

The services themselves are **executed over DICOM** (DIMSE, DICOMweb, or UPS workitems). FHIR is used only to **describe** and **discover** them, and to **record** their executions. That boundary between the two standards is intentional.

---

## Contents

1. [Design options considered](#1-design-options-considered)
2. [Model](#2-model)
3. [Input and output data requirements](#3-input-and-output-data-requirements)
4. [Rules between fields (FHIRPath invariants)](#4-rules-between-fields-fhirpath-invariants)
5. [Linking the catalog (Device) and the contract (Operation)](#5-linking-the-catalog-device-and-the-contract-operation)
6. [Clinical Reasoning module and CDS Hooks](#6-clinical-reasoning-module-and-cds-hooks)
7. [Examples](#7-examples)
8. [Building and validating](#8-building-and-validating)
9. [Known issues and open points](#9-known-issues-and-open-points)

---

## 1. Design options considered

| Need | A. `DeviceDefinition` / `Device` in a shared registry | B. `CapabilityStatement` + `OperationDefinition` per vendor | Chosen: hybrid |
|---|---|---|---|
| Vendor, version, regulatory, intended use | ✅ native (`manufacturer`, `deviceVersion`, `regulatoryIdentifier`, `guideline.intendedUse`) | ⚠️ partial (`software`, `publisher`) | ✅ |
| Simple input facts (modality, age, sex) | ✅ `property` | ✅ | ✅ |
| Combined/conditional rules (≤ 5 mm, CT ⇒ …) | ❌ `property` is a flat list | ✅ profiles + invariants | ✅ |
| Output format (SEG / SR / SC) | ⚠️ `property` or `conformsTo` | ✅ `outputProfile` | ✅ |
| Runtime endpoint | ✅ `Device` + `Endpoint` | ✅ `implementation.url` | ✅ |
| Discovery across vendors | ✅ one database (needs a custom SearchParameter on `property`) | ❌ must know each base URL | ✅ |

The hybrid uses:

* **`CapabilityStatement`** for one vendor deployment, listing its services;
* **`OperationDefinition`** for one AI service, i.e. the **data contract**;
* **`Parameters` profiles** referenced from `inputProfile` / `outputProfile` for the detailed input and output requirements;
* **`DeviceDefinition` / `Device`**, kept for the product catalog and deployed instances, now linked to the contract.

### Why `Parameters` profiles and not logical models

`OperationDefinition.inputProfile` is typed `canonical(StructureDefinition)`, but its **definition** says: *"a single profile that covers all the parameters. The profile is a constraint on the parameters resource as a whole."* The HL7 validator enforces this, so a logical model there gives the error *"The 'in' profile … is not a profile on the 'Parameters' resource"*.

The comment on the element also says the constraints apply *"whether the operation is invoked by a POST with parameters or not"*. Using the profile to describe the payload of an operation carried over DICOM is therefore consistent with the specification.

To make clear that this is a description of the payload rather than a list of runtime arguments, all inputs are grouped under one `study` parameter and all outputs under `result`.

---

## 2. Model

```mermaid
classDiagram
	direction LR

	namespace Vendor_and_services {
		class AIServiceVendorCapabilityStatement {
			<<CapabilityStatement>>
			kind = instance
			publisher 1..1 : vendor name
			software.name / version 1..1
			implementation.url 1..1 : runtime base URL
			implementation.extension[endpoint] 0..*
			rest.operation 1..*
		}
		class AIServiceOperationDefinition {
			<<OperationDefinition>>
			version, title, publisher, description 1..1
			kind = operation, system = true
			inputProfile 1..1
			outputProfile 1..1
			parameter[study] in 1..1
			parameter[result] out 1..*
		}
	}

	namespace Data_requirements {
		class AIServiceInputParameters {
			<<Parameters profile>>
			parameter[study] 1..1
			part[modality] 1..* CID 29
			part[anatomy] 0..* CID 4
			part[sliceThickness] 0..1 mm
			part[sequence] 0..*
			part[patientAge] 0..1 a
			part[patientSex] 0..*
			part[priors] 0..1
		}
		class AIServiceOutputParameters {
			<<Parameters profile>>
			parameter[result] 1..*
			part[objectType] 1..1 SOP Class UID
			part[template] 0..1
			part[finding] 0..*
		}
		class VendorInputProfile {
			<<Parameters profile>>
			tightened cardinality
			fixed codes / narrower bindings
			minValue / maxValue
			FHIRPath invariants
		}
		class VendorOutputProfile {
			<<Parameters profile>>
			allowed objectType codes
			fixed finding codes
		}
		class AIServiceInputDefinition {
			<<StructureDefinition profile>>
			ais-input-1
		}
		class AIServiceOutputDefinition {
			<<StructureDefinition profile>>
			ais-output-1
		}
	}

	namespace Catalog_and_deployment {
		class AIService {
			<<DeviceDefinition>>
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
			property 1..* summary facts
			guideline.relatedArtifact
		}
		class AIServiceDevice {
			<<Device>>
			definition 1..1 canonical AIService
			extension[endpoint] 1..*
		}
	}

	namespace Clinical_reasoning {
		class DecisionSupportPlanDefinition {
			<<PlanDefinition>>
			type = eca-rule
			actor.option.typeCanonical
			action.trigger named-event
			action.input.requirement DataRequirement
			action.output.requirement DataRequirement
			action.definitionCanonical
		}
		class GuidanceResponse {
			<<GuidanceResponse>>
			moduleCanonical
			performer Device
			inputParameters
			outputParameters
			indicator
		}
	}

	namespace Endpoints {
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

	AIServiceVendorCapabilityStatement "1" --> "1..*" AIServiceOperationDefinition : rest.operation.definition
	AIServiceVendorCapabilityStatement --> DICOMDimseEndpoint : endpoint ext
	AIServiceVendorCapabilityStatement --> DICOMWebEndpoint : endpoint ext
	AIServiceOperationDefinition --> VendorInputProfile : inputProfile
	AIServiceOperationDefinition --> VendorOutputProfile : outputProfile
	AIServiceInputParameters <|-- VendorInputProfile : derives
	AIServiceOutputParameters <|-- VendorOutputProfile : derives
	VendorInputProfile ..> AIServiceInputDefinition : validated by
	VendorOutputProfile ..> AIServiceOutputDefinition : validated by
	AIService --> AIServiceOperationDefinition : guideline.relatedArtifact
	AIServiceDevice --> AIService : definition
	AIServiceDevice --> DICOMDimseEndpoint : endpoint ext
	AIServiceDevice --> DICOMWebEndpoint : endpoint ext
	DecisionSupportPlanDefinition --> AIServiceOperationDefinition : action.definitionCanonical
	DecisionSupportPlanDefinition --> AIService : actor.option.typeCanonical
	DecisionSupportPlanDefinition --> AIServiceVendorCapabilityStatement : actor.option.typeCanonical
	DecisionSupportPlanDefinition ..> VendorInputProfile : input.requirement.profile
	DecisionSupportPlanDefinition ..> VendorOutputProfile : output.requirement.profile
	GuidanceResponse --> DecisionSupportPlanDefinition : moduleCanonical
	GuidanceResponse --> AIServiceDevice : performer
	GuidanceResponse ..> VendorInputProfile : inputParameters conforms to
	GuidanceResponse ..> VendorOutputProfile : outputParameters conforms to
```

`VendorInputProfile` / `VendorOutputProfile` stand for the profiles each AI service publishes, e.g. `AcmeHemorrhageInput`. `DecisionSupportPlanDefinition` and `GuidanceResponse` are **examples** of the Clinical Reasoning pattern; they are not profiled yet.

| Artifact | File | Role |
|---|---|---|
| `AIServiceVendorCapabilityStatement` | [operations.fsh](input/fsh/operations.fsh) | One vendor deployment; lists its AI services |
| `AIServiceOperationDefinition` | [operations.fsh](input/fsh/operations.fsh) | One AI service; carries the data contract |
| `AIServiceInputParameters` / `AIServiceOutputParameters` | [operations.fsh](input/fsh/operations.fsh) | Base input/output data elements that services constrain |
| `AIServiceInputDefinition` / `AIServiceOutputDefinition` | [operations.fsh](input/fsh/operations.fsh) | Rules for the StructureDefinitions referenced by `inputProfile` / `outputProfile` |
| `AIServiceOutputObjectTypeVS` | [operations.fsh](input/fsh/operations.fsh) | DICOM SOP Classes (by UID) an AI service can produce |
| `AIService` (`DeviceDefinition`) / `AIServiceDevice` (`Device`) | [profiles.fsh](input/fsh/profiles.fsh) | Product catalog / deployed instance |
| `DICOMDimseEndpoint` / `DICOMWebEndpoint` | [profiles.fsh](input/fsh/profiles.fsh) | Runtime DICOM endpoints |
| `AIServiceEndpointReference` | [extensions.fsh](input/fsh/extensions.fsh) | Endpoint link from `Device` and `CapabilityStatement.implementation` |

---

## 3. Input and output data requirements

**Base input profile** `AIServiceInputParameters`. All parts sit under `parameter[study]`:

| Part | Type | Base cardinality | Binding / unit |
|---|---|---|---|
| `modality` | CodeableConcept | **1..\*** (every service must state it) | DICOM CID 29, required |
| `anatomy` | CodeableConcept | 0..\* | DICOM CID 4, required |
| `sliceThickness` | Quantity | 0..1 | UCUM `mm` |
| `sequence` | CodeableConcept | 0..\* | local sequence VS, extensible |
| `patientAge` | Quantity | 0..1 | UCUM `a` |
| `patientSex` | code | 0..\* | administrative-gender |
| `priors` | boolean | 0..1 | |

**Base output profile** `AIServiceOutputParameters`. One or more `parameter[result]`, each with:

| Part | Type | Base cardinality | Binding |
|---|---|---|---|
| `objectType` | Coding | **1..1** | DICOM SOP Class UID (`urn:ietf:rfc:3986`), e.g. Segmentation, Comprehensive (3D) SR, Secondary Capture, Parametric Map, KOS |
| `template` | string | 0..1 | e.g. `TID 1500` |
| `finding` | CodeableConcept | 0..\* | |

**What a service can do** in its own profile, derived from the base:

* make optional parts mandatory (`0..1` → `1..1`) or remove them (`0..0`);
* fix codes (`modality = DCM#CT`) or narrow bindings to a smaller value set;
* set ranges (`^maxValueQuantity = 2.5 'mm'`, `^minValueQuantity = 18 'a'`);
* add FHIRPath invariants for rules between fields (section 4).

A service **cannot** relax the base: SUSHI refuses `modality 0..1`.

**Enforcing that a service's profile derives from the base.** The FHIR validator does **not** follow the `inputProfile` canonical and check the target against `only Canonical(...)`. The derivation is therefore checked by validating the service's StructureDefinition itself against `AIServiceInputDefinition` / `AIServiceOutputDefinition`, using invariants `ais-input-1` / `ais-output-1`:

```
derivation = 'constraint' and type = 'Parameters'
  and baseDefinition = 'http://example.org/StructureDefinition/ai-service-input-parameters'
```

**Checking a study.** A consumer builds a `Parameters` instance from the DICOM header values and validates it against the service's `inputProfile`. That answers "can this study be sent to this service?" before anything is sent over DICOM.

---

## 4. Rules between fields (FHIRPath invariants)

FHIR Patch is **not** the right tool here: it is an operation that modifies resources, not a way to express constraints. Rules between fields are **invariants** (`obeys`) on the service's input profile, placed on `parameter[study]`:

```fsh
Invariant: acme-ich-1
Description: "If the modality is CT, the slice thickness SHALL be present and SHALL NOT exceed 5 mm."
Severity: #error
Expression: "part.where(name = 'modality').value.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'CT').exists() implies part.where(name = 'sliceThickness').value.where(value <= 5).exists()"

Invariant: acme-ich-2
Description: "If the modality is MR, at least one sequence SHALL be present."
Severity: #error
Expression: "part.where(name = 'modality').value.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'MR').exists() implies part.where(name = 'sequence').exists()"
```

Write the right-hand side as `….where(value <= 5).exists()`, not `… .value <= 5`. The second form evaluates to empty when slice thickness is missing, and the rule would then pass silently.

Results from the HL7 validator against `AcmeHemorrhageInput`:

| Study | Expected | Result |
|---|---|---|
| Head CT, 5 mm | pass | ✅ 0 errors |
| CT, 7 mm | reject | ❌ `acme-ich-1` |
| CT, no slice thickness | reject | ❌ `acme-ich-1` |
| MR, no sequence | reject | ❌ `acme-ich-2` |
| MR with T2 sequence | pass | ✅ 0 errors |
| US (not accepted) | reject | ❌ value set binding |

Against `AcmeLungNoduleInput`, CT at 3 mm (max 2.5) for a 12-year-old (min 18) is rejected by the `maxValue` and `minValue` checks.

---

## 5. Linking the catalog (Device) and the contract (Operation)

Without links, the `DeviceDefinition`/`Device` side and the `CapabilityStatement`/`OperationDefinition` side only meet at the `Endpoint`s. The links used now:

| From | To | Element | Notes |
|---|---|---|---|
| `AIService` (DeviceDefinition) | `OperationDefinition` | `guideline.relatedArtifact.resource` (`type = documentation`) | Standard element; "this product's data contract is this operation" |
| `PlanDefinition` | `OperationDefinition` | `action.definitionCanonical` | Standard; R6 allows `OperationDefinition` here |
| `PlanDefinition` | `AIService` and/or `CapabilityStatement` | `actor.option.typeCanonical` | Standard; R6 allows `DeviceDefinition` and `CapabilityStatement` |
| `GuidanceResponse` | `AIServiceDevice` | `performer` | Standard; the deployed instance that ran |
| `AIServiceDevice` | `AIService` | `definition` | Standard |
| `CapabilityStatement` / `Device` | `Endpoint` | `AIServiceEndpointReference` extension | R6 `Device` has no `endpoint` element |

There is still **no direct link** between `AIServiceDevice` and the vendor `CapabilityStatement`. R6 has no element for it; an extension would be needed if that link is wanted.

To avoid drift, treat the **input profile as the normative requirements** and keep `DeviceDefinition.property` only as a few **searchable summary facts** (modality, anatomy, output type).

---

## 6. Clinical Reasoning module and CDS Hooks

References: [Clinical Reasoning module](https://hl7.org/fhir/clinicalreasoning-module.html), [CDS on FHIR](https://hl7.org/fhir/clinicalreasoning-cds-on-fhir.html), [CDS Hooks](https://cds-hooks.hl7.org/).

### 6.1 How a CDS service is represented

**In CDS Hooks.** The service publishes a **discovery** endpoint (`GET {base}/cds-services`). Each service entry has:

| CDS Hooks field | Meaning |
|---|---|
| `id` | Service id; invoked at `POST {base}/cds-services/{id}` |
| `hook` | Workflow point when it is called, e.g. `patient-view`, `order-select`, `order-sign` |
| `title`, `description` | Human-readable metadata |
| `prefetch` | Data needed, as **FHIR query templates** such as `Patient/{{context.patientId}}` |
| `usageRequirements` | Free-text prerequisites |

The request carries `hook`, `hookInstance`, `context` (defined by the hook), `prefetch` results and `fhirServer`. The response is **cards** (`summary`, `detail`, `indicator` info/warning/critical, `source`, `suggestions`/`actions`, `links`) and, in CDS Hooks 2.0, `systemActions`.

**In the FHIR Clinical Reasoning module**, the CDS on FHIR page maps it as follows:

| CDS Hooks | FHIR Clinical Reasoning |
|---|---|
| Service | `PlanDefinition` (`url` minus base → `id`; `title`; `description`) |
| Hook | `PlanDefinition.action.trigger` (`TriggerDefinition`, `type = named-event`, `name` = hook), or a reusable `EventDefinition` |
| Hook context fields | `ParameterDefinition` (`name`, `min`/`max`, `type`, `profile`) |
| Prefetch | `DataRequirement` (on `PlanDefinition.action.input` or `Library.dataRequirement`) → FHIR query |
| Service logic | `PlanDefinition.library` (CQL `Library`) and `action.condition` expressions; evaluated with `PlanDefinition/$apply` |
| Response | `GuidanceResponse` + `RequestOrchestration` |
| Card / suggestion / action | `RequestOrchestration.action` / `.action.action` / `.action.action.action` |
| Card indicator | `RequestOrchestration.priority`; in R6 also `GuidanceResponse.indicator` (bound to `cdshooks-indicator`) |
| Request service | `GuidanceResponse.performer` (a `Device`) |

R5 core defined `CDSHooksServicePlanDefinition`, `CDSHooksGuidanceResponse` and `CDSHooksRequestOrchestration` profiles and a `cqf-cdsHooksEndpoint` extension. **These are not in the R6 `6.0.0-snapshot1` core package.** The extension now lives in the FHIR extensions pack, and the CDS-related profiles are expected to sit in the Clinical Reasoning IGs (CRMI / CPG).

### 6.2 How data requirements are expressed

`DataRequirement` describes **FHIR data** that a module needs:

* `type` (FHIR resource type) and `profile`;
* `subject`;
* `codeFilter` (`path` + `valueSet` / `code`);
* `dateFilter`;
* `valueFilter` (R6: `path`, `comparator`, value);
* `sort`, `limit`.

The CDS on FHIR page maps it directly to a prefetch query, e.g. `type` + `codeFilter` → `ImagingStudy?modality:in=…`.

### 6.3 How outputs are expressed

* **Design time:** `PlanDefinition.action.output.requirement` (a `DataRequirement`) says what resource types or profiles the action produces. `action.definitionCanonical` points to what is performed: an `ActivityDefinition`, or, in R6, an **`OperationDefinition`**.
* **Run time:** `GuidanceResponse`, which has `status`, `performer`, `outputParameters` (a `Parameters` reference), `result`, `dataRequirement` for data still needed, and in R6 also `inputParameters` and `indicator`. Proposed actions are in `RequestOrchestration`.

### 6.4 Fit for imaging AI and how it connects to this model

| Topic | Clinical Reasoning / CDS Hooks | Imaging AI need | How this IG connects |
|---|---|---|---|
| Service description | `PlanDefinition` | Product + data contract | `PlanDefinition.action.definitionCanonical` → `AIServiceOperationDefinition`; `actor.option.typeCanonical` → `AIService` / `CapabilityStatement` |
| Trigger | Hook = EHR workflow event | Study available / study opened in viewer | No standard imaging hook. The example uses a custom `named-event` `imaging-study-available`; FHIRcast `ImagingStudy-open` is a candidate |
| Input requirements | `DataRequirement` on **FHIR** resources (prefetch) | DICOM-level attributes (slice thickness, sequence, kVp) | `ImagingStudy` + `codeFilter` covers modality/body site only (R6 `ImagingStudy.series` has no slice thickness). The DICOM-level rules are referenced as `requirement.type = Parameters` + `requirement.profile = AcmeHemorrhageInput` |
| Rules between inputs | CQL / FHIRPath `action.condition` | CT ⇒ ≤ 5 mm | FHIRPath invariants on the input profile; could also be an `action.condition` expression |
| Output | Cards / `RequestOrchestration` | DICOM SEG / SR / SC | `action.output.requirement` (`ImagingSelection`, `Observation`) + `Parameters` profile `AcmeHemorrhageOutput` |
| Transport | HTTPS JSON (CDS Hooks) | DICOM DIMSE / DICOMweb / UPS | `CapabilityStatement.implementation` + `Endpoint` |
| Execution record | `GuidanceResponse` | Which device processed which study and what it produced | `GuidanceResponse.performer` → `AIServiceDevice`; `inputParameters` / `outputParameters` → instances of the service's input/output profiles |

**Conclusions:**

* `PlanDefinition` is a good **standard bridge**. Without extensions, it links the catalog (`DeviceDefinition`), the deployment (`CapabilityStatement`) and the contract (`OperationDefinition` + `Parameters` profiles).
* `GuidanceResponse` records **executions**, linking the deployed `Device` to the input and output `Parameters` instances.
* CDS Hooks itself is aimed at **EHR-workflow, card-returning** services with FHIR prefetch. Imaging AI that returns DICOM objects over DICOM does not fit it directly. A CDS Hooks façade would make sense only for a viewer- or EHR-facing triage notification, with the hemorrhage result returned as a card.

---

## 7. Examples

Vendor **Acme Imaging AI** ([operations-examples.fsh](input/fsh/operations-examples.fsh), [clinical-reasoning-examples.fsh](input/fsh/clinical-reasoning-examples.fsh)):

| Example | Type | Content |
|---|---|---|
| `AcmeAICapabilityStatement` | CapabilityStatement | Vendor deployment with 2 operations, DIMSE endpoint `ACME_AI` |
| `AcmeLungNoduleDetection` | OperationDefinition | CT, thorax, slice ≤ 2.5 mm, age ≥ 18 → Segmentation + Comprehensive 3D SR (TID 1500) |
| `AcmeHemorrhageDetection` | OperationDefinition | CT or MR, head; CT ⇒ ≤ 5 mm; MR ⇒ sequence → Secondary Capture + Comprehensive SR |
| `AcmeLungNoduleInput/Output`, `AcmeHemorrhageInput/Output` | Parameters profiles | Each service's input/output contract |
| `ChestCTStudyForLungNodule`, `HeadCTStudyForHemorrhage` | Parameters | Study descriptions that satisfy each service's requirements |
| `AcmeHemorrhageAIService` | DeviceDefinition (`AIService`) | Catalog entry; `guideline.relatedArtifact` → `AcmeHemorrhageDetection` |
| `AcmeHemorrhageDeviceAtHospital` | Device (`AIServiceDevice`) | Deployed instance → `AcmeAIDimseEndpoint` |
| `AcmeHemorrhageDecisionSupport` | PlanDefinition | Trigger, input/output `DataRequirement`s, actor, `definitionCanonical` → OperationDefinition |
| `HemorrhageGuidanceResponse` + `HemorrhageResultObjects` | GuidanceResponse + Parameters | One run: performer device, input study, output objects, indicator `warning` |

---

## 8. Building and validating

```bash
# compile FSH
sushi build .

# full IG
./_updatePublisher.sh && ./_genonce.sh

# standalone validation (download validator_cli.jar from
# https://github.com/hapifhir/org.hl7.fhir.core/releases/latest)
R=fsh-generated/resources
java -jar validator_cli.jar -version 6.0.0-snapshot1 \
  -ig fhir.dicom#2025.3.20250714 -ig $R \
  $R/OperationDefinition-*.json $R/Parameters-*.json $R/PlanDefinition-*.json

# check a service's input profile derives from the base
java -jar validator_cli.jar -version 6.0.0-snapshot1 -ig $R \
  $R/StructureDefinition-acme-hemorrhage-input.json \
  -profile http://example.org/StructureDefinition/ai-service-input-definition

# check whether a study is acceptable for a service
java -jar validator_cli.jar -version 6.0.0-snapshot1 -ig fhir.dicom#2025.3.20250714 -ig $R \
  my-study.json -profile http://example.org/StructureDefinition/acme-hemorrhage-input
```

---

## 9. Known issues and open points

* [modality.fsh](input/fsh/modality.fsh) (`AISModality` logical model) produces 7 SUSHI errors because of its indentation. It has been superseded by `AIServiceInputParameters`.
* The standalone validator reports *"Example URLs are not allowed"* for `example.org` identifiers and addresses in the examples. This is expected outside the IG Publisher.
* A required binding is **not** checked against a code fixed in a derived profile. If a service fixes a valid code outside the base value set, validation passes. Add an invariant or a terminology check if this matters.
* `DeviceDefinition.property` has no standard search parameter. Define a composite `SearchParameter` (type + value) if the registry is queried by property.
* There is no standard CDS Hooks hook for imaging events (a custom `imaging-study-available` hook or FHIRcast is needed).
* There is no standard element linking `Device` ↔ `CapabilityStatement`.
* `PlanDefinition` / `GuidanceResponse` are examples only. Consider profiling them, possibly on CRMI / CPG profiles.
