# Model Overview

```mermaid
classDiagram
	class DeviceDefinition {
		FHIR resource
	}
	class AIService {
		profile of DeviceDefinition
		identifier 1..*
		deviceVersion 1..1
		deviceName 1..1
		description 1..1
		manufacturer 1..1
		property 1..*
	}
	DeviceDefinition <|-- AIService

	class DeviceDefinitionProperty {
		type CodeableConcept
		value[x] typed by property slice
	}
	AIService "1" *-- "1..*" DeviceDefinitionProperty : property

	class AIServiceInputProperty {
		input-format
		acquisition
		anatomy
		preferred-sequence
		priors
		patient-age
		patient-gender
	}
	DeviceDefinitionProperty ..> AIServiceInputProperty : type code

	class AIServicePropertyValueSets {
		acquisition DICOM CID 29
		anatomy DICOM CID 4
		preferred sequence local extensible set
		input format FHIR MIME types
		patient gender FHIR administrative gender
	}
	AIService ..> AIServicePropertyValueSets : property value bindings

	class Device {
		FHIR resource
	}
	class AIServiceDevice {
		profile of Device
		definition 1..1 canonical AIService
		endpoint reference extension 1..*
	}
	Device <|-- AIServiceDevice

	class AIServiceEndpointReference {
		Extension on Device
		value Reference DICOMDimseEndpoint or DICOMWebEndpoint
	}
	AIServiceDevice "1" *-- "1..*" AIServiceEndpointReference : endpoint references

	class Endpoint {
		FHIR resource
	}
	class DICOMDimseEndpoint {
		profile of Endpoint
		identifier[AETitle] 1..1
		connectionType DICOM DIMSE
		environmentType 1..*
		address url 1..1
	}
	Endpoint <|-- DICOMDimseEndpoint

	class DICOMWebEndpoint {
		profile of Endpoint
		connectionType 1..* DICOMweb codes
		environmentType 1..*
		address url 1..1
		payload 1..*
		payload.mimeType 1..*
	}
	Endpoint <|-- DICOMWebEndpoint

	AIServiceDevice "1" --> "1" AIService : Device.definition

	class DICOMEndpointConnectionType {
		dicom-dimse
	}
	DICOMDimseEndpoint ..> DICOMEndpointConnectionType : connection type

	class DICOMWebConnectionTypeVS {
		dicom-qido-rs
		dicom-wado-rs
		dicom-stow-rs
		dicom-wado-uri
	}
	DICOMWebEndpoint ..> DICOMWebConnectionTypeVS : required binding

	class DICOMEndpointIPAddress {
		Extension on Endpoint.address
		valueString 1..1
	}
	class DICOMEndpointPort {
		Extension on Endpoint.address
		valuePositiveInt 1..1
		maximum 65535
	}
	DICOMDimseEndpoint "1" *-- "1" DICOMEndpointIPAddress : address extension
	DICOMDimseEndpoint "1" *-- "1" DICOMEndpointPort : address extension

	class PACSArchiveDimseEndpoint {
		example instance
		AE Title PACS_ARCHIVE
		address dicom://10.20.30.40:11112
		IP 10.20.30.40
		port 11112
		environment Production
	}
	PACSArchiveDimseEndpoint ..> DICOMDimseEndpoint : InstanceOf

	class PACSArchiveDICOMWebEndpoint {
		example instance
		address https://pacs.example.org/dicomweb
		QIDO-RS WADO-RS STOW-RS
		payload application/dicom+json
		payload application/dicom
	}
	PACSArchiveDICOMWebEndpoint ..> DICOMWebEndpoint : InstanceOf
```

The `AIService` property slices constrain input values as follows:

| Property | Value type | Constraint |
| --- | --- | --- |
| Input format | `CodeableConcept` | Required MIME type |
| Acquisition | `CodeableConcept` | Extensible binding to DICOM CID 29 acquisition modality |
| Anatomy | `CodeableConcept` | Required binding to DICOM CID 4 Anatomic Region |
| Preferred sequence | `CodeableConcept` | Extensible local sequence terminology; DICOM pulse-sequence names may be vendor-specific |
| Priors | `boolean` | Whether prior studies are required |
| Patient age | `Quantity` | UCUM years (`a`) |
| Patient gender | `CodeableConcept` | Required administrative-gender code |

`Device` has no native Endpoint reference in the selected FHIR R6 snapshot, so `AIServiceDevice` uses the `AIServiceEndpointReference` extension to reference either endpoint profile. `Device.definition` is constrained to the `AIService` DeviceDefinition profile.

`DICOMWebEndpoint` uses the standard FHIR Endpoint Connection Type codes for QIDO-RS, WADO-RS, STOW-RS, and WADO-URI. DICOMweb payload media types are carried in `Endpoint.payload.mimeType`; MIME types and administrative gender reuse their standard FHIR ValueSets. Patient age and prior-study requirements remain a UCUM `Quantity` and boolean, respectively, so they do not need ValueSets.
