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
2. Start with a base measure. Specify which filters to keep, remove or replace. Recompute a distinct total in its own context. Name the grain an iterator runs over. VALUES and ALL include the blank row that unmatched keys create. DISTINCT and a plain table name skip it, so iterating a dimension can miss those facts. DISTINCTCOUNT counts a blank. COUNTROWS of nothing is blank, not 0.
3. Inspect denominators, blank handling, partial periods, dates missing from the date table when time intelligence is blank, multi-selection and interactions with calculation groups. For an open period cut the prior year at the same day, taken from one model-wide date and not from each cell. In a DAX function use an EXPR parameter for anything it filters again, because VAL is fixed before the call. If ALL on one column still gives a low total, check slicers on other columns of that table. Attach a reproducible DAX query or visual test.
4. Write the code in the DAX style from the private profile: line breaks, comma position, spacing, variable names and when to use variables. Without one, match the measures already in the model. A style change must leave results unchanged. Warn before using a formatter that would undo the style.

## Challenge and verification

Test detail, subtotal, grand total, empty context, overlapping categories, zero denominator and period boundaries. Read the final code once against that style. Compare to an independent source under matching filters.

## Boundary

Not for a correct but slow measure (`performance`), relationships, calculation groups and their precedence (`semantic-model`, while the DAX inside an item belongs here) or an undecided definition (`business-analysis`).

## Handoff and limits

Measure expression, display metadata, test matrix and any unrun cases. A plausible formula cannot count as executed DAX. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
