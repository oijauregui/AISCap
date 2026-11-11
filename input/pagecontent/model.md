# Model Overview

## Overall model

```mermaid
classDiagram
	direction LR

	namespace Vendor_and_services {
		class AIServiceVendorCapabilityStatement {
			<<CapabilityStatement>>
			kind = instance
			publisher 1..1 : vendor name
			software.name / version 1..1
			implementation.url 1..1 : runtime base URL
			implementation.extension[endpoint] 0..*
			rest.operation 1..*
		}
		class AIServiceOperationDefinition {
			<<OperationDefinition>>
			version, title, publisher, description 1..1
			kind = operation, system = true
			inputProfile 1..1
			outputProfile 1..1
			parameter[study] in 1..1
			parameter[result] out 1..*
		}
	}

	namespace Data_requirements {
		class AIServiceInputParameters {
			<<Parameters profile>>
			parameter[study] 1..1
			part[modality] 1..* CID 29
			part[anatomy] 0..* CID 4
			part[sliceThickness] 0..1 mm
			part[sequence] 0..*
			part[patientAge] 0..1 a
			part[patientSex] 0..*
			part[priors] 0..1
		}
		class AIServiceOutputParameters {
			<<Parameters profile>>
			parameter[result] 1..*
			part[objectType] 1..1 SOP Class UID
			part[template] 0..1
			part[finding] 0..*
		}
		class VendorInputProfile {
			<<Parameters profile>>
			tightened cardinality
			fixed codes / narrower bindings
			minValue / maxValue
			FHIRPath invariants
		}
		class VendorOutputProfile {
			<<Parameters profile>>
			allowed objectType codes
			fixed finding codes
		}
		class AIServiceInputDefinition {
			<<StructureDefinition profile>>
			ais-input-1
		}
		class AIServiceOutputDefinition {
			<<StructureDefinition profile>>
			ais-output-1
		}
	}

	namespace Catalog_and_deployment {
		class AIService {
			<<DeviceDefinition>>
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
			property 1..* summary facts
			guideline.relatedArtifact
		}
		class AIServiceDevice {
			<<Device>>
			definition 1..1 canonical AIService
			extension[endpoint] 1..*
		}
	}

	namespace Clinical_reasoning {
		class DecisionSupportPlanDefinition {
			<<PlanDefinition>>
			type = eca-rule
			actor.option.typeCanonical
			action.trigger named-event
			action.input.requirement DataRequirement
			action.output.requirement DataRequirement
			action.definitionCanonical
		}
		class GuidanceResponse {
			<<GuidanceResponse>>
			moduleCanonical
			performer Device
			inputParameters
			outputParameters
			indicator
		}
	}

	namespace Endpoints {
		class DICOMDimseEndpoint {
			<<Endpoint>>
			identifier[AETitle] 1..1
			connectionType = dicom-dimse
		}
		class DICOMWebEndpoint {
			<<Endpoint>>
			connectionType QIDO / WADO / STOW
		}
	}

	AIServiceVendorCapabilityStatement "1" --> "1..*" AIServiceOperationDefinition : rest.operation.definition
	AIServiceVendorCapabilityStatement --> DICOMDimseEndpoint : endpoint ext
	AIServiceVendorCapabilityStatement --> DICOMWebEndpoint : endpoint ext
	AIServiceOperationDefinition --> VendorInputProfile : inputProfile
	AIServiceOperationDefinition --> VendorOutputProfile : outputProfile
	AIServiceInputParameters <|-- VendorInputProfile : derives
	AIServiceOutputParameters <|-- VendorOutputProfile : derives
	VendorInputProfile ..> AIServiceInputDefinition : validated by
	VendorOutputProfile ..> AIServiceOutputDefinition : validated by
	AIService --> AIServiceOperationDefinition : guideline.relatedArtifact
	AIServiceDevice --> AIService : definition
	AIServiceDevice --> DICOMDimseEndpoint : endpoint ext
	AIServiceDevice --> DICOMWebEndpoint : endpoint ext
	DecisionSupportPlanDefinition --> AIServiceOperationDefinition : action.definitionCanonical
	DecisionSupportPlanDefinition --> AIService : actor.option.typeCanonical
	DecisionSupportPlanDefinition --> AIServiceVendorCapabilityStatement : actor.option.typeCanonical
	DecisionSupportPlanDefinition ..> VendorInputProfile : input.requirement.profile
	DecisionSupportPlanDefinition ..> VendorOutputProfile : output.requirement.profile
	GuidanceResponse --> DecisionSupportPlanDefinition : moduleCanonical
	GuidanceResponse --> AIServiceDevice : performer
	GuidanceResponse ..> VendorInputProfile : inputParameters conforms to
	GuidanceResponse ..> VendorOutputProfile : outputParameters conforms to
```

