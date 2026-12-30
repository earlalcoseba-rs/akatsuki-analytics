# From request to live report

Follow this order for a new or materially changed report. Skip a stage only when it does not apply and say why. A small fix enters at the stage it changes and uses the review route in architecture section 8.

| Stage | Guide | Takes in | Produces | Who agrees |
| --- | --- | --- | --- | --- |
| 1 Intake | `work-intake` | Ticket or message | One request with source, owner and amendments | Requester |
| 2 Requirements | `business-analysis` | Stage 1 | Testable requirements, definitions, load and refresh targets, tolerance | Business owner |
| 3 Access and ownership | `access-governance` | Stage 2 | Who sees what, mapping source, item owner, sensitivity | Data owner |
| 4 Design | `semantic-model`, `report-design`, then GF-01 to GF-03 | Stages 2 and 3, organization template | Reviewed grain, relationships, storage mode, page layout | Developer and business owner |
| 5 Data | `sql-server`, `cloud-data`, `dbt-models`, `power-query` | Stage 4 | Source changes and tested queries | Source owner |
| 6 Model and report | `semantic-model`, `dax-measures`, `report-design` | Stages 4 and 5 | PBIP change on a branch, published from Desktop to development | Developer |
| 7 Proof | `reconciliation`, `performance`, then GF-04 and GF-05 | Stage 6 and an independent reference | Expected and observed results, timings, review verdicts | Business owner accepts the result |
| 8 Merge | `bi-devops` | Reviewed branch | Pull request, passed check, merged commit deployed to development with key checks repeated | Another developer where one exists |
| 9 Documents | `documentation` | Accepted definitions and merged commit | Technical, business and user documents for that commit | Technical and business owner |
| 10 Release | `release-readiness` | Merged commit and checklist below | Approved deployment and post-release result | Named release approver |
| 11 Support | `platform-administration` | Release record and support owner | Watched refresh, alerts, incident route | Support owner |
| 12 Reuse | `report-design` | Accepted solution | Proposed improvement to the organization template | Template owner |

Name the people for the last column during intake. One person can hold several, but cannot review their own work independently.

## Choose a release route

| Situation | Route |
| --- | --- |
| You can create environments, sign-in and approvals, or someone will do it for you | GitHub or Azure DevOps starter below |
| The platform cannot require an approver, or nobody can grant the setup | Manual route |
| The organization already uses Fabric Git integration or deployment pipelines | Keep it. Use the checks and the checklist here |

The starters need a development and a production workspace. With only production, prove the work in a separate Desktop copy, then use the manual route. Test calculations, layout and roles in development. After release repeat one reference result, one restricted view, refresh and load time in production.

The starters passed offline tests with synthetic files. They have **not run against a live Power BI tenant**. Prove the whole route once with a harmless report in development.

## Manual route

This needs edit rights in the target workspace, and no administrator or pipeline.

1. Save the project as PBIP and keep it in version control. Where Python is allowed, copy `check.py` from the starter files to a `pipeline` folder and run `python pipeline/check.py --base <last released commit>`. For a first release omit `--base`. Ignore the message that parameter.yml is missing. Bind a report that uses a published model to the production one before publishing, then ignore the message about it once the ID shown is the production model. Where Python is not allowed, compare changed objects by hand and record that the check did not run.
2. Give the approver the commit or saved copy, change list, test results, target workspace and rollback copy. Wait for a written yes that names them.
3. Stop if the target already holds this model and any table uses incremental refresh, because publishing from Desktop replaces its stored history. Use `bi-devops`. Otherwise open that exact version in Power BI Desktop. Set production connections, then publish to the named workspace.
4. Finish the first-release checklist. Record who published, when and which version.

## Pipeline setup

Do this once per report repository. The [starter files](../templates/pipeline) are in the kit. In chat, the coordinator can fetch them when it can read the kit repository. Otherwise download the ZIP from github.com/earlalcoseba-rs/akatsuki-analytics. A coordinator without the files must say so and never rewrite them from memory.

1. Copy `check.py`, `approval.py`, `deploy.py` and `approved-removals.txt` to a `pipeline` folder in the report repository. Copy `parameter.yml` to its root.
2. Put the PBIP folders in the same repository. Fill in every REPLACE_ME. Use the whole connection text, because the tool replaces that text everywhere, including table names. Never enter a password. Use a private repository.
3. Copy the files for one platform and follow its steps.

| Ask for | From | Why |
| --- | --- | --- |
| App registration (service principal) for each target, with federated sign-in | Entra administrator | Signs in without a stored secret |
| Service principals allowed to use Fabric APIs | Fabric administrator | Without it every deployment is refused |
| Contributor on one workspace for each app registration | Workspace administrator | Development sign-in must not reach production. Grant production last, after an approver is confirmed |
| Environment, approver and branch rule | Repository or project administrator | Makes a person approve production |

