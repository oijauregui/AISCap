"""Map DICOM headers to the AIScap ImagingStudy reference model.

This is the implementer-side mapping: each element of the AIScapImagingStudy profile that AI
service filters refer to is filled from DICOM attributes, following the profile's DICOM mapping.
The result is a transient ImagingStudy (JSON) per study; nothing is stored in FHIR.
"""
import glob
import os
import re
from collections import defaultdict
from datetime import date

import pydicom

EXT = 'http://example.org/StructureDefinition/'
SLICE_THICKNESS = EXT + 'aiscap-slice-thickness'
MR_SEQUENCE = EXT + 'aiscap-mr-sequence'
PATIENT_AGE = EXT + 'aiscap-patient-age'
DCM = 'http://dicom.nema.org/resources/ontology/DCM'
SCT = 'http://snomed.info/sct'
UCUM = 'http://unitsofmeasure.org'
SEQUENCE_CS = 'http://example.org/CodeSystem/aiscap-preferred-sequence'

# Filter paths this implementation can evaluate (its mapping coverage). A service whose filters use
# other paths, e.g. a new extension, cannot be matched automatically until the mapping is extended.
SUPPORTED_PATHS = {
    'series.modality',
    'series.bodySite.concept',
    f"series.extension('{SLICE_THICKNESS}').value",
    f"series.extension('{MR_SEQUENCE}').value",
    f"extension('{PATIENT_AGE}').value",
}

# Body Part Examined (0018,0015) -> SNOMED CT, a subset of DICOM PS3.16 Annex L / CID 4.
BODY_PART_TO_SNOMED = {
    'CHEST': ('816094009', 'Thorax'),
    'THORAX': ('816094009', 'Thorax'),
    'HEAD': ('69536005', 'Head'),
    'BRAIN': ('12738006', 'Brain'),
    'NECK': ('45048000', 'Neck'),
    'ABDOMEN': ('818981001', 'Abdomen'),
    'PELVIS': ('816092008', 'Pelvis'),
    'CHESTABDOMEN': ('416550000', 'Chest and Abdomen'),
    'CHESTABDPELVIS': ('416775004', 'Chest, Abdomen and Pelvis'),
    'HEART': ('80891009', 'Heart'),
    'BREAST': ('76752008', 'Breast'),
}
SNOMED_LABELS = {code: text for code, text in BODY_PART_TO_SNOMED.values()}
SCHEME_TO_SYSTEM = {'SCT': SCT, 'SRT': 'http://snomed.info/srt', 'DCM': DCM}

# MR sequence: implementation-defined interpretation of the MR attributes (here: keywords).
MR_SEQUENCE_KEYWORDS = [
    ('flair', 'flair', 'FLAIR'),
    ('adc', 'apparent-diffusion-coefficient', 'Apparent diffusion coefficient'),
    ('dwi', 'diffusion-weighted', 'Diffusion-weighted imaging'),
    ('diff', 'diffusion-weighted', 'Diffusion-weighted imaging'),
    ('swi', 'susceptibility-weighted', 'Susceptibility-weighted imaging'),
    ('t2', 't2-weighted', 'T2-weighted'),
    ('t1', 't1-weighted', 'T1-weighted'),
    ('mprage', 't1-weighted', 'T1-weighted'),
]


def _age_from_dicom(ds):
    """Patient's Age (0010,1010) like '065Y', else Patient's Birth Date + Study Date."""
    age = str(ds.get('PatientAge', '') or '').strip().upper()
    m = re.fullmatch(r'(\d{3})([DWMY])', age)
    if m:
        n, unit = int(m.group(1)), m.group(2)
        return round(n / {'Y': 1, 'M': 12, 'W': 52.1775, 'D': 365.25}[unit], 2)
    birth, study = str(ds.get('PatientBirthDate', '') or ''), str(ds.get('StudyDate', '') or '')
    if len(birth) == 8 and len(study) == 8:
        b, s = date(int(birth[:4]), int(birth[4:6]), int(birth[6:])), date(int(study[:4]), int(study[4:6]), int(study[6:]))
        return s.year - b.year - ((s.month, s.day) < (b.month, b.day))
    return None


