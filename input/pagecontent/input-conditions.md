An AI service often has rules that combine several input attributes, for example *"if the modality is CT, the slice thickness SHALL be ≤ 5 mm; if it is MR, a sequence SHALL be stated"*. This page explains where such rules are expressed.

### Where the rules live

```mermaid
flowchart LR
  PD["PlanDefinition<br/>AcmeHemorrhageDetection"]
  DR["action.input.requirement<br/>(DataRequirement)<br/>type = ImagingStudy<br/>codeFilter: CT, MR, Head<br/>(AND only, searchable)"]
  SD["ImagingStudy profile<br/>AcmeHemorrhageImagingStudy"]
  INV["Invariant acme-ich-1 (FHIRPath)<br/>a head series that is<br/>CT with slice thickness ≤ 5 mm<br/>OR MR with a sequence"]
  STUDY["ImagingStudy<br/>(from DICOM headers)"]
  VAL{{"FHIR validator"}}

  PD --> DR
  DR -- "profile" --> SD
  SD -- "obeys" --> INV
  STUDY --> VAL
  SD --> VAL
  VAL -- "pass / fail" --> RESULT["Study suitable<br/>for the service?"]
```

* The **`DataRequirement`** in the PlanDefinition holds the simple, searchable filters (modality, anatomy, slice-thickness range). Its filters are combined with AND only; it cannot express OR or if-then rules.
* The **rules between attributes** are FHIRPath **invariants** on the service's `ImagingStudy` profile, which the `DataRequirement` references through `profile`.
* Any FHIR validator enforces the invariant when an `ImagingStudy` is validated against the profile. No Clinical Reasoning engine is needed.
* Invariants are written as *"the study has at least one series that …"*, so localizers and other extra series do not make a study fail.

```
series.where(bodySite.concept.coding.where(system = 'http://snomed.info/sct' and code = '69536005').exists()
  and ((modality.coding.where(code = 'CT').exists()
        and extension('http://example.org/StructureDefinition/ai-service-slice-thickness').value.where(value <= 5).exists())
    or (modality.coding.where(code = 'MR').exists()
        and extension('http://example.org/StructureDefinition/ai-service-mr-sequence').exists()))).exists()
```

### What PlanDefinition offers out of the box

| Mechanism | Can express | Limits |
| --- | --- | --- |
| `DataRequirement` filters | AND of simple filters on one resource type | No OR, no if-then |
| Several `action.input` | All inputs required (AND) | No alternatives |
| `action.condition` (FHIRPath / CQL) | Any logic, also across inputs (CQL) | Needs a `$apply` engine; not checked by validators; not searchable |
| Nested actions + `selectionBehavior` | Alternative input sets (CT path or MR path) | "Which action to pick" semantics; a stretch for input alternatives |

This guide uses **profile invariants**: they are standard, work with any validator, and keep the PlanDefinition searchable. Rules spanning several inputs (e.g. patient age *and* slice thickness) cannot be expressed in a single profile invariant; they would need `action.condition` with CQL.
