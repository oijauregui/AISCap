Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $SCT = http://snomed.info/sct
Alias: $UCUM = http://unitsofmeasure.org
Alias: $RFC3986 = urn:ietf:rfc:3986

// ============================================================================
// Vendor "Acme Imaging AI" - service 1: CT lung nodule detection
// ============================================================================

Profile: AcmeLungNoduleInput
Parent: AIServiceInputParameters
Id: acme-lung-nodule-input
Title: "Acme Lung Nodule Detection - Input Requirements"
Description: "Chest CT, slice thickness up to 2.5 mm, adult patients."
* parameter[study].part[modality] 1..1
* parameter[study].part[modality].valueCodeableConcept = $DCM#CT
* parameter[study].part[anatomy] 1..1
* parameter[study].part[anatomy].valueCodeableConcept = $SCT#816094009
* parameter[study].part[sliceThickness] 1..1
* parameter[study].part[sliceThickness].valueQuantity ^maxValueQuantity = 2.5 'mm' "mm"
* parameter[study].part[sequence] 0..0
* parameter[study].part[patientAge] 1..1
* parameter[study].part[patientAge].valueQuantity ^minValueQuantity = 18 'a' "years"

Profile: AcmeLungNoduleOutput
Parent: AIServiceOutputParameters
Id: acme-lung-nodule-output
Title: "Acme Lung Nodule Detection - Output"
Description: "Produces a DICOM Segmentation of detected nodules and a Comprehensive 3D SR (TID 1500) with measurements."
* parameter[result] 2..2
* parameter[result].part[objectType].valueCoding from AcmeLungNoduleOutputTypeVS (required)
* parameter[result].part[finding].valueCodeableConcept = $SCT#27925004

ValueSet: AcmeLungNoduleOutputTypeVS
Id: acme-lung-nodule-output-type
Title: "Acme Lung Nodule Detection Output Types"
Description: "Output object types produced by the Acme Lung Nodule Detection service."
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.66.4 "Segmentation Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.34 "Comprehensive 3D SR Storage"

Instance: AcmeLungNoduleDetection
InstanceOf: AIServiceOperationDefinition
Title: "Acme Lung Nodule Detection"
Description: "Detects and segments pulmonary nodules on chest CT."
Usage: #example
* url = "http://example.org/OperationDefinition/AcmeLungNoduleDetection"
* version = "2.1.0"
* name = "AcmeLungNoduleDetection"
* title = "Acme Lung Nodule Detection"
* status = #active
* kind = #operation
* publisher = "Acme Imaging AI"
* description = "Detects and segments pulmonary nodules on chest CT. Invoked over DICOM; this definition describes the data contract."
* code = #acme-lung-nodule
* system = true
* type = false
* instance = false
* inputProfile = Canonical(AcmeLungNoduleInput)
* outputProfile = Canonical(AcmeLungNoduleOutput)
* parameter[study].name = #study
* parameter[study].use = #in
* parameter[study].min = 1
* parameter[study].max = "1"
* parameter[study].documentation = "Chest CT study to analyse."
* parameter[study].part[+].name = #modality
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #CodeableConcept
* parameter[study].part[+].name = #anatomy
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #CodeableConcept
* parameter[study].part[+].name = #sliceThickness
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #Quantity
* parameter[study].part[+].name = #patientAge
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #Quantity
* parameter[result].name = #result
* parameter[result].use = #out
* parameter[result].min = 2
* parameter[result].max = "2"
* parameter[result].documentation = "One Segmentation and one TID 1500 SR."
* parameter[result].part[+].name = #objectType
* parameter[result].part[=].use = #out
* parameter[result].part[=].min = 1
* parameter[result].part[=].max = "1"
* parameter[result].part[=].type = #Coding
* parameter[result].part[+].name = #finding
* parameter[result].part[=].use = #out
* parameter[result].part[=].min = 0
* parameter[result].part[=].max = "*"
* parameter[result].part[=].type = #CodeableConcept

// ============================================================================
// Vendor "Acme Imaging AI" - service 2: intracranial hemorrhage (CT or MR)
// ============================================================================

