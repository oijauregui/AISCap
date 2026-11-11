Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $UCUM = http://unitsofmeasure.org
Alias: $RFC3986 = urn:ietf:rfc:3986
Alias: $DICOMCID29VS = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_29.html

// ============================================================================
// Terminology
// ============================================================================

ValueSet: AIServiceOutputObjectTypeVS
Id: ai-service-output-object-type
Title: "AI Service Output Object Type"
Description: "DICOM SOP Classes that an AI service may produce as output, identified by SOP Class UID."
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.66.4 "Segmentation Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.33 "Comprehensive SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.34 "Comprehensive 3D SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.7 "Secondary Capture Image Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.30 "Parametric Map Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.59 "Key Object Selection Document Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.11.1 "Grayscale Softcopy Presentation State Storage"

// ============================================================================
// Base input / output data requirements (spec level)
// ============================================================================

Profile: AIServiceInputParameters
Parent: Parameters
Id: ai-service-input-parameters
Title: "AI Service Input Data Requirements"
Description: """Base description of the imaging payload accepted by an AI service. This profile describes the characteristics of the DICOM data that the service requires; the operation is executed over DICOM (DIMSE, DICOMweb, or UPS), not by POSTing this Parameters resource.
Each AI service publishes a profile derived from this one in `OperationDefinition.inputProfile`. The `modality` part is mandatory for every service; the other parts are optional and a service constrains only those that apply to it."""
* parameter 1..*
* parameter ^slicing.discriminator.type = #value
* parameter ^slicing.discriminator.path = "name"
* parameter ^slicing.rules = #open
* parameter contains study 1..1
* parameter[study] ^short = "Characteristics of the imaging study accepted as input"
* parameter[study].name = "study"
* parameter[study].value[x] 0..0
* parameter[study].resource 0..0
* parameter[study].part 1..*
* parameter[study].part ^slicing.discriminator.type = #value
* parameter[study].part ^slicing.discriminator.path = "name"
* parameter[study].part ^slicing.rules = #open
* parameter[study].part contains
    modality 1..* and
    anatomy 0..* and
    sliceThickness 0..1 and
    sequence 0..* and
    patientAge 0..1 and
    patientSex 0..* and
    priors 0..1
* parameter[study].part[modality] ^short = "Accepted acquisition modality (DICOM CID 29)"
* parameter[study].part[modality].name = "modality"
* parameter[study].part[modality].value[x] 1..1
* parameter[study].part[modality].value[x] only CodeableConcept
* parameter[study].part[modality].valueCodeableConcept from $DICOMCID29VS (required)
* parameter[study].part[anatomy] ^short = "Accepted anatomic region (DICOM CID 4)"
* parameter[study].part[anatomy].name = "anatomy"
* parameter[study].part[anatomy].value[x] 1..1
* parameter[study].part[anatomy].value[x] only CodeableConcept
* parameter[study].part[anatomy].valueCodeableConcept from AIServiceAnatomyVS (required)
* parameter[study].part[sliceThickness] ^short = "Slice thickness of the input series, in mm"
* parameter[study].part[sliceThickness].name = "sliceThickness"
* parameter[study].part[sliceThickness].value[x] 1..1
* parameter[study].part[sliceThickness].value[x] only Quantity
* parameter[study].part[sliceThickness].valueQuantity.value 1..1
* parameter[study].part[sliceThickness].valueQuantity.system 1..1
* parameter[study].part[sliceThickness].valueQuantity.system = $UCUM
* parameter[study].part[sliceThickness].valueQuantity.code 1..1
* parameter[study].part[sliceThickness].valueQuantity.code = #mm
* parameter[study].part[sequence] ^short = "Accepted MR sequence"
* parameter[study].part[sequence].name = "sequence"
* parameter[study].part[sequence].value[x] 1..1
* parameter[study].part[sequence].value[x] only CodeableConcept
* parameter[study].part[sequence].valueCodeableConcept from AIServicePreferredSequenceVS (extensible)
* parameter[study].part[patientAge] ^short = "Patient age at acquisition, in years"
* parameter[study].part[patientAge].name = "patientAge"
* parameter[study].part[patientAge].value[x] 1..1
* parameter[study].part[patientAge].value[x] only Quantity
* parameter[study].part[patientAge].valueQuantity.value 1..1
* parameter[study].part[patientAge].valueQuantity.system 1..1
* parameter[study].part[patientAge].valueQuantity.system = $UCUM
* parameter[study].part[patientAge].valueQuantity.code 1..1
* parameter[study].part[patientAge].valueQuantity.code = #a
* parameter[study].part[patientSex] ^short = "Accepted patient sex"
* parameter[study].part[patientSex].name = "patientSex"
* parameter[study].part[patientSex].value[x] 1..1
* parameter[study].part[patientSex].value[x] only code
* parameter[study].part[patientSex].valueCode from http://hl7.org/fhir/ValueSet/administrative-gender (required)
* parameter[study].part[priors] ^short = "Whether prior studies are available/required"
* parameter[study].part[priors].name = "priors"
* parameter[study].part[priors].value[x] 1..1
* parameter[study].part[priors].value[x] only boolean

