# Workstation and service setup

Use an approved Windows x64 workstation. From a reviewed, extracted copy run **Start.cmd**. Press Enter at each question for an offline introduction with sample data. No compiler is required for the interview. macOS, Linux and locked-down workstations can use the [chat setup](hosts.md), official clients below and a separate approved Windows environment for Desktop work.

## GitHub in chat

A GitHub repository is a source, independent of the choice of assistant. This route needs no installer or VS Code. In the wizard it is the goal **Improve this kit**.

1. Use the named repository and approved revision. Resolve a branch to one full commit when possible. With existing authorized access, read AGENTS.md and hosts/elephant.txt at that commit. Report each result separately. An account that can push grants the assistant no write authority.
2. If a read is unavailable, use a matching supplied copy and name that route. Keep a missing or unverified file visible. Continue intake without claiming a verified setup. Never open a new connection just because GitHub was selected.
3. For GitHub-only framework work, plan only the requested repository task. Separate the human's sign-in and permissions from the assistant's observed operations. Reuse an existing scoped grant for changes. Without one, stay read-only.

For example, after “chat only” and “GitHub only for framework work”, keep both answers. Report the two read outcomes, then name the smallest allowed check for that repository. Do not offer workstation installation or unrelated services.

## What the launcher changes

1. Answer two questions, or up to seven for a project. Type **?** at any of them for help.

| Goal | Questions | What setup may install or connect |
| --- | --- | --- |
| Try with sample data | Where you will talk to the team | No data tools. Only VS Code and its assistant extension if you chose Copilot or Codex |
| Work on a Power BI project | Also tools, which of them to connect, environments and VS Code | Only the tools you choose to connect |
| Improve this kit | Where you will talk to the team | Same as the first goal. GitHub is recorded for use. |

Naming a tool does not connect it. Leave a tool unconnected to work from exported files. For a tool missing from the list choose **Another tool** and type its name. Tools marked “found on this PC” are only a hint.

2. Read the summary: your choices, what setup will look for, what it will not do, where it saves and the next step. Confirm to save it to **work/profile.json** in this copy. Declining changes nothing. Later runs show the saved choices and let you continue or change them. Keep the file in a private, writable location.
3. Review the local inventory. Type **INSTALL** to request only the listed missing packages, extensions and Azure DevOps CLI extension. No automatic upgrades or blanket license acceptance. WinGet, VS Code and provider prompts remain interactive. Check publishers before consenting. The setup does not start or authorize an MCP server.
4. Follow the optional access walk-through for the tools you chose to connect. Setup ends with six facts: tools, environments, integrations, permitted, verified and unverified. Each service can be skipped. Use an approved development target, verify the active account first and sign in through the provider. Interactive login can update the vendor's local account cache. The kit stores no credentials or probe responses. Provider logs and histories remain subject to their own settings.
5. Open your [assistant](hosts.md) separately and give it the non-sensitive tool selection. Fill the task capability record for each required identity. The wizard cannot see or grant the permissions of a remote agent.

### Selected services

All checks below are optional. Unverified services stay out of dependent work. No probe attempts a write to a remote business resource. Sign-in, CLI diagnostics and warehouse queries can use network resources or incur charges. Get approval for the target and compute first.

