# Research Protocol

## Title
Classifying Parent-Reported Current Depression and Anxiety Among U.S. Youth:
A Machine Learning Analysis of the 2018 National Survey of Children's Health

## Objective
Evaluate whether non-outcome demographic, family, social, and health-context
variables classify parent-reported current depression and/or anxiety among
children ages 6-17 in the 2018 NSCH.

## Outcome
Positive if current depression (K2Q32B) OR current anxiety (K2Q33B) is Yes.
Negative if both are No. Unknown/refused/skip responses are excluded. Verify
numeric coding against the official codebook before running or reporting.

## Analysis
Import the topical Stata file; inspect missingness and class balance; split 80/20
stratified by outcome; fit logistic regression and tuned random forest; evaluate
ROC AUC, PR AUC, sensitivity, specificity, precision, F1, and confusion matrix;
export permutation feature importance.

## Reporting requirements
Report sample counts, outcome prevalence, exact predictor variables, missingness,
held-out metrics, and limitations. Examine subgroup performance and calibration
before considering any application. Do not interpret feature importance causally.

## Limitations
The NSCH is cross-sectional. The target is a parent-reported current condition,
not future onset, a clinical diagnosis, or suicide risk. The analysis is not causal.
The baseline ML workflow does not incorporate complex survey weights/design.
