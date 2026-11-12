{% raw %}
AI service definitions (`AIScapPlanDefinition`) stored on a HAPI FHIR JPA server are automatically published on the server's **CDS Hooks discovery endpoint** (`GET {server}/cds-services`). This uses the Clinical Reasoning module of HAPI ([hapi-fhir-jpaserver-starter](https://github.com/hapifhir/hapi-fhir-jpaserver-starter), [clinical-reasoning](https://github.com/cqframework/clinical-reasoning)).

### How a PlanDefinition becomes a CDS service

```mermaid
flowchart LR
  subgraph PD["PlanDefinition (AIScapPlanDefinition)"]
    ID["id, title, description"]
    TR["action.trigger<br/>named-event: imaging-study-available"]
    LIB["library = #prefetch"]
    CL["contained Library<br/>dataRequirement[]<br/>type + codeFilter"]
  end
  HAPI(["HAPI FHIR JPA server<br/>cr + cdshooks enabled"])
  subgraph DISC["GET /cds-services"]
    S["service<br/>id, title, description"]
    H["hook"]
    P["prefetch item1, item2, ..."]
  end
  ID --> HAPI
  TR --> HAPI
  LIB --> CL
  CL --> HAPI
  HAPI --> S
  HAPI --> H
  HAPI --> P
```

| CDS Hooks discovery | Taken from |
| --- | --- |
| `id` | `PlanDefinition.id` |
| `title`, `description` | `PlanDefinition.title`, `PlanDefinition.description` |
| `hook` | `PlanDefinition.action.trigger` with `type = named-event`, its `name` (first one found) |
| `prefetch` | `dataRequirement` of the Library referenced by `PlanDefinition.library` (or by the `crmi-effectiveDataRequirements` extension) |

Rules applied by HAPI:

* A PlanDefinition **without** a `named-event` trigger is not published. `AIScapPlanDefinition` therefore requires `action.trigger` (`named-event`, name fixed to `imaging-study-available`).
* Prefetch is **not** taken from `PlanDefinition.action.input`, only from the Library. `AIScapPlanDefinition` therefore requires a **contained** Library referenced from `library` (invariant `aisp-3`) that repeats the input data requirements.
* Each `codeFilter` of a `dataRequirement` becomes one prefetch template `{type}?patient=Patient/{{context.patientId}}&{search parameter}={codes}`. HAPI only reads `codeFilter.path` (not `codeFilter.searchParam`) and turns it into the parameter name by replacing dots with dashes. Only filters whose path equals a search parameter name produce a valid query:
  * `modality` (top-level `ImagingStudy.modality`) → `modality=…` ✅
  * `series.bodySite.concept` → `series-bodysite-concept=…` ❌ the client's FHIR server rejects the unknown parameter and the prefetch fails.

  The contained Library therefore lists only the `modality` filter. Body site, slice thickness and the other rules stay in `action.input` and the ImagingStudy profile, so the prefetch is a coarse pre-selection (all the patient's CT/MR studies) and the profile is the exact check. (The `cqf-fhirQueryPattern` extension on a `dataRequirement` would let HAPI publish an exact query, e.g. with `body-site`, but as an opaque string instead of structured filters.)
* `valueFilter` (e.g. slice thickness) is ignored.
* A `Patient` prefetch is always added.
* The discovery response is served as ISO-8859-1, so non-Latin-1 characters (e.g. `≤`) in `title` / `description` appear as `?`. Use plain text such as "up to 5 mm".
* Not published: `publisher`, `useContext`, outputs, and the `DeviceDefinition` link. CDS Hooks discovery only has `id`, `hook`, `title`, `description`, `prefetch` (and `usageRequirements`), so discovery by modality or output stays on the FHIR API (see [Model](model.html)).

### Result for the examples

Tested on `hapiproject/hapi:latest` with `hapi.fhir.fhir_version=R5`, `hapi.fhir.cr.enabled=true` and `hapi.fhir.cdshooks.enabled=true` (HAPI has no R6 server). The prefetch queries were also run against the example data; they return the patient and the patient's studies with the listed modalities.

```json
{
  "services": [
    {
      "hook": "imaging-study-available",
      "title": "Acme Lung Nodule Detection",
      "description": "Detects and segments pulmonary nodules on chest CT (slice thickness up to 2.5 mm, adults). Produces a DICOM Segmentation and a TID 1500 SR.",
      "id": "AcmeLungNoduleDetection",
      "prefetch": {
        "item1": "Patient?_id={{context.patientId}}",
        "item2": "ImagingStudy?patient=Patient/{{context.patientId}}&modality=http://dicom.nema.org/resources/ontology/DCM|CT"
      }
    },
    {
      "hook": "imaging-study-available",
      "title": "Acme Intracranial Hemorrhage Detection",
      "description": "Triage of intracranial hemorrhage on head CT (slice thickness up to 5 mm) or head MR (sequence stated). Produces a Secondary Capture overlay and a Comprehensive SR.",
      "id": "AcmeHemorrhageDetection",
      "prefetch": {
        "item1": "Patient?_id={{context.patientId}}",
        "item2": "ImagingStudy?patient=Patient/{{context.patientId}}&modality=http://dicom.nema.org/resources/ontology/DCM|CT,http://dicom.nema.org/resources/ontology/DCM|MR"
      }
    }
  ]
}
```

### Running it

```bash
docker run -d -p 8080:8080 \
  -e hapi.fhir.fhir_version=R5 \
  -e hapi.fhir.cr.enabled=true \
  -e hapi.fhir.cdshooks.enabled=true \
  hapiproject/hapi:latest

# PUT the PlanDefinitions (fsh-generated/resources/PlanDefinition-*.json), then:
curl http://localhost:8080/cds-services
```

`imaging-study-available` is not a standard CDS Hooks hook. A client has to know and fire it; the standard hooks (`patient-view`, `order-select`, `order-sign`, …) are not imaging events.
{% endraw %}