| Selection | Installation and sign-in | What the check covers |
| --- | --- | --- |
| Power BI | Power BI Desktop, DAX Studio, Azure CLI. Use Desktop sign-in and the intended Entra tenant for CLI. | [GET group](https://learn.microsoft.com/en-us/rest/api/power-bi/groups/get-group) for one workspace GUID. A local-only developer can skip this. Verify model read, Build, refresh and publish separately as applicable. |
| Fabric | Azure CLI. Sign in with the account for the selected workspace. | [GET workspace](https://learn.microsoft.com/en-us/rest/api/fabric/core/workspaces/get-workspace). Check capacity, item and endpoint operations separately. |
| SQL Server | [sqlcmd](https://learn.microsoft.com/en-us/sql/tools/sqlcmd/sqlcmd-download-install), integrated authentication, approved server and database. | A constant SELECT tests a database session. It says nothing about table, procedure or write permissions. Use an approved client for other authentication methods or complex names. |
| Snowflake | Snowflake CLI. Create a named SSO profile via [snow connection add](https://docs.snowflake.com/en/developer-guide/snowflake-cli/command-reference/connection-commands/add-connection) with approved authentication. | [Connection test](https://docs.snowflake.com/en/developer-guide/snowflake-cli/command-reference/connection-commands/test-connection). Confirm the role, warehouse and required object separately. |
| Databricks | Databricks CLI. Use [interactive OAuth](https://docs.databricks.com/aws/en/dev-tools/cli/authentication) with the approved workspace and profile. | `databricks current-user me` tests the workspace identity endpoint. Compute and Unity Catalog grants require their own checks. |
| dbt | [dbt CLI](https://docs.getdbt.com/docs/local/install-dbt). Use the project's compatible adapter, developer profile and target. Keep existing locked versions if required. | [dbt debug](https://docs.getdbt.com/reference/commands/debug) in a trusted project. Can write local logs and run a connection test. No build or model test. |
| Jira Cloud | Atlassian CLI. [Browser login](https://developer.atlassian.com/cloud/acli/reference/commands/jira-auth-login/) for the intended site. | [One test issue summary](https://developer.atlassian.com/cloud/acli/reference/commands/jira-workitem-view/). No edit, transition or comment. Use the approved client for Data Center. |
| Confluence Cloud | Atlassian CLI. [Browser login](https://developer.atlassian.com/cloud/acli/reference/commands/confluence-auth/), separate from Jira. | [One test page](https://developer.atlassian.com/cloud/acli/reference/commands/confluence-page/) by its number. No edit or comment. If either fails, update the CLI. Use the approved client for Data Center. |
| HaloITSM | Open the organization's portal and use its sign-in flow. No generic API client or tenant URL is assumed. | Human confirmation of an approved test ticket only. If an agent needs access, ask the integration owner for a scoped approved connector and verify its own read. |
| Azure DevOps Services | Git, Azure CLI and the [Azure DevOps extension](https://learn.microsoft.com/en-us/azure/devops/cli/). Use Entra sign-in and an organization slug plus a project GUID or simple name. | Project metadata only. Test repository reads, boards and pipeline rights separately. Use the organization's own client for Azure DevOps Server. |
| GitHub | Git. No sign-in is started. | Branch names of one repository you type, with sign-in prompts turned off. Success on a public repository proves no account access. Check writes separately. |
| Another tool | None. The name is recorded. | None. Use the vendor's approved client and record the result yourself. |

For multiple tenants, sign in separately with the approved tenant and skip repeated login prompts. The [Azure REST client](https://learn.microsoft.com/en-us/cli/azure/reference-index#az-rest) uses the active credential. Power BI and Fabric probes target the commercial cloud. If delegated scopes, consent or tenant policy block the CLI, use an approved method for the same operation and record its scope. Never broaden privileges merely to pass setup.

## Reconfigure or repair

Run from PowerShell in the kit directory. Use a quoted, comma-separated list. The script also accepts selection numbers, **all** and **none**.

```powershell
# Preview without saving or installing
.\scripts\Setup.ps1 -Mode Plan -Tools 'PowerBI,SQLServer' -Assistant ChatGPT
# Use two tools but connect only one. An omitted -Connect means all of them.
.\scripts\Setup.ps1 -Mode Plan -Tools 'PowerBI,SQLServer' -Connect SQLServer -Environments Development
# Set up to improve this kit
.\scripts\Setup.ps1 -Mode Configure -Goal Kit -Assistant ClaudeCode
# Save just these preferences without running installers or sign-in
.\scripts\Setup.ps1 -Mode Configure -Tools 'PowerBI,SQLServer' -Assistant Claude
# Inspect current selections and local installation
.\scripts\Setup.ps1 -Mode Check
# Ask again, preserving existing tasks
.\scripts\Setup.ps1 -Mode Reset
# Retry a single service with confirmation
.\scripts\Connect.ps1 -Service PowerBI
```

- **Profile from 0.3 or 0.4** — It still works and is not rewritten until you change it. Version 0.4 cannot read a changed profile. After going back, run its Reset mode.
- **Installation blocked** — Use your managed software catalog or request approval. [WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/) and [VS Code CLI](https://code.visualstudio.com/docs/configure/command-line) may be unavailable on managed machines. Keep script execution policies intact.
- **Detection incomplete** — Reopen the terminal after installation so PATH is current. Inspect the actual app and version in its client. The inventory uses executable names, common locations and extension IDs. It may miss custom installations. Installer success does not prove compatibility.
- **Access incomplete** — Record the failed operation and ask the service owner for the minimum necessary access. Run unrelated tasks offline. A nonzero probe exit is inconclusive about the underlying cause.
- **Removing the kit** — Preserve authorized work in approved storage before removing the folder. Uninstall selected software separately if appropriate. Sign out using each vendor client. Removing the kit leaves vendor accounts and apps unchanged.
