Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $SCT = http://snomed.info/sct
Alias: $UsageContextType = http://terminology.hl7.org/CodeSystem/usage-context-type
Alias: $DeviceNameType = http://terminology.hl7.org/CodeSystem/device-nametype

// ============================================================================
// Vendor and catalog
// ============================================================================

Instance: AcmeImagingAI
InstanceOf: Organization
Title: "Acme Imaging AI"
Description: "Example AI vendor."
Usage: #example
* name = "Acme Imaging AI"

Instance: AcmeLungNoduleAIService
InstanceOf: AIScapDeviceDefinition
Title: "Acme Lung Nodule Detection (catalog entry)"
Description: "Catalog entry of the Acme lung nodule service."
Usage: #example
* url = "http://example.org/DeviceDefinition/AcmeLungNoduleAIService"
* version = "2.1.0"
* status = #active
* identifier[AIServiceID].type.text = "AI Service Identifier"
* identifier[AIServiceID].system = "https://acme.example.org/ai-services"
* identifier[AIServiceID].value = "acme-lung-nodule"
* deviceName.name = "Acme Lung Nodule Detection"
* deviceName.type = $DeviceNameType#registered-name
* deviceVersion.value = "2.1.0"
* description = "Detects and segments pulmonary nodules on chest CT."
* manufacturer = Reference(AcmeImagingAI)
* property[inputFormat].valueCodeableConcept = urn:ietf:bcp:13#application/dicom
* property[acquisition].valueCodeableConcept = $DCM#CT "Computed Tomography"
* property[anatomy].valueCodeableConcept = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* property[preferredSequence].valueCodeableConcept.text = "Not applicable (CT)"
* property[priors].valueBoolean = false
* property[patientAge].valueQuantity = 18 'a' "years"
* property[patientGender].valueCodeableConcept = http://hl7.org/fhir/administrative-gender#unknown
* guideline.intendedUse = "Detection and segmentation of pulmonary nodules."

Instance: AcmeHemorrhageAIService
InstanceOf: AIScapDeviceDefinition
Title: "Acme Intracranial Hemorrhage Detection (catalog entry)"
Description: "Catalog entry of the Acme hemorrhage service."
Usage: #example
* url = "http://example.org/DeviceDefinition/AcmeHemorrhageAIService"
* version = "1.4.0"
* status = #active
* identifier[AIServiceID].type.text = "AI Service Identifier"
* identifier[AIServiceID].system = "https://acme.example.org/ai-services"
* identifier[AIServiceID].value = "acme-hemorrhage"
* deviceName.name = "Acme Intracranial Hemorrhage Detection"
* deviceName.type = $DeviceNameType#registered-name
* deviceVersion.value = "1.4.0"
* description = "Triage of intracranial hemorrhage on head CT or brain MR."
* manufacturer = Reference(AcmeImagingAI)
* property[inputFormat].valueCodeableConcept = urn:ietf:bcp:13#application/dicom
* property[acquisition][0].valueCodeableConcept = $DCM#CT "Computed Tomography"
* property[acquisition][1].valueCodeableConcept = $DCM#MR "Magnetic Resonance"
* property[anatomy].valueCodeableConcept = $SCT#69536005 "Head"
* property[preferredSequence].valueCodeableConcept = AIScapPreferredSequence#t2-weighted
* property[priors].valueBoolean = false
* property[patientAge].valueQuantity = 18 'a' "years"
* property[patientGender].valueCodeableConcept = http://hl7.org/fhir/administrative-gender#unknown
* guideline.intendedUse = "Triage support for suspected intracranial hemorrhage."

// Deployed instance and its DICOM endpoint (Device.definition -> AIScapDeviceDefinition)

Instance: AcmeAIDimseEndpoint
InstanceOf: DICOMDimseEndpoint
Title: "Acme AI Platform DIMSE Endpoint"
Description: "DICOM receiver of the Acme AI platform."
Usage: #example
* identifier[AETitle].type.text = "DICOM AE Title"
* identifier[AETitle].system = "https://radiology.example.org/identifiers/ae-title"
* identifier[AETitle].value = "ACME_AI"
* status = #active
* name = "Acme AI Platform"
* connectionType = DICOMEndpointConnectionType#dicom-dimse
* environmentType = http://hl7.org/fhir/endpoint-environment#prod "Production"
* address = "dicom://10.20.30.50:104"
* address.extension[ipAddress].valueString = "10.20.30.50"
* address.extension[port].valuePositiveInt = 104

