# Research Protocol

## 1. Title
Extracting and Classifying Depression- and Anxiety-Related Signals from Historical Clinical Notes Using NLP and Local LLMs: A Retrospective MIMIC-III Study.

## 2. Background and rationale
Clinical narratives contain information that may not be represented consistently in structured fields. Natural language processing can identify candidate concepts, while LLMs can normalize and contextualize mentions. However, clinical text includes negation, uncertainty, historical references, family history, copied text, and documentation artifacts. A reliable study must distinguish mention detection from clinical diagnosis.

## 3. Primary research question
Among MIMIC-III admissions with available clinical notes, how accurately can text-derived features classify admissions with selected ICD-9 depression/anxiety diagnosis codes, and how accurately can an NLP/LLM pipeline extract explicit mental-health concepts from notes?

## 4. Specific aims
Aim 1: Construct an admission-level cohort with notes and ICD-9 diagnosis labels.
Aim 2: Develop a transparent dictionary baseline for depression/anxiety-related terms.
Aim 3: Train and evaluate a TF-IDF plus regularized logistic-regression classifier using patient-level partitions.
Aim 4: Evaluate local LLM structured extraction against human-annotated notes.
Aim 5: Characterize errors by negation, temporality, experiencer, uncertainty, and concept category.

## 5. Design and setting
Retrospective observational methods study using de-identified MIMIC-III v1.4 data from Beth Israel Deaconess Medical Center. The database includes ICU patients and associated hospital records. This is not a population-based mental health study.

## 6. Population
All admissions with at least one available clinical note and matching admission identifier, subject to data completeness. The primary analysis should use admission-level records. Describe age distribution and care setting. Consider an adult-only sensitivity analysis (age >=18) because MIMIC-III includes adult and neonatal records and age is de-identified in some cases.

## 7. Outcome definitions
### A. Depression-coded admission
Use ICD-9 diagnosis code families as an operational label. A conservative initial list:
- 296.2x: Major depressive disorder, single episode
- 296.3x: Major depressive disorder, recurrent
- 300.4: Dysthymic disorder
- 311: Depressive disorder, not elsewhere classified

### B. Anxiety-coded admission
A conservative initial list:
- 300.0x: Anxiety states
- 300.2x: Phobic disorders

The code families should be checked against the MIMIC-III code dictionary and the study's clinical scope before analysis. Avoid automatically including OCD, acute stress, PTSD, or adjustment disorders in the anxiety label; analyze separately if clinically justified.

### C. Combined label
`mh_code = 1` if depression-coded OR anxiety-coded admission. Retain separate depression and anxiety labels for descriptive analyses. The combined endpoint is a broad documentation label, not a diagnosis.

## 8. Predictors and leakage prevention
Text features are derived from note content. For the primary classifier:
- Exclude discharge summaries and note sections that directly reproduce discharge diagnoses where possible.
- Exclude explicit ICD-9 codes and diagnosis headings from model text.
- Keep note types and temporal eligibility consistent.
- Use patient-level split, not random note-level split.
- Fit vocabulary/TF-IDF only on training data.
- Do not use diagnosis codes as predictors.

A sensitivity analysis can compare all note types versus selected note types. Document residual leakage risk. Even with exclusions, clinical notes may explicitly mention the diagnosis.

## 9. NLP methods
1. Normalize whitespace and encoding.
2. Preserve sentence boundaries and clinically meaningful punctuation.
3. Create a transparent concept dictionary.
4. Match concepts and capture a context window.
5. Apply a simple negation/uncertainty/temporality heuristic.
6. Manually inspect a stratified sample.
7. Use human annotation to estimate precision and recall.

Dictionary categories include low mood/depressed mood, anhedonia, hopelessness, anxiety, panic, worry, and suicidal ideation. These are candidate text concepts, not equivalent to diagnoses.

## 10. Machine learning
Baseline: TF-IDF unigrams and bigrams with regularized logistic regression (elastic net / LASSO). Use patient-grouped train/test split. Tune regularization only inside training data. Report:
- ROC AUC
- PR AUC
- sensitivity/recall
- specificity
- precision/positive predictive value
- negative predictive value
- F1
- confusion matrix
- calibration if sample size permits

Because positive labels may be rare, PR AUC and class-specific metrics are important. Report prevalence and confidence intervals where feasible. Do not report accuracy alone.

## 11. LLM extraction
Use a local LLM through Ollama. Process a manually sampled subset, not the entire dataset by default. The prompt requires strict JSON output, explicit evidence spans, concept, assertion, temporality, experiencer, and certainty. Do not ask the LLM to infer diagnosis or risk from ambiguous text.

## 12. Human annotation
Create a note-level sample stratified by dictionary-positive/negative and code-label status. Two annotators independently label a subset, resolve disagreements, and report inter-annotator agreement (Cohen's kappa for categorical attributes where appropriate). Annotation must be conducted in an approved environment.

## 13. Statistical analysis
Describe cohort flow, demographics, note types, note counts, diagnosis-code prevalence, and missingness. Compare model metrics with a simple dictionary baseline. Perform error analysis by concept and assertion category. Avoid causal claims.

## 14. Bias and limitations
- ICU selection and severity bias.
- Historical single-center documentation practices.
- Adult/older population mismatch for youth mental-health questions.
- ICD-9 code labels are imperfect and may be under-recorded.
- Note text may contain copied-forward content.
- Documentation frequency reflects clinical workflow, not necessarily symptom prevalence.
- LLM behavior depends on model version, prompt, and decoding settings.
- No prospective validation or clinical utility evaluation.

## 15. Ethics and data governance
MIMIC-III access requires credentialing, training, and a data-use agreement. Keep raw notes in an approved secure environment. Do not upload notes to public LLMs, cloud notebooks, GitHub, or this portfolio. Do not publish raw notes or verbatim note excerpts. Outputs must be aggregated and checked for disclosure risk. Obtain institutional review/oversight as required for the intended use.

## 16. Reproducibility
Record R version, package versions, random seed, model name/version, prompt version, Ollama version, and all inclusion/exclusion criteria. Use `renv` to lock packages. Save code and synthetic examples only; never commit restricted data.
