# 01_import_and_quality.R
source("R/00_setup.R")

read_mimic_csv <- function(filename, select = NULL) {
  path <- file.path(RAW_DIR, filename)
  if (!file.exists(path)) stop("File not found: ", path)
  data.table::fread(path, select = select, na.strings = c("", "NA"),
                    showProgress = TRUE, data.table = FALSE) |>
    janitor::clean_names()
}

notes <- read_mimic_csv("NOTEEVENTS.csv",
  select = c("ROW_ID", "SUBJECT_ID", "HADM_ID", "CHARTDATE",
             "CHARTTIME", "CATEGORY", "DESCRIPTION", "TEXT"))
diagnoses <- read_mimic_csv("DIAGNOSES_ICD.csv")
icd_dictionary <- read_mimic_csv("D_ICD_DIAGNOSES.csv")
admissions <- read_mimic_csv("ADMISSIONS.csv")
patients <- read_mimic_csv("PATIENTS.csv")

# Standardize code fields and identifiers.
diagnoses <- diagnoses |>
  mutate(icd9_code = str_replace_all(as.character(icd9_code), "\\.", ""),
         icd9_code = str_trim(icd9_code))
icd_dictionary <- icd_dictionary |>
  mutate(icd9_code = str_replace_all(as.character(icd9_code), "\\.", ""))

notes <- notes |>
  mutate(
    hadm_id = as.character(hadm_id),
    subject_id = as.character(subject_id),
    text = as.character(text),
    category = as.character(category),
    chartdate = as.character(chartdate)
  )

# Data-quality summary. This contains aggregate counts only.
quality <- tibble(
  table = c("NOTEEVENTS", "DIAGNOSES_ICD", "D_ICD_DIAGNOSES",
            "ADMISSIONS", "PATIENTS"),
  rows = c(nrow(notes), nrow(diagnoses), nrow(icd_dictionary),
           nrow(admissions), nrow(patients))
)

note_quality <- tibble(
  metric = c("missing_subject_id", "missing_hadm_id", "missing_text",
             "empty_text", "duplicate_row_id", "notes_without_hadm_id"),
  value = c(
    sum(is.na(notes$subject_id)),
    sum(is.na(notes$hadm_id)),
    sum(is.na(notes$text)),
    sum(!is.na(notes$text) & str_trim(notes$text) == ""),
    sum(duplicated(notes$row_id)),
    sum(is.na(notes$hadm_id))
  )
)

write_csv(quality, file.path(TABLE_DIR, "data_quality_summary.csv"))
write_csv(note_quality, file.path(TABLE_DIR, "note_quality_checks.csv"))

saveRDS(list(notes = notes, diagnoses = diagnoses,
             icd_dictionary = icd_dictionary,
             admissions = admissions, patients = patients),
        file.path(PROCESSED_DIR, "imported_data.rds"))

message("Import complete. Aggregate data-quality tables saved.")
