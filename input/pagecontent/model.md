### Overall model

```mermaid
classDiagram
	direction LR

	namespace Service_definition {
		class AIScapPlanDefinition {
			<<PlanDefinition>>
			url, title, description 1..1
			publisher 1..1 = vendor
			version 1..1 = AI service version
			usage 1..1 = intended use
			actor.option.typeReference Endpoint
			actor.option.typeCanonical 0..1 DeviceDefinition
			action.trigger 0..1 named-event imaging-study-available
			trigger REQUIRED to be listed in CDS Hooks
			action 1..1, no sub-actions
			action.input.requirement DataRequirement on ImagingStudy
			action.output extension dicomSopClass + requirement ImagingSelection
			rule aisp-2 action lists series.modality codes
			rule aisp-4 actor option references something
		}
		class InputRequirement {
			<<DataRequirement>>
			type = ImagingStudy
			codeFilter series.modality
			codeFilter series.bodySite.concept
			codeFilter series.extension mr-sequence
			valueFilter series.extension slice-thickness
			valueFilter extension patient-age
			same-series rule for series filters
		}
		class Output {
			<<PlanDefinition.action.output>>
			extension dicomSopClass 1..1
			coding format e.g. structured-report, segmentation
			coding sopClassUid optional, urn:oid:...
			requirement.type = ImagingSelection
		}
	}

	namespace Reference_model {
		class AIScapImagingStudy {
			<<ImagingStudy profile>>
			series.modality, series.bodySite
			series.uid, series.instance.sopClass
			extension patientAge, series.extension sliceThickness / mrSequence
			DICOM mapping aiscap-dicom
		}
	}

	namespace DICOM_attribute_extensions {
		class AIScapSliceThickness {
			<<Extension on ImagingStudy.series>>
			valueQuantity mm
			DICOM Slice Thickness 0018,0050
		}
		class AIScapMRSequence {
			<<Extension on ImagingStudy.series>>
			valueCodeableConcept T1 / T2 / FLAIR ...
			DICOM Scanning Sequence 0018,0020 ...
		}
		class AIScapPatientAge {
			<<Extension on ImagingStudy>>
			valueQuantity a
			DICOM Patient's Age 0010,1010
		}
		class AIScapDicomSopClass {
			<<Extension on PlanDefinition.action.output>>
			coding format 1..1 AIScapOutputFormat
			coding sopClassUid 0..n AIScapDicomSopClassVS
			DICOM SOP Class UID 0008,0016
		}
	}

	namespace Catalog_and_deployment {
		class AIScapDeviceDefinition {
			<<DeviceDefinition, optional>>
			url, version
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
		}
		class AIScapDevice {
			<<Device, optional>>
			definition 1..1 canonical AIScapDeviceDefinition
			extension[endpoint] 0..n
		}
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

	namespace Search_parameters {
		class AIScapInputModality {
			<<SearchParameter>>
			input-modality token
		}
		class AIScapInputBodySite {
			<<SearchParameter>>
			input-body-site token
		}
		class AIScapInputCode {
			<<SearchParameter>>
			input-code token
		}
		class AIScapOutputSopClassSearch {
			<<SearchParameter>>
			output-sop-class token
		}
		class AIScapCatalogEntry {
			<<SearchParameter>>
			device-definition reference
		}
	}

	namespace Examples {
		class AcmeLungNoduleDetection {
			<<PlanDefinition instance>>
			thorax CT up to 2.5 mm, age 18 or older
			Segmentation + Structured Report
		}
		class AcmeHemorrhageDetection {
			<<PlanDefinition instance>>
			head CT up to 5 mm, age 18 or older
			Secondary Capture + Structured Report
		}
	}

	AcmeLungNoduleDetection ..|> AIScapPlanDefinition : conforms to
	AcmeHemorrhageDetection ..|> AIScapPlanDefinition : conforms to

	AIScapPlanDefinition *-- InputRequirement : action.input
	AIScapPlanDefinition *-- Output : action.output
	AIScapPlanDefinition --> DICOMDimseEndpoint : actor.option.typeReference
	AIScapPlanDefinition --> DICOMWebEndpoint : actor.option.typeReference
	AIScapPlanDefinition ..> AIScapDeviceDefinition : actor.option.typeCanonical optional
	InputRequirement ..> AIScapImagingStudy : filter paths, requirement.profile
	AIScapImagingStudy *-- AIScapSliceThickness : series.extension
	AIScapImagingStudy *-- AIScapMRSequence : series.extension
	AIScapImagingStudy *-- AIScapPatientAge : extension
	Output ..> AIScapDicomSopClass : extension dicomSopClass
	AIScapDevice --> AIScapDeviceDefinition : definition
	AIScapInputModality ..> InputRequirement : indexes series.modality codes
	AIScapInputBodySite ..> InputRequirement : indexes series.bodySite codes
	AIScapInputCode ..> InputRequirement : indexes all codeFilter codes
	AIScapOutputSopClassSearch ..> Output : indexes format and SOP Class UID
	AIScapCatalogEntry ..> AIScapPlanDefinition : searches

	click AIScapPlanDefinition href "StructureDefinition-aiscap-plan-definition.html" "AIScapPlanDefinition profile"
	click InputRequirement href "walkthrough.html#11-input-requirements-filters-on-imagingstudy" "Input requirements"
	click Output href "walkthrough.html#13-output-description-dicom-sop-class-of-the-returned-objects" "Output description"
	click AIScapImagingStudy href "StructureDefinition-aiscap-imaging-study.html" "AIScap ImagingStudy reference model"
	click AIScapSliceThickness href "StructureDefinition-aiscap-slice-thickness.html" "Series Slice Thickness extension"
	click AIScapMRSequence href "StructureDefinition-aiscap-mr-sequence.html" "Series MR Sequence extension"
	click AIScapPatientAge href "StructureDefinition-aiscap-patient-age.html" "Patient Age at Study extension"
	click AIScapDicomSopClass href "StructureDefinition-aiscap-dicom-sop-class.html" "DICOM SOP Class extension"
	click AIScapDeviceDefinition href "StructureDefinition-AIScapDeviceDefinition.html" "AIScapDeviceDefinition profile"
	click AIScapDevice href "StructureDefinition-AIScapDevice.html" "AIScapDevice profile"
	click DICOMDimseEndpoint href "StructureDefinition-DICOMDimseEndpoint.html" "DICOMDimseEndpoint profile"
	click DICOMWebEndpoint href "StructureDefinition-DICOMWebEndpoint.html" "DICOMWebEndpoint profile"
	click AIScapInputModality href "SearchParameter-aiscap-input-modality.html" "input-modality SearchParameter"
	click AIScapInputBodySite href "SearchParameter-aiscap-input-body-site.html" "input-body-site SearchParameter"
	click AIScapInputCode href "SearchParameter-aiscap-input-code.html" "input-code SearchParameter"
	click AIScapOutputSopClassSearch href "SearchParameter-aiscap-output-sop-class.html" "output-sop-class SearchParameter"
	click AIScapCatalogEntry href "SearchParameter-aiscap-catalog-entry.html" "device-definition SearchParameter"
	click AcmeLungNoduleDetection href "PlanDefinition-AcmeLungNoduleDetection.html" "Example: Acme Lung Nodule Detection"
	click AcmeHemorrhageDetection href "PlanDefinition-AcmeHemorrhageDetection.html" "Example: Acme Intracranial Hemorrhage Detection"
```

