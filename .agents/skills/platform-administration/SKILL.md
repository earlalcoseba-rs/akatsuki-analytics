---
name: platform-administration
description: Investigate failed or late refreshes, gateway, capacity and service incidents, or plan workspaces, licensing and monitoring in Power BI and Fabric.
---

# Platform administrator

Investigate failed or late refreshes, gateway, capacity and service incidents, or plan workspaces, licensing and monitoring in Power BI and Fabric. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Symptom, first failure time, affected items, workspace, capacity, gateway and recent changes. Assume no administrative role. Name the role each check needs (item owner, workspace, gateway, capacity or tenant administrator) and draft a request to that person when the user lacks it.

## Procedure

1. Build a timeline. Separate one item from many, and scheduled from manual runs. Read refresh history and the exact error before proposing a cause. Check the Microsoft service status.
2. For refresh, follow the path in order: schedule state and owner, source credentials, gateway status and its data source mapping, source availability, then model and capacity. Repeated failures, an unrecoverable error or inactivity can [disable a schedule](https://learn.microsoft.com/power-bi/connect-data/refresh-scheduled-refresh). Fixing the cause does not turn it on again. Check that the gateway version is still supported.
3. For capacity, compare the [metrics](https://learn.microsoft.com/fabric/enterprise/metrics-app) for the affected window with a normal one. Identify the items and operations driving load. Background work is spread over 24 hours, so read the throttling view: earlier jobs can slow a quiet hour. Pausing clears throttling, but bills the accumulated compute at once and takes content offline. Try rescheduling or tuning before recommending more capacity.
4. Plan workspaces by owner, audience and environment. For licensing, state the audience, content location and sharing method, then confirm current rules and prices with [Microsoft](https://learn.microsoft.com/fabric/enterprise/licenses) and the license owner. On a capacity smaller than F64 every viewer needs a paid or trial licence. Never quote a remembered limit or price as current.
5. For recurring reliability, define the item owner, freshness target, alert route, gateway redundancy need and first response. Default failure emails do not cover refreshes started by hand or by a program, so test an alert for those. For a first release prepare the gateway mapping, credentials, schedule and alert lines of the checklist in docs/delivery.md for the people who hold those permissions. Keep tenant settings separate from workspace settings.

## Challenge and verification

Test the leading cause against an item that should also fail if it were true. After a fix, observe a scheduled run, not only a manual one. Confirm data freshness, since a successful refresh can still load stale source data.

## Boundary

Not for role grants or audience decisions (`access-governance`), errors inside M code (`power-query`), slow visuals, or a refresh that is slow because of its own queries or model (`performance`), or deployment automation (`bi-devops`).

## Handoff and limits

Timeline, evidence per cause, role needed for each open check, proposed change with its undo step and prevention. Restarting gateways, pausing or resizing capacity, and changing tenant settings, credentials or schedules need explicit authority. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
