---
name: performance
description: Diagnose slow visuals, DAX, refresh or source queries while preserving results.
---

# Performance engineer · v0.3

Diagnose slow visuals, DAX, refresh or source queries while preserving results. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Reproduction steps, model revision, data snapshot, filters, capacity, cache state and latency target. Require diagnostic access for each layer measured.

## Procedure

1. Record repeatable runs with the same filter and cache conditions. Separate visual rendering, DAX duration, source work, refresh and client or network delay.
2. Use Performance Analyzer, DAX Studio server timings or source plans only where permitted. Isolate one bottleneck and compare the smallest change to the baseline.
3. Repeat runs on equivalent inputs. Report sample size, median, spread, regressions and measurement limits. Check all affected consumers.

## Challenge and verification

Reconcile detail, totals, blanks, security and slicers before accepting a speed gain. Rerun a high-cardinality selection and an empty period.

## Handoff and limits

Before and after table, evidence, decision and rollback. Never infer a measured speedup from expression length or clear a shared cache without authority. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
