# 03_text_preprocessing.R
source("R/00_setup.R")
cohort <- readRDS(file.path(PROCESSED_DIR, "admission_level.rds"))

clean_clinical_text <- function(x) {
  x <- as.character(x)
  x <- str_replace_all(x, "\\r\\n?", "\n")
  x <- str_replace_all(x, "[[:cntrl:]]", " ")
  x <- str_replace_all(x, "[[:space:]]+", " ")
  x <- str_trim(x)
  # Do not remove negation terms, punctuation indiscriminately, or all numbers:
  # they may carry clinical meaning.
  x
}

cohort <- cohort |>
  mutate(note_text_clean = clean_clinical_text(note_text))

# Conservative note text filtering. Do not attempt to de-identify further by
# regex and assume the result is safe. MIMIC is already de-identified, but still
# remains restricted data.
cohort <- cohort |>
  filter(!is.na(note_text_clean), str_length(note_text_clean) > 0)

# Optional: remove obvious administrative headers only after manual inspection.
# Do not remove clinical sections blindly.
write_csv(
  cohort |> select(subject_id, hadm_id, split, mh_code,
                   depression_code, anxiety_code, n_notes,
                   note_categories, note_text_clean),
  file.path(PROCESSED_DIR, "text_cohort.csv")
)

text_summary <- cohort |>
  mutate(character_count = str_length(note_text_clean),
         word_count = str_count(note_text_clean, boundary("word"))) |>
  summarise(
    admissions = n(),
    median_characters = median(character_count),
    median_words = median(word_count),
    p95_words = quantile(word_count, 0.95)
  )

write_csv(text_summary, file.path(TABLE_DIR, "text_summary.csv"))
saveRDS(cohort, file.path(PROCESSED_DIR, "text_cohort.rds"))
