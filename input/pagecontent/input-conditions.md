An AI service often has rules that combine several input attributes, for example *"head CT with slice thickness up to 5 mm, or head MR that is T2-weighted or FLAIR"*. The data the service receives is DICOM, so these rules are expressed in a form an implementer can evaluate directly on DICOM attributes. They are built in levels: use the simplest level that is enough.

### Levels

```mermaid
flowchart TB
  L1["Level 1: filters<br/>one DataRequirement on ImagingStudy<br/>codeFilter + valueFilter, combined with AND<br/>series filters apply to the same series"]
  L2["Level 2: alternatives<br/>sub-actions with selectionBehavior = any<br/>each sub-action = one Level 1 filter set (OR)"]
  L3["Level 3: optional profile<br/>requirement.profile with FHIRPath invariants<br/>informative, applies to FHIR data only"]
  DICOM(["evaluated on DICOM attributes<br/>via the DICOM mapping"])
  L1 --> L2 --> L3
  L1 --> DICOM
  L2 --> DICOM
```

| Level | Use it for | Example | Evaluated on DICOM? | Searchable? |
| --- | --- | --- | --- | --- |
| 1. Filters | AND of simple conditions | Thorax CT series, slice thickness up to 2.5 mm, age 18 or older | ✅ | codes ✅, value limits ❌ |
| 2. Alternatives | OR of Level 1 sets | Head CT up to 5 mm **or** head MR T2/FLAIR | ✅ | codes ✅ |
| 3. Profile | Anything else (counting series, comparing attributes) | – | ❌ FHIR only | ❌ |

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

### Level 2: alternatives

```
action  detect-hemorrhage   selectionBehavior = any
  ├─ action head-ct  input: series.modality = CT, series.bodySite = Head, slice thickness le 5 mm, age ge 18 a
  └─ action head-mr  input: series.modality = MR, series.bodySite = Head, MR sequence in {T2, FLAIR}, age ge 18 a
```

The study is suitable if **any** sub-action's filters are satisfied. Rules `aisp-2` and `aisp-3` make each sub-action a complete, modality-tagged alternative.

### Level 3: optional profile

`requirement.profile` may reference an `ImagingStudy` profile with FHIRPath invariants for logic that Levels 1 and 2 cannot express. It is optional and informative: a FHIR validator can only check it against FHIR data, and the service receives DICOM. Write invariants as *"the study has at least one series that …"* and numeric checks as `.value.where(value <= N).exists()`, so missing values do not pass.

### What PlanDefinition offers out of the box

| Mechanism | Can express | Limits |
| --- | --- | --- |
| `DataRequirement` filters | AND of simple filters on one resource type | No OR; same-series semantics are this guide's convention |
| Several `action.input` | All inputs required (AND) | No alternatives |
| Sub-actions + `selectionBehavior` | Alternative input sets | Used by this guide for OR |
| `action.condition` (FHIRPath / CQL) | Any logic | Needs an evaluation engine on FHIR data; not searchable |
