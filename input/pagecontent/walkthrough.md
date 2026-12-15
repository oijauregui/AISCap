This page walks through how an imaging AI service is **defined** and how it is **discovered**, and lists what is still open.

The AI services themselves are invoked over DICOM (DIMSE, DICOMweb, UPS). FHIR is used only to describe and find them, so every requirement below is written so that an implementer can evaluate it on DICOM attributes without building FHIR resources.

### 1. How an AI service is defined

One AI service = one `PlanDefinition` ([AIScapPlanDefinition](StructureDefinition-aiscap-plan-definition.html)) plus a catalog entry `DeviceDefinition` ([AIScapDeviceDefinition](StructureDefinition-AIScapDeviceDefinition.html)).

```mermaid
flowchart LR
  PD["PlanDefinition<br/>AIScapPlanDefinition<br/>title, version, publisher, description<br/>useContext focus: modality, anatomy"]
  DD["DeviceDefinition<br/>AIScapDeviceDefinition<br/>manufacturer, version, regulatory, intended use"]
  DEV["Device<br/>AIScapDevice"]
  EP["Endpoint<br/>DICOM DIMSE / DICOMweb"]
  ACT["action<br/>trigger imaging-study-available"]
  IN["input.requirement<br/>type ImagingStudy<br/>codeFilter + valueFilter"]
  OUT["output.requirement<br/>type ImagingSelection<br/>codeFilter + valueFilter"]
  PD -- "actor.option.typeCanonical" --> DD
  DEV -- "definition" --> DD
  DEV -- "endpoint extension" --> EP
  PD --> ACT
  ACT --> IN
  ACT --> OUT
```

| Part | Element | Content |
| --- | --- | --- |
| Identity | `url`, `version`, `title`, `publisher`, `description`, `status` | Who provides the service and what it does |
| Catalog entry | `actor.option.typeCanonical` → `AIScapDeviceDefinition` | Product data: manufacturer, version, intended use, identifiers |
| Discovery summary | `useContext` (code `focus`) | Accepted modalities (DICOM codes, at least one: rule `aisp-1`) and anatomy (SNOMED CT) |
| Input requirements | `action.input.requirement` | Filters on `ImagingStudy` (section 1.1) |
| Output description | `action.output.requirement` | Filters on `ImagingSelection` (section 1.3) |
| CDS Hooks hook | `action.trigger` | `named-event` `imaging-study-available` |
| Deployment | `Device.definition` → `DeviceDefinition`; `Device` → `Endpoint` | A deployed instance and its DICOM endpoints (optional) |

#### 1.1 Input requirements: filters on ImagingStudy

Each input requirement is a `DataRequirement` with `type = ImagingStudy` and a list of filters, all of which must hold (AND):

* **`codeFilter`**: the element at `path` has one of the listed codes (modality, body site, MR sequence).
* **`valueFilter`**: the element at `path` compares to a value (`le 5 mm`, `ge 18 a`).

DICOM attributes that `ImagingStudy` does not carry are added as **extensions**, and filters point at them with FHIRPath `extension('url')` (allowed by the restricted "Simple" FHIRPath subset used for these paths):

| Requirement | Filter path | DICOM attribute |
| --- | --- | --- |
| Modality | `series.modality` | Modality (0008,0060) |
| Anatomy | `series.bodySite.concept` | Anatomic Region Sequence (0008,2218), or Body Part Examined (0018,0015) mapped to SNOMED CT through DICOM PS3.16 Annex L |
| Slice thickness | `series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value` | Slice Thickness (0018,0050) |
| MR sequence | `series.extension('http://example.org/StructureDefinition/aiscap-mr-sequence').value` | Scanning Sequence (0018,0020), Sequence Name (0018,0024), … (interpretation implementation-defined) |
| Patient age | `extension('http://example.org/StructureDefinition/aiscap-patient-age').value` | Patient's Age (0010,1010), or Patient's Birth Date (0010,0030) and Study Date (0008,0020) |