Profile: AIServiceOutputParameters
Parent: Parameters
Id: ai-service-output-parameters
Title: "AI Service Output Data Description"
Description: """Base description of the DICOM objects produced by an AI service. Each AI service publishes a profile derived from this one in `OperationDefinition.outputProfile`. The `objectType` part is mandatory for every result."""
* parameter 1..*
* parameter ^slicing.discriminator.type = #value
* parameter ^slicing.discriminator.path = "name"
* parameter ^slicing.rules = #open
* parameter contains result 1..*
* parameter[result] ^short = "A DICOM object produced by the AI service"
* parameter[result].name = "result"
* parameter[result].value[x] 0..0
* parameter[result].resource 0..0
* parameter[result].part 1..*
* parameter[result].part ^slicing.discriminator.type = #value
* parameter[result].part ^slicing.discriminator.path = "name"
* parameter[result].part ^slicing.rules = #open
* parameter[result].part contains
    objectType 1..1 and
    template 0..1 and
    finding 0..*
* parameter[result].part[objectType] ^short = "DICOM SOP Class of the produced object"
* parameter[result].part[objectType].name = "objectType"
* parameter[result].part[objectType].value[x] 1..1
* parameter[result].part[objectType].value[x] only Coding
* parameter[result].part[objectType].valueCoding from AIServiceOutputObjectTypeVS (extensible)
* parameter[result].part[template] ^short = "DICOM SR template the object conforms to (e.g. TID 1500)"
* parameter[result].part[template].name = "template"
* parameter[result].part[template].value[x] 1..1
* parameter[result].part[template].value[x] only string
* parameter[result].part[finding] ^short = "Finding or segmented structure type reported"
* parameter[result].part[finding].name = "finding"
* parameter[result].part[finding].value[x] 1..1
* parameter[result].part[finding].value[x] only CodeableConcept

// ============================================================================
// Rules for the StructureDefinitions referenced from inputProfile / outputProfile
// ============================================================================

Invariant: ais-input-1
Description: "An AI service input profile SHALL be a constraint on AIServiceInputParameters."
Severity: #error
Expression: "derivation = 'constraint' and type = 'Parameters' and baseDefinition = 'http://example.org/StructureDefinition/ai-service-input-parameters'"

Invariant: ais-output-1
Description: "An AI service output profile SHALL be a constraint on AIServiceOutputParameters."
Severity: #error
Expression: "derivation = 'constraint' and type = 'Parameters' and baseDefinition = 'http://example.org/StructureDefinition/ai-service-output-parameters'"

Profile: AIServiceInputDefinition
Parent: StructureDefinition
Id: ai-service-input-definition
Title: "AI Service Input Profile Definition"
Description: "Rules for the StructureDefinition an AI service publishes as its OperationDefinition.inputProfile. Validate vendor input profiles against this profile."
* obeys ais-input-1

Profile: AIServiceOutputDefinition
Parent: StructureDefinition
Id: ai-service-output-definition
Title: "AI Service Output Profile Definition"
Description: "Rules for the StructureDefinition an AI service publishes as its OperationDefinition.outputProfile. Validate vendor output profiles against this profile."
* obeys ais-output-1

// ============================================================================
// OperationDefinition: one AI service
// ============================================================================

Profile: AIServiceOperationDefinition
Parent: OperationDefinition
Id: ai-service-operation-definition
Title: "AI Service Operation Definition"
Description: """One AI service offered by a vendor. The input and output data requirements are expressed as Parameters profiles derived from AIServiceInputParameters and AIServiceOutputParameters. The operation is executed over DICOM; this OperationDefinition is the FHIR description of the contract."""
* version 1..1
* title 1..1
* publisher 1..1
* description 1..1
* kind = #operation
* system = true
* type = false
* instance = false
* inputProfile 1..1
* inputProfile only Canonical(AIServiceInputDefinition)
* inputProfile ^short = "Input data requirements (profile derived from AIServiceInputParameters)"
* outputProfile 1..1
* outputProfile only Canonical(AIServiceOutputDefinition)
* outputProfile ^short = "Output data description (profile derived from AIServiceOutputParameters)"
* parameter 2..*
* parameter ^slicing.discriminator.type = #value
* parameter ^slicing.discriminator.path = "name"
* parameter ^slicing.rules = #open
* parameter contains
    study 1..1 and
    result 1..1
* parameter[study].name = #study
* parameter[study].use = #in
* parameter[study].min = 1
* parameter[study].max = "1"
* parameter[study].type 0..0
* parameter[study].part 1..*
* parameter[result].name = #result
* parameter[result].use = #out
* parameter[result].type 0..0
* parameter[result].part 1..*

// ============================================================================
// CapabilityStatement: one vendor / deployment
// ============================================================================

Profile: AIServiceVendorCapabilityStatement
Parent: CapabilityStatement
Id: ai-service-vendor-capability-statement
Title: "AI Service Vendor Capability Statement"
Description: "A vendor deployment exposing one or more AI services. Each AI service is an operation whose definition conforms to AIServiceOperationDefinition. The runtime endpoint is given in implementation.url and, for DICOM transport, in the AIServiceEndpointReference extension."
* kind = #instance
* publisher 1..1
* publisher ^short = "Vendor name"
* software 1..1
* software.name 1..1
* software.version 1..1
* implementation 1..1
* implementation.url 1..1
* implementation.url ^short = "Base URL of the runtime instance"
* implementation.extension contains AIServiceEndpointReference named endpoint 0..*
* rest 1..1
* rest.mode = #server
* rest.operation 1..*
* rest.operation.definition only Canonical(AIServiceOperationDefinition)
