Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $UCUM = http://unitsofmeasure.org

// ============================================================================
// Extensions for DICOM attributes that ImagingStudy does not carry.
// They give DataRequirement filters a FHIRPath to point at, e.g.
//   series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value
// (the restricted "Simple" FHIRPath subset allows .extension("url")).
// ============================================================================

Extension: AIScapSliceThickness
Id: aiscap-slice-thickness
Title: "Series Slice Thickness"
Description: "Nominal slice thickness of the images in the series, in mm (DICOM Slice Thickness (0018,0050))."
Context: ImagingStudy.series
* value[x] 1..1
* value[x] only Quantity
* valueQuantity.value 1..1
* valueQuantity.system 1..1
* valueQuantity.system = $UCUM
* valueQuantity.code 1..1
* valueQuantity.code = #mm

Extension: AIScapMRSequence
Id: aiscap-mr-sequence
Title: "Series MR Sequence"
Description: "MR sequence / weighting of the series (derived from DICOM Scanning Sequence (0018,0020), Sequence Name (0018,0024) and related MR attributes)."
Context: ImagingStudy.series
* value[x] 1..1
* value[x] only CodeableConcept
* valueCodeableConcept from AIScapPreferredSequenceVS (extensible)

Extension: AIScapPatientAge
Id: aiscap-patient-age
Title: "Patient Age at Study"
Description: "Age of the patient at the time of the study, in years (DICOM Patient's Age (0010,1010), or derived from Patient's Birth Date (0010,0030) and Study Date (0008,0020))."
Context: ImagingStudy
* value[x] 1..1
* value[x] only Quantity
* valueQuantity.value 1..1
* valueQuantity.system 1..1
* valueQuantity.system = $UCUM
* valueQuantity.code 1..1
* valueQuantity.code = #a

Mapping: AIScapSliceThicknessToDICOM
Source: AIScapSliceThickness
Target: "https://dicomstandard.org/current"
Id: dicom
Title: "DICOM Tag Mapping"
* -> "Slice Thickness (0018,0050), per image; the series value is the common nominal value of its images"

Mapping: AIScapMRSequenceToDICOM
Source: AIScapMRSequence
Target: "https://dicomstandard.org/current"
Id: dicom
Title: "DICOM Tag Mapping"
* -> "Scanning Sequence (0018,0020), Sequence Variant (0018,0021), Sequence Name (0018,0024), Echo/Repetition/Inversion Time (0018,0081/0080/0082); interpretation into T1/T2/FLAIR/DWI/ADC/SWI is implementation-defined"

Mapping: AIScapPatientAgeToDICOM
Source: AIScapPatientAge
Target: "https://dicomstandard.org/current"
Id: dicom
Title: "DICOM Tag Mapping"
* -> "Patient's Age (0010,1010), e.g. 064Y; or computed from Patient's Birth Date (0010,0030) and Study Date (0008,0020)"

// ============================================================================
// AI service definition (discovery)
// ============================================================================

Invariant: aisp-1
Description: "At least one useContext SHALL state an accepted DICOM modality (code = focus, value from the DICOM DCM code system)."
Severity: #error
Expression: "useContext.where(code.system = 'http://terminology.hl7.org/CodeSystem/usage-context-type' and code.code = 'focus' and value.ofType(CodeableConcept).coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM').exists()).exists()"

Invariant: aisp-2
Description: "Each action without sub-actions SHALL have an ImagingStudy input requirement that lists the accepted modalities as explicit codes on series.modality."
Severity: #error
Expression: "repeat(action).where(action.empty()).all(input.requirement.where(type = 'ImagingStudy' and codeFilter.where(path = 'series.modality' and code.exists()).exists()).exists())"

Invariant: aisp-3
Description: "An action with sub-actions SHALL have selectionBehavior 'any' and no inputs of its own: each sub-action is one alternative, complete set of input requirements."
Severity: #error
Expression: "repeat(action).where(action.exists()).all(selectionBehavior = 'any' and input.empty())"