Invariant: acme-ich-1
Description: "If the modality is CT, the slice thickness SHALL be present and SHALL NOT exceed 5 mm."
Severity: #error
Expression: "part.where(name = 'modality').value.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'CT').exists() implies part.where(name = 'sliceThickness').value.where(value <= 5).exists()"

Invariant: acme-ich-2
Description: "If the modality is MR, at least one sequence SHALL be present."
Severity: #error
Expression: "part.where(name = 'modality').value.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'MR').exists() implies part.where(name = 'sequence').exists()"

ValueSet: AcmeHemorrhageModalityVS
Id: acme-hemorrhage-modality
Title: "Acme Hemorrhage Detection Modalities"
Description: "Modalities accepted by the Acme Intracranial Hemorrhage Detection service."
* $DCM#CT "Computed Tomography"
* $DCM#MR "Magnetic Resonance"

Profile: AcmeHemorrhageInput
Parent: AIServiceInputParameters
Id: acme-hemorrhage-input
Title: "Acme Intracranial Hemorrhage Detection - Input Requirements"
Description: "Head CT (slice thickness up to 5 mm) or brain MR (sequence required)."
* parameter[study] obeys acme-ich-1 and acme-ich-2
* parameter[study].part[modality] 1..1
* parameter[study].part[modality].valueCodeableConcept from AcmeHemorrhageModalityVS (required)
* parameter[study].part[anatomy] 1..1
* parameter[study].part[anatomy].valueCodeableConcept = $SCT#69536005
* parameter[study].part[priors] 0..0

Profile: AcmeHemorrhageOutput
Parent: AIServiceOutputParameters
Id: acme-hemorrhage-output
Title: "Acme Intracranial Hemorrhage Detection - Output"
Description: "Produces a Secondary Capture overlay and a Comprehensive SR with the triage result."
* parameter[result] 1..2
* parameter[result].part[objectType].valueCoding from AcmeHemorrhageOutputTypeVS (required)
* parameter[result].part[finding].valueCodeableConcept = $SCT#1386000

ValueSet: AcmeHemorrhageOutputTypeVS
Id: acme-hemorrhage-output-type
Title: "Acme Hemorrhage Detection Output Types"
Description: "Output object types produced by the Acme Intracranial Hemorrhage Detection service."
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.7 "Secondary Capture Image Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.33 "Comprehensive SR Storage"

Instance: AcmeHemorrhageDetection
InstanceOf: AIServiceOperationDefinition
Title: "Acme Intracranial Hemorrhage Detection"
Description: "Triage of intracranial hemorrhage on head CT or brain MR."
Usage: #example
* url = "http://example.org/OperationDefinition/AcmeHemorrhageDetection"
* version = "1.4.0"
* name = "AcmeHemorrhageDetection"
* title = "Acme Intracranial Hemorrhage Detection"
* status = #active
* kind = #operation
* publisher = "Acme Imaging AI"
* description = "Triage of intracranial hemorrhage on head CT or brain MR. Invoked over DICOM; this definition describes the data contract."
* code = #acme-hemorrhage
* system = true
* type = false
* instance = false
* inputProfile = Canonical(AcmeHemorrhageInput)
* outputProfile = Canonical(AcmeHemorrhageOutput)
* parameter[study].name = #study
* parameter[study].use = #in
* parameter[study].min = 1
* parameter[study].max = "1"
* parameter[study].documentation = "Head CT or brain MR study to analyse."
* parameter[study].part[+].name = #modality
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #CodeableConcept
* parameter[study].part[+].name = #anatomy
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 1
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #CodeableConcept
* parameter[study].part[+].name = #sliceThickness
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 0
* parameter[study].part[=].max = "1"
* parameter[study].part[=].type = #Quantity
* parameter[study].part[=].documentation = "Required for CT, maximum 5 mm (invariant acme-ich-1)."
* parameter[study].part[+].name = #sequence
* parameter[study].part[=].use = #in
* parameter[study].part[=].min = 0
* parameter[study].part[=].max = "*"
* parameter[study].part[=].type = #CodeableConcept
* parameter[study].part[=].documentation = "Required for MR (invariant acme-ich-2)."
* parameter[result].name = #result
* parameter[result].use = #out
* parameter[result].min = 1
* parameter[result].max = "2"
* parameter[result].documentation = "Secondary Capture overlay and/or Comprehensive SR."
* parameter[result].part[+].name = #objectType
* parameter[result].part[=].use = #out
* parameter[result].part[=].min = 1
* parameter[result].part[=].max = "1"
* parameter[result].part[=].type = #Coding
* parameter[result].part[+].name = #finding
* parameter[result].part[=].use = #out
* parameter[result].part[=].min = 0
* parameter[result].part[=].max = "*"
* parameter[result].part[=].type = #CodeableConcept

