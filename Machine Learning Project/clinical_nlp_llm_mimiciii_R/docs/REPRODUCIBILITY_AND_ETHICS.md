# Reproducibility, Security, and Ethics Checklist

## Before data access
- [ ] PhysioNet credentialing complete.
- [ ] Required CITI training complete.
- [ ] MIMIC-III data-use agreement signed.
- [ ] Institutional review/oversight determined for the intended project.
- [ ] Approved secure computing environment available.

## Data handling
- [ ] Raw CSV files stored outside synchronized/public folders.
- [ ] No raw notes uploaded to ChatGPT, public APIs, GitHub, or public notebooks.
- [ ] LLM inference remains local unless explicitly approved.
- [ ] No patient-level records included in screenshots, presentations, or portfolio artifacts.
- [ ] No raw note excerpts published.
- [ ] Outputs reviewed for small-cell and disclosure risk.

## Analysis
- [ ] Cohort criteria documented.
- [ ] ICD code lists reviewed and versioned.
- [ ] Note types and exclusion criteria documented.
- [ ] Patient-level split used.
- [ ] TF-IDF vocabulary fitted only on training data.
- [ ] Class imbalance addressed without test-set leakage.
- [ ] Metrics include PR-AUC, recall, precision, specificity, F1.
- [ ] Error analysis completed.
- [ ] Limitations stated.

## LLM evaluation
- [ ] Model name/version recorded.
- [ ] Prompt version recorded.
- [ ] Temperature and decoding settings recorded.
- [ ] Human reference annotations prepared.
- [ ] Evidence spans verified against source.
- [ ] Hallucinated concepts counted as false positives.
- [ ] Invalid JSON counted as failure.
- [ ] LLM output not treated as ground truth.

## Portfolio
Only publish code, protocol, synthetic examples, aggregate non-identifying results approved for release, and a description of methods. Do not publish restricted records or note excerpts.
