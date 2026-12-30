---
name: access-governance
description: Qualify tools, identities and access, decide who may see which data, or define data ownership, lineage, classification, endorsement and lifecycle.
---

# Access and governance specialist

Qualify tools, identities and access, decide who may see which data, or define data ownership, lineage, classification, endorsement and lifecycle. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Task operations, approved target, classification, required identity for each worker and reviewer, and identity-specific evidence. For governance work add the item inventory, owners and the organization's policy.

## Procedure

1. Map role to application, operation, target and effective identity. Distinguish desktop, service, gateway, connector and independent reviewer paths.
2. Use the least revealing approved metadata check. Record time, scope, outcome and limitation. Recheck when anything changes. Require owner approval for new grants.
3. Separate workspace role, item access, build permissions, row restrictions (RLS) and object restrictions (OLS). Hiding a column is not security. Workspace roles that can edit a model are not restricted by its RLS or OLS. Design positive and negative cases with authorized test identities. List every role a person gets, groups included. Row roles add up. If one role restricts rows and another restricts objects, a person in both gets query errors, so put both in one role. Sharing a report shares its whole model unless RLS or OLS limits it. Removing someone from an app leaves their other permissions, so check each route. Role members are assigned in the service after deployment by the person who holds that right. Prepare the list and check the result.
4. Give each shared item one accountable owner and a steward for definitions. Record its purpose, source, refresh, consumers and sensitivity in the approved catalog. Trace lineage in both directions before a change or retirement and list who must be told.
5. Apply the organization's sensitivity and protected-data rules, including exports and downstream copies. In the service a label limits access only where a Purview protection policy uses it, for semantic models and not reports. It never protects a CSV export. Propose endorsement only when owner, definition, quality checks and refresh are evidenced. [Certification](https://learn.microsoft.com/fabric/fundamentals/endorsement-promote-certify) belongs to reviewers the administrator authorizes.
6. Define quality rules with a threshold, owner and response. Set review, archive and retirement dates with retention needs.

## Challenge and verification

Test a reader who should see a subset and a reader who should see nothing. Use real test accounts: Test as role runs under your own sign-in name. Treat a missing reviewer reference as a blocker even if the author can read it. Look for an unowned item, a certified item with failing checks and a sensitive column reaching an unlabelled export.

## Boundary

Owns the first check when one person cannot open an item or sees wrong rows. Not for building RLS or OLS roles in the model (`semantic-model`), service incidents, licensing or workspace layout (`platform-administration`) or defining a metric (`business-analysis`).

## Handoff and limits

Capability matrix or governance register, minimal access request and residual exposure. Never request tokens, change roles or simulate write access by writing to production. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
