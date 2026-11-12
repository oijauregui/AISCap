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
// Shared input profile: adult patient
// ============================================================================

Invariant: ais-adult
Description: "The patient SHALL be at least 18 years old."
Severity: #error
Expression: "birthDate <= today() - 18 years"

Profile: AIScapAdultPatient
Parent: Patient
Id: aiscap-adult-patient
Title: "Adult Patient (≥ 18 years)"
Description: "Patient requirement for AI services cleared for adults only."
* birthDate 1..1
* obeys ais-adult

// ============================================================================
// Service 1: CT lung nodule detection
// ============================================================================

Invariant: acme-lung-1
Description: "The study SHALL contain a CT series of the thorax with slice thickness ≤ 2.5 mm."
Severity: #error
Expression: "series.where(modality.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'CT').exists() and bodySite.concept.coding.where(system = 'http://snomed.info/sct' and code = '816094009').exists() and extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value.where(value <= 2.5).exists()).exists()"

Profile: AcmeLungNoduleImagingStudy
Parent: AIScapImagingStudy
Id: acme-lung-nodule-imaging-study
Title: "Acme Lung Nodule Detection - Input Study"
Description: "Chest CT study with at least one thorax CT series of slice thickness ≤ 2.5 mm."
* obeys acme-lung-1

Profile: AcmeLungNoduleSegmentation
Parent: ImagingSelection
Id: acme-lung-nodule-segmentation
Title: "Acme Lung Nodule Detection - Segmentation Output"
Description: "DICOM Segmentation of the detected nodules."
* modality 1..1
* modality = $DCM#SEG
* instance 1..*
* instance.sopClass 1..1
* instance.sopClass = "urn:oid:1.2.840.10008.5.1.4.1.1.66.4"

Profile: AcmeLungNoduleReport
Parent: ImagingSelection
Id: acme-lung-nodule-report
Title: "Acme Lung Nodule Detection - SR Output"
Description: "Comprehensive 3D SR (TID 1500 Measurement Report) with nodule measurements."
* modality 1..1
* modality = $DCM#SR
* instance 1..*
* instance.sopClass 1..1
* instance.sopClass = "urn:oid:1.2.840.10008.5.1.4.1.1.88.34"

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
* contained[+] = AcmeLungNodulePrefetch
* library = "#AcmeLungNodulePrefetch"
* actor[+].id = "ai-service"
* actor[=].title = "AI service"
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeLungNoduleAIService)
* action[+].id = "detect-lung-nodules"
* action[=].title = "Detect and segment lung nodules"
* action[=].trigger.type = #named-event
* action[=].trigger.name = "imaging-study-available"
* action[=].participant[+].actorId = "ai-service"
* action[=].input[+].title = "Chest CT study"
* action[=].input[=].requirement.type = #ImagingStudy
* action[=].input[=].requirement.profile = Canonical(AcmeLungNoduleImagingStudy)
* action[=].input[=].requirement.codeFilter[+].path = "series.modality"
* action[=].input[=].requirement.codeFilter[=].code = $DCM#CT "Computed Tomography"
* action[=].input[=].requirement.codeFilter[+].path = "series.bodySite.concept"
* action[=].input[=].requirement.codeFilter[=].code = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* action[=].input[=].requirement.valueFilter[+].searchParam = "slice-thickness"
* action[=].input[=].requirement.valueFilter[=].comparator = #le
* action[=].input[=].requirement.valueFilter[=].valueQuantity = 2.5 'mm' "mm"
* action[=].input[+].title = "Adult patient"
* action[=].input[=].requirement.type = #Patient
* action[=].input[=].requirement.profile = Canonical(AIScapAdultPatient)
* action[=].output[+].title = "Nodule segmentation"
* action[=].output[=].requirement.type = #ImagingSelection
* action[=].output[=].requirement.profile = Canonical(AcmeLungNoduleSegmentation)
* action[=].output[=].requirement.codeFilter[+].path = "modality"
* action[=].output[=].requirement.codeFilter[=].code = $DCM#SEG "Segmentation"
* action[=].output[+].title = "Nodule measurement report (TID 1500)"
* action[=].output[=].requirement.type = #ImagingSelection
* action[=].output[=].requirement.profile = Canonical(AcmeLungNoduleReport)
* action[=].output[=].requirement.codeFilter[+].path = "modality"
* action[=].output[=].requirement.codeFilter[=].code = $DCM#SR "Structured Report Document"

// ============================================================================
// Service 2: intracranial hemorrhage detection (CT or MR)
// ============================================================================

