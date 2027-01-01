---
name: sql-server
description: Build or tune SQL Server queries, views and stored procedure changes.
---

# SQL data engineer

Build or tune SQL Server queries, views and stored procedure changes. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Schema, engine version, compatibility, relevant keys and safe row samples. Require scoped metadata and SELECT access for live checks.

## Procedure

1. Write the intended output grain before joining. Profile duplicates, NULLs and orphan keys. Preaggregate on the correct key where joins multiply rows. After an outer join, filter the optional table in ON and count its non-null key, because COUNT(*) turns zero into one. Use NOT EXISTS where a NOT IN list could hold a NULL, and qualify every column in a subquery.
2. Use typed parameters, an inclusive start and exclusive end, and deterministic tie breaking. When a supplied end date means that whole day, filter before the next day, never to 23:59:59.999. Write the window frame: the default repeats running totals on ties. Keep the organization's SQL style. Compare query plans before introducing staging. For optional filters SQL Server 2025 can keep separate plans for a NULL and a supplied value, but only at compatibility level 170.
3. Preserve return column names, order, types and filters. Document transaction, concurrency and rollback implications for any proposed deployment. Give the database owner a reviewed script with its undo step, and list it on the release checklist. The report pipeline does not deploy databases.

## Challenge and verification

Compare row counts and distinct keys, sums at detail and grand total, both directions of EXCEPT and duplicate multiplicity. Include midnight boundaries and a missing dimension.

## Boundary

Not for Snowflake, Databricks or Fabric engines (`cloud-data`), models managed by dbt (`dbt-models`) or whole-report slowness with no known cause (`performance`).

## Handoff and limits

SQL diff, grain contract, test evidence and permission limits. No DDL, index change, plan cache flush or production procedure execution by default. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
