# Data Dictionary and Table Map

## Required source files

| File | Required columns | Purpose |
|---|---|---|
| NOTEEVENTS.csv | ROW_ID, SUBJECT_ID, HADM_ID, CHARTDATE, CATEGORY, DESCRIPTION, TEXT | Free-text clinical notes |
| DIAGNOSES_ICD.csv | SUBJECT_ID, HADM_ID, SEQ_NUM, ICD9_CODE | Admission diagnosis codes |
| D_ICD_DIAGNOSES.csv | ICD9_CODE, SHORT_TITLE, LONG_TITLE | Code descriptions |
| ADMISSIONS.csv | SUBJECT_ID, HADM_ID, ADMITTIME, DISCHTIME, ADMISSION_TYPE | Admission metadata |
| PATIENTS.csv | SUBJECT_ID, GENDER, DOB, DOD, EXPIRE_FLAG | Patient-level metadata |

Column casing may differ depending on how the CSVs are imported. The scripts normalize names to lower case.

## Key identifiers
- `subject_id`: patient identifier.
- `hadm_id`: hospital admission identifier.
- `row_id`: note row identifier.
- `icd9_code`: ICD-9 diagnosis code.

## Derived variables
- `depression_code`: at least one selected depression ICD-9 code on the admission.
- `anxiety_code`: at least one selected anxiety ICD-9 code on the admission.
- `mh_code`: depression_code OR anxiety_code.
- `note_text_clean`: normalized text used for text analysis.
- `dict_concepts`: dictionary-matched concepts.
- `assertion`: present, negated, uncertain, historical, or other/unknown.

## Important cautions
The diagnosis table may contain multiple codes per admission. Deduplicate at the admission level before joining to notes. Joining raw diagnosis rows directly to notes can multiply note rows. Notes can also be duplicated or repeated across categories. Check for missing HADM_ID and missing TEXT.
