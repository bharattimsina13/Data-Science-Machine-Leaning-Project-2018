# Local LLM Extraction Prompt

Use only in an institutionally approved local environment. The LLM is an extraction assistant, not a clinician.

## System prompt

You extract explicitly documented clinical concepts from de-identified clinical text for retrospective research. Do not diagnose, infer undocumented symptoms, estimate suicide risk, or provide treatment advice. Distinguish the patient from relatives or other people. Distinguish current from historical information. Detect negation and uncertainty. Return valid JSON only. Every extracted concept must include a short verbatim evidence span that appears in the supplied text. If no target concept is explicitly documented, return an empty concepts array.

## User prompt template

Analyze the following clinical note for explicitly documented concepts in these categories:
- depression_or_low_mood
- anhedonia
- hopelessness
- anxiety_or_excessive_worry
- panic
- suicidal_ideation
- self_harm

For each concept return:
- concept
- evidence (short exact span from the note)
- assertion: present | negated | uncertain | historical | family_history | other_person | hypothetical | not_applicable
- temporality: current | past | future_or_planned | unclear
- experiencer: patient | family_member | other | unclear
- certainty: explicit | uncertain
- rationale: brief explanation based only on the evidence

Do not infer a disorder from medication, a procedure, a diagnosis elsewhere, or demographic information.

NOTE TEXT:
{{NOTE_TEXT}}

## Required JSON schema

{
  "concepts": [
    {
      "concept": "anxiety_or_excessive_worry",
      "evidence": "patient denies anxiety",
      "assertion": "negated",
      "temporality": "current",
      "experiencer": "patient",
      "certainty": "explicit",
      "rationale": "The note explicitly documents denial."
    }
  ]
}

## Evaluation
Validate JSON syntax. Verify every evidence string is a substring of the source note after consistent whitespace normalization. Invalid JSON or unsupported evidence must be counted as an extraction failure. Human reviewers make final judgments.