Diagram links:

* Service definition: [PlanDefinition](StructureDefinition-aiscap-plan-definition.html), [input requirements](walkthrough.html#11-input-requirements-filters-on-imagingstudy), [output description](walkthrough.html#13-output-description-dicom-sop-class-of-the-returned-objects), [ImagingStudy reference model](StructureDefinition-aiscap-imaging-study.html).
* Extensions: [slice thickness](StructureDefinition-aiscap-slice-thickness.html), [MR sequence](StructureDefinition-aiscap-mr-sequence.html), [patient age](StructureDefinition-aiscap-patient-age.html), [DICOM SOP Class](StructureDefinition-aiscap-dicom-sop-class.html).
* Catalog and deployment: [DeviceDefinition](StructureDefinition-AIScapDeviceDefinition.html), [Device](StructureDefinition-AIScapDevice.html), [DIMSE endpoint](StructureDefinition-DICOMDimseEndpoint.html), [DICOMweb endpoint](StructureDefinition-DICOMWebEndpoint.html).
* Search parameters: [input modality](SearchParameter-aiscap-input-modality.html), [input body site](SearchParameter-aiscap-input-body-site.html), [input code](SearchParameter-aiscap-input-code.html), [output SOP class](SearchParameter-aiscap-output-sop-class.html), [device definition](SearchParameter-aiscap-catalog-entry.html).
* Examples: [lung nodule detection](PlanDefinition-AcmeLungNoduleDetection.html), [intracranial hemorrhage detection](PlanDefinition-AcmeHemorrhageDetection.html).

See the [Walkthrough](walkthrough.html) for how services are defined and discovered.

> **`action.trigger` is optional, but required for CDS Hooks.** A service is only advertised on a CDS Hooks discovery endpoint if its top-level action has the `named-event` trigger `imaging-study-available`; the trigger name becomes the CDS Hooks hook. Discovery through FHIR search does not need it. See [CDS Hooks](cds-hooks.html).

### Device catalog model

```mermaid
classDiagram
	class DeviceDefinition {
		FHIR resource
	}
	class AIScapDeviceDefinition {
		profile of DeviceDefinition
		identifier 1..*
		deviceVersion 1..1
		deviceName 1..1
		description 1..1
		manufacturer 1..1
	}
	DeviceDefinition <|-- AIScapDeviceDefinition

	class Device {
		FHIR resource
	}
	class AIScapDevice {
		profile of Device
		definition 1..1 canonical AIScapDeviceDefinition
		endpoint reference extension 1..*
	}
	Device <|-- AIScapDevice

	class AIScapEndpointReference {
		Extension on Device
		value Reference DICOMDimseEndpoint or DICOMWebEndpoint
	}
	AIScapDevice "1" *-- "1..*" AIScapEndpointReference : endpoint references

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

	AIScapDevice "1" --> "1" AIScapDeviceDefinition : Device.definition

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

	class AcmeHemorrhageAIService {
		example instance
		Acme Intracranial Hemorrhage Detection 1.4.0
	}
	AcmeHemorrhageAIService ..> AIScapDeviceDefinition : InstanceOf

	class AcmeLungNoduleAIService {
		example instance
		Acme Lung Nodule Detection 2.1.0
	}
	AcmeLungNoduleAIService ..> AIScapDeviceDefinition : InstanceOf

	class AcmeHemorrhageDeviceAtHospital {
		example instance
		deployed at Example Hospital
	}
	AcmeHemorrhageDeviceAtHospital ..> AIScapDevice : InstanceOf

	class AcmeAIDimseEndpoint {
		example instance
		AE Title ACME_AI
		address dicom://10.20.30.50:104
	}
	AcmeAIDimseEndpoint ..> DICOMDimseEndpoint : InstanceOf
	AcmeHemorrhageDeviceAtHospital --> AcmeAIDimseEndpoint : endpoint
	AcmeHemorrhageDeviceAtHospital --> AcmeHemorrhageAIService : definition

	click DeviceDefinition href "https://build.fhir.org/devicedefinition.html" "FHIR DeviceDefinition resource"
	click Device href "https://build.fhir.org/device.html" "FHIR Device resource"
	click Endpoint href "https://build.fhir.org/endpoint.html" "FHIR Endpoint resource"
	click AIScapDeviceDefinition href "StructureDefinition-AIScapDeviceDefinition.html" "AIScapDeviceDefinition profile"
	click AIScapDevice href "StructureDefinition-AIScapDevice.html" "AIScapDevice profile"
	click AIScapEndpointReference href "StructureDefinition-aiscap-endpoint-reference.html" "AIScapEndpointReference extension"
	click DICOMDimseEndpoint href "StructureDefinition-DICOMDimseEndpoint.html" "DICOMDimseEndpoint profile"
	click DICOMWebEndpoint href "StructureDefinition-DICOMWebEndpoint.html" "DICOMWebEndpoint profile"
	click DICOMEndpointConnectionType href "CodeSystem-dicom-endpoint-connection-type.html" "DICOM Endpoint Connection Type code system"
	click DICOMWebConnectionTypeVS href "ValueSet-dicomweb-connection-type.html" "DICOMweb connection type value set"
	click DICOMEndpointIPAddress href "StructureDefinition-dicom-endpoint-ip-address.html" "DICOM Endpoint IP Address extension"
	click DICOMEndpointPort href "StructureDefinition-dicom-endpoint-port.html" "DICOM Endpoint Port extension"
	click PACSArchiveDimseEndpoint href "Endpoint-PACSArchiveDimseEndpoint.html" "Example: PACS archive DIMSE endpoint"
	click PACSArchiveDICOMWebEndpoint href "Endpoint-PACSArchiveDICOMWebEndpoint.html" "Example: PACS archive DICOMweb endpoint"
	click AcmeHemorrhageAIService href "DeviceDefinition-AcmeHemorrhageAIService.html" "Example: Acme hemorrhage catalog entry"
	click AcmeLungNoduleAIService href "DeviceDefinition-AcmeLungNoduleAIService.html" "Example: Acme lung nodule catalog entry"
	click AcmeHemorrhageDeviceAtHospital href "Device-AcmeHemorrhageDeviceAtHospital.html" "Example: deployed hemorrhage service"
	click AcmeAIDimseEndpoint href "Endpoint-AcmeAIDimseEndpoint.html" "Example: Acme AI DIMSE endpoint"
```

Diagram links:

* FHIR resources: [DeviceDefinition](https://build.fhir.org/devicedefinition.html), [Device](https://build.fhir.org/device.html), [Endpoint](https://build.fhir.org/endpoint.html).
* Profiles and extensions: [DeviceDefinition](StructureDefinition-AIScapDeviceDefinition.html), [Device](StructureDefinition-AIScapDevice.html), [endpoint reference](StructureDefinition-aiscap-endpoint-reference.html), [DIMSE endpoint](StructureDefinition-DICOMDimseEndpoint.html), [DICOMweb endpoint](StructureDefinition-DICOMWebEndpoint.html), [IP address](StructureDefinition-dicom-endpoint-ip-address.html), [port](StructureDefinition-dicom-endpoint-port.html).
* Terminology: [DICOM connection type](CodeSystem-dicom-endpoint-connection-type.html), [DICOMweb connection types](ValueSet-dicomweb-connection-type.html).
* Examples: [PACS DIMSE endpoint](Endpoint-PACSArchiveDimseEndpoint.html), [PACS DICOMweb endpoint](Endpoint-PACSArchiveDICOMWebEndpoint.html), [hemorrhage catalog entry](DeviceDefinition-AcmeHemorrhageAIService.html), [lung nodule catalog entry](DeviceDefinition-AcmeLungNoduleAIService.html), [deployed hemorrhage service](Device-AcmeHemorrhageDeviceAtHospital.html), [Acme AI DIMSE endpoint](Endpoint-AcmeAIDimseEndpoint.html).

The `AIScapDeviceDefinition` (catalog entry) and `AIScapDevice` (deployment) are **optional**: vendor, version, intended use and endpoint are already in the `AIScapPlanDefinition`. They add product-level or deployment detail when needed and do not repeat the input or output requirements. The HL7 AI Transparency IG's `AI-Device` profile is FHIR R4, so this R6 guide cannot derive from it; its elements can be represented on these profiles where needed.

`Device` has no native Endpoint reference in the selected FHIR R6 snapshot, so `AIScapDevice` can use the optional `AIScapEndpointReference` extension; the primary place for a service's endpoint is `AIScapPlanDefinition.actor.option.typeReference`. `Device.definition` is constrained to the `AIScapDeviceDefinition` DeviceDefinition profile.

`DICOMWebEndpoint` uses the standard FHIR Endpoint Connection Type codes for QIDO-RS, WADO-RS, STOW-RS, and WADO-URI. DICOMweb payload media types are carried in `Endpoint.payload.mimeType`.

### AI service discovery

Each AI service is an `AIScapPlanDefinition`. It carries its own provenance: `publisher` (vendor), `version`, `usage` (intended use), and its runtime DICOM endpoint in `actor.option.typeReference` (`type = device`). An `AIScapDeviceDefinition` catalog entry (`actor.option.typeCanonical`) and an `AIScapDevice` deployment are optional.

* `action.input.requirement` is a `DataRequirement` on `ImagingStudy` with `codeFilter`s (modality, body site, MR sequence) and `valueFilter`s (slice thickness, patient age). DICOM attributes missing from `ImagingStudy` are extensions, referenced in filter paths with `extension('url')`. Filters on `series.*` apply to the same series.
* One service = one `action` with one set of input requirements; no sub-actions. A product that accepts different kinds of studies is published as separate PlanDefinitions.
* `action.output` is one DICOM object the service returns: `extension[dicomSopClass]` gives its generic format (Structured Report, Presentation State, Secondary Capture, Segmentation, ...) and optionally the exact SOP Class UID; `requirement.type` is `ImagingSelection` (DICOM SOP instances), required by FHIR rule `pld-1`.

* `action.trigger` (named-event `imaging-study-available`) is optional, but **required for the service to be advertised via CDS Hooks**.

Services are discovered by searching their requirements with this guide's custom SearchParameters on `PlanDefinition` (to be loaded on the registry server): `input-modality`, `input-body-site`, `input-code` (any input code), `output-sop-class` and `device-definition`. `useContext` is not used.

| Example service | Input | Output |
| --- | --- | --- |
| `AcmeLungNoduleDetection` | Thorax CT series up to 2.5 mm; age 18 or older | Segmentation + Structured Report |
| `AcmeHemorrhageDetection` | Head CT series up to 5 mm; age 18 or older | Secondary Capture + Structured Report |
