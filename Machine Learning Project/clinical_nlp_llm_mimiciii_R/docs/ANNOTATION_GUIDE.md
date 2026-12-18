# Human Annotation Guide

## Purpose
Create a reference standard for evaluating extraction of explicitly documented mental-health concepts. Annotators must label what the note says, not infer what the patient has.

## Unit of annotation
One clinical note (or pre-defined note excerpt) per row. Use a random study identifier. Do not export patient identifiers into annotation files unless the approved workflow explicitly requires them.

## Concept labels
- depression_or_low_mood
- anhedonia
- hopelessness
- anxiety_or_excessive_worry
- panic
- suicidal_ideation
- self_harm
- other_mental_health
- none_of_above

## Assertion labels
- present: explicitly affirmed for the patient.
- negated: explicitly denied (e.g., "denies anxiety").
- uncertain: possible, suspected, rule out, unclear.
- historical: past history, not current.
- family_history: pertains to a relative.
- other_person: pertains to someone other than the patient.
- hypothetical: conditional or educational mention.
- not_applicable: insufficient context.

## Temporality
- current
- past
- future_or_planned
- unclear

## Experiencer
- patient
- family_member
- other
- unclear

## Evidence
Copy only the minimum phrase needed to justify the label into the secure annotation file. Do not include names, dates, addresses, or other identifiers. Never place note excerpts in a public portfolio.

## Decision rules
1. "No depression" = concept present, assertion negated.
2. "History of depression" = historical unless the note also documents current symptoms.
3. "Mother has anxiety" = family_history; not patient anxiety.
4. "Rule out depression" = uncertain.
5. "Patient appears anxious" = present if explicitly documented as an observation.
6. Do not infer depression from antidepressant medication alone.
7. Do not infer anxiety from benzodiazepine use alone.
8. Do not infer suicidal ideation from a diagnosis code alone.

## Quality assurance
- Double-annotate at least 20% of the sample.
- Calculate agreement for concept presence and assertion.
- Resolve disagreements with a third reviewer or consensus meeting.
- Freeze the codebook before final evaluation.