def _body_site(ds):
    seq = ds.get('AnatomicRegionSequence')
    if seq:
        item = seq[0]
        return {'system': SCHEME_TO_SYSTEM.get(str(item.get('CodingSchemeDesignator', '')), ''),
                'code': str(item.get('CodeValue', '')), 'display': str(item.get('CodeMeaning', ''))}
    bpe = str(ds.get('BodyPartExamined', '') or '').strip().upper()
    if bpe in BODY_PART_TO_SNOMED:
        # no display: the short labels in the table are not SNOMED CT display terms
        return {'system': SCT, 'code': BODY_PART_TO_SNOMED[bpe][0]}
    return None


def label(coding):
    """Human-readable label of a coding for reports."""
    return coding.get('display') or SNOMED_LABELS.get(coding.get('code')) or coding.get('code', '')


def _mr_sequences(ds):
    text = ' '.join(str(ds.get(k, '') or '') for k in ('SeriesDescription', 'SequenceName', 'ProtocolName')).lower()
    found = []
    for keyword, code, display in MR_SEQUENCE_KEYWORDS:
        if re.search(rf'(?<![a-z0-9]){keyword}', text) and code not in (c['code'] for c in found):
            found.append({'system': SEQUENCE_CS, 'code': code, 'display': display})
    return found


def read_headers(folder):
    """Read DICOM headers (no pixel data) of all files under folder."""
    headers = []
    for path in sorted(glob.glob(os.path.join(folder, '**', '*'), recursive=True)):
        if not os.path.isfile(path):
            continue
        try:
            ds = pydicom.dcmread(path, stop_before_pixels=True)
        except Exception:
            continue
        if 'StudyInstanceUID' in ds and 'SeriesInstanceUID' in ds:
            headers.append(ds)
    return headers


def to_imaging_studies(headers, patient_age_override=None):
    """Group headers by study and series and build AIScapImagingStudy JSON per study."""
    studies = defaultdict(lambda: defaultdict(list))
    for ds in headers:
        studies[str(ds.StudyInstanceUID)][str(ds.SeriesInstanceUID)].append(ds)
    result = []
    for study_uid, series_map in studies.items():
        first = next(iter(series_map.values()))[0]
        study = {
            'resourceType': 'ImagingStudy',
            'meta': {'profile': ['http://example.org/StructureDefinition/aiscap-imaging-study']},
            'identifier': [{'system': 'urn:dicom:uid', 'value': f'urn:oid:{study_uid}'}],
            'status': 'available',
            'subject': {'display': f"DICOM Patient ID {first.get('PatientID', '') or 'unknown'}"},
            'description': str(first.get('StudyDescription', '') or '') or None,
            'series': [],
        }
        age = patient_age_override if patient_age_override is not None else _age_from_dicom(first)
        if age is not None:
            study['extension'] = [{'url': PATIENT_AGE, 'valueQuantity': {'value': age, 'unit': 'years', 'system': UCUM, 'code': 'a'}}]
        for series_uid, instances in series_map.items():
            ds = instances[0]
            series = {'uid': series_uid, 'numberOfInstances': len(instances)}
            if ds.get('SeriesNumber') is not None:
                series['number'] = int(ds.SeriesNumber)
            modality = str(ds.get('Modality', '') or '')
            if modality:
                series['modality'] = {'coding': [{'system': DCM, 'code': modality}]}
            site = _body_site(ds)
            if site:
                series['bodySite'] = [{'concept': {'coding': [site]}}]
            extensions = []
            thicknesses = {float(i.SliceThickness) for i in instances if i.get('SliceThickness') not in (None, '')}
            if thicknesses:
                # one nominal value per series; if images differ, use the largest (conservative for "up to" limits)
                extensions.append({'url': SLICE_THICKNESS, 'valueQuantity': {'value': max(thicknesses), 'unit': 'mm', 'system': UCUM, 'code': 'mm'}})
            if modality == 'MR':
                extensions += [{'url': MR_SEQUENCE, 'valueCodeableConcept': {'coding': [c]}} for c in _mr_sequences(ds)]
            if extensions:
                series['extension'] = extensions
            study['series'].append(series)
        if study['description'] is None:
            del study['description']
        result.append(study)
    return result
