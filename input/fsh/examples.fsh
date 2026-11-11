Instance: PACSArchiveDimseEndpoint
InstanceOf: DICOMDimseEndpoint
Title: "PACS Archive DIMSE Endpoint"
Description: "An illustrative production PACS archive on a private hospital network."
Usage: #example
* identifier[AETitle].type.text = "DICOM AE Title"
* identifier[AETitle].system = "https://radiology.example.org/identifiers/ae-title"
* identifier[AETitle].value = "PACS_ARCHIVE"
* status = #active
* name = "Hospital PACS Archive"
* connectionType = DICOMEndpointConnectionType#dicom-dimse
* environmentType = http://hl7.org/fhir/endpoint-environment#prod "Production"
* address = "dicom://10.20.30.40:11112"
* address.extension[ipAddress].valueString = "10.20.30.40"
* address.extension[port].valuePositiveInt = 11112

Instance: PACSArchiveDICOMWebEndpoint
InstanceOf: DICOMWebEndpoint
Title: "PACS Archive DICOMweb Endpoint"
Description: "An illustrative production DICOMweb endpoint supporting query, retrieve, and store services."
Usage: #example
* status = #active
* name = "Hospital PACS Archive DICOMweb"
* connectionType[0] = $EndpointConnectionType#dicom-qido-rs
* connectionType[1] = $EndpointConnectionType#dicom-wado-rs
* connectionType[2] = $EndpointConnectionType#dicom-stow-rs
* environmentType = http://hl7.org/fhir/endpoint-environment#prod "Production"
* address = "https://pacs.example.org/dicomweb"
* payload[0].mimeType[0] = #application/dicom+json
* payload[1].mimeType[0] = #application/dicom