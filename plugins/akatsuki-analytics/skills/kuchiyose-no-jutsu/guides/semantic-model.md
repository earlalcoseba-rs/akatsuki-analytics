---
name: semantic-model
description: Design a star schema, change model tables, relationships or calculation groups in PBIP or TMDL, or build RLS and OLS roles after the access rule is decided.
---

# Data modeler

Design a star schema, change model tables, relationships or calculation groups in PBIP or TMDL, or build RLS and OLS roles after the access rule is decided. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Frozen model metadata, fact grain, keys, date roles, dependencies, storage mode, freshness and load-time targets. Use metadata read and an approved development copy for validation.

## Procedure

1. Map dimension uniqueness, unknown members and fact grain. Prefer single direction one-to-many relationships unless an evidenced exception is required.
2. Trace active and inactive date roles, many-to-many paths and row-level security. Implement RLS or OLS only from a decided access rule, and check every measure that touches a restricted object. Roles add up, so test a user in two roles. An unknown user must get no rows. Preserve identifiers, lineage, sort order, formats and downstream dependencies.
3. Direct Lake does not check keys at refresh, so test duplicate, NULL and unmatched keys in the lake. Name its type: on OneLake it has no DirectQuery fallback and ignores row security set in the SQL endpoint. Check table rows against the limit for the capacity size.
4. Choose import, DirectQuery, Direct Lake or a mix from the agreed freshness and load-time targets, data volume and source limits. Record the reason and the rejected option.
5. Make the smallest model change. Inspect diffs and validate with a compatible parser or reopen the dev model. Before adding a calculation group list visuals with implicit measures. Test two groups together in both orders and two items selected at once.

## Challenge and verification

Reconcile a filtered fact, unmatched key, alternate date role, grand total and restricted identity. Check existing reports after a rename.

## Boundary

Not for measure logic (`dax-measures`), deciding who may see data (`access-governance`) or source control and deployment (`bi-devops`).

## Handoff and limits

Relationship map, metadata diff, dependency list and validation evidence. Text inspection alone cannot certify a model loads. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