// ============================================================================
// Vendor deployment
// ============================================================================

Instance: AcmeAIDimseEndpoint
InstanceOf: DICOMDimseEndpoint
Title: "Acme AI Platform DIMSE Endpoint"
Description: "DICOM receiver of the Acme AI platform."
Usage: #example
* identifier[AETitle].type.text = "DICOM AE Title"
* identifier[AETitle].system = "https://radiology.example.org/identifiers/ae-title"
* identifier[AETitle].value = "ACME_AI"
* status = #active
* name = "Acme AI Platform"
* connectionType = DICOMEndpointConnectionType#dicom-dimse
* environmentType = http://hl7.org/fhir/endpoint-environment#prod "Production"
* address = "dicom://10.20.30.50:104"
* address.extension[ipAddress].valueString = "10.20.30.50"
* address.extension[port].valuePositiveInt = 104

Instance: AcmeAICapabilityStatement
InstanceOf: AIServiceVendorCapabilityStatement
Title: "Acme Imaging AI - Platform Capabilities"
Description: "Acme Imaging AI platform deployment exposing two AI services."
Usage: #example
* url = "http://example.org/CapabilityStatement/AcmeAICapabilityStatement"
* name = "AcmeAICapabilityStatement"
* status = #active
* date = "2026-11-11"
* publisher = "Acme Imaging AI"
* kind = #instance
* software.name = "Acme AI Platform"
* software.version = "5.3.2"
* implementation.description = "Acme AI Platform at Example Hospital"
* implementation.url = "https://ai.example.org/acme"
* implementation.extension[endpoint].valueReference = Reference(AcmeAIDimseEndpoint)
* fhirVersion = #6.0.0-snapshot1
* format[+] = #json
* rest.mode = #server
* rest.operation[+].name = "acme-lung-nodule"
* rest.operation[=].definition = Canonical(AcmeLungNoduleDetection)
* rest.operation[+].name = "acme-hemorrhage"
* rest.operation[=].definition = Canonical(AcmeHemorrhageDetection)

// ============================================================================
// Example study descriptions (what a consumer derives from DICOM headers)
// ============================================================================

Instance: ChestCTStudyForLungNodule
InstanceOf: AcmeLungNoduleInput
Title: "Chest CT study meeting the Lung Nodule Detection requirements"
Usage: #example
* parameter[study].name = "study"
* parameter[study].part[modality].name = "modality"
* parameter[study].part[modality].valueCodeableConcept = $DCM#CT "Computed Tomography"
* parameter[study].part[anatomy].name = "anatomy"
* parameter[study].part[anatomy].valueCodeableConcept = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* parameter[study].part[sliceThickness].name = "sliceThickness"
* parameter[study].part[sliceThickness].valueQuantity = 1.25 'mm' "mm"
* parameter[study].part[patientAge].name = "patientAge"
* parameter[study].part[patientAge].valueQuantity = 64 'a' "years"

Instance: HeadCTStudyForHemorrhage
InstanceOf: AcmeHemorrhageInput
Title: "Head CT study meeting the Hemorrhage Detection requirements"
Usage: #example
* parameter[study].name = "study"
* parameter[study].part[modality].name = "modality"
* parameter[study].part[modality].valueCodeableConcept = $DCM#CT "Computed Tomography"
* parameter[study].part[anatomy].name = "anatomy"
* parameter[study].part[anatomy].valueCodeableConcept = $SCT#69536005 "Head"
* parameter[study].part[sliceThickness].name = "sliceThickness"
* parameter[study].part[sliceThickness].valueQuantity = 5 'mm' "mm"
