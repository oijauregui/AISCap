CodeSystem: DICOMEndpointConnectionType
Id: dicom-endpoint-connection-type
Title: "DICOM Endpoint Connection Type"
Description: "Connection types for DICOM endpoints."
* ^caseSensitive = true
* ^content = #complete
* #dicom-dimse "DICOM DIMSE" "DICOM Message Service Element communication over a DICOM association."

CodeSystem: AIServiceInputProperty
Id: ai-service-input-property
Title: "AI Service Input Property"
Description: "Types of input required or supported by an AI service."
* ^caseSensitive = true
* ^content = #complete
* #input-format "Input format" "MIME type of an input accepted by the AI service."
* #acquisition "Acquisition" "Acquisition-related input data required by the AI service."
* #anatomy "Anatomy" "Anatomical region represented in the input data."
* #preferred-sequence "Preferred sequence" "Preferred imaging sequence input for the AI service."
* #priors "Prior studies" "Whether prior studies are required by the AI service."
* #patient-age "Patient age" "Patient age input required by the AI service."
* #patient-gender "Patient gender" "Applicable administrative gender for the AI service."

Alias: $DICOMCID4 = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_4.html
Alias: $DICOMCID29 = http://dicom.nema.org/medical/dicom/current/output/chtml/part16/sect_CID_29.html
Alias: $EndpointConnectionType = http://terminology.hl7.org/CodeSystem/endpoint-connection-type

ValueSet: AIServiceAcquisitionVS
Id: ai-service-acquisition
Title: "AI Service Acquisition Modality"
Description: "DICOM acquisition modalities accepted as inputs by an AI service. Other acquisition details may be represented with additional codings or text."
* include codes from valueset $DICOMCID29

ValueSet: AIServiceAnatomyVS
Id: ai-service-anatomy
Title: "AI Service Anatomy"
Description: "DICOM Anatomic Region concepts accepted by an AI service."
* include codes from valueset $DICOMCID4

CodeSystem: AIServicePreferredSequence
Id: ai-service-preferred-sequence
Title: "AI Service Preferred Imaging Sequence"
Description: "Common imaging sequence preferences for AI service inputs. These locally defined codes are suggestions; DICOM does not define a general enumerated ValueSet for preferred pulse sequence names, which may be vendor-specific."
* ^caseSensitive = true
* ^content = #complete
* #t1-weighted "T1-weighted"
* #t2-weighted "T2-weighted"
* #flair "FLAIR"
* #diffusion-weighted "Diffusion-weighted imaging"
* #apparent-diffusion-coefficient "Apparent diffusion coefficient"
* #susceptibility-weighted "Susceptibility-weighted imaging"

ValueSet: AIServicePreferredSequenceVS
Id: ai-service-preferred-sequence
Title: "AI Service Preferred Sequence"
Description: "Common imaging sequence preferences. Because DICOM pulse sequence names can be vendor-specific, this ValueSet is extensible."
* include codes from system AIServicePreferredSequence

ValueSet: DICOMWebConnectionTypeVS
Id: dicomweb-connection-type
Title: "DICOMweb Endpoint Connection Type"
Description: "Standard FHIR endpoint connection types for DICOMweb services."
* $EndpointConnectionType#dicom-wado-rs "DICOM WADO-RS"
* $EndpointConnectionType#dicom-qido-rs "DICOM QIDO-RS"
* $EndpointConnectionType#dicom-stow-rs "DICOM STOW-RS"
* $EndpointConnectionType#dicom-wado-uri "DICOM WADO-URI"