Instance: AcmeHemorrhageDeviceAtHospital
InstanceOf: AIScapDevice
Title: "Acme Hemorrhage Detection deployed at Example Hospital"
Description: "Deployed instance of the Acme hemorrhage service."
Usage: #example
* definition = Canonical(AcmeHemorrhageAIService)
* status = #active
* extension[endpoint].valueReference = Reference(AcmeAIDimseEndpoint)

// ============================================================================
// Service 1: CT lung nodule detection (one set of input requirements)
// ============================================================================

Instance: AcmeLungNoduleDetection
InstanceOf: AIScapPlanDefinition
Title: "Acme Lung Nodule Detection"
Description: "Detects and segments pulmonary nodules on chest CT."
Usage: #example
* url = "http://example.org/PlanDefinition/AcmeLungNoduleDetection"
* version = "2.1.0"
* name = "AcmeLungNoduleDetection"
* title = "Acme Lung Nodule Detection"
* status = #active
* publisher = "Acme Imaging AI"
* description = "Detects and segments pulmonary nodules on chest CT (slice thickness up to 2.5 mm, adults). Produces a DICOM Segmentation and a TID 1500 SR."
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $DCM#CT "Computed Tomography"
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* actor[+].id = "ai-service"
* actor[=].title = "AI service"
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeLungNoduleAIService)
* action[0].id = "detect-lung-nodules"
* action[0].title = "Detect and segment lung nodules"
* action[0].trigger.type = #named-event
* action[0].trigger.name = "imaging-study-available"
* action[0].participant[+].actorId = "ai-service"
* action[0].input[0].title = "Thorax CT series with slice thickness up to 2.5 mm, adult patient"
* action[0].input[0].requirement.type = #ImagingStudy
* action[0].input[0].requirement.codeFilter[0].path = "series.modality"
* action[0].input[0].requirement.codeFilter[0].code = $DCM#CT "Computed Tomography"
* action[0].input[0].requirement.codeFilter[1].path = "series.bodySite.concept"
* action[0].input[0].requirement.codeFilter[1].code = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* action[0].input[0].requirement.valueFilter[0].path = "series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value"
* action[0].input[0].requirement.valueFilter[0].comparator = #le
* action[0].input[0].requirement.valueFilter[0].valueQuantity = 2.5 'mm' "mm"
* action[0].input[0].requirement.valueFilter[1].path = "extension('http://example.org/StructureDefinition/aiscap-patient-age').value"
* action[0].input[0].requirement.valueFilter[1].comparator = #ge
* action[0].input[0].requirement.valueFilter[1].valueQuantity = 18 'a' "years"
* action[0].output[0].title = "Nodule segmentation (DICOM Segmentation)"
* action[0].output[0].requirement.type = #ImagingSelection
* action[0].output[0].requirement.codeFilter[0].path = "modality"
* action[0].output[0].requirement.codeFilter[0].code = $DCM#SEG "Segmentation"
* action[0].output[0].requirement.valueFilter[0].path = "instance.sopClass"
* action[0].output[0].requirement.valueFilter[0].comparator = #eq
* action[0].output[0].requirement.valueFilter[0].valueString = "urn:oid:1.2.840.10008.5.1.4.1.1.66.4"
* action[0].output[1].title = "Nodule measurement report (Comprehensive 3D SR, TID 1500)"
* action[0].output[1].requirement.type = #ImagingSelection
* action[0].output[1].requirement.codeFilter[0].path = "modality"
* action[0].output[1].requirement.codeFilter[0].code = $DCM#SR "Structured Report Document"
* action[0].output[1].requirement.valueFilter[0].path = "instance.sopClass"
* action[0].output[1].requirement.valueFilter[0].comparator = #eq
* action[0].output[1].requirement.valueFilter[0].valueString = "urn:oid:1.2.840.10008.5.1.4.1.1.88.34"

// ============================================================================
// Service 2: intracranial hemorrhage detection
// Two alternative input sets (sub-actions, selectionBehavior = any):
//   head CT up to 5 mm  OR  head MR with a T2-weighted or FLAIR series
// ============================================================================

