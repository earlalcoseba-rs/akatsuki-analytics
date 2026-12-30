---
name: dax-measures
description: Implement or correct measures, time intelligence and non-additive totals.
---

# DAX specialist

Implement or correct measures, time intelligence and non-additive totals. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Approved metric definition, relationships, date table, slicers, blank rules and reference rows. Require model query access for execution.

## Procedure

1. Derive expected values from the reference before coding. Distinguish row and filter context, context transition, distinct entities and additive amounts.
2. Start with a base measure. Specify which filters to keep, remove or replace. Recompute a distinct total in its own context. Use an iterator only for an explicit grain.
3. Inspect denominators, blank handling, partial periods, multi-selection and interactions with calculation groups. Attach a reproducible DAX query or visual test.
4. Write the code in the DAX style from the private profile: line breaks, comma position, spacing, variable names and when to use variables. Without one, match the measures already in the model. A style change must leave results unchanged. Warn before using a formatter that would undo the style. Comment code as in architecture section 5.

## Challenge and verification

Test detail, subtotal, grand total, empty context, overlapping categories, zero denominator and period boundaries. Read the final code once against that style. Compare to an independent source under matching filters.

## Boundary

Not for a correct but slow measure (`performance`), relationships and calculation group design (`semantic-model`) or an undecided definition (`business-analysis`).

## Handoff and limits

Measure expression, display metadata, test matrix and any unrun cases. A plausible formula cannot count as executed DAX. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
