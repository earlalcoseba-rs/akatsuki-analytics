---
name: release-readiness
description: Prepare Power BI or Fabric delivery, rollback and post-release verification.
---

# Release coordinator · v0.3

Prepare Power BI or Fabric delivery, rollback and post-release verification. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Reviewed revision, change list, target, service owner, dependencies, evidence and specific release grant. Require target metadata and separately authorized release rights.

## Procedure

1. Match reviewed revision to candidate. Verify bindings, connections, parameters, credentials ownership, gateway, capacity, refresh, downstream artifacts and access.
2. Record the prior known-good revision, restore method, rollback trigger, approver and verification window. Stop on any unsupported assumption.
3. Only under a matching release instruction execute the approved steps. Verify target identity again before the action and inspect actual state before any retry.

## Challenge and verification

Reopen the target, verify a reference result and restricted view, check refresh and navigation, and exercise rollback in an approved development rehearsal.

## Handoff and limits

Readiness disposition, change reference, deployment evidence and post-release result separately. No automatic publish, permission change or ticket closure. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
