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

Profile: AIScapDeviceDefinition
Parent: DeviceDefinition
Description: "Catalog entry of an AI service: product identity, manufacturer, version and intended use. The input and output requirements are not repeated here; they are stated in the AIScapPlanDefinition that references this DeviceDefinition."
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

Profile: AIScapDevice
Parent: Device
Description: "A deployed AI Service device instance linked to its DeviceDefinition and one or more DICOM endpoints."
* definition 1..1
* definition only canonical
* definition ^type.targetProfile = "http://example.org/StructureDefinition/AIScapDeviceDefinition"
* extension contains AIScapEndpointReference named endpoint 1..*

Profile: DICOMWebEndpoint
Parent: Endpoint
Description: "A DICOMweb endpoint using standard FHIR DICOMweb connection types."
* connectionType 1..*
* connectionType from DICOMWebConnectionTypeVS (required)
* environmentType 1..*
* payload 1..*
* payload.mimeType 1..*