{% raw %}
### 1. How an AI service is defined

One AI service = one `PlanDefinition` resource ([AIScapPlanDefinition](StructureDefinition-aiscap-plan-definition.html)) that represents Clinical Decision Support services as defined in the [FHIR Clinical reasoning module](https://build.fhir.org/clinicalreasoning-cds-on-fhir.html#consuming-decision-support). The PlanDefinition itself carries the service's provenance (vendor, version, intended use) and its runtime endpoint; a catalog entry `DeviceDefinition` ([AIScapDeviceDefinition](StructureDefinition-AIScapDeviceDefinition.html)) and a deployed `Device` are optional.


```mermaid
flowchart LR
  PD["PlanDefinition<br/>AIScapPlanDefinition<br/>publisher = vendor, version, usage = intended use<br/>title, description"]
  EP["Endpoint<br/>DICOM DIMSE / DICOMweb"]
  DD["DeviceDefinition<br/>AIScapDeviceDefinition<br/>(optional catalog entry)"]
  DEV["Device<br/>AIScapDevice<br/>(optional deployment)"]
  ACT["action"]
  IN["input.requirement<br/>type ImagingStudy<br/>codeFilter + valueFilter"]
  OUT["output<br/>extension dicomSopClass: SR, PR, SC, SEG, ...<br/>requirement.type ImagingSelection"]
  PD -- "actor.option.typeReference" --> EP
  PD -. "actor.option.typeCanonical (optional)" .-> DD
  DEV -. "definition" .-> DD
  PD --> ACT
  ACT --> IN
  ACT --> OUT
```

PlanDefinition elements represent the following *attributes of each AI CDS Service*:

| Part | Element | Content |
| --- | --- | --- |
| Identity | `url`, `title`, `description`, `status` | What the service is and does |
| Vendor / manufacturer | `publisher` (1..1) | Who provides the AI service |
| Version | `version` (1..1) | Version of the AI service; by convention the AI software version |
| Intended use | `usage` (1..1) | Clinical intended use of the AI service (markdown) |
| Runtime endpoint | `actor.option.typeReference` → `Endpoint` (`type = device`) | DICOM DIMSE / DICOMweb endpoint the service receives studies on (optional) |
| Input requirements | `action.input.requirement` | Filters on `ImagingStudy` (section 1.1). They are also what services are searched on (section 2) |
| Output description | `action.output` | DICOM SOP Class of each returned object (format + optional UID), in `extension[dicomSopClass]` (section 1.3) |
| Catalog entry | `actor.option.typeCanonical` → `AIScapDeviceDefinition` (`type = device`) | Optional product-level detail. |
| CDS Hooks hook | `action.trigger` (0..1) | `named-event` `imaging-study-available`. **Optional, allows using CDS Hooks Discovery API implementations** (see [section 3](#3-integration-with-cds-hooks)) |
| Deployment | `Device.definition` → `DeviceDefinition` | **Optional allows using the AI Transparency on FHIR Device profile to reference AI Generated data downstream** (see [section 4](#4-ai-transparency-on-fhir)) |

> **`action.trigger` is optional, but required for CDS Hooks.** Leave it out if the service only needs to be found through FHIR search. Add it (`type = named-event`, `name = imaging-study-available`, on the top-level action) if the service must be advertised on a CDS Hooks discovery endpoint: services without it are not listed there, and the trigger name becomes the CDS Hooks hook.

Every actor option states `type = device` and references the endpoint, the catalog entry, or both (rule `aisp-4`). Example: `actor.option[0]` = `typeReference` → `Endpoint/AcmeAIDimseEndpoint`, `actor.option[1]` = `typeCanonical` → `DeviceDefinition/AcmeLungNoduleAIService`.

> **DeviceDefinition / Device are optional.** Vendor, version, intended use and endpoint are in the PlanDefinition, so a service can be fully described without them. They add product-level or deployment detail, and a `Device` is what AI-generated data can point back to (see [section 4](#4-ai-transparency-on-fhir)).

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

**Caveat: Same-series rule.** All filters of one requirement whose path starts with `series.` SHALL be satisfied by the **same series** (FHIR does not define this; this guide does). "Thorax CT with slice thickness up to 2.5 mm" therefore means one series that is CT, thorax and thin, not a CT series plus a different thin series.

Example (Acme Lung Nodule Detection):

```
input.requirement  type = ImagingStudy
  codeFilter   series.modality = DCM#CT
  codeFilter   series.bodySite.concept = SCT#816094009 (thorax)
  valueFilter  series.extension('…aiscap-slice-thickness').value  le 2.5 mm
  valueFilter  extension('…aiscap-patient-age').value              ge 18 a
```

#### 1.3 Output description: DICOM SOP Class of the returned objects

Each `action.output` is one DICOM object the service returns. Its kind is stated in the [DICOM SOP Class](StructureDefinition-aiscap-dicom-sop-class.html) extension on the output, as a CodeableConcept with:

* **`coding[format]` (mandatory):** the generic format, i.e. the SOP Class family, from [AIScapOutputFormat](CodeSystem-aiscap-output-format.html). This is what clients search on.
* **`coding[sopClassUid]` (optional):** the exact SOP Class UID, coded as `urn:ietf:rfc:3986` / `urn:oid:<UID>`, from [AIScapDicomSopClassVS](ValueSet-aiscap-dicom-sop-class.html) (extensible).

```
action.output
  extension[dicomSopClass]
    coding[format]       = AIScapOutputFormat#structured-report
    coding[sopClassUid]  = urn:ietf:rfc:3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.33  (Comprehensive SR Storage)
  requirement.type       = ImagingSelection
```

`requirement.type = ImagingSelection` says "DICOM SOP instances": `ImagingSelection` is FHIR's representation of a selection of DICOM instances, so it maps directly to the returned DICOM objects. No `ImagingSelection` resource is ever created. The requirement is needed only because FHIR requires every output to have one (rule `pld-1`).

| Format (`coding[format]`) | SOP Classes in AIScapDicomSopClassVS (`coding[sopClassUid]`) |
| --- | --- |
| `structured-report` | Basic Text SR (…88.11), Enhanced SR (…88.22), Comprehensive SR (…88.33), Comprehensive 3D SR (…88.34) |
| `presentation-state` | Grayscale (…11.1), Color (…11.2), Pseudo-Color (…11.3) Softcopy Presentation State |
| `secondary-capture` | Secondary Capture Image (…7), Multi-frame True Color Secondary Capture (…7.4) |
| `segmentation` | Segmentation (…66.4), Surface Segmentation (…66.5) |
| `parametric-map` | Parametric Map (…30) |
| `key-object-selection` | Key Object Selection Document (…88.59) |
| `encapsulated-document` | Encapsulated PDF (…104.1) |

UIDs abbreviated: `…` = `1.2.840.10008.5.1.4.1.1.`. DICOM does not publish a FHIR code system or value set of SOP Classes (none in the `fhir.dicom` package, FHIR core or HL7 terminology), so AIScapDicomSopClassVS is a local selection of SOP Class UIDs from DICOM PS3.4 / PS3.6. The SR template (e.g. TID 1500) and the content (e.g. which findings) are not part of the output description.

### 2. How AI services are discovered

The service definitions are stored on a FHIR server (a registry). Services are found by searching their **requirements** directly, with this guide's custom SearchParameters. FHIR defines no standard search parameter on `PlanDefinition.action.input` or `.output`, so the registry must load these SearchParameter resources once. The requirements are not repeated anywhere else for discovery (e.g. in `useContext`).

**a) Search on the requirements** (at any action level, including alternatives):

| SearchParameter | Indexes | Example |
| --- | --- | --- |
| [`input-modality`](SearchParameter-aiscap-input-modality.html) | input `codeFilter` on `series.modality` | `PlanDefinition?input-modality=http://dicom.nema.org/resources/ontology/DCM\|MR` |
| [`input-body-site`](SearchParameter-aiscap-input-body-site.html) | input `codeFilter` on `series.bodySite.concept` | `PlanDefinition?input-body-site=http://snomed.info/sct\|69536005` (head) |
| [`input-code`](SearchParameter-aiscap-input-code.html) | any input `codeFilter` code (modality, anatomy, MR sequence, ...) | `PlanDefinition?input-code=http://example.org/CodeSystem/aiscap-preferred-sequence\|flair` |
| [`output-sop-class`](SearchParameter-aiscap-output-sop-class.html) | output format code and SOP Class UID | `PlanDefinition?output-sop-class=http://example.org/CodeSystem/aiscap-output-format\|segmentation` |
| [`device-definition`](SearchParameter-aiscap-catalog-entry.html) | the catalog entry | `PlanDefinition?…&_include=PlanDefinition:device-definition` |

Parameters combine with AND, e.g. *head MR in, DICOM Structured Report out*:

```
PlanDefinition?input-modality=http://dicom.nema.org/resources/ontology/DCM|MR
              &input-body-site=http://snomed.info/sct|69536005
              &output-sop-class=http://example.org/CodeSystem/aiscap-output-format|structured-report
```

Note that a search matches codes anywhere in the service, also across alternatives: a service with *CT of the head* **or** *MR of the thorax* matches `input-modality=CT&input-body-site=thorax`. The exact check (c) resolves this.

**b) Standard metadata search** (no extra SearchParameters needed):

| Question | Query |
| --- | --- |
| Services by vendor | `PlanDefinition?publisher=Acme` |
| A service by URL / version | `PlanDefinition?url=…&version=…` |
| All AI services | `PlanDefinition?_profile=http://example.org/StructureDefinition/aiscap-plan-definition` (if instances declare `meta.profile`) |

**c) Exact check against a study.** Search narrows candidates by code. To decide whether a given study is suitable, the client evaluates the candidate's filters on the study's DICOM attributes (same-series rule, alternatives, comparisons). Value limits (slice thickness, age) are not searchable; they are checked in this step.

**CDS Hooks.** Services can also be discovered through a CDS Hooks discovery endpoint; see [section 3](#3-integration-with-cds-hooks).

**Endpoint.** The runtime DICOM endpoint of a chosen service is in `actor.option.typeReference`; `_include` it or read the referenced `Endpoint`. Optional catalog and deployment details: `DeviceDefinition` (via `actor.option.typeCanonical`) → `Device?definition=<DeviceDefinition url>`.

### 3. Integration with CDS Hooks

The AI service definitions can also be offered through **[CDS Hooks](https://cds-hooks.hl7.org/)**, so that CDS clients (EHRs, RIS, PACS, viewers) discover AI services with the standard CDS Hooks discovery API instead of a FHIR search. The mapping follows the FHIR [Clinical Reasoning module](https://hl7.org/fhir/clinicalreasoning-cds-on-fhir.html): a CDS service corresponds to a `PlanDefinition`, its hook to `action.trigger`, and its prefetch to `DataRequirement`s.

A CDS Hooks server publishes the services on its discovery endpoint:

```
GET {baseUrl}/cds-services   →   { "services": [ ... one entry per AIScapPlanDefinition with a trigger ... ] }
```

#### 3.1 Mapping to the discovery API

| CDS Hooks discovery field | Taken from the PlanDefinition | Notes |
| --- | --- | --- |
| `id` | `id` | The service is invoked at `POST {baseUrl}/cds-services/{id}` |
| `hook` | `action.trigger.name` (`type = named-event`) | `imaging-study-available`. **Only PlanDefinitions with an `action.trigger` are listed**; the trigger is optional in the profile |
| `title` | `title` | |
| `description` | `description` | |
| `prefetch` | `action.input.requirement` filters that have a **standard** FHIR search parameter | `series.modality` → `modality`, `series.bodySite.concept` → `body-site`, plus `patient={{context.patientId}}` |
| `usageRequirements` | the remaining input filters, as text | Slice thickness, MR sequence, patient age: no standard search parameter, so they cannot be prefetch query parameters |

Prefetch templates are FHIR queries that the CDS client runs against **its own** FHIR server, so they may only use standard search parameters. Requirements on extensions (slice thickness, MR sequence, age) stay in the PlanDefinition and are evaluated on the DICOM data (section 2c). The outputs (`action.output`), the provenance (`publisher`, `version`, `usage`) and the endpoint and catalog entry (`actor`) have no field in the discovery response; clients that need them read the PlanDefinition by its `id`.

#### 3.2 Worked example: Acme Lung Nodule Detection

**Step 1: the PlanDefinition** (abridged from the [example](PlanDefinition-AcmeLungNoduleDetection.html)). The service accepts a thorax CT series with slice thickness up to 2.5 mm, for adult patients, and returns a Segmentation and a Structured Report.

```json
{
  "resourceType": "PlanDefinition",
  "id": "AcmeLungNoduleDetection",
  "url": "http://example.org/PlanDefinition/AcmeLungNoduleDetection",
  "version": "2.1.0",
  "title": "Acme Lung Nodule Detection",
  "publisher": "Acme Imaging AI",
  "description": "Detects and segments pulmonary nodules on chest CT (slice thickness up to 2.5 mm, adults). Produces a DICOM Segmentation and a TID 1500 SR.",
  "usage": "Intended use: computer-aided detection and segmentation of pulmonary nodules on chest CT in adults, to support the radiologist. Not for use as a stand-alone diagnosis.",
  "actor": [{
    "id": "ai-service",
    "option": [
      { "type": "device", "typeCanonical": "http://example.org/DeviceDefinition/AcmeLungNoduleAIService" },
      { "type": "device", "typeReference": { "reference": "Endpoint/AcmeAIDimseEndpoint" } }
    ]
  }],
  "action": [{
    "id": "detect-lung-nodules",
    "trigger": [{ "type": "named-event", "name": "imaging-study-available" }],
    "input": [{
      "title": "Thorax CT series with slice thickness up to 2.5 mm, adult patient",
      "requirement": {
        "type": "ImagingStudy",
        "codeFilter": [
          { "path": "series.modality",
            "code": [{ "system": "http://dicom.nema.org/resources/ontology/DCM", "code": "CT" }] },
          { "path": "series.bodySite.concept",
            "code": [{ "system": "http://snomed.info/sct", "code": "816094009" }] }
        ],
        "valueFilter": [
          { "path": "series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value",
            "comparator": "le",
            "valueQuantity": { "value": 2.5, "system": "http://unitsofmeasure.org", "code": "mm" } },
          { "path": "extension('http://example.org/StructureDefinition/aiscap-patient-age').value",
            "comparator": "ge",
            "valueQuantity": { "value": 18, "system": "http://unitsofmeasure.org", "code": "a" } }
        ]
      }
    }],
    "output": [
      { "title": "Nodule segmentation",
        "extension": [{ "url": "http://example.org/StructureDefinition/aiscap-dicom-sop-class",
          "valueCodeableConcept": { "coding": [
            { "system": "http://example.org/CodeSystem/aiscap-output-format", "code": "segmentation" },
            { "system": "urn:ietf:rfc:3986", "code": "urn:oid:1.2.840.10008.5.1.4.1.1.66.4" } ] } }],
        "requirement": { "type": "ImagingSelection" } },
      { "title": "Nodule measurement report",
        "extension": [{ "url": "http://example.org/StructureDefinition/aiscap-dicom-sop-class",
          "valueCodeableConcept": { "coding": [
            { "system": "http://example.org/CodeSystem/aiscap-output-format", "code": "structured-report" },
            { "system": "urn:ietf:rfc:3986", "code": "urn:oid:1.2.840.10008.5.1.4.1.1.88.34" } ] } }],
        "requirement": { "type": "ImagingSelection" } }
    ]
  }]
}
```

**Step 2: how each data requirement maps.**

| Input filter | Standard search parameter? | Goes to |
| --- | --- | --- |
| `codeFilter` `series.modality` = DCM `CT` | ✅ `modality` | `prefetch` |
| `codeFilter` `series.bodySite.concept` = SNOMED CT `816094009` (thorax) | ✅ `body-site` | `prefetch` |
| `valueFilter` slice thickness `le` 2.5 mm | ❌ (extension) | `usageRequirements` |
| `valueFilter` patient age `ge` 18 a | ❌ (extension) | `usageRequirements` |
| `action.output` (Segmentation, Structured Report) | – | not in discovery (read the PlanDefinition) |
| `publisher`, `version`, `usage`, `actor` (endpoint) | – | not in discovery; `usage` can be summarized in `usageRequirements` |

**Step 3: the resulting entry in `GET {baseUrl}/cds-services`.**

```json
{
  "services": [
    {
      "id": "AcmeLungNoduleDetection",
      "hook": "imaging-study-available",
      "title": "Acme Lung Nodule Detection",
      "description": "Detects and segments pulmonary nodules on chest CT (slice thickness up to 2.5 mm, adults). Produces a DICOM Segmentation and a TID 1500 SR.",
      "prefetch": {
        "patient": "Patient/{{context.patientId}}",
        "studies": "ImagingStudy?patient={{context.patientId}}&modality=http://dicom.nema.org/resources/ontology/DCM|CT&body-site=http://snomed.info/sct|816094009"
      },
      "usageRequirements": "Thorax CT series with slice thickness up to 2.5 mm; patient age 18 years or older. Returns a DICOM Segmentation and a DICOM Structured Report."
    }
  ]
}
```

The prefetch returns the patient and the patient's thorax CT studies; whether a study also meets the slice-thickness and age limits is decided on its DICOM attributes. The `prefetch` keys (`patient`, `studies`) are chosen by the CDS service; the values are standard FHIR queries with CDS Hooks prefetch tokens. See [CDS Hooks](cds-hooks.html) for the general mapping.

### 4. AI Transparency on FHIR

The HL7 [AI Transparency on FHIR](https://build.fhir.org/ig/HL7/aitransparency-ig/branches/main/en/index.html) implementation guide (`hl7.fhir.uv.aitransparency`, trial use) defines how to record that FHIR data was **produced or changed by AI**, so that downstream users can see it. This guide describes AI services *before* they run; AI Transparency describes the data they produce *after* they ran. The optional `Device` connects the two.

#### 4.1 What AI Transparency defines

| Artifact | Purpose |
| --- | --- |
| Security label `AIAST` ("Artificial Intelligence asserted", `http://terminology.hl7.org/CodeSystem/v3-ObservationValue`) in `meta.security` | Marks a resource as asserted by AI |
| [`AI-Provenance`](https://build.fhir.org/ig/HL7/aitransparency-ig/branches/main/en/StructureDefinition-AI-Provenance.html) (Provenance) | `target` = the AI-produced resources; `agent.who` = the AI system (an `AI-Device`); optional `entity` for the model card and input prompt |
| [`AI-Device`](https://build.fhir.org/ig/HL7/aitransparency-ig/branches/main/en/StructureDefinition-AI-Device.html) (Device) | The AI system: `type` (1..1), manufacturer, name, model number, version, contact, safety; extensions `aiKind` (kind of AI technique) and `modelCardDescription` (reference to an `AI-ModelCard`) |
| `AI-ModelCard` (DocumentReference) | The model card of the AI system |

#### 4.2 How it connects to an AI service definition

```mermaid
flowchart LR
  RES["AI result in FHIR<br/>e.g. Observation, DiagnosticReport,<br/>ImagingSelection (from DICOM SR / SEG)<br/>meta.security AIAST"]
  PROV["Provenance<br/>AI-Provenance"]
  DEV["Device<br/>AIScapDevice<br/>(AI-Device elements)"]
  DD["DeviceDefinition<br/>AIScapDeviceDefinition"]
  PD["PlanDefinition<br/>AIScapPlanDefinition"]
  PROV -- "target" --> RES
  PROV -- "agent.who" --> DEV
  DEV -- "definition" --> DD
  PD -- "actor.option.typeCanonical" --> DD
```

When a deployed AI service produces results that are represented in FHIR (for example measurements from a DICOM SR as `Observation`s, or a DICOM Segmentation as an `ImagingSelection`), the producing system records an `AI-Provenance` whose `agent.who` is the `Device` of the deployed service. From that `Device`, `Device.definition` leads to the `DeviceDefinition`, and `PlanDefinition?device-definition=<DeviceDefinition url>` finds the AI service definition: what the service accepts, what it returns, its vendor, version and intended use.

This is why `AIScapDevice` and `AIScapDeviceDefinition` are kept as optional profiles: they are not needed to discover a service, but they are the anchor that AI-generated data points back to.

#### 4.3 FHIR version gap

AI Transparency on FHIR is based on FHIR **R4** (4.0.1) and is a continuous-integration build; this guide is FHIR **R6**. An R6 guide cannot depend on an R4 package or derive its profiles from R4 profiles, so `AIScapDevice` is not formally an `AI-Device`. The `AI-Device` elements map to R6 `Device` as follows:

| AI-Device (R4) | AIScapDevice (R6) |
| --- | --- |
| `manufacturer`, `modelNumber`, `identifier`, `contact`, `safety`, `type` | same element names |
| `deviceName` | `name` |
| `version` | `deviceVersion` |
| `owner`, `url` | no R6 element |
| extensions `aiKind`, `modelCardDescription` | not available in R6 without a cross-version equivalent |

Until both guides share a FHIR version, give the R4 `AI-Device` used in a producing system and the R6 `AIScapDevice` / `AIScapDeviceDefinition` in the registry the **same identifier**, so AI-generated data can be traced to the service definition across versions.

### 5. Open points

* **Requirements not covered yet:** prior studies (a second ImagingStudy input?), patient sex (Patient's Sex (0010,0040)), contrast, laterality, reconstruction kernel, kVp. Each needs an extension (or a native element) and a DICOM mapping.
* **Output detail.** Outputs state only the format (SR, Presentation State, Secondary Capture, ...). If the SR template (e.g. TID 1500) or the produced findings matter for discovery, they need an additional extension.
* **Terminology for body site and MR sequence.** Body Part Examined is a code string, not SNOMED CT; the PS3.16 Annex L mapping must be applied. MR sequence has no standard DICOM code list; the local code system needs agreement.
* **Searching on value limits.** "Services that accept 3 mm slices" is not searchable; it is checked per candidate (2c).
* **Same-series rule and alternatives** are conventions of this guide; generic FHIR tools do not know them.
* **CDS Hooks discovery implementation** for these PlanDefinitions (reading `action.input` directly) is still to be built.
* **AI Transparency alignment.** `AIScapDevice` mirrors `AI-Device` only informally (R4 vs R6); formal alignment needs a common FHIR version.
* **Clean-up.** The unused `AISModality` logical model; the `fhir.dicom` dependency errors in the IG build.
{% endraw %}
