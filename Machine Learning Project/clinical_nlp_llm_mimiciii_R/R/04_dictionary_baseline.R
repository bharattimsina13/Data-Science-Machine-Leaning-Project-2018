# 04_dictionary_baseline.R
source("R/00_setup.R")
cohort <- readRDS(file.path(PROCESSED_DIR, "text_cohort.rds"))

# Transparent, deliberately conservative lexicon. Expand only with documented
# clinical review. These are textual concepts, not diagnostic criteria.
lexicon <- tribble(
  ~concept, ~pattern,
  "depression_or_low_mood", "\\b(depress(ed|ion)?|low mood|sad(ness)?|dysphori(a|c))\\b",
  "anhedonia", "\\b(anhedonia|loss of interest|no longer enjoys?)\\b",
  "hopelessness", "\\b(hopeless(ness)?|worthless(ness)?)\\b",
  "anxiety_or_worry", "\\b(anxiet(y|ies)|anxious|excessive worry|worr(y|ied|ies))\\b",
  "panic", "\\b(panic attack|panic disorder|panic symptoms)\\b",
  "suicidal_ideation", "\\b(suicid(al|e)|suicidal ideation|thoughts of suicide)\\b",
  "self_harm", "\\b(self[- ]harm|self[- ]injur(y|ious))\\b"
)

# Simple context heuristic. This is a baseline only and will miss complex syntax.
classify_assertion <- function(text, match_start, match_end) {
  left <- max(1, match_start - 100)
  right <- min(nchar(text), match_end + 50)
  context <- str_to_lower(substr(text, left, right))
  neg <- str_detect(context,
    "\\b(no|not|denies|denied|without|negative for|never)\\b")
  uncertain <- str_detect(context,
    "\\b(possible|possibly|may have|might have|rule out|question of|suspected)\\b")
  historical <- str_detect(context,
    "\\b(history of|historical|previously|in the past|prior episode)\\b")
  if (neg) "negated" else if (uncertain) "uncertain" else
    if (historical) "historical" else "possible_present"
}

extract_dictionary_hits <- function(note_id, text) {
  map_dfr(seq_len(nrow(lexicon)), function(i) {
    pat <- lexicon$pattern[i]
    loc <- str_locate_all(str_to_lower(text), regex(pat))[[1]]
    if (nrow(loc) == 0) return(tibble())
    tibble(
      study_admission_id = note_id,
      concept = lexicon$concept[i],
      evidence = substr(text, loc[,1], loc[,2]),
      assertion = map2_chr(loc[,1], loc[,2],
                           ~ classify_assertion(text, .x, .y))
    )
  })
}

hits <- map2_dfr(
  seq_len(nrow(cohort)),
  cohort$note_text_clean,
  ~ extract_dictionary_hits(.x, .y)
)

counts <- hits |>
  count(concept, assertion, name = "mentions") |>
  arrange(concept, assertion)

write_csv(hits, file.path(PROCESSED_DIR, "dictionary_hits.csv"))
write_csv(counts, file.path(TABLE_DIR, "dictionary_concept_counts.csv"))

admission_features <- hits |>
  filter(assertion == "possible_present") |>
  count(study_admission_id, concept, name = "mention_count") |>
  pivot_wider(names_from = concept, values_from = mention_count,
              values_fill = 0)

cohort_features <- cohort |>
  mutate(study_admission_id = row_number()) |>
  left_join(admission_features, by = "study_admission_id")

# The row-number key above is not stable across reloads; save an explicit key
# before feature joins in production. This script writes the aggregate hits
# and counts for transparent review.
