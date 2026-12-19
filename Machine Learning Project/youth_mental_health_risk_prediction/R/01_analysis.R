# Youth mental health classification | 2018 NSCH
# Run from project root: source("R/01_analysis.R")

pkgs <- c("haven","tidyverse","tidymodels","ranger","vip","janitor")
need <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly=TRUE)]
if (length(need)) stop("Install packages: install.packages(c(",
                       paste(sprintf('"%s"', need), collapse=", "), "))")

suppressPackageStartupMessages({
  library(haven); library(tidyverse); library(tidymodels)
  library(ranger); library(vip); library(janitor)
})
set.seed(20261218)
dir.create("outputs", showWarnings=FALSE)
file <- "data/nsch_2018_topical.dta"
if (!file.exists(file)) stop(
  "Download 2018 NSCH Topical STATA ZIP from Census and place extracted .dta at: ",
  file, "\nhttps://www.census.gov/data/datasets/2018/demo/nsch/nsch2018.html"
)

raw <- read_dta(file) |> clean_names()
write_csv(tibble(variable=names(raw)), "outputs/available_variables.csv")

outcomes <- c("k2q32b","k2q33b")
if (!all(outcomes %in% names(raw))) stop(
  "Outcome variables K2Q32B and/or K2Q33B not found. Check correct topical file/codebook."
)

num_code <- function(x) suppressWarnings(as.numeric(as.character(zap_labels(x))))
yes_no <- function(x) case_when(num_code(x)==1 ~ 1L,
                                num_code(x)==2 ~ 0L,
                                TRUE ~ NA_integer_)

dat <- raw |>
  mutate(dep_current=yes_no(k2q32b),
         anx_current=yes_no(k2q33b),
         current_mh=case_when(
           dep_current==1L | anx_current==1L ~ 1L,
           dep_current==0L & anx_current==0L ~ 0L,
           TRUE ~ NA_integer_
         ))

# Restrict to ages 6-17 if age variable is available.
age_name <- intersect(c("sc_age_years","age"), names(dat))
if (length(age_name)) {
  dat <- dat |> mutate(age_years=num_code(.data[[age_name[1]]])) |>
    filter(age_years >= 6, age_years <= 17)
} else warning("Age field not detected; inspect available_variables.csv and codebook.")

analysis <- dat |> filter(!is.na(current_mh))
if (nrow(analysis)<500 || n_distinct(analysis$current_mh)!=2)
  stop("Insufficient usable records or only one outcome class. Verify coding.")
write_csv(analysis |> count(current_mh) |> mutate(prop=n/sum(n)),
          "outputs/outcome_distribution.csv")

# Candidate predictors: included only when present in this exact public-use file.
# Confirm labels and meaning in the 2018 NSCH codebook before final reporting.
candidate <- c(
 "age_years","sc_sex","sc_race_r","sc_hispanic_r",
 "k2q35a","k2q35b","k2q35c","k2q35d","k2q35e",
 "k2q34a","k2q34b","k2q34c","k2q34d",
 "k6q27","k6q28","k6q29","k6q30",
 "k7q30","k7q31","k7q32","k7q33",
 "k8q11","k8q12","k8q21","k8q22","k8q30","k8q31","k8q32",
 "fpl_i1","fpl_i2","fpl_i3","fpl_i4","fam_structure","parent_educ"
)
predictors <- intersect(candidate, names(analysis))
predictors <- setdiff(predictors, c("k2q32a","k2q32b","k2q33a","k2q33b",
                                    "dep_current","anx_current","current_mh"))
if (length(predictors)<3) stop(
 "Fewer than 3 candidate predictors matched. Inspect available_variables.csv and ",
 "expand candidate using the official codebook."
)

model_df <- analysis |> select(current_mh, all_of(predictors)) |>
  mutate(current_mh=factor(if_else(current_mh==1L,"yes","no"),
                           levels=c("yes","no"))) |>
  select(where(~n_distinct(.x,na.rm=TRUE)>1)) |>
  select(where(~mean(is.na(.x))<=0.50))
