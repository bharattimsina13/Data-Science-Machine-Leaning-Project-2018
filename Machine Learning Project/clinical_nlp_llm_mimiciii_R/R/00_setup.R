# 00_setup.R - package installation, paths, and configuration
options(stringsAsFactors = FALSE)
set.seed(20261218)

required_packages <- c(
  "data.table", "dplyr", "stringr", "readr", "purrr", "tidyr",
  "tibble", "ggplot2", "quanteda", "quanteda.textstats",
  "glmnet", "yardstick", "rsample", "recipes", "parsnip",
  "workflows", "tune", "textrecipes", "httr2", "jsonlite",
  "lubridate", "janitor", "Matrix"
)

missing <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing)) {
  install.packages(missing, repos = "https://cloud.r-project.org")
}

suppressPackageStartupMessages({
  library(data.table)
  library(dplyr)
  library(stringr)
  library(readr)
  library(purrr)
  library(tidyr)
  library(tibble)
  library(ggplot2)
  library(quanteda)
  library(glmnet)
  library(yardstick)
  library(rsample)
  library(recipes)
  library(parsnip)
  library(workflows)
  library(tune)
  library(textrecipes)
  library(httr2)
  library(jsonlite)
  library(lubridate)
  library(janitor)
})

PROJECT_ROOT <- normalizePath(".", winslash = "/", mustWork = TRUE)
RAW_DIR <- file.path(PROJECT_ROOT, "data", "raw")
PROCESSED_DIR <- file.path(PROJECT_ROOT, "data", "processed")
TABLE_DIR <- file.path(PROJECT_ROOT, "outputs", "tables")
FIGURE_DIR <- file.path(PROJECT_ROOT, "outputs", "figures")
LLM_DIR <- file.path(PROJECT_ROOT, "outputs", "llm")

for (p in c(RAW_DIR, PROCESSED_DIR, TABLE_DIR, FIGURE_DIR, LLM_DIR)) {
  dir.create(p, recursive = TRUE, showWarnings = FALSE)
}

required_files <- c("NOTEEVENTS.csv", "DIAGNOSES_ICD.csv",
                    "D_ICD_DIAGNOSES.csv", "ADMISSIONS.csv", "PATIENTS.csv")
missing_files <- required_files[
  !file.exists(file.path(RAW_DIR, required_files))
]

if (length(missing_files)) {
  message("Missing raw files in ", RAW_DIR, ":")
  message(paste(" -", missing_files, collapse = "\n"))
  message("Read README.md and obtain authorized MIMIC-III v1.4 files.")
} else {
  message("All required source files found.")
}

message("Project setup complete.")