Instance: AcmeHemorrhageDetection
InstanceOf: AIScapPlanDefinition
Title: "Acme Intracranial Hemorrhage Detection"
Description: "Triage of intracranial hemorrhage on head CT or brain MR."
Usage: #example
* url = "http://example.org/PlanDefinition/AcmeHemorrhageDetection"
* version = "1.4.0"
* name = "AcmeHemorrhageDetection"
* title = "Acme Intracranial Hemorrhage Detection"
* status = #active
* publisher = "Acme Imaging AI"
* description = "Triage of intracranial hemorrhage on head CT (slice thickness up to 5 mm) or head MR (T2-weighted or FLAIR), adults. Produces a Secondary Capture overlay and a Comprehensive SR."
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $DCM#CT "Computed Tomography"
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $DCM#MR "Magnetic Resonance"
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $SCT#69536005 "Head"
* actor[+].id = "ai-service"
* actor[=].title = "AI service"
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeHemorrhageAIService)
* action[0].id = "detect-hemorrhage"
* action[0].title = "Detect intracranial hemorrhage"
* action[0].trigger.type = #named-event
* action[0].trigger.name = "imaging-study-available"
* action[0].participant[+].actorId = "ai-service"
* action[0].selectionBehavior = #any
// --- alternative 1: head CT ---
* action[0].action[0].id = "head-ct"
* action[0].action[0].title = "Head CT"
* action[0].action[0].input[0].title = "Head CT series with slice thickness up to 5 mm, adult patient"
* action[0].action[0].input[0].requirement.type = #ImagingStudy
* action[0].action[0].input[0].requirement.codeFilter[0].path = "series.modality"
* action[0].action[0].input[0].requirement.codeFilter[0].code = $DCM#CT "Computed Tomography"
* action[0].action[0].input[0].requirement.codeFilter[1].path = "series.bodySite.concept"
* action[0].action[0].input[0].requirement.codeFilter[1].code = $SCT#69536005 "Head"
* action[0].action[0].input[0].requirement.valueFilter[0].path = "series.extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value"
* action[0].action[0].input[0].requirement.valueFilter[0].comparator = #le
* action[0].action[0].input[0].requirement.valueFilter[0].valueQuantity = 5 'mm' "mm"
* action[0].action[0].input[0].requirement.valueFilter[1].path = "extension('http://example.org/StructureDefinition/aiscap-patient-age').value"
* action[0].action[0].input[0].requirement.valueFilter[1].comparator = #ge
* action[0].action[0].input[0].requirement.valueFilter[1].valueQuantity = 18 'a' "years"
// --- alternative 2: head MR ---
* action[0].action[1].id = "head-mr"
* action[0].action[1].title = "Head MR"
* action[0].action[1].input[0].title = "Head MR series, T2-weighted or FLAIR, adult patient"
* action[0].action[1].input[0].requirement.type = #ImagingStudy
* action[0].action[1].input[0].requirement.codeFilter[0].path = "series.modality"
* action[0].action[1].input[0].requirement.codeFilter[0].code = $DCM#MR "Magnetic Resonance"
* action[0].action[1].input[0].requirement.codeFilter[1].path = "series.bodySite.concept"
* action[0].action[1].input[0].requirement.codeFilter[1].code = $SCT#69536005 "Head"
* action[0].action[1].input[0].requirement.codeFilter[2].path = "series.extension('http://example.org/StructureDefinition/aiscap-mr-sequence').value"
* action[0].action[1].input[0].requirement.codeFilter[2].code[0] = AIScapPreferredSequence#t2-weighted "T2-weighted"
* action[0].action[1].input[0].requirement.codeFilter[2].code[1] = AIScapPreferredSequence#flair "FLAIR"
* action[0].action[1].input[0].requirement.valueFilter[0].path = "extension('http://example.org/StructureDefinition/aiscap-patient-age').value"
* action[0].action[1].input[0].requirement.valueFilter[0].comparator = #ge
* action[0].action[1].input[0].requirement.valueFilter[0].valueQuantity = 18 'a' "years"
// --- outputs (same for both alternatives) ---
* action[0].output[0].title = "Hemorrhage overlay (Secondary Capture)"
* action[0].output[0].requirement.type = #ImagingSelection
* action[0].output[0].requirement.valueFilter[0].path = "instance.sopClass"
* action[0].output[0].requirement.valueFilter[0].comparator = #eq
* action[0].output[0].requirement.valueFilter[0].valueString = "urn:oid:1.2.840.10008.5.1.4.1.1.7"
* action[0].output[1].title = "Triage report (Comprehensive SR)"
* action[0].output[1].requirement.type = #ImagingSelection
* action[0].output[1].requirement.codeFilter[0].path = "modality"
* action[0].output[1].requirement.codeFilter[0].code = $DCM#SR "Structured Report Document"
* action[0].output[1].requirement.valueFilter[0].path = "instance.sopClass"
* action[0].output[1].requirement.valueFilter[0].comparator = #eq
* action[0].output[1].requirement.valueFilter[0].valueString = "urn:oid:1.2.840.10008.5.1.4.1.1.88.33"
