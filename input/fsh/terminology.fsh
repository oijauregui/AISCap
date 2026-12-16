Alias: $RFC3986 = urn:ietf:rfc:3986
CodeSystem: DICOMEndpointConnectionType
Id: dicom-endpoint-connection-type
Title: "DICOM Endpoint Connection Type"
Description: "Connection types for DICOM endpoints."
* ^caseSensitive = true
* ^content = #complete
* #dicom-dimse "DICOM DIMSE" "DICOM Message Service Element communication over a DICOM association."

Alias: $EndpointConnectionType = http://terminology.hl7.org/CodeSystem/endpoint-connection-type

CodeSystem: AIScapPreferredSequence
Id: aiscap-preferred-sequence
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

ValueSet: AIScapPreferredSequenceVS
Id: aiscap-preferred-sequence
Title: "AI Service Preferred Sequence"
Description: "Common imaging sequence preferences. Because DICOM pulse sequence names can be vendor-specific, this ValueSet is extensible."
* include codes from system AIScapPreferredSequence

ValueSet: DICOMWebConnectionTypeVS
Id: dicomweb-connection-type
Title: "DICOMweb Endpoint Connection Type"
Description: "Standard FHIR endpoint connection types for DICOMweb services."
* $EndpointConnectionType#dicom-wado-rs "DICOM WADO-RS"
* $EndpointConnectionType#dicom-qido-rs "DICOM QIDO-RS"
* $EndpointConnectionType#dicom-stow-rs "DICOM STOW-RS"
* $EndpointConnectionType#dicom-wado-uri "DICOM WADO-URI"

CodeSystem: AIScapOutputFormat
Id: aiscap-output-format
Title: "AI Service Output Format"
Description: "Generic format of the DICOM objects an AI service produces. Each format groups the DICOM SOP Classes listed in its definition; the exact SOP Class is an implementation detail of the service."
* ^caseSensitive = true
* ^content = #complete
* #structured-report "DICOM Structured Report" "SR Storage SOP Classes (1.2.840.10008.5.1.4.1.1.88.x), e.g. Basic Text, Enhanced, Comprehensive and Comprehensive 3D SR."
* #presentation-state "Presentation State" "Softcopy Presentation State Storage SOP Classes (1.2.840.10008.5.1.4.1.1.11.x), e.g. Grayscale, Color and Pseudo-Color Softcopy Presentation State."
* #secondary-capture "Secondary Capture" "Secondary Capture Image Storage SOP Classes (1.2.840.10008.5.1.4.1.1.7 and 1.2.840.10008.5.1.4.1.1.7.x)."
* #segmentation "Segmentation" "Segmentation Storage (1.2.840.10008.5.1.4.1.1.66.4) and Surface Segmentation Storage (1.2.840.10008.5.1.4.1.1.66.5)."
* #parametric-map "Parametric Map" "Parametric Map Storage (1.2.840.10008.5.1.4.1.1.30)."
* #key-object-selection "Key Object Selection" "Key Object Selection Document Storage (1.2.840.10008.5.1.4.1.1.88.59)."
* #encapsulated-document "Encapsulated Document" "Encapsulated Document Storage SOP Classes (1.2.840.10008.5.1.4.1.1.104.x), e.g. Encapsulated PDF."

ValueSet: AIScapOutputFormatVS
Id: aiscap-output-format
Title: "AI Service Output Format"
Description: "Generic formats of DICOM objects produced by AI services. Extensible: other DICOM object families may be added."
* include codes from system AIScapOutputFormat

ValueSet: AIScapDicomSopClassVS
Id: aiscap-dicom-sop-class
Title: "DICOM SOP Classes for AI Service Outputs"
Description: "DICOM Storage SOP Classes that AI services commonly return, identified by their SOP Class UID (DICOM PS3.4 Annex B, UIDs registered in PS3.6 Annex A) and coded as URIs (system urn:ietf:rfc:3986, code urn:oid: followed by the UID). DICOM does not publish a FHIR value set of SOP Classes; this is a local selection. Extensible: any other DICOM SOP Class UID may be used."
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.11 "Basic Text SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.22 "Enhanced SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.33 "Comprehensive SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.34 "Comprehensive 3D SR Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.88.59 "Key Object Selection Document Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.11.1 "Grayscale Softcopy Presentation State Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.11.2 "Color Softcopy Presentation State Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.11.3 "Pseudo-Color Softcopy Presentation State Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.7 "Secondary Capture Image Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.7.4 "Multi-frame True Color Secondary Capture Image Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.66.4 "Segmentation Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.66.5 "Surface Segmentation Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.30 "Parametric Map Storage"
* $RFC3986#urn:oid:1.2.840.10008.5.1.4.1.1.104.1 "Encapsulated PDF Storage"
