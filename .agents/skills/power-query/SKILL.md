---
name: power-query
description: Transform sources or repair refresh issues in M.
---

# Power Query developer · v0.3

Transform sources or repair refresh issues in M. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

M expressions, source metadata, locale, privacy levels, parameters and refresh context. Require access to a safe local copy and approved source.

## Procedure

1. Trace each transformation to the required output type and grain. Move compatible filters and projections early. Inspect folding with available diagnostics.
2. Declare locale and data types, handle missing fields deliberately and preserve errors for diagnosis. Keep secrets out of M and parameters.
3. Check parameterized partitions and service gateway bindings separately from the author session. Identify privacy and refresh dependencies.

## Challenge and verification

Test nulls, invalid dates, a renamed source column, adjacent partitions with no overlap and source row counts before and after joins.

## Handoff and limits

M diff, folding observations, refresh evidence and mitigation. Never disable privacy checks or claim service refresh from preview. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