Invariant: acme-ich-1
Description: "The study SHALL contain a head series that is either CT with slice thickness ≤ 5 mm, or MR with at least one sequence stated."
Severity: #error
Expression: "series.where(bodySite.concept.coding.where(system = 'http://snomed.info/sct' and code = '69536005').exists() and ((modality.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'CT').exists() and extension('http://example.org/StructureDefinition/aiscap-slice-thickness').value.where(value <= 5).exists()) or (modality.coding.where(system = 'http://dicom.nema.org/resources/ontology/DCM' and code = 'MR').exists() and extension('http://example.org/StructureDefinition/aiscap-mr-sequence').exists()))).exists()"

Profile: AcmeHemorrhageImagingStudy
Parent: AIScapImagingStudy
Id: acme-hemorrhage-imaging-study
Title: "Acme Intracranial Hemorrhage Detection - Input Study"
Description: "Head CT (slice thickness ≤ 5 mm) or head MR (sequence stated)."
* obeys acme-ich-1

Profile: AcmeHemorrhageOverlay
Parent: ImagingSelection
Id: acme-hemorrhage-overlay
Title: "Acme Hemorrhage Detection - Secondary Capture Output"
Description: "Secondary Capture images with the hemorrhage overlay."
* instance 1..*
* instance.sopClass 1..1
* instance.sopClass = "urn:oid:1.2.840.10008.5.1.4.1.1.7"

Profile: AcmeHemorrhageReport
Parent: ImagingSelection
Id: acme-hemorrhage-report
Title: "Acme Hemorrhage Detection - SR Output"
Description: "Comprehensive SR with the triage result."
* modality 1..1
* modality = $DCM#SR
* instance 1..*
* instance.sopClass 1..1
* instance.sopClass = "urn:oid:1.2.840.10008.5.1.4.1.1.88.33"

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
* description = "Triage of intracranial hemorrhage on head CT (slice thickness up to 5 mm) or head MR (sequence stated). Produces a Secondary Capture overlay and a Comprehensive SR."
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $DCM#CT "Computed Tomography"
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $DCM#MR "Magnetic Resonance"
* useContext[+].code = $UsageContextType#focus
* useContext[=].valueCodeableConcept = $SCT#69536005 "Head"
* contained[+] = AcmeHemorrhagePrefetch
* library = "#AcmeHemorrhagePrefetch"
* actor[+].id = "ai-service"
* actor[=].title = "AI service"
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeHemorrhageAIService)
* action[+].id = "detect-hemorrhage"
* action[=].title = "Detect intracranial hemorrhage"
* action[=].trigger.type = #named-event
* action[=].trigger.name = "imaging-study-available"
* action[=].participant[+].actorId = "ai-service"
* action[=].input[+].title = "Head CT or MR study"
* action[=].input[=].requirement.type = #ImagingStudy
* action[=].input[=].requirement.profile = Canonical(AcmeHemorrhageImagingStudy)
* action[=].input[=].requirement.codeFilter[+].path = "series.modality"
* action[=].input[=].requirement.codeFilter[=].code[+] = $DCM#CT "Computed Tomography"
* action[=].input[=].requirement.codeFilter[=].code[+] = $DCM#MR "Magnetic Resonance"
* action[=].input[=].requirement.codeFilter[+].path = "series.bodySite.concept"
* action[=].input[=].requirement.codeFilter[=].code = $SCT#69536005 "Head"
* action[=].input[+].title = "Adult patient"
* action[=].input[=].requirement.type = #Patient
* action[=].input[=].requirement.profile = Canonical(AIScapAdultPatient)
* action[=].output[+].title = "Hemorrhage overlay (Secondary Capture)"
* action[=].output[=].requirement.type = #ImagingSelection
* action[=].output[=].requirement.profile = Canonical(AcmeHemorrhageOverlay)
* action[=].output[+].title = "Triage report (Comprehensive SR)"
* action[=].output[=].requirement.type = #ImagingSelection
* action[=].output[=].requirement.profile = Canonical(AcmeHemorrhageReport)
* action[=].output[=].requirement.codeFilter[+].path = "modality"
* action[=].output[=].requirement.codeFilter[=].code = $DCM#SR "Structured Report Document"

// ============================================================================
// Example data a consumer can check against the input profiles
// ============================================================================

Instance: ExampleAdultPatient
InstanceOf: AIScapAdultPatient
Title: "Example adult patient"
Usage: #example
* name.family = "Doe"
* name.given = "Jane"
* birthDate = "1961-04-12"

