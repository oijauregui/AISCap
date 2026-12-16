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

Extension: AIScapDicomSopClass
Id: aiscap-dicom-sop-class
Title: "DICOM SOP Class"
Description: "DICOM SOP Class of the objects an AI service returns for this output. The generic format (Structured Report, Presentation State, Secondary Capture, Segmentation, ...) is mandatory; the exact SOP Class UID(s) may be added."
Context: PlanDefinition.action.output
* value[x] 1..1
* value[x] only CodeableConcept
* valueCodeableConcept.coding 1..*
* valueCodeableConcept.coding ^slicing.discriminator.type = #value
* valueCodeableConcept.coding ^slicing.discriminator.path = "system"
* valueCodeableConcept.coding ^slicing.rules = #open
* valueCodeableConcept.coding contains
    format 1..1 and
    sopClassUid 0..*
* valueCodeableConcept.coding[format] ^short = "Generic format (SOP Class family)"
* valueCodeableConcept.coding[format].system 1..1
* valueCodeableConcept.coding[format].system = "http://example.org/CodeSystem/aiscap-output-format"
* valueCodeableConcept.coding[format].code 1..1
* valueCodeableConcept.coding[format] from AIScapOutputFormatVS (required)
* valueCodeableConcept.coding[sopClassUid] ^short = "Exact DICOM SOP Class UID (urn:oid:...)"
* valueCodeableConcept.coding[sopClassUid].system 1..1
* valueCodeableConcept.coding[sopClassUid].system = "urn:ietf:rfc:3986"
* valueCodeableConcept.coding[sopClassUid].code 1..1
* valueCodeableConcept.coding[sopClassUid] from AIScapDicomSopClassVS (extensible)

Mapping: AIScapDicomSopClassToDICOM
Source: AIScapDicomSopClass
Target: "https://dicomstandard.org/current"
Id: dicom
Title: "DICOM Tag Mapping"
* -> "SOP Class UID (0008,0016) of the returned objects; coding[format] groups SOP Classes into the formats of the AIScapOutputFormat code system"

// ============================================================================
// Reference model: the DICOM study attributes that input requirements refer to
// ============================================================================

Alias: $DICOMCID29VS = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_29.html
Alias: $DICOMCID4VS = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_4.html

Profile: AIScapImagingStudy
Parent: ImagingStudy
Id: aiscap-imaging-study
Title: "AIScap ImagingStudy (reference model)"
Description: """Reference model of the DICOM study attributes that AI service input requirements refer to. The filter paths in `AIScapPlanDefinition.action.input.requirement` (`type = ImagingStudy`) are expressed against this profile, and every element used by a filter has a DICOM mapping (see the Mappings tab).

Implementers map this profile to their DICOM data once. They do **not** need to create or store ImagingStudy resources: to check a study against a service's requirements they read the mapped DICOM attributes (or build a transient ImagingStudy from them) and evaluate the filters. New extensions referenced by a service's filters must be added to the implementer's mapping before the service can be matched automatically."""
* identifier 1..*
* identifier ^short = "Study Instance UID (system urn:dicom:uid, value urn:oid:<UID>)"
* series 1..*
* series.uid MS
* series.modality MS
* series.modality from $DICOMCID29VS (required)
* series.bodySite MS
* series.bodySite from $DICOMCID4VS (extensible)
* series.extension contains
    AIScapSliceThickness named sliceThickness 0..1 MS and
    AIScapMRSequence named mrSequence 0..* MS
* series.instance.sopClass MS
* extension contains AIScapPatientAge named patientAge 0..1 MS