The first two rows follow the [ImagingStudy DICOM mapping](https://build.fhir.org/imagingstudy-mappings.html#dicom); the extensions carry their own DICOM mapping. The extensions are [Series Slice Thickness](StructureDefinition-aiscap-slice-thickness.html), [Series MR Sequence](StructureDefinition-aiscap-mr-sequence.html) and [Patient Age at Study](StructureDefinition-aiscap-patient-age.html).

**Same-series rule.** All filters of one requirement whose path starts with `series.` SHALL be satisfied by the **same series** (FHIR does not define this; this guide does). "Thorax CT with slice thickness up to 2.5 mm" therefore means one series that is CT, thorax and thin, not a CT series plus a different thin series.

Example (Acme Lung Nodule Detection):

```
input.requirement  type = ImagingStudy
  codeFilter   series.modality = DCM#CT
  codeFilter   series.bodySite.concept = SCT#816094009 (thorax)
  valueFilter  series.extension('…aiscap-slice-thickness').value  le 2.5 mm
  valueFilter  extension('…aiscap-patient-age').value              ge 18 a
```

#### 1.2 Alternatives (OR)

Filters only combine with AND. Alternatives are expressed as **sub-actions** of an action with `selectionBehavior = any`; each sub-action holds one complete set of input requirements (rule `aisp-3`).

Example (Acme Intracranial Hemorrhage Detection): *head CT up to 5 mm* **or** *head MR, T2-weighted or FLAIR*:

```
action  detect-hemorrhage   selectionBehavior = any   (trigger, outputs)
  ├─ action head-ct  input: series.modality = CT, series.bodySite = Head, slice thickness le 5 mm, age ge 18 a
  └─ action head-mr  input: series.modality = MR, series.bodySite = Head, MR sequence in {T2, FLAIR}, age ge 18 a
```

Every action without sub-actions must list its accepted modalities as `series.modality` codes (rule `aisp-2`), so that each alternative is findable by modality.

Logic that cannot be written as alternatives of AND-filters can be added as an optional `requirement.profile` (a FHIR profile with invariants). It is informative only: it applies to FHIR data, not to the DICOM data the service receives. See [Input Conditions](input-conditions.html).

#### 1.3 Output description: filters on ImagingSelection

Each output is a `DataRequirement` with `type = ImagingSelection`:

| Filter | Path | DICOM attribute |
| --- | --- | --- |
| `codeFilter` | `modality` (e.g. `DCM#SEG`, `DCM#SR`) | Modality (0008,0060) of the produced series |
| `valueFilter` `eq` (string) | `instance.sopClass` (e.g. `urn:oid:1.2.840.10008.5.1.4.1.1.66.4`) | SOP Class UID (0008,0016) |

### 2. How AI services are discovered

The service definitions are stored on a FHIR server (a registry). A client searches them in three ways.

**a) Standard search, no server configuration**, using `useContext`:

| Question | Query |
| --- | --- |
| Services accepting CT | `PlanDefinition?context-type-value=focus$http://dicom.nema.org/resources/ontology/DCM\|CT` |
| Services for the head | `PlanDefinition?context=http://snomed.info/sct\|69536005` |
| Services by vendor | `PlanDefinition?publisher=Acme` |
| All AI services | `PlanDefinition?_profile=http://example.org/StructureDefinition/aiscap-plan-definition` (if instances declare `meta.profile`) |

**b) Search on the requirements** with this guide's SearchParameters (to be loaded on the server). They index the codes of input and output `codeFilter`s at any action level, including alternatives:

| Question | Query |
| --- | --- |
| Input requirement includes MR | `PlanDefinition?input-code=http://dicom.nema.org/resources/ontology/DCM\|MR` |
| Accepts FLAIR series | `PlanDefinition?input-code=http://example.org/CodeSystem/aiscap-preferred-sequence\|flair` |
| Produces a Segmentation | `PlanDefinition?output-code=http://dicom.nema.org/resources/ontology/DCM\|SEG` |
| CT in, Segmentation out | `PlanDefinition?input-code=…\|CT&output-code=…\|SEG` |
| Service with its catalog entry | `PlanDefinition?…&_include=PlanDefinition:device-definition` |

These queries were run on a HAPI FHIR R5 server loaded with the examples and return the expected services (R6 server: not yet available).

**c) Exact check against a study.** Search narrows candidates by code. To decide whether a given study is suitable, the client evaluates the candidate's filters on the study's DICOM attributes (same-series rule, alternatives, comparisons). Value limits (slice thickness, age) are not searchable; they are checked in this step.

**CDS Hooks.** A service can also be advertised on a CDS Hooks discovery endpoint: `id`, `title`, `description` come from the PlanDefinition and `hook` from `action.trigger`. See [CDS Hooks](cds-hooks.html).

**Deployment and endpoint.** From a chosen service: `DeviceDefinition` (via `actor`) → deployed `Device?definition=<DeviceDefinition url>` → its `Endpoint`s (Device endpoint extension).

### 3. Open points

* **Catalog duplication.** `AIScapDeviceDefinition` still requires input properties (acquisition, anatomy, patient age, preferred sequence, …) that repeat the PlanDefinition requirements. Make them optional or remove them, and keep the DeviceDefinition for product and regulatory data.
* **Requirements not covered yet:** prior studies (a second ImagingStudy input?), patient sex (Patient's Sex (0010,0040)), contrast, laterality, reconstruction kernel, kVp. Each needs an extension (or a native element) and a DICOM mapping.
* **SR template.** "TID 1500" cannot be expressed on `ImagingSelection`; an extension or a code on the output requirement is needed.
* **Terminology for body site and MR sequence.** Body Part Examined is a code string, not SNOMED CT; the PS3.16 Annex L mapping must be applied. MR sequence has no standard DICOM code list; the local code system needs agreement.
* **Searching on value limits.** "Services that accept 3 mm slices" is not searchable; it is checked per candidate (2c).
* **Same-series rule and alternatives** are conventions of this guide; generic FHIR tools do not know them.
* **CDS Hooks discovery implementation** for these PlanDefinitions (reading `action.input` directly) is still to be built.
* **Clean-up.** The unused `AISModality` logical model; the `fhir.dicom` dependency errors in the IG build.