model_df <- model_df |>
  mutate(across(where(is.labelled), ~as_factor(.x))) |>
  mutate(across(where(is.character), as.factor))
used <- setdiff(names(model_df),"current_mh")
write_csv(tibble(predictor=used),"outputs/predictors_used.csv")

sp <- initial_split(model_df, prop=.80, strata=current_mh)
train <- training(sp); test <- testing(sp)
rec <- recipe(current_mh~., data=train) |>
  step_unknown(all_nominal_predictors()) |>
  step_novel(all_nominal_predictors()) |>
  step_impute_mode(all_nominal_predictors()) |>
  step_impute_median(all_numeric_predictors()) |>
  step_zv(all_predictors()) |>
  step_dummy(all_nominal_predictors()) |>
  step_normalize(all_numeric_predictors())

# Logistic regression baseline
log_wf <- workflow() |> add_recipe(rec) |>
  add_model(logistic_reg() |> set_engine("glm") |> set_mode("classification"))
log_fit <- fit(log_wf, train)
log_p <- predict(log_fit,test,type="prob") |>
  bind_cols(predict(log_fit,test,type="class")) |>
  bind_cols(test |> select(current_mh))
log_m <- metric_set(roc_auc,pr_auc,accuracy,sens,spec,precision,f_meas)(
  log_p, truth=current_mh, estimate=.pred_class, .pred_yes, event_level="first"
) |> mutate(model="Logistic regression")

# Tuned random forest
rf_spec <- rand_forest(trees=700, mtry=tune(), min_n=tune()) |>
  set_engine("ranger", importance="permutation", probability=TRUE) |>
  set_mode("classification")
rf_wf <- workflow() |> add_recipe(rec) |> add_model(rf_spec)
folds <- vfold_cv(train,v=5,strata=current_mh)
grid <- grid_regular(mtry(range=c(2L,min(10L,length(used)))),
                     min_n(range=c(5L,30L)),levels=4)
tuned <- tune_grid(rf_wf,resamples=folds,grid=grid,
                   metrics=metric_set(roc_auc,pr_auc))
best <- select_best(tuned,metric="roc_auc")
rf_fit <- fit(finalize_workflow(rf_wf,best),train)
rf_p <- predict(rf_fit,test,type="prob") |>
  bind_cols(predict(rf_fit,test,type="class")) |>
  bind_cols(test |> select(current_mh))
rf_m <- metric_set(roc_auc,pr_auc,accuracy,sens,spec,precision,f_meas)(
  rf_p,truth=current_mh,estimate=.pred_class,.pred_yes,event_level="first"
) |> mutate(model="Random forest")

bind_rows(log_m,rf_m) |> select(model,.metric,.estimate) |>
  write_csv("outputs/test_metrics.csv")
conf_mat(rf_p,truth=current_mh,estimate=.pred_class) |>
  pluck("table") |> as.data.frame() |>
  write_csv("outputs/random_forest_confusion_matrix.csv")

roc_data <- bind_rows(
  log_p |> mutate(model="Logistic regression"),
  rf_p |> mutate(model="Random forest")
) |> group_by(model) |>
  roc_curve(truth=current_mh,.pred_yes,event_level="first")
p_roc <- autoplot(roc_data)
ggsave("outputs/roc_curves.png",p_roc,width=7,height=5,dpi=300)

rf_engine <- extract_fit_parsnip(rf_fit)$fit
importance <- enframe(rf_engine$variable.importance,
                      name="feature",value="permutation_importance") |>
  arrange(desc(permutation_importance))
write_csv(importance,"outputs/random_forest_variable_importance.csv")
ggsave("outputs/variable_importance.png",
       vip(rf_engine,num_features=min(20,nrow(importance))),
       width=8,height=6,dpi=300)
saveRDS(log_fit,"outputs/logistic_regression_model.rds")
saveRDS(rf_fit,"outputs/random_forest_model.rds")
write_csv(rf_p,"outputs/random_forest_test_predictions.csv")
capture.output(sessionInfo(),file="outputs/session_info.txt")
cat("Done. Records:",nrow(analysis),"; predictors:",length(used),
    ". See outputs/. Interpret as cross-sectional classification only.\n")