Profile: AIScapPlanDefinition
Parent: PlanDefinition
Id: aiscap-plan-definition
Title: "AI Service Definition"
Description: """Discoverable description of an imaging AI service: who provides it, which data it needs, and what it produces. The service itself is invoked over DICOM; the requirements are expressed so that implementers can evaluate them on DICOM attributes.
* `useContext` (code `focus`) carries the accepted modalities and anatomy for discovery with standard search parameters.
* `actor.option.typeCanonical` points to the `AIScapDeviceDefinition` (the catalog entry).
* `action.input.requirement` describes the required data as filters on `ImagingStudy`: `codeFilter` for codes (modality, body site, MR sequence) and `valueFilter` for values (slice thickness, patient age). DICOM attributes missing from `ImagingStudy` are addressed through the AIScap extensions, e.g. `series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value`. All filters of one requirement whose path starts with `series.` SHALL be satisfied by the **same series**.
* Alternatives (e.g. *head CT up to 5 mm* **or** *head MR with T2/FLAIR*) are sub-actions of an action with `selectionBehavior = any`; each sub-action holds one complete set of input requirements.
* `action.output.requirement` describes the produced DICOM objects as filters on `ImagingSelection` (`modality`, `instance.sopClass`).
* `requirement.profile` is optional and informative: it can carry logic that filters cannot express, but it applies to FHIR data only.
* `action.trigger` (named-event `imaging-study-available`) names the CDS Hooks hook used when the service is advertised through CDS Hooks discovery."""
* obeys aisp-1 and aisp-2 and aisp-3
* url 1..1
* version 1..1
* title 1..1
* status 1..1
* publisher 1..1
* description 1..1
* useContext 1..*
* useContext ^short = "Accepted modality and anatomy (code = focus) for discovery"
* actor 1..*
* actor.option 1..*
* actor.option.type = #device
* actor.option.typeCanonical 1..1
* actor.option.typeCanonical only Canonical(AIScapDeviceDefinition)
* action 1..*
* action.trigger 1..1
* action.trigger ^short = "CDS Hooks hook the service is advertised for"
* action.trigger.type = #named-event
* action.trigger.name 1..1
* action.trigger.name = "imaging-study-available"
* action.input ^short = "Input requirements (on actions without sub-actions)"
* action.input.requirement 1..1
* action.input.requirement.profile ^short = "Optional, informative profile for logic that filters cannot express"
* action.output 1..*
* action.output.requirement 1..1

// ============================================================================
// Search parameters for discovery
// ============================================================================

Instance: AIScapInputCode
InstanceOf: SearchParameter
Title: "AI Service input code"
Description: "Searches AI service definitions by codes in their input data requirements (e.g. accepted modality, anatomy, MR sequence), at any action level."
Usage: #definition
* id = "aiscap-input-code"
* url = "http://example.org/SearchParameter/aiscap-input-code"
* name = "AIScapInputCode"
* status = #active
* description = "Codes in PlanDefinition.action(.action)*.input.requirement.codeFilter.code (e.g. DCM|CT)."
* code = #input-code
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.repeat(action).input.requirement.codeFilter.code"
* processingMode = #normal

Instance: AIScapOutputCode
InstanceOf: SearchParameter
Title: "AI Service output code"
Description: "Searches AI service definitions by codes in their output data requirements (e.g. produced object modality SEG, SR), at any action level."
Usage: #definition
* id = "aiscap-output-code"
* url = "http://example.org/SearchParameter/aiscap-output-code"
* name = "AIScapOutputCode"
* status = #active
* description = "Codes in PlanDefinition.action(.action)*.output.requirement.codeFilter.code (e.g. DCM|SEG)."
* code = #output-code
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.repeat(action).output.requirement.codeFilter.code"
* processingMode = #normal

Instance: AIScapCatalogEntry
InstanceOf: SearchParameter
Title: "AI Service catalog entry"
Description: "The AIScapDeviceDefinition DeviceDefinition of an AI service definition. Enables _include=PlanDefinition:device-definition."
Usage: #definition
* id = "aiscap-catalog-entry"
* url = "http://example.org/SearchParameter/aiscap-catalog-entry"
* name = "AIScapCatalogEntry"
* status = #active
* description = "PlanDefinition.actor.option.typeCanonical (DeviceDefinition)."
* code = #device-definition
* base = #PlanDefinition
* type = #reference
* target = #DeviceDefinition
* expression = "PlanDefinition.actor.option.typeCanonical"
* processingMode = #normal
