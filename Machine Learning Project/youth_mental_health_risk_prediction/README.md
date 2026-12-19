# Youth Mental Health Risk Classification (2018 NSCH)

This project uses real, public-use 2018 National Survey of Children's Health (NSCH)
microdata to classify parent-reported current depression and/or anxiety among
children ages 6-17.

## Data
Download the **2018 Topical STATA data file** from:
https://www.census.gov/data/datasets/2018/demo/nsch/nsch2018.html

Extract the `.dta` file and save it as:
`data/nsch_2018_topical.dta`

The official 2018 NSCH public-use file includes:
- K2Q32A / K2Q32B: depression ever / currently
- K2Q33A / K2Q33B: anxiety ever / currently

Verify exact response coding and all predictor names in the official codebook before
interpreting results. The data are not included in this ZIP; download them from Census.

## Research question
Among youth ages 6-17, how accurately can demographic, family, social, and health
context variables classify parent-reported current depression and/or anxiety?

## Models
- Logistic regression baseline
- Tuned random forest
- Stratified 80/20 train/test split
- ROC AUC, PR AUC, sensitivity, specificity, precision, F1, confusion matrix
- Permutation feature importance

## Run
Install packages:
`install.packages(c("haven","tidyverse","tidymodels","ranger","vip","janitor"))`

From the project root in RStudio:
`source("R/01_analysis.R")`

## Critical limitations
This is a cross-sectional classification exercise, not a forecast of future onset,
a suicide-risk model, a clinical diagnosis, or a causal analysis. The outcomes are
parent-reported current conditions. Survey weighting/design is not applied to the
machine-learning fit; use official survey methods for population estimates. Assess
calibration and subgroup performance before any proposed application. This is an
educational portfolio project, not clinical decision support.
