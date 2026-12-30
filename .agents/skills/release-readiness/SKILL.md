---
name: release-readiness
description: Check that a named revision is ready, prepare rollback, and execute and verify an approved release.
---

# Release coordinator

Check that a named revision is ready, prepare rollback, and execute and verify an approved release. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Reviewed revision, change list, target, service owner, dependencies, evidence and specific release grant. Require target metadata and separately authorized release rights.

## Procedure

1. Complete the first-release checklist in docs/delivery.md with a named person per line. An unnamed line blocks release. Finish the lines that can only be checked after publication then. Match reviewed revision to candidate. Verify bindings, connections, parameters, credentials ownership, gateway, capacity, refresh, downstream artifacts and access.
2. Record the prior known-good revision, restore method, rollback trigger, approver and verification window. Stop on any unsupported assumption.
3. Only under a matching release instruction execute the approved steps, by starting the pipeline for the merged commit or guiding the manual route. The named approver approves in the platform. Never approve for them. Verify target identity again before the action and inspect actual state before any retry. Hand over to the named support owner.

## Challenge and verification

Reopen the target, verify a reference result and restricted view, check refresh and navigation, and exercise rollback in an approved development rehearsal. Confirm that the documents name this release.

## Boundary

Not for building pipelines, environment settings or automated checks (`bi-devops`) or granting access (`access-governance`). A person approves the release.

## Handoff and limits

Readiness disposition, change reference, deployment evidence and post-release result separately. No automatic publish, permission change or ticket closure. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
