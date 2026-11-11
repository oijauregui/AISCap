Alias: $DCM = http://dicom.nema.org/resources/ontology/DCM
Alias: $SCT = http://snomed.info/sct
Alias: $RFC3986 = urn:ietf:rfc:3986
Alias: $PlanDefType = http://terminology.hl7.org/CodeSystem/plan-definition-type
Alias: $DeviceNameType = http://terminology.hl7.org/CodeSystem/device-nametype
Alias: $CDSIndicator = http://terminology.hl7.org/CodeSystem/cdshooks-indicator

// ============================================================================
// Catalog side: DeviceDefinition / Device for the Acme hemorrhage service
// ============================================================================

Instance: AcmeImagingAI
InstanceOf: Organization
Title: "Acme Imaging AI"
Description: "Example AI vendor."
Usage: #example
* name = "Acme Imaging AI"

Instance: AcmeHemorrhageAIService
InstanceOf: AIService
Title: "Acme Intracranial Hemorrhage Detection (catalog entry)"
Description: "Catalog entry of the Acme hemorrhage service. Its data contract is the AcmeHemorrhageDetection OperationDefinition."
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
* property[preferredSequence].valueCodeableConcept = AIServicePreferredSequence#t2-weighted
* property[priors].valueBoolean = false
* property[patientAge].valueQuantity = 18 'a' "years"
* property[patientGender].valueCodeableConcept = http://hl7.org/fhir/administrative-gender#unknown
* guideline.intendedUse = "Triage support for suspected intracranial hemorrhage."
* guideline.relatedArtifact[+].type = #documentation
* guideline.relatedArtifact[=].label = "Data contract"
* guideline.relatedArtifact[=].display = "AcmeHemorrhageDetection OperationDefinition (input and output profiles)"
* guideline.relatedArtifact[=].resource = Canonical(AcmeHemorrhageDetection)

Instance: AcmeHemorrhageDeviceAtHospital
InstanceOf: AIServiceDevice
Title: "Acme Hemorrhage Detection deployed at Example Hospital"
Description: "Runtime instance of the Acme hemorrhage service."
Usage: #example
* definition = Canonical(AcmeHemorrhageAIService)
* status = #active
* extension[endpoint].valueReference = Reference(AcmeAIDimseEndpoint)

// ============================================================================
// Clinical Reasoning: the AI service as a decision-support PlanDefinition
// ============================================================================

Instance: AcmeHemorrhageDecisionSupport
InstanceOf: PlanDefinition
Title: "Acme Hemorrhage Detection - decision support definition"
Description: "Clinical Reasoning view of the Acme hemorrhage service: when to run it, which data it needs, what it produces, who performs it, and which OperationDefinition carries the detailed data contract."
Usage: #example
* url = "http://example.org/PlanDefinition/AcmeHemorrhageDecisionSupport"
* version = "1.4.0"
* name = "AcmeHemorrhageDecisionSupport"
* title = "Acme Intracranial Hemorrhage Detection"
* status = #active
* type = $PlanDefType#eca-rule "ECA Rule"
* publisher = "Acme Imaging AI"
* description = "Runs hemorrhage detection when a head CT or brain MR study becomes available."
* actor[+].id = "ai-service"
* actor[=].title = "AI service"
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeHemorrhageAIService)
* actor[=].option[+].type = #device
* actor[=].option[=].typeCanonical = Canonical(AcmeAICapabilityStatement)
* action[+].id = "detect-hemorrhage"
* action[=].title = "Detect intracranial hemorrhage"
* action[=].trigger[+].type = #named-event
* action[=].trigger[=].name = "imaging-study-available"
* action[=].input[+].id = "study"
* action[=].input[=].title = "Head CT or brain MR study"
* action[=].input[=].requirement.type = #ImagingStudy
* action[=].input[=].requirement.codeFilter[+].path = "series.modality"
* action[=].input[=].requirement.codeFilter[=].valueSet = Canonical(AcmeHemorrhageModalityVS)
* action[=].input[=].requirement.codeFilter[+].path = "series.bodySite.concept"
* action[=].input[=].requirement.codeFilter[=].code = $SCT#69536005 "Head"
* action[=].input[+].id = "acquisition"
* action[=].input[=].title = "DICOM-level acquisition requirements (slice thickness, sequence, CT/MR rules)"
* action[=].input[=].requirement.type = #Parameters
* action[=].input[=].requirement.profile = Canonical(AcmeHemorrhageInput)
* action[=].output[+].id = "overlay"
* action[=].output[=].title = "Secondary Capture overlay"
* action[=].output[=].requirement.type = #ImagingSelection
* action[=].output[+].id = "finding"
* action[=].output[=].title = "Hemorrhage finding"
* action[=].output[=].requirement.type = #Observation
* action[=].output[=].requirement.codeFilter[+].path = "code"
* action[=].output[=].requirement.codeFilter[=].code = $SCT#1386000 "Intracranial hemorrhage"
* action[=].output[+].id = "result-objects"
* action[=].output[=].title = "DICOM result objects"
* action[=].output[=].requirement.type = #Parameters
* action[=].output[=].requirement.profile = Canonical(AcmeHemorrhageOutput)
* action[=].participant[+].actorId = "ai-service"
* action[=].definitionCanonical = Canonical(AcmeHemorrhageDetection)

// ============================================================================
// One execution of the service, captured as a GuidanceResponse
// ============================================================================

Instance: HemorrhageResultObjects
InstanceOf: AcmeHemorrhageOutput
Title: "Result objects of one hemorrhage detection run"
Usage: #example
* parameter[result].name = "result"
* parameter[result].part[objectType].name = "objectType"
* parameter[result].part[objectType].valueCoding = $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.7 "Secondary Capture Image Storage"
* parameter[result].part[finding].name = "finding"
* parameter[result].part[finding].valueCodeableConcept = $SCT#1386000 "Intracranial hemorrhage"

Instance: HemorrhageGuidanceResponse
InstanceOf: GuidanceResponse
Title: "Hemorrhage detection run on a head CT"
Description: "Execution record: which service ran (PlanDefinition), which deployed device performed it, which study description was used, and which DICOM objects were produced."
Usage: #example
* requestIdentifier.system = "urn:ietf:rfc:3986"
* requestIdentifier.value = "urn:uuid:5f1c2a8e-6c1f-4b51-9d0a-7a3e6a2f9b10"
* moduleCanonical = Canonical(AcmeHemorrhageDecisionSupport)
* status = #success
* occurrenceDateTime = "2026-11-11T10:15:00+01:00"
* performer = Reference(AcmeHemorrhageDeviceAtHospital)
* inputParameters = Reference(HeadCTStudyForHemorrhage)
* outputParameters = Reference(HemorrhageResultObjects)
* indicator = $CDSIndicator#warning "Warning"