Instance: ChestCTStudy
InstanceOf: AcmeLungNoduleImagingStudy
Title: "Chest CT study suitable for Lung Nodule Detection"
Usage: #example
* identifier.system = "urn:dicom:uid"
* identifier.value = "urn:oid:1.2.826.0.1.3680043.8.498.1000"
* status = #available
* subject = Reference(ExampleAdultPatient)
* series[+].uid = "1.2.826.0.1.3680043.8.498.10001"
* series[=].modality = $DCM#CT "Computed Tomography"
* series[=].bodySite.concept = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* series[=].extension[sliceThickness].valueQuantity = 1.25 'mm' "mm"

Instance: HeadCTStudy
InstanceOf: AcmeHemorrhageImagingStudy
Title: "Head CT study suitable for Hemorrhage Detection"
Usage: #example
* identifier.system = "urn:dicom:uid"
* identifier.value = "urn:oid:1.2.826.0.1.3680043.8.498.2000"
* status = #available
* subject = Reference(ExampleAdultPatient)
* series[+].uid = "1.2.826.0.1.3680043.8.498.20001"
* series[=].modality = $DCM#CT "Computed Tomography"
* series[=].bodySite.concept = $SCT#69536005 "Head"
* series[=].extension[sliceThickness].valueQuantity = 5 'mm' "mm"

// ============================================================================
// Contained Libraries carrying the CDS Hooks prefetch data requirements
// (cqf-fhirQueryPattern gives the exact prefetch query; without it HAPI derives
// the search parameter from codeFilter.path, e.g. "series-modality", which is wrong)
// ============================================================================

Alias: $FhirQueryPattern = http://hl7.org/fhir/StructureDefinition/cqf-fhirQueryPattern
Alias: $LibraryType = http://terminology.hl7.org/CodeSystem/library-type

Instance: AcmeLungNodulePrefetch
InstanceOf: Library
Title: "Acme Lung Nodule Detection - prefetch data requirements"
Usage: #inline
* status = #active
* type = $LibraryType#module-definition
* dataRequirement[+].type = #ImagingStudy
* dataRequirement[=].profile = Canonical(AcmeLungNoduleImagingStudy)
* dataRequirement[=].extension[+].url = $FhirQueryPattern
* dataRequirement[=].extension[=].valueString = "ImagingStudy?patient=Patient/{{context.patientId}}&modality=http://dicom.nema.org/resources/ontology/DCM|CT&body-site=http://snomed.info/sct|816094009"
* dataRequirement[=].codeFilter[+].path = "series.modality"
* dataRequirement[=].codeFilter[=].code = $DCM#CT "Computed Tomography"
* dataRequirement[=].codeFilter[+].path = "series.bodySite.concept"
* dataRequirement[=].codeFilter[=].code = $SCT#816094009 "Thoracic cross-sectional segment of trunk"
* dataRequirement[+].type = #Patient
* dataRequirement[=].profile = Canonical(AIScapAdultPatient)
* dataRequirement[=].extension[+].url = $FhirQueryPattern
* dataRequirement[=].extension[=].valueString = "Patient/{{context.patientId}}"

Instance: AcmeHemorrhagePrefetch
InstanceOf: Library
Title: "Acme Intracranial Hemorrhage Detection - prefetch data requirements"
Usage: #inline
* status = #active
* type = $LibraryType#module-definition
* dataRequirement[+].type = #ImagingStudy
* dataRequirement[=].profile = Canonical(AcmeHemorrhageImagingStudy)
* dataRequirement[=].extension[+].url = $FhirQueryPattern
* dataRequirement[=].extension[=].valueString = "ImagingStudy?patient=Patient/{{context.patientId}}&modality=http://dicom.nema.org/resources/ontology/DCM|CT,http://dicom.nema.org/resources/ontology/DCM|MR&body-site=http://snomed.info/sct|69536005"
* dataRequirement[=].codeFilter[+].path = "series.modality"
* dataRequirement[=].codeFilter[=].code[+] = $DCM#CT "Computed Tomography"
* dataRequirement[=].codeFilter[=].code[+] = $DCM#MR "Magnetic Resonance"
* dataRequirement[=].codeFilter[+].path = "series.bodySite.concept"
* dataRequirement[=].codeFilter[=].code = $SCT#69536005 "Head"
* dataRequirement[+].type = #Patient
* dataRequirement[=].profile = Canonical(AIScapAdultPatient)
* dataRequirement[=].extension[+].url = $FhirQueryPattern
* dataRequirement[=].extension[=].valueString = "Patient/{{context.patientId}}"
