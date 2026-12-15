{% raw %}
AI service definitions (`AIScapPlanDefinition`) can also be advertised on a **CDS Hooks discovery endpoint** (`GET {base}/cds-services`). The mapping follows the [Clinical Reasoning module](https://hl7.org/fhir/clinicalreasoning-cds-on-fhir.html): a CDS service corresponds to a PlanDefinition and its hook to `action.trigger`.

> **Prerequisite: `action.trigger`.** In `AIScapPlanDefinition` the trigger is optional (0..1). A service is only advertised through CDS Hooks if its top-level action has `action.trigger` with `type = named-event` and `name = imaging-study-available`. Services without it can still be found through FHIR search, but do not appear on the CDS Hooks discovery endpoint.

### Mapping

```mermaid
flowchart LR
  subgraph PD["PlanDefinition (AIScapPlanDefinition)"]
    ID["id, title, description"]
    TR["action.trigger (required here)<br/>named-event: imaging-study-available"]
    IN["action(.action).input.requirement<br/>ImagingStudy filters"]
  end
  subgraph DISC["GET /cds-services"]
    S["service<br/>id, title, description"]
    H["hook"]
    P["prefetch"]
  end
  ID --> S
  TR --> H
  IN -- "modality and body-site codes" --> P
```

| CDS Hooks discovery | Taken from |
| --- | --- |
| `id` | `PlanDefinition.id` |
| `title`, `description` | `PlanDefinition.title`, `PlanDefinition.description` |
| `hook` | `action.trigger.name` (`named-event`), i.e. `imaging-study-available`; **no trigger = not listed** |
| `prefetch` (optional) | e.g. `ImagingStudy?patient={{context.patientId}}&modality={codes}&body-site={codes}` from the `series.modality` and `series.bodySite.concept` filters of the input requirements |
| `usageRequirements` (optional) | Human-readable summary of the input requirements |

Notes:

* Prefetch is a FHIR query against the client's FHIR server. Only filters with a standard search parameter belong in it (`modality`, `body-site`). Slice thickness, MR sequence and age have no standard search parameter and stay in the PlanDefinition, to be evaluated on the DICOM data; they can be summarized in `usageRequirements`.
* A worked example (PlanDefinition → discovery entry) is in the [Walkthrough](walkthrough.html#32-worked-example-acme-lung-nodule-detection).
* CDS Hooks discovery carries only `id`, `hook`, `title`, `description`, `prefetch` and `usageRequirements`. Discovery by modality, output or vendor uses the FHIR search API (see the [Walkthrough](walkthrough.html#2-how-ai-services-are-discovered)).
* `imaging-study-available` is not a standard CDS Hooks hook; a client has to know and fire it.
* The discovery endpoint for these PlanDefinitions is to be implemented. An earlier test with HAPI FHIR's Clinical Reasoning module showed that HAPI only reads prefetch from a `Library` referenced by `PlanDefinition.library` (not from `action.input`), derives search parameter names from `codeFilter.path`, and ignores `valueFilter`; this guide does not follow those HAPI-specific constraints.
{% endraw %}