### GitHub

1. Copy `github/build.yml` and `github/deploy.yml` to `.github/workflows`. Require a pull request and the **check** job on the default branch.
2. Create the environments **development** and **production**. On production add **Required reviewers**, turn off administrator bypass, prevent self-review where a second person exists, and allow only the default branch. In private repositories required reviewers depend on the [plan](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments). If the option is missing, create no production sign-in and use the manual route.
3. In each environment set the variables AZURE_CLIENT_ID, AZURE_TENANT_ID and WORKSPACE_ID. Set the federated credential subject of each app registration to its own environment, so that only an approved job can sign in to production.
4. To release, open **Actions**, choose **Deploy**, then the target and the full merged commit. The approver opens the waiting run, checks the commit and approves.

### Azure DevOps

1. Copy `azure-devops/azure-pipelines.yml` to the repository root and create one pipeline from it. On main, require a pull request with this pipeline as **Build validation**. The starter expects a branch called main.
2. Create the environments **development** and **production**. On production open **Approvals and checks** and add an approver. Do not let approvers approve their own runs where a second person exists.
3. Create the service connections **powerbi-development** and **powerbi-production** with workload identity federation. On the production connection add the same approval and a branch control check for main, and permit only this pipeline. This matters because the sign-in belongs to the connection, not to the environment. If the connection names an Azure subscription, its identity also needs Reader there.
4. Create the variable groups **powerbi-development** and **powerbi-production**, each with WORKSPACE_ID.
5. To release, run the pipeline from main with the target and the full merged commit. The approver checks the commit and approves.

### What the starter does and does not do

- The build stops on a removed or renamed table, column, measure, relationship, role, row filter or page unless it is listed in `approved-removals.txt`. It also stops on a report that points to a missing model, a cache or PBIX file, a likely password, a copied item ID, a merge conflict marker, or a setting that is missing, unused or equal for both targets. It stops on a report bound by connection unless a find_replace entry matches its model ID and has no item_type, item_name, file_path or is_regex. Reports that share one model across targets need another route. It cannot judge numbers, layout or a changed filter expression.
- A production run stops before sign-in unless the platform confirms a required approver. A refused or unclear answer also stops it. This script is a second check. The platform settings above are the real lock, because anyone who can change the pipeline can change the script.
- Deployment adds and updates models and reports. It never deletes. Remove leftovers by hand after separate approval.
- It does not deploy databases, dataflows, gateways, permissions or schedules. Those stay on the checklist.
- To go back, release the earlier merged commit. Items added since then stay until removed by hand. Then revert the change through a pull request, listing what the revert removes. This restores definitions, never data. A first release has no earlier version, so keep the audience out until the checks pass.

## First-release checklist

Write a name in place of each role. The guide prepares the exact change and checks the result. The person who holds the permission makes the change. Any line without a name blocks the release. For a later release, check the lines that changed and always the app, refresh and reference-result lines.

| Setting | Person | Guide | Done when |
| --- | --- | --- | --- |
| Views, tables and procedures exist in production | Database owner | `sql-server` or `cloud-data` | Objects match the reviewed script |
| Gateway maps the production source | Gateway administrator | `platform-administration` | Connection test succeeds |
| Source credentials are set on the model | Model owner, after choosing Take over if a pipeline created it | `platform-administration` | One manual refresh succeeds |
| Members are assigned to RLS and OLS roles | Data owner approves, model owner or workspace administrator assigns | `access-governance` | Allowed and refused test users behave as designed |
| Refresh schedule and failure alerts are set | Model owner | `platform-administration` | A scheduled run succeeds and the alert reaches someone |
| Reference result and load time are repeated | Developer | `reconciliation`, `performance` | Both meet the agreed targets in production |
| App is updated and new content is visible to the right audiences, if an app is used | App owner | `release-readiness` | A test reader sees the new version inside the app |
| Audience has app or viewer access | Workspace administrator | `access-governance` | A test reader can open it and an outsider cannot |
| Documents name this release | Developer | `documentation` | Links work for the audience |
| Support owner accepts | Support owner | `platform-administration` | They know the alert route, source contacts and the way back |

## Reuse your organization's template

Record the template's location, version and owner in the private [organization profile](../templates/organization.md). Use the same file for themes, layouts, model conventions and standard measures. Start a new report from that version. Without a template, continue with the supplied house standard and say that none was provided.

After a release is accepted, ask whether one solution would help other reports. Propose it only when it solved a real need, passed its checks and works without project data. The proposal names the source release, the problem solved, one case where it should not be used, the effect on existing reports and a new template version. The template owner decides. Keep the previous version. Existing reports change only through their own request. Never put a company's template in a public repository.
