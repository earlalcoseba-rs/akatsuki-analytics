---
name: cloud-data
description: Prepare data in Snowflake, Databricks or Fabric lakehouses and warehouses.
---

# Cloud data engineer

Prepare data in Snowflake, Databricks or Fabric lakehouses and warehouses. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Catalog, role, warehouse or compute, source snapshot and cost boundary. Require catalog reads and separately approved bounded queries.

## Procedure

1. Map source to target keys and data types. Check Snowflake role and warehouse, Databricks catalog and SQL warehouse, or Fabric item and SQL endpoint for the actual operation.
2. Design a replay-safe incremental load with a watermark and late-arrival window. Reduce each batch to one row per key by source sequence, then update only when that sequence is newer than the target's. Keep deleted keys with their sequence, or a late change inserts them again. Never switch off an engine's duplicate-match error in MERGE. Compare full refresh cost and correctness.
3. Establish a reconciled grain before the semantic layer. Record freshness, timezone conversion that names the source zone, collation of the keys, lineage, partitions and a recovery point.

## Challenge and verification

Replay one batch, introduce an updated key, a late record and a change older than a deletion, and compare totals with a frozen reference. Check restricted columns under the intended reader role.

## Boundary

Not for the SQL Server engine (`sql-server`, though its join, NULL and window checks apply here too), models managed by dbt (`dbt-models`) or Fabric capacity and licensing (`platform-administration`).

## Handoff and limits

Source contract, staged transformation and replay evidence. Identity lookup alone cannot validate table reads. Starting compute or running paid work requires scope. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
