Extension: DICOMEndpointIPAddress
Id: dicom-endpoint-ip-address
Title: "DICOM Endpoint IP Address"
Description: "The IPv4 or IPv6 address of the DICOM DIMSE endpoint, without a URL scheme, port, or IPv6 brackets."
Context: Endpoint.address
* extension 0..0
* value[x] 1..1
* value[x] only string

Extension: DICOMEndpointPort
Id: dicom-endpoint-port
Title: "DICOM Endpoint Port"
Description: "The TCP listening port of the DICOM DIMSE endpoint, from 1 to 65535."
Context: Endpoint.address
* extension 0..0
* value[x] 1..1
* value[x] only positiveInt
* valuePositiveInt ^maxValuePositiveInt = 65535

Extension: AIServiceEndpointReference
Id: ai-service-endpoint-reference
Title: "AI Service Endpoint Reference"
Description: "A DICOM DIMSE or DICOMweb endpoint used by a deployed AI Service device or AI service vendor deployment."
Context: Device, CapabilityStatement.implementation
* extension 0..0
* value[x] 1..1
* value[x] only Reference(DICOMDimseEndpoint or DICOMWebEndpoint)