Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $UCUM = http://unitsofmeasure.org
Alias: $UsageContextType = http://terminology.hl7.org/CodeSystem/usage-context-type
Alias: $DICOMCID29VS = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_29.html

// ============================================================================
// ImagingStudy series extensions for DICOM acquisition attributes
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
Description: "MR sequence / weighting of the series (derived from DICOM Sequence Name (0018,0024), Scanning Sequence (0018,0020) and related attributes)."
Context: ImagingStudy.series
* value[x] 1..1
* value[x] only CodeableConcept
* valueCodeableConcept from AIScapPreferredSequenceVS (extensible)

// ============================================================================
// Base input profile: imaging study as seen by AI services
// ============================================================================

Profile: AIScapImagingStudy
Parent: ImagingStudy
Id: aiscap-imaging-study
Title: "AI Service Imaging Study"
Description: "Imaging study carrying the DICOM acquisition attributes that AI services use to state their input requirements. Each AI service derives its own input profile from this one and adds its rules as invariants."
* series 1..*
* series.modality from $DICOMCID29VS (required)
* series.extension contains
    AIScapSliceThickness named sliceThickness 0..1 and
    AIScapMRSequence named mrSequence 0..*

// ============================================================================
// AI service definition (discovery)
// ============================================================================

Invariant: aisp-1
Description: "At least one useContext SHALL state an accepted DICOM modality (code = focus, value from the DICOM DCM code system)."
Severity: #error
Expression: "useContext.where(code.system = 'http://terminology.hl7.org/CodeSystem/usage-context-type' and code.code = 'focus' and value.ofType(CodeableConcept).coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM').exists()).exists()"

Invariant: aisp-2
Description: "Each action SHALL have an ImagingStudy input requirement that lists the accepted modalities as explicit codes on series.modality."
Severity: #error
Expression: "action.all(input.requirement.where(type = 'ImagingStudy' and codeFilter.where(path = 'series.modality' and code.exists()).exists()).exists())"

Invariant: aisp-3
Description: "PlanDefinition.library SHALL reference a contained Library that carries the data requirements used for CDS Hooks prefetch."
Severity: #error
Expression: "library.exists() and library.all(startsWith('#') and (%resource.contained.ofType(Library).where(dataRequirement.exists()).id contains substring(1)))"

Profile: AIScapPlanDefinition
Parent: PlanDefinition
Id: aiscap-plan-definition
Title: "AI Service Definition"
Description: """Discoverable description of an imaging AI service: who provides it, which data it needs, and what it produces.
* `useContext` (focus) carries the accepted modalities and anatomy for simple discovery with standard search parameters.
* `actor.option.typeCanonical` points to the `AIScapDeviceDefinition` DeviceDefinition (the catalog entry).
* `action.input.requirement` describes the required data: an `ImagingStudy` (profile derived from `AIScapImagingStudy`) and optionally a `Patient`.
* `action.output.requirement` describes the produced data, typically `ImagingSelection` profiles fixing the DICOM SOP Class.
* `action.trigger` (named-event `imaging-study-available`) and a contained `Library` referenced from `library` expose the service through CDS Hooks discovery (`GET /cds-services`): the trigger name becomes the hook and the Library `dataRequirement`s become the prefetch templates."""
* obeys aisp-1 and aisp-2 and aisp-3
* contained ^short = "Library with the data requirements used as CDS Hooks prefetch"
* library 1..1
* library ^short = "Reference (#id) to the contained prefetch Library"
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
* action.input 1..*
* action.input.requirement 1..1
* action.input.requirement.profile 1..*
* action.output 1..*
* action.output.requirement 1..1
* action.output.requirement.profile 1..*

// ============================================================================
// Search parameters for discovery
// ============================================================================

Instance: AIScapInputCode
InstanceOf: SearchParameter
Title: "AI Service input code"
Description: "Searches AI service definitions by codes in their input data requirements (e.g. accepted modality, anatomy)."
Usage: #definition
* id = "aiscap-input-code"
* url = "http://example.org/SearchParameter/aiscap-input-code"
* name = "AIScapInputCode"
* status = #active
* description = "Codes in PlanDefinition.action.input.requirement.codeFilter.code (e.g. DCM|CT)."
* code = #input-code
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.action.input.requirement.codeFilter.code"
* processingMode = #normal

Instance: AIScapOutputCode
InstanceOf: SearchParameter
Title: "AI Service output code"
Description: "Searches AI service definitions by codes in their output data requirements (e.g. produced object modality SEG, SR)."
Usage: #definition
* id = "aiscap-output-code"
* url = "http://example.org/SearchParameter/aiscap-output-code"
* name = "AIScapOutputCode"
* status = #active
* description = "Codes in PlanDefinition.action.output.requirement.codeFilter.code (e.g. DCM|SEG)."
* code = #output-code
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.action.output.requirement.codeFilter.code"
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

Instance: ImagingStudySliceThickness
InstanceOf: SearchParameter
Title: "ImagingStudy series slice thickness"
Description: "Searches imaging studies by series slice thickness. Usable in DataRequirement.valueFilter.searchParam."
Usage: #definition
* id = "imagingstudy-slice-thickness"
* url = "http://example.org/SearchParameter/imagingstudy-slice-thickness"
* name = "ImagingStudySliceThickness"
* status = #active
* description = "ImagingStudy.series slice thickness extension (mm)."
* code = #slice-thickness
* base = #ImagingStudy
* type = #quantity
* expression = "ImagingStudy.series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value"
* processingMode = #normal

Instance: ImagingStudyMRSequence
InstanceOf: SearchParameter
Title: "ImagingStudy series MR sequence"
Description: "Searches imaging studies by series MR sequence."
Usage: #definition
* id = "imagingstudy-mr-sequence"
* url = "http://example.org/SearchParameter/imagingstudy-mr-sequence"
* name = "ImagingStudyMRSequence"
* status = #active
* description = "ImagingStudy.series MR sequence extension."
* code = #mr-sequence
* base = #ImagingStudy
* type = #token
* expression = "ImagingStudy.series.extension('http://example.org/StructureDefinition/aiscap-mr-sequence').value"
* processingMode = #normal
