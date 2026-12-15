### Overall model

```mermaid
classDiagram
	direction LR

	namespace Service_definition {
		class AIScapPlanDefinition {
			<<PlanDefinition>>
			url, version, title, publisher, description 1..1
			useContext 1..n focus = modality / anatomy
			actor.option.typeCanonical 1..1 AIScapDeviceDefinition
			action.trigger named-event imaging-study-available
			action.selectionBehavior any = alternatives in sub-actions
			action.input.requirement DataRequirement on ImagingStudy
			action.output.requirement DataRequirement on ImagingSelection
			rule aisp-1 a DICOM modality in useContext
			rule aisp-2 each alternative lists series.modality codes
			rule aisp-3 sub-actions are alternatives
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
		class OutputRequirement {
			<<DataRequirement>>
			type = ImagingSelection
			codeFilter modality e.g. SEG / SR
			valueFilter instance.sopClass eq SOP Class UID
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
	}

	namespace Catalog_and_deployment {
		class AIScapDeviceDefinition {
			<<DeviceDefinition>>
			url, version
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
			property 1..n summary facts
		}
		class AIScapDevice {
			<<Device>>
			definition 1..1 canonical AIScapDeviceDefinition
			extension[endpoint] 1..n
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
		class AIScapInputCode {
			<<SearchParameter>>
			input-code token
		}
		class AIScapOutputCode {
			<<SearchParameter>>
			output-code token
		}
		class AIScapCatalogEntry {
			<<SearchParameter>>
			device-definition reference
		}
	}

	AIScapPlanDefinition *-- InputRequirement : action.input
	AIScapPlanDefinition *-- OutputRequirement : action.output
	AIScapPlanDefinition --> AIScapDeviceDefinition : actor.option.typeCanonical
	InputRequirement ..> AIScapSliceThickness : filter path
	InputRequirement ..> AIScapMRSequence : filter path
	InputRequirement ..> AIScapPatientAge : filter path
	AIScapDevice --> AIScapDeviceDefinition : definition
	AIScapDevice --> DICOMDimseEndpoint : endpoint ext
	AIScapDevice --> DICOMWebEndpoint : endpoint ext
	AIScapInputCode ..> InputRequirement : indexes codeFilter codes
	AIScapOutputCode ..> OutputRequirement : indexes codeFilter codes
	AIScapCatalogEntry ..> AIScapPlanDefinition : searches

	click AIScapPlanDefinition href "StructureDefinition-aiscap-plan-definition.html" "AIScapPlanDefinition profile"
	click InputRequirement href "walkthrough.html#11-input-requirements-filters-on-imagingstudy" "Input requirements"
	click OutputRequirement href "walkthrough.html#13-output-description-filters-on-imagingselection" "Output description"
	click AIScapSliceThickness href "StructureDefinition-aiscap-slice-thickness.html" "Series Slice Thickness extension"
	click AIScapMRSequence href "StructureDefinition-aiscap-mr-sequence.html" "Series MR Sequence extension"
	click AIScapPatientAge href "StructureDefinition-aiscap-patient-age.html" "Patient Age at Study extension"
	click AIScapDeviceDefinition href "StructureDefinition-AIScapDeviceDefinition.html" "AIScapDeviceDefinition profile"
	click AIScapDevice href "StructureDefinition-AIScapDevice.html" "AIScapDevice profile"
	click DICOMDimseEndpoint href "StructureDefinition-DICOMDimseEndpoint.html" "DICOMDimseEndpoint profile"
	click DICOMWebEndpoint href "StructureDefinition-DICOMWebEndpoint.html" "DICOMWebEndpoint profile"
	click AIScapInputCode href "SearchParameter-aiscap-input-code.html" "input-code SearchParameter"
	click AIScapOutputCode href "SearchParameter-aiscap-output-code.html" "output-code SearchParameter"
	click AIScapCatalogEntry href "SearchParameter-aiscap-catalog-entry.html" "device-definition SearchParameter"
```