Mapping: AIScapImagingStudyToDICOM
Source: AIScapImagingStudy
Target: "https://dicomstandard.org/current"
Id: aiscap-dicom
Title: "AIScap DICOM reference mapping"
Description: "Mapping of the reference model elements used by AI service input requirements to DICOM attributes."
* identifier -> "Study Instance UID (0020,000D)"
* series.uid -> "Series Instance UID (0020,000E)"
* series.modality -> "Modality (0008,0060)"
* series.bodySite -> "Anatomic Region Sequence (0008,2218); or Body Part Examined (0018,0015) mapped to SNOMED CT through DICOM PS3.16 Annex L (e.g. CHEST -> 816094009 Thorax, HEAD -> 69536005 Head)"
* series.extension[sliceThickness] -> "Slice Thickness (0018,0050) of the images in the series"
* series.extension[mrSequence] -> "Scanning Sequence (0018,0020), Sequence Variant (0018,0021), Sequence Name (0018,0024) and related MR attributes; interpretation implementation-defined"
* series.instance.sopClass -> "SOP Class UID (0008,0016)"
* extension[patientAge] -> "Patient's Age (0010,1010); or computed from Patient's Birth Date (0010,0030) and Study Date (0008,0020)"

// ============================================================================
// AI service definition (discovery)
// ============================================================================

Invariant: aisp-2
Description: "Each action SHALL have an ImagingStudy input requirement that lists the accepted modalities as explicit codes on series.modality."
Severity: #error
Expression: "action.all(input.requirement.where(type = 'ImagingStudy' and codeFilter.where(path = 'series.modality' and code.exists()).exists()).exists())"

Invariant: aisp-4
Description: "Each actor option SHALL reference a catalog entry (typeCanonical, DeviceDefinition) or a runtime endpoint (typeReference, Endpoint)."
Severity: #error
Expression: "actor.option.all(typeCanonical.exists() or typeReference.exists())"

Profile: AIScapPlanDefinition
Parent: PlanDefinition
Id: aiscap-plan-definition
Title: "AI Service Definition"
Description: """Discoverable description of an imaging AI service: who provides it, which data it needs, and what it produces. The service itself is invoked over DICOM; the requirements are expressed so that implementers can evaluate them on DICOM attributes. Services are discovered by searching the requirements themselves with this guide's SearchParameters (input-modality, input-body-site, input-code, output-sop-class).
* Provenance: `publisher` is the vendor/manufacturer, `version` the version of the AI service, `usage` its intended use.
* `actor.option` (type `device`): `typeReference` points to the runtime DICOM `Endpoint`; `typeCanonical` optionally points to an `AIScapDeviceDefinition` catalog entry.
* `action.input.requirement` describes the required data as filters on `ImagingStudy`: `codeFilter` for codes (modality, body site, MR sequence) and `valueFilter` for values (slice thickness, patient age). DICOM attributes missing from `ImagingStudy` are addressed through the AIScap extensions, e.g. `series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value`. All filters of one requirement whose path starts with `series.` SHALL be satisfied by the **same series**.
* `action.output` describes each DICOM object the service returns: `extension[dicomSopClass]` gives its generic format (Structured Report, Presentation State, Secondary Capture, Segmentation, ...) and optionally the exact SOP Class UID; `requirement.type` is `ImagingSelection`, FHIR's representation of a set of DICOM SOP instances (a requirement is mandatory for an output, rule pld-1).
* `requirement.profile` is optional and informative: it can carry logic that filters cannot express, but it applies to FHIR data only.
* One AI service = one `action` with one set of input requirements (no sub-actions); a service that accepts different kinds of studies is published as separate PlanDefinitions.
* `action.trigger` is **optional**, but **required for CDS Hooks**: only services whose action has a `named-event` trigger (`imaging-study-available`) are advertised on a CDS Hooks discovery endpoint, with the trigger name as the hook. FHIR search discovery does not need it."""
* obeys aisp-2 and aisp-4
* url 1..1
* version 1..1
* version ^short = "Version of the AI service (by convention the AI software version)"
* title 1..1
* status 1..1
* publisher 1..1
* publisher ^short = "Vendor / manufacturer of the AI service"
* description 1..1
* usage 1..1
* usage ^short = "Intended use of the AI service"
* useContext ^short = "Not used for discovery in this guide: search the input requirements instead (input-modality, input-body-site, input-code)"
* actor ^short = "The AI service as participant: its runtime endpoint and/or catalog entry"
* actor.option 1..*
* actor.option.type = #device
* actor.option.typeReference only Reference(DICOMDimseEndpoint or DICOMWebEndpoint)
* actor.option.typeReference ^short = "Runtime DICOM endpoint of the AI service"
* actor.option.typeCanonical only Canonical(AIScapDeviceDefinition)
* actor.option.typeCanonical ^short = "Optional catalog entry (DeviceDefinition) of the AI service"
* action 1..1
* action ^short = "The AI service: one action with its inputs, outputs and optional trigger"
* action.action 0..0
* action.trigger 0..1
* action.trigger ^short = "CDS Hooks hook. Optional, but REQUIRED for the service to be advertised via CDS Hooks"
* action.trigger ^definition = "The CDS Hooks hook this service is advertised for. Optional for FHIR search discovery. A service is only listed on a CDS Hooks discovery endpoint if its top-level action has this named-event trigger; the trigger name becomes the CDS Hooks hook."
* action.trigger.type = #named-event
* action.trigger.name 1..1
* action.trigger.name = "imaging-study-available"
* action.input 1..*
* action.input ^short = "Input requirements (all must hold)"
* action.input.requirement 1..1
* action.input.requirement.profile ^short = "Reference model the filter paths are expressed against: AIScapImagingStudy (or a profile derived from it)"
* action.output 1..*
* action.output ^short = "A DICOM object returned by the service"
* action.output.extension contains AIScapDicomSopClass named dicomSopClass 1..1
* action.output.extension[dicomSopClass] ^short = "DICOM SOP Class of the returned object: generic format (SR, Presentation State, Secondary Capture, Segmentation, ...) and optional exact SOP Class UID"
* action.output.requirement 1..1
* action.output.requirement ^short = "Type ImagingSelection: DICOM SOP instances (no filters needed)"
* action.output.requirement.type = #ImagingSelection

