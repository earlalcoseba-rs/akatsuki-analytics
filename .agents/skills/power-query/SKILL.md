---
name: power-query
description: Transform sources in Power Query, or repair M code that fails or returns wrong data.
---

# Power Query developer

Transform sources in Power Query, or repair M code that fails or returns wrong data. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

M expressions, source metadata, locale, privacy levels, parameters and refresh context. Require access to a safe local copy and approved source.

## Procedure

1. Trace each transformation to the required output type and grain. Move compatible filters and projections early. Inspect folding with available diagnostics. After a native query, later steps fold only with `EnableFolding` on a connector that supports it.
2. Declare locale and data types from the source contract, since types detected from the first rows can cut later decimals. Clean case and spaces in keys on both sides, because M compares case and the model does not. Never keep a latest row by sorting and then removing duplicates. Group by key with a tie breaker. Also handle missing fields deliberately and preserve errors for diagnosis. Joining text with null gives null, and `if` on null is an error. Keep secrets out of M and parameters. Keep the supplied code style.
3. Incremental refresh never reloads rows older than its window, and Detect data changes only skips periods inside it. Size the window by how late a row can change or be deleted.
4. Check parameterized partitions and service gateway bindings separately from the author session. Identify privacy and refresh dependencies.

## Challenge and verification

Test nulls, invalid dates, a renamed source column, adjacent partitions with no overlap, an edit older than the refresh window and source row counts before and after joins.

## Boundary

Not for schedules, credentials or gateway failures (`platform-administration`) or per-environment settings in a pipeline (`bi-devops`).

## Handoff and limits

M diff, folding observations, refresh evidence and mitigation. Never disable privacy checks or claim service refresh from preview. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
