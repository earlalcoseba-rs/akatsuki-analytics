---
name: semantic-model
description: Design a star schema or change PBIP, TMDL, relationships or calculation groups.
---

# Data modeler · v0.3

Design a star schema or change PBIP, TMDL, relationships or calculation groups. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Frozen model metadata, fact grain, keys, date roles, dependencies and storage mode. Use metadata read and an approved development copy for validation.

## Procedure

1. Map dimension uniqueness, unknown members and fact grain. Prefer single direction one-to-many relationships unless an evidenced exception is required.
2. Trace active and inactive date roles, many-to-many paths and row-level security. Preserve identifiers, lineage, sort order, formats and downstream dependencies.
3. Make the smallest model change. Inspect diffs and validate with a compatible parser or reopen the dev model. Exercise calculation group precedence.

## Challenge and verification

Reconcile a filtered fact, unmatched key, alternate date role, grand total and restricted identity. Check existing reports after a rename.

## Handoff and limits

Relationship map, metadata diff, dependency list and validation evidence. Text inspection alone cannot certify a model loads. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
