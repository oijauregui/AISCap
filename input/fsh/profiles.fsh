// This is a simple example of a FSH file.
// This file can be renamed, and additional FSH files can be added.
// SUSHI will look for definitions in any file using the .fsh ending.
Profile: DICOMDimseEndpoint
Parent: Endpoint
Description: "An Endpoint for DICOM DIMSE connections with an AE Title, environment type, IP address, and TCP port."
* identifier 1..*
* identifier ^slicing.discriminator.type = #value
* identifier ^slicing.discriminator.path = "type.text"
* identifier ^slicing.rules = #open
* identifier contains AETitle 1..1
* identifier[AETitle]
  * ^short = "DICOM AE Title"
* identifier[AETitle].type.text = "DICOM AE Title" (exactly)
* identifier[AETitle].system 1..1
* identifier[AETitle].value 1..1
* connectionType 1..1
* connectionType = DICOMEndpointConnectionType#dicom-dimse
* environmentType 1..*
* address.extension contains
    DICOMEndpointIPAddress named ipAddress 1..1 and
    DICOMEndpointPort named port 1..1
* address ^definition = "The URL for connecting to the DIMSE endpoint. The IP address and port extensions describe the same destination as the URL, when the URL value is present. A URL can include both an IP address and a port; the extensions expose these components separately."

Profile: AIService
Parent: DeviceDefinition
Description: "An AI Service device definition."
* identifier 1..*
* identifier ^slicing.discriminator.type = #value
* identifier ^slicing.discriminator.path = "type.text"
* identifier ^slicing.rules = #open
* identifier contains AIServiceID 1..1
* identifier[AIServiceID]
  * ^short = "Unique AI Service Identifier"
* identifier[AIServiceID].type.text = "AI Service Identifier" (exactly)
* identifier[AIServiceID].system 1..1
* identifier[AIServiceID].value 1..1
* deviceVersion 1..1
* deviceName 1..1
* description 1..1
  * ^short = "Description of what the AI system does"
* manufacturer 1..1
* property 1..*
* property ^slicing.discriminator.type = #value
* property ^slicing.discriminator.path = "type.coding.code"
* property ^slicing.rules = #open
* property contains
  inputFormat 1..* and
  acquisition 1..* and
  anatomy 1..* and
  preferredSequence 1..* and
  priors 1..1 and
  patientAge 1..1 and
  patientGender 1..1
* property[inputFormat].type = AIServiceInputProperty#input-format
* property[inputFormat].value[x] only CodeableConcept
* property[inputFormat].valueCodeableConcept from http://hl7.org/fhir/ValueSet/mimetypes (required)
* property[acquisition].type = AIServiceInputProperty#acquisition
* property[acquisition].value[x] only CodeableConcept
* property[acquisition].valueCodeableConcept from AIServiceAcquisitionVS (extensible)
* property[anatomy].type = AIServiceInputProperty#anatomy
* property[anatomy].value[x] only CodeableConcept
* property[anatomy].valueCodeableConcept from AIServiceAnatomyVS (required)
* property[preferredSequence].type = AIServiceInputProperty#preferred-sequence
* property[preferredSequence].value[x] only CodeableConcept
* property[preferredSequence].valueCodeableConcept from AIServicePreferredSequenceVS (extensible)
* property[priors].type = AIServiceInputProperty#priors
* property[priors].value[x] only boolean
* property[patientAge].type = AIServiceInputProperty#patient-age
* property[patientAge].value[x] only Quantity
* property[patientAge].valueQuantity.system = "http://unitsofmeasure.org" (exactly)
* property[patientAge].valueQuantity.code = #a (exactly)
* property[patientGender].type = AIServiceInputProperty#patient-gender
* property[patientGender].value[x] only CodeableConcept
* property[patientGender].valueCodeableConcept from http://hl7.org/fhir/ValueSet/administrative-gender (required)

Profile: AIServiceDevice
Parent: Device
Description: "A deployed AI Service device instance linked to its DeviceDefinition and one or more DICOM endpoints."
* definition 1..1
* definition only canonical
* definition ^type.targetProfile = "http://example.org/StructureDefinition/AIService"
* extension contains AIServiceEndpointReference named endpoint 1..*

Profile: DICOMWebEndpoint
Parent: Endpoint
Description: "A DICOMweb endpoint using standard FHIR DICOMweb connection types."
* connectionType 1..*
* connectionType from DICOMWebConnectionTypeVS (required)
* environmentType 1..*
* payload 1..*
* payload.mimeType 1..*