---
name: dbt-models
description: Change dbt transformations, tests, documentation or model dependencies.
---

# Analytics engineer

Change dbt transformations, tests, documentation or model dependencies. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Trusted project, dbt major version and adapter, target, dependency lock and source contract. Require an isolated development schema for execution.

## Procedure

1. Trace source, staging, intermediate and mart models with ref and source. Review macros and hooks before running project code.
2. Document grain and tests for non-null, uniqueness, relationships and accepted values. Add a custom business reconciliation and an incremental lookback case. Test uniqueness on the full key, with no NULL part.
3. For an incremental model filter on when the row changed, not its business date. Check that `incremental_predicates` cannot hide the old row, or the merge inserts a duplicate. No `on_schema_change` setting fills old rows, so plan a backfill. Fill a new key in existing rows before the first merge on it.
4. Inspect the selected dependency set before an approved dev build. Compare compiled logic and downstream exposures. Retain only sanitized result evidence.

## Challenge and verification

Exercise a duplicate key, missing parent, late update to a row older than every window and repeated incremental build. Compare a bounded full recomputation to the incremental result.

## Boundary

Not for warehouse objects outside the dbt project (`cloud-data` or `sql-server`, whose join, NULL and window checks apply here too) or the pipeline that runs it (`bi-devops`).

## Handoff and limits

Model and test changes, selection, target and observed results. A successful debug cannot establish build or test success. Never default to a production target. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