## Device catalog model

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

## Vendor capabilities and AI service operations

An AI vendor deployment is described by an `AIServiceVendorCapabilityStatement`. Each AI service it offers is an `AIServiceOperationDefinition` referenced from `CapabilityStatement.rest.operation.definition`. The operation is executed over DICOM (DIMSE, DICOMweb, or UPS); the FHIR resources only describe the contract.

```mermaid
classDiagram
	class AIServiceVendorCapabilityStatement {
		profile of CapabilityStatement
		kind = instance
		publisher 1..1 vendor
		software.name / version 1..1
		implementation.url 1..1 runtime base URL
		implementation endpoint extension 0..*
		rest.operation 1..*
	}
	class AIServiceOperationDefinition {
		profile of OperationDefinition
		version, title, publisher, description 1..1
		inputProfile 1..1
		outputProfile 1..1
		parameter[study] in
		parameter[result] out
	}
	class AIServiceInputParameters {
		profile of Parameters
		parameter[study].part modality 1..*
		anatomy, sliceThickness, sequence
		patientAge, patientSex, priors 0..
	}
	class AIServiceOutputParameters {
		profile of Parameters
		parameter[result].part objectType 1..1
		template, finding 0..
	}
	class VendorInputProfile {
		profile of AIServiceInputParameters
		tightened cardinalities, fixed codes,
		min/max values, FHIRPath invariants
	}
	class VendorOutputProfile {
		profile of AIServiceOutputParameters
	}
	AIServiceVendorCapabilityStatement "1" --> "1..*" AIServiceOperationDefinition : rest.operation.definition
	AIServiceVendorCapabilityStatement ..> DICOMDimseEndpoint : AIServiceEndpointReference
	AIServiceOperationDefinition --> VendorInputProfile : inputProfile
	AIServiceOperationDefinition --> VendorOutputProfile : outputProfile
	AIServiceInputParameters <|-- VendorInputProfile
	AIServiceOutputParameters <|-- VendorOutputProfile
```

Rules:

* The base input profile defines the data elements a service can constrain. `modality` is mandatory for all services; the others are optional and each service tightens only those that apply (cardinality, fixed codes, narrower bindings, `minValue`/`maxValue`).
* Conditional rules between elements are expressed as FHIRPath invariants on `parameter[study]` of the vendor input profile, e.g. `acme-ich-1`: *if modality is CT, slice thickness SHALL be present and ≤ 5 mm*.
* A vendor input/output profile SHALL derive directly from `AIServiceInputParameters` / `AIServiceOutputParameters`. This is checked by validating the vendor StructureDefinition against `AIServiceInputDefinition` / `AIServiceOutputDefinition` (invariants `ais-input-1`, `ais-output-1`); the FHIR validator does not follow the `inputProfile` canonical to check this itself.
* A consumer can check whether a study is suitable for a service by building a `Parameters` instance from the DICOM header values and validating it against the service's `inputProfile` (see the `ChestCTStudyForLungNodule` and `HeadCTStudyForHemorrhage` examples).

The example vendor `AcmeAICapabilityStatement` offers two services:

| Service | Input | Output |
| --- | --- | --- |
| `AcmeLungNoduleDetection` | CT, thorax, slice thickness ≤ 2.5 mm, age ≥ 18 | Segmentation + Comprehensive 3D SR (TID 1500) |
| `AcmeHemorrhageDetection` | CT or MR, head; CT ⇒ slice thickness ≤ 5 mm; MR ⇒ sequence required | Secondary Capture + Comprehensive SR |