// ============================================================================
// Search parameters for discovery
// ============================================================================

Instance: AIScapInputModality
InstanceOf: SearchParameter
Title: "AI Service input modality"
Description: "Searches AI service definitions by the accepted acquisition modality: the codes of input codeFilters on series.modality."
Usage: #definition
* id = "aiscap-input-modality"
* url = "http://example.org/SearchParameter/aiscap-input-modality"
* name = "AIScapInputModality"
* status = #active
* description = "PlanDefinition.action.input.requirement.codeFilter where path = 'series.modality' (e.g. DCM|CT)."
* code = #input-modality
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.action.input.requirement.codeFilter.where(path = 'series.modality').code"
* processingMode = #normal

Instance: AIScapInputBodySite
InstanceOf: SearchParameter
Title: "AI Service input body site"
Description: "Searches AI service definitions by the accepted anatomy: the codes of input codeFilters on series.bodySite.concept."
Usage: #definition
* id = "aiscap-input-body-site"
* url = "http://example.org/SearchParameter/aiscap-input-body-site"
* name = "AIScapInputBodySite"
* status = #active
* description = "PlanDefinition.action.input.requirement.codeFilter where path = 'series.bodySite.concept' (e.g. SNOMED CT 69536005 Head)."
* code = #input-body-site
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.action.input.requirement.codeFilter.where(path = 'series.bodySite.concept').code"
* processingMode = #normal

Instance: AIScapInputCode
InstanceOf: SearchParameter
Title: "AI Service input code"
Description: "Searches AI service definitions by any code in their input data requirements (modality, anatomy, MR sequence, ...). Use input-modality or input-body-site for an exact match on one requirement."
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

Instance: AIScapOutputSopClassSearch
InstanceOf: SearchParameter
Title: "AI Service output SOP Class"
Description: "Searches AI service definitions by the DICOM SOP Class of the objects they return: the generic format (e.g. segmentation) or an exact SOP Class UID."
Usage: #definition
* id = "aiscap-output-sop-class"
* url = "http://example.org/SearchParameter/aiscap-output-sop-class"
* name = "AIScapOutputSopClass"
* status = #active
* description = "DICOM SOP Class extension on PlanDefinition.action.output (generic format code or SOP Class UID)."
* code = #output-sop-class
* base = #PlanDefinition
* type = #token
* expression = "PlanDefinition.action.output.extension('http://example.org/StructureDefinition/aiscap-dicom-sop-class').value"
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
