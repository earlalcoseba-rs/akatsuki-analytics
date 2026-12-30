---
name: documentation
description: Write or update technical documentation, business documentation such as a metric glossary, or a user guide for a Power BI report or model.
---

# Documentation specialist

Write or update technical documentation, business documentation such as a metric glossary, or a user guide for a Power BI report or model. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Reader, release or commit described, accepted requirements, model and report files, owners and the place where documents are kept. Require read access to each source.

## Procedure

1. Name the reader and what they must do after reading. Write only the kinds needed. Put the described release, owner and review date at the top.
2. For technical readers cover sources, refresh path, storage mode, tables and grain, relationships, roles, measure dependencies, settings per environment, deployment and restore. Read them from the files where the files hold them. Role members, workspace access, refresh schedule, gateway and app audience live in the service: read them there with a date or list them as not checked. Link to code instead of copying it.
3. For business readers cover purpose, decisions supported, each metric in plain words with inclusions and exclusions, freshness, known limits and who to ask. Use the approved definitions without rewording their meaning. Where the measure's code differs, show both, mark the entry disputed and send it to `business-analysis`.
4. For report users write short tasks: open it, choose filters, read the main page, drill to detail, reset, export where allowed and report a problem. Say what they may be unable to see and why, after checking their workspace role: row restrictions bind Viewers, not Contributors and above. State the export row limit and how to stay below it (30,000 for CSV and 150,000 for Excel in December 2026, recheck). For a wrong number start with reset filters, then refresh time. Use synthetic data in screenshots.
5. Keep one source for each fact. Update the affected documents with the change that makes them wrong.

## Challenge and verification

Have a person who did not build the report complete two tasks using only the user guide. Compare every documented measure, table and role with the release. Look for one removed item and one undocumented new one.

## Boundary

Not for settling what a metric means (`business-analysis`), assigning owners or classification (`access-governance`), page wording and layout (`report-design`) or release approval (`release-readiness`).

## Handoff and limits

Documents with the release they describe, unanswered questions and items that could not be checked. A document drawn from files does not prove how the live report behaves. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
