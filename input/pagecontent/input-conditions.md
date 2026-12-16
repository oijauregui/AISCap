An AI service states its input requirements as filters, for example *"thorax CT series with slice thickness up to 2.5 mm, patient 18 years or older"*. The data the service receives is DICOM, so the filters are written in a form an implementer can evaluate directly on DICOM attributes. Keep them simple: one AI service has **one** set of requirements.

### Levels

```mermaid
flowchart TB
  L1["Level 1: filters<br/>one DataRequirement on ImagingStudy<br/>codeFilter + valueFilter, combined with AND<br/>series filters apply to the same series"]
  L2["Level 2: optional profile<br/>requirement.profile with FHIRPath invariants<br/>informative, applies to FHIR data only"]
  DICOM(["evaluated on DICOM attributes<br/>via the DICOM mapping"])
  L1 --> L2
  L1 --> DICOM
```

| Level | Use it for | Example | Evaluated on DICOM? | Searchable? |
| --- | --- | --- | --- | --- |
| 1. Filters | AND of simple conditions | Thorax CT series, slice thickness up to 2.5 mm, age 18 or older | ✅ | codes ✅, value limits ❌ |
| 2. Profile | Anything else (counting series, comparing attributes) | – | ❌ FHIR only | ❌ |

### Level 1: filters

```
input.requirement  type = ImagingStudy
  codeFilter   series.modality = DCM#CT
  codeFilter   series.bodySite.concept = SCT#816094009 (thorax)
  valueFilter  series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value  le 2.5 mm
  valueFilter  extension('http://example.org/StructureDefinition/aiscap-patient-age').value              ge 18 a
```

* All filters must hold (AND).
* **Same-series rule:** filters whose path starts with `series.` must be satisfied by one and the same series.
* DICOM attributes missing from `ImagingStudy` are AIScap extensions, addressed with `extension('url')`. Each filter path maps to one DICOM attribute (see the [Walkthrough](walkthrough.html#11-input-requirements-filters-on-imagingstudy)).

**No alternatives.** A PlanDefinition has exactly one action and no sub-actions. A product that accepts different kinds of studies (e.g. head CT *or* head MR) is published as **separate PlanDefinitions**, one per kind of study, each with its own simple filter set.

### Level 2: optional profile

`requirement.profile` may reference an `ImagingStudy` profile with FHIRPath invariants for logic that filters cannot express. It is optional and informative: a FHIR validator can only check it against FHIR data, and the service receives DICOM. Write invariants as *"the study has at least one series that …"* and numeric checks as `.value.where(value <= N).exists()`, so missing values do not pass.

### What PlanDefinition offers out of the box

| Mechanism | Can express | Use in this guide |
| --- | --- | --- |
| `DataRequirement` filters | AND of simple filters on one resource type | ✅ the way requirements are stated; same-series semantics are this guide's convention |
| Several `action.input` | All inputs required (AND) | ✅ e.g. an `ImagingStudy` and a `Patient` requirement |
| Sub-actions + `selectionBehavior` | Alternative input sets (OR) | ❌ not used: one service, one set of requirements |
| `action.condition` (FHIRPath / CQL) | Any logic | ❌ needs an evaluation engine on FHIR data; not searchable |