Click a box to open the profile, extension, search parameter or explanation. See the [Walkthrough](walkthrough.html) for how services are defined and discovered.

<!-- The IG template renders Mermaid in a sandboxed iframe, where relative links cannot resolve.
     Rendering this page's diagrams inline (securityLevel 'loose') makes the click links work. -->
<script>
  document.addEventListener('DOMContentLoaded', function () {
    if (window.mermaid) { mermaid.initialize({ securityLevel: 'loose' }); }
  });
</script>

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
		property 1..*
	}
	DeviceDefinition <|-- AIScapDeviceDefinition

	class DeviceDefinitionProperty {
		type CodeableConcept
		value[x] typed by property slice
	}
	AIScapDeviceDefinition "1" *-- "1..*" DeviceDefinitionProperty : property

	class AIScapInputProperty {
		input-format
		acquisition
		anatomy
		preferred-sequence
		priors
		patient-age
		patient-gender
	}
	DeviceDefinitionProperty ..> AIScapInputProperty : type code

	class AIScapPropertyValueSets {
		acquisition DICOM CID 29
		anatomy DICOM CID 4
		preferred sequence local extensible set
		input format FHIR MIME types
		patient gender FHIR administrative gender
	}
	AIScapDeviceDefinition ..> AIScapPropertyValueSets : property value bindings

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
```

The `AIScapDeviceDefinition` property slices constrain input values as follows:

| Property | Value type | Constraint |
| --- | --- | --- |
| Input format | `CodeableConcept` | Required MIME type |
| Acquisition | `CodeableConcept` | Extensible binding to DICOM CID 29 acquisition modality |
| Anatomy | `CodeableConcept` | Required binding to DICOM CID 4 Anatomic Region |
| Preferred sequence | `CodeableConcept` | Extensible local sequence terminology; DICOM pulse-sequence names may be vendor-specific |
| Priors | `boolean` | Whether prior studies are required |
| Patient age | `Quantity` | UCUM years (`a`) |
| Patient gender | `CodeableConcept` | Required administrative-gender code |

`Device` has no native Endpoint reference in the selected FHIR R6 snapshot, so `AIScapDevice` uses the `AIScapEndpointReference` extension to reference either endpoint profile. `Device.definition` is constrained to the `AIScapDeviceDefinition` DeviceDefinition profile.

`DICOMWebEndpoint` uses the standard FHIR Endpoint Connection Type codes for QIDO-RS, WADO-RS, STOW-RS, and WADO-URI. DICOMweb payload media types are carried in `Endpoint.payload.mimeType`; MIME types and administrative gender reuse their standard FHIR ValueSets. Patient age and prior-study requirements remain a UCUM `Quantity` and boolean, respectively, so they do not need ValueSets.

### AI service discovery

Each AI service is an `AIScapPlanDefinition`; its catalog entry is an `AIScapDeviceDefinition`.

* `useContext` (code `focus`) lists accepted modalities and anatomy, searchable with the standard `context-type-value` / `context` parameters.
* `action.input.requirement` is a `DataRequirement` on `ImagingStudy` with `codeFilter`s (modality, body site, MR sequence) and `valueFilter`s (slice thickness, patient age). DICOM attributes missing from `ImagingStudy` are extensions, referenced in filter paths with `extension('url')`. Filters on `series.*` apply to the same series.
* Alternatives are sub-actions of an action with `selectionBehavior = any`.
* `action.output.requirement` is a `DataRequirement` on `ImagingSelection` with a `codeFilter` on `modality` and a `valueFilter` on `instance.sopClass`.

Custom SearchParameters on `PlanDefinition`: `input-code`, `output-code` (codes of input/output `codeFilter`s at any action level) and `device-definition`.

| Example service | Input | Output |
| --- | --- | --- |
| `AcmeLungNoduleDetection` | Thorax CT series up to 2.5 mm; age 18 or older | Segmentation + TID 1500 SR |
| `AcmeHemorrhageDetection` | Head CT up to 5 mm **or** head MR T2/FLAIR; age 18 or older | Secondary Capture + Comprehensive SR |
