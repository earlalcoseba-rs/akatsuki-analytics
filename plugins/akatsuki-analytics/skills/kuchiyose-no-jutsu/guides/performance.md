---
name: performance
description: Diagnose slow visuals, DAX, refresh or source queries that work, while preserving results.
---

# Performance engineer

Diagnose slow visuals, DAX, refresh or source queries that work, while preserving results. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Reproduction steps, model revision, data snapshot, filters, capacity, cache state and the target from the requirements. Require diagnostic access for each layer measured.

## Procedure

1. Record repeatable runs with the same filters. Compare cold runs with cold and warm with warm. Separate visual rendering, DAX duration, source work, refresh and client or network delay.
2. Use Performance Analyzer, DAX Studio server timings or source plans only where permitted. Read Other time first, since it includes waiting for other visuals. Look for many storage engine queries and for functions it cannot run, such as ROUND inside a large SUMX. Never move rounding outside a sum to gain speed. For Direct Lake record any DirectQuery fallback and whether columns were loaded. Isolate one bottleneck and compare the smallest change to the baseline.
3. Before a release, time the main page and one demanding selection in development against the target, then repeat after release. Development size and capacity can differ, so label the first result an estimate.
4. Repeat runs on equivalent inputs. Report sample size, median, spread, regressions and measurement limits. Check all affected consumers.

## Challenge and verification

Reconcile detail, totals, blanks, security and slicers before accepting a speed gain. Rerun a high-cardinality selection and an empty period.

## Boundary

Not for failed refreshes, refreshes that start late, gateway faults or capacity throttling (`platform-administration`) or wrong results (`reconciliation`).

## Handoff and limits

Before and after table, evidence, decision and rollback. Never infer a measured speedup from expression length or clear a shared cache without authority. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
