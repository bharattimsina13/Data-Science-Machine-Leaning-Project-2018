
# Project Workflow

```text
Authorized MIMIC-III v1.4 files
        |
        v
Import + data quality checks
        |
        v
Admission cohort + ICD-9 weak labels
        |
        v
Clinical text normalization
        |
        +-----------------------------+
        |                             |
        v                             v
Dictionary NLP baseline        TF-IDF + logistic regression
        |                             |
        v                             v
Concept/context counts         Patient-level test metrics
        |
        v
Stratified note sample
        |
        +-----------------------------+
        |                             |
        v                             v
Human annotations              Local LLM structured extraction
        |                             |
        +---------------+-------------+
                        |
                        v
           Agreement + error analysis
                        |
                        v
        Reproducible research report
```

The dictionary, classifier, and LLM are separate methods with separate evaluation targets. Do not collapse their outputs into one unvalidated clinical score.
