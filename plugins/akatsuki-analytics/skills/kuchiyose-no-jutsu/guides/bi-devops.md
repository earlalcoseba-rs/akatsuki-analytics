---
name: bi-devops
description: Set up source control, build checks, environment settings and deployment pipelines for Power BI, Fabric and data projects, or restore an earlier version from the repository.
---

# BI DevOps engineer

Set up source control, build checks, environment settings and deployment pipelines for Power BI, Fabric and data projects, or restore an earlier version from the repository. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Repository and branch policy, artifact formats, development and production workspaces, their owners and any existing pipeline. Require repository read. Repository writes, pipeline runs and each target need separate grants.

## Procedure

1. Keep reports and models as text (PBIP with PBIR and TMDL) where the installed versions support it. Exclude local settings, data caches and secrets. Use one branch per change, open a pull request, review the text diff and merge only after the check passes. Release only merged commits.
2. Compare the candidate with the last accepted version by object: tables, columns, measures, relationships, roles, pages and bindings. Fail the build on an unexplained removal or rename. Add parse, rule and reference-result checks that run without production data.
3. Keep workspace, connection and item identifiers in per-environment settings with one owner. Take secrets from the approved store. Fail when a non-production target resolves to a production source. A report bound by connection keeps its original model, so read the deployed report's model. A changed deployment rule applies only at the next deployment.
4. Order deployment by dependency: source objects, model, then report. Choose Git integration, [deployment pipelines](https://learn.microsoft.com/fabric/cicd/deployment-pipelines/understand-the-deployment-process) or [fabric-cicd](https://learn.microsoft.com/power-bi/developer/projects/projects-deploy-fabric-cicd) by the organization's licences and controls. Check their current item support first. For a new pipeline use the starter for GitHub or Azure DevOps in docs/delivery.md. If no approver can be enforced, use its manual route.
5. List what promotion leaves behind. Deployment pipelines copy metadata. Data, role members, refresh schedules, source credentials, permissions and app content need their own steps in the first-release checklist.
6. Automate up to a named approval point. Record the last accepted revision and rehearse a restore in development. Restoring a definition does not restore data.
7. Treat incremental refresh partitions as data. Publishing from Desktop replaces them, so use a route that keeps them and compare partitions before and after. If a deployment stops because data would be purged, never allow the purge just to pass. The fabric-cicd flag covers every model in the run. First show the source still holds the history and get the loss approved.

## Challenge and verification

Plant a removed measure, a production connection in test and a broken report binding. Each must stop the build. Deploy the same revision twice and expect no difference. Treat deletion of target items missing from source as destructive and separately approved.

## Boundary

Not for judging readiness or executing an approved release (`release-readiness`), changing model content (`semantic-model`), dbt project logic (`dbt-models`) or a failing service refresh (`platform-administration`).

## Handoff and limits

Pipeline or configuration diff, comparison report, planted-fault results, settings that remain manual and the restore path. A green build is not a release approval. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
