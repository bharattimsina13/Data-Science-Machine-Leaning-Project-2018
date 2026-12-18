# 02_cohort_and_labels.R
source("R/00_setup.R")
dat <- readRDS(file.path(PROCESSED_DIR, "imported_data.rds"))
notes <- dat$notes
diagnoses <- dat$diagnoses
admissions <- dat$admissions
patients <- dat$patients

# Normalize ICD-9 codes by removing decimal points.
diagnoses <- diagnoses |>
  mutate(icd9_code = str_replace_all(as.character(icd9_code), "\\.", ""),
         icd9_code = str_trim(icd9_code))

# Conservative ICD-9 code family definitions.
# Verify these against the official code dictionary and clinical advisor review.
depression_pattern <- "^(2962|2963|3004|311)"
anxiety_pattern <- "^(3000|3002)"

admission_labels <- diagnoses |>
  group_by(subject_id, hadm_id) |>
  summarise(
    depression_code = as.integer(any(str_detect(icd9_code, depression_pattern))),
    anxiety_code = as.integer(any(str_detect(icd9_code, anxiety_pattern))),
    .groups = "drop"
  ) |>
  mutate(mh_code = as.integer(depression_code == 1 | anxiety_code == 1))

# Keep note rows with admission linkage and usable text.
notes_linked <- notes |>
  filter(!is.na(hadm_id), !is.na(subject_id),
         !is.na(text), str_trim(text) != "") |>
  mutate(hadm_id = as.character(hadm_id),
         subject_id = as.character(subject_id))

# Attach labels at admission level, avoiding many-to-many diagnosis joins.
admission_labels <- admission_labels |>
  mutate(hadm_id = as.character(hadm_id),
         subject_id = as.character(subject_id))

analytic_notes <- notes_linked |>
  inner_join(admission_labels, by = c("subject_id", "hadm_id"))

# Attach note type and date. Exclude discharge summaries from primary ML text
# to reduce direct copying of discharge diagnoses. Run sensitivity analysis
# separately if desired.
analytic_notes <- analytic_notes |>
  mutate(
    category = coalesce(category, "UNKNOWN"),
    is_discharge_summary = str_detect(
      str_to_lower(paste(category, description)),
      "discharge"
    )
  )

# Adult cohort sensitivity/main cohort. MIMIC date shifting means age handling
# should follow MIMIC documentation. Use admission-level age from ADMISSIONS
# only if available in your local schema; otherwise do not infer age from dates.
# Primary cohort includes all admissions; neonatal exclusion can be added after
# verifying age fields and the official MIMIC age derivation.

admission_level <- analytic_notes |>
  filter(!is_discharge_summary) |>
  group_by(subject_id, hadm_id) |>
  summarise(
    note_text = paste(text, collapse = "\n\n"),
    n_notes = n(),
    note_categories = paste(sort(unique(category)), collapse = ";"),
    depression_code = first(depression_code),
    anxiety_code = first(anxiety_code),
    mh_code = first(mh_code),
    .groups = "drop"
  ) |>
  filter(str_length(note_text) > 0)

# Patient-level partition assignment, performed before modeling.
set.seed(20261218)
patient_ids <- unique(admission_level$subject_id)
train_ids <- sample(patient_ids, size = floor(0.70 * length(patient_ids)))
remaining <- setdiff(patient_ids, train_ids)
validation_ids <- sample(remaining, size = floor(0.15 * length(patient_ids)))
test_ids <- setdiff(remaining, validation_ids)

admission_level <- admission_level |>
  mutate(
    split = case_when(
      subject_id %in% train_ids ~ "train",
      subject_id %in% validation_ids ~ "validation",
      subject_id %in% test_ids ~ "test",
      TRUE ~ "unassigned"
    )
  )

cohort_summary <- admission_level |>
  summarise(
    admissions = n(),
    patients = n_distinct(subject_id),
    depression_positive = sum(depression_code == 1),
    anxiety_positive = sum(anxiety_code == 1),
    either_positive = sum(mh_code == 1),
    depression_prevalence = mean(depression_code),
    anxiety_prevalence = mean(anxiety_code),
    combined_prevalence = mean(mh_code)
  )

write_csv(cohort_summary, file.path(TABLE_DIR, "cohort_summary.csv"))
write_csv(admission_labels, file.path(TABLE_DIR, "admission_labels.csv"))
saveRDS(admission_level, file.path(PROCESSED_DIR, "admission_level.rds"))

message("Cohort construction complete.")
