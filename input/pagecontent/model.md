### Overall model

```mermaid
classDiagram
	direction LR

	namespace Service_definition {
		class AIScapPlanDefinition {
			<<PlanDefinition>>
			url, version, title, publisher, description 1..1
			useContext 1..* focus = modality / anatomy
			actor.option.typeCanonical 1..1 AIScapDeviceDefinition
			action.input.requirement 1..* DataRequirement
			action.output.requirement 1..* DataRequirement
			aisp-1 modality in useContext
			action.trigger named-event imaging-study-available
			library 1..1 contained prefetch Library
			aisp-2 ImagingStudy input with modality codes
			aisp-3 library resolves to contained Library
		}
	}

	namespace Input_requirements {
		class AIScapImagingStudy {
			<<ImagingStudy profile>>
			series 1..*
			series.modality CID 29 required
			series.extension[sliceThickness] 0..1 mm
			series.extension[mrSequence] 0..*
		}
		class VendorImagingStudy {
			<<ImagingStudy profile>>
			FHIRPath invariant
			e.g. head series AND CT le 5 mm OR MR with sequence
		}
		class AIScapAdultPatient {
			<<Patient profile>>
			birthDate 1..1
			ais-adult age ge 18
		}
	}

	namespace Output_description {
		class VendorOutputProfile {
			<<ImagingSelection profile>>
			modality e.g. SEG / SR
			instance.sopClass fixed SOP Class UID
		}
	}

	namespace Catalog_and_deployment {
		class AIScapDeviceDefinition {
			<<DeviceDefinition>>
			url, version
			identifier[AIServiceID] 1..1
			deviceName, deviceVersion 1..1
			manufacturer 1..1
			property 1..* summary facts
		}
		class AIScapDevice {
			<<Device>>
			definition 1..1 canonical AIScapDeviceDefinition
			extension[endpoint] 1..*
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
		class ImagingStudySliceThickness {
			<<SearchParameter>>
			slice-thickness quantity
		}
		class ImagingStudyMRSequence {
			<<SearchParameter>>
			mr-sequence token
		}
	}

	AIScapPlanDefinition --> AIScapDeviceDefinition : actor.option.typeCanonical
	AIScapPlanDefinition --> VendorImagingStudy : input.requirement.profile
	AIScapPlanDefinition --> AIScapAdultPatient : input.requirement.profile
	AIScapPlanDefinition --> VendorOutputProfile : output.requirement.profile
	AIScapImagingStudy <|-- VendorImagingStudy : derives
	AIScapDevice --> AIScapDeviceDefinition : definition
	AIScapDevice --> DICOMDimseEndpoint : endpoint ext
	AIScapDevice --> DICOMWebEndpoint : endpoint ext
	AIScapInputCode ..> AIScapPlanDefinition : searches
	AIScapOutputCode ..> AIScapPlanDefinition : searches
	AIScapCatalogEntry ..> AIScapPlanDefinition : searches
	ImagingStudySliceThickness ..> AIScapImagingStudy : searches
	ImagingStudyMRSequence ..> AIScapImagingStudy : searches

	click AIScapPlanDefinition href "StructureDefinition-aiscap-plan-definition.html" "AIScapPlanDefinition profile"
	click AIScapImagingStudy href "StructureDefinition-aiscap-imaging-study.html" "AIScapImagingStudy profile"
	click VendorImagingStudy href "StructureDefinition-acme-hemorrhage-imaging-study.html" "Example vendor profile: AcmeHemorrhageImagingStudy"
	click AIScapAdultPatient href "StructureDefinition-aiscap-adult-patient.html" "AIScapAdultPatient profile"
	click VendorOutputProfile href "StructureDefinition-acme-lung-nodule-segmentation.html" "Example vendor profile: AcmeLungNoduleSegmentation"
	click AIScapDeviceDefinition href "StructureDefinition-AIScapDeviceDefinition.html" "AIScapDeviceDefinition profile"
	click AIScapDevice href "StructureDefinition-AIScapDevice.html" "AIScapDevice profile"
	click DICOMDimseEndpoint href "StructureDefinition-DICOMDimseEndpoint.html" "DICOMDimseEndpoint profile"
	click DICOMWebEndpoint href "StructureDefinition-DICOMWebEndpoint.html" "DICOMWebEndpoint profile"
	click AIScapInputCode href "SearchParameter-aiscap-input-code.html" "input-code SearchParameter"
	click AIScapOutputCode href "SearchParameter-aiscap-output-code.html" "output-code SearchParameter"
	click AIScapCatalogEntry href "SearchParameter-aiscap-catalog-entry.html" "device-definition SearchParameter"
	click ImagingStudySliceThickness href "SearchParameter-imagingstudy-slice-thickness.html" "slice-thickness SearchParameter"
	click ImagingStudyMRSequence href "SearchParameter-imagingstudy-mr-sequence.html" "mr-sequence SearchParameter"
```

Click a box to open the profile or search parameter. `VendorImagingStudy` and `VendorOutputProfile` stand for each vendor's own profiles and link to an Acme example.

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

Each AI service is an `AIScapPlanDefinition`:

* `useContext` (code `focus`) lists accepted modalities and anatomy, searchable with the standard `context-type-value` / `context` parameters.
* `actor.option.typeCanonical` points to the `AIScapDeviceDefinition` DeviceDefinition (catalog entry).
* `action.input.requirement` is a `DataRequirement` on `ImagingStudy` (profile derived from `AIScapImagingStudy`, plus `codeFilter` on `modality` / `series.bodySite.concept` and `valueFilter` on `slice-thickness`) and optionally on `Patient`.
* `action.output.requirement` is a `DataRequirement` on `ImagingSelection` profiles that fix the produced DICOM SOP Class, with a `codeFilter` on `modality` (SEG, SR).

DICOM acquisition attributes are carried as `ImagingStudy.series` extensions (`aiscap-slice-thickness`, `aiscap-mr-sequence`). Conditional rules (e.g. *CT ⇒ slice thickness ≤ 5 mm*) are FHIRPath invariants on the service's ImagingStudy profile, written as "the study has at least one series that …".

Custom SearchParameters: `PlanDefinition` `input-code`, `output-code`, `device-definition`; `ImagingStudy` `slice-thickness`, `mr-sequence`.

| Example service | Input | Output |
| --- | --- | --- |
| `AcmeLungNoduleDetection` | CT thorax series ≤ 2.5 mm; adult | Segmentation + TID 1500 SR |
| `AcmeHemorrhageDetection` | Head CT ≤ 5 mm or head MR with sequence; adult | Secondary Capture + Comprehensive SR |
