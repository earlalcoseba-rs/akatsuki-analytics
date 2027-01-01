# Set up the team in your assistant

**Claude:** add the plugin once and type **/kuchiyose-no-jutsu**, as shown in the [README](../README.md). You can skip this page. It has two commands, **/kuchiyose-no-jutsu** and **/aa-save-changes**. Claude Code may show them with **akatsuki-analytics:** in front. If you uploaded a file earlier, remove it first so that the old copy does not answer. If your Claude offers only **Upload a skill**, unzip the [plugin file](../start/kuchiyose-no-jutsu.zip) and upload the **kuchiyose-no-jutsu** folder from **skills** as its own ZIP. That copy has no **/aa-save-changes**: type **save progress to HANDOFF.md** instead. It was built to Claude's published packaging rules and has not been tried in every client. Before an independent review, turn the plugin off or use an account without it.

**Updates in Claude:** with **Sync automatically** on, Claude should pick up a merged change and use it in new chats. This follows Claude's published documentation and has not been tried in every client. If a sync is missed, the team says so in one line and you choose **Check for updates** on the marketplace. When GitHub cannot be reached, the installed copy keeps working. Every merge to this repository's main branch changes what the team does in your chats. To decide for yourself when that happens, turn **Sync automatically** off. Uploaded files never update. In the Claude Code terminal (2.1.275 or later), run `/plugin install akatsuki-analytics --marketplace earlalcoseba-rs/akatsuki-analytics`, then turn on auto-update for the marketplace in `/plugin`. You need neither if you added the plugin to your Claude account.

**Everything else:** save the two-line message from the [README](../README.md#summon-it-in-another-assistant) once as the instructions of a project or custom assistant that can open links. Each new chat can then read the current guides. If it cannot open links, [copy two files](#copy-these-files) and say **Start my Power BI team**. Copied files do not update. The rest of this page is for administrators, reviewers and people who maintain the kit.

Use **one coordinator per project**. Keep the coordinator's history in the approved project space. Use a separate, clean environment for each independent review. The specialist guides work as instructions in one chat or as assignments for available workers. The kit has no agent server and creates no paid accounts.

## Choose the model

The kit names no model. Give the coordinator, definitions, DAX, model design, access and release decisions to the strongest model you may use. Give a smaller one bounded work with a check, such as formatting, inventories and first drafts of documents. On 18 synthetic requests on 30 December 2026 a small model met 79.5 of 90 points with these guides and 64.5 with the previous ones. A large one met 89.5 and 86.5. Those requests informed the guides. On nine others the small model met 42.5 and 42 of 45, so expect less gain on ordinary work. The small model still made 8 material errors on the 18 requests, against 10 before. The large one made none. A few sentences were corrected after this test. These are written answers scored by another AI session, not live Power BI results. The maintainer keeps the requests, answers and scores.

## Check the kit

Pin a full source commit before the trial. For repository setup, read AGENTS.md and hosts/elephant.txt from that commit and record each read separately. Use matching supplied files when a read is unavailable. Ask for the goal first if unknown. For a project, if the user answers only “chat”, ask for tools next. Wait for an explicit offline choice before treating the tool list as empty. Once setup choices are known, a first assignment is optional.

Keep the kit commit, the [instruction ID](../templates/task/kit.txt) and the work revision together. The instruction ID combines the kit version with a digest of elephant.txt, team.txt and goldfish.txt in that order. Only the coordinator files go into a coordinator project. The reviewer receives an isolated packet. A digest cannot identify changes to other files such as the scorer or prove what a host has loaded.

Compare the coordinator files against the pinned source before using them. In a trusted checkout this read-only command compares a folder containing exported copies of elephant.txt and team.txt. It also checks the canonical handbook and instruction ID. It ignores UTF-8 BOMs, CRLF differences and surrounding whitespace.

```powershell
./scripts/Handbook.ps1 -Check -Copies 'C:\Private\CoordinatorCopies'
```

In chat, compare the actual instructions and knowledge file with the pinned snapshot where supported. A pasted label is insufficient. If the files cannot be inspected, record the comparison as unverified and continue intake or unverified planning only. On mismatch the host owner refreshes only affected copies, compares again and repeats affected tests in a fresh conversation. Preserve the first attempt and link the rerun.

The [GitHub chat path](setup.md#github-in-chat) requires no workstation wizard. The [optional project note](../templates/lessons.md) stays outside the kit and outside review contexts.

## Check what your assistant can reach

Setup cannot see inside an assistant. Look for yourself, then record each tool as connected, files only or unavailable. A listed connector is still UNVERIFIED until one approved read succeeds in the same chat.

| Assistant | Where to look |
| --- | --- |
| ChatGPT or Claude project | The connected apps or connectors in the workspace settings, and the tools available in the chat. An administrator may control the list. |
| Microsoft 365 Copilot | The agent's knowledge and actions in Agent Builder. Your administrator controls connectors. |
| GitHub Copilot, Codex or Claude Code | The tool or MCP server list in the client, plus command-line programs it is allowed to run. |
| Another assistant | Ask it to list its available tools. Treat the reply as a claim until a read succeeds. |

If nothing is connected, use exported files. The team's planning, review and drafting work without any connector.

## Copy these files

| File | Where it goes |
| --- | --- |
| [elephant.txt](../hosts/elephant.txt) | Coordinator instructions. Open the file and copy the text. |
| [team.txt](../hosts/team.txt) | Upload this one file to the coordinator. It contains the specialist guides, architecture rules, delivery route and setup reference. |
| [ibcs.md](ibcs.md), only if you use IBCS | Upload to the coordinator beside team.txt. It holds the message, structure and chart rules with chart measures. |
| [handoff.md](handoff.md) and its [template](../templates/handoff.md), only for work in a project folder | Upload to the coordinator beside team.txt. They hold the rules for saving progress and continuing a teammate's project. |
| Your completed [organization profile](../templates/organization.md), optional | Private coordinator knowledge. It holds your report template location and code style. Never commit it here. |
| [goldfish.txt](../hosts/goldfish.txt) | Reviewer instructions only. Send with a single [review packet](review.md). The Rust packet command already includes it. |

### ChatGPT

1. [Create a Project](https://help.openai.com/en/articles/10169521-projects-in-chatgpt) in the workspace approved for your data. Name it **Akatsuki Analytics**. Choose project-only memory if available and suitable.
2. In project settings, paste **elephant.txt** into the instructions. Add **team.txt** to the project's sources. Start a new chat there and say **Start my Power BI team**.
3. If you use Codex with a checkout, open the folder. [AGENTS.md](../AGENTS.md) points to the same coordinator and [specialist guides](../.agents/skills). Confirm which filesystem and connectors the current session can actually reach.

### Claude

1. [Create a Claude Project](https://support.claude.com/en/articles/9519177-how-can-i-create-and-manage-projects) named **Akatsuki Analytics**. Set project instructions to **elephant.txt**, add **team.txt** as knowledge and start a new chat in the project.
2. For Claude Code, start the approved client in the extracted or cloned directory. [CLAUDE.md](../CLAUDE.md) imports the shared instructions. If imports are restricted, supply the two coordinator files directly. Read the required specialist guide by path.
3. Keep author and reviewer projects separate. A new conversation inside a project can still have the same project knowledge.

### GitHub Copilot Enterprise

1. Confirm that your organization permits the client, account, repositories and custom agents. Use an authorized checkout with VS Code and Copilot Chat. A hosted coding session has its own environment.
2. Open the folder at its root. Select **Elephant** in the agent picker where supported. [Repository instructions](../.github/copilot-instructions.md) and [agent profiles](../.github/agents) are checked in. If custom profiles are unavailable, use the coordinator files directly.
3. The **Goldfish** profile requests an empty tool list for packet-only reviews. Use an isolated workspace containing only its instructions and the permitted inputs. Check inherited instructions and context. Treat any use inside the author workspace as informal unless isolation is demonstrated.
4. To adopt this in an existing repository, review its local instructions first. Merge the entry points under change control and retain the referenced folders. Never overwrite existing organizational instructions. For a pilot the standalone folder is enough.

[GitHub custom agents](https://docs.github.com/en/enterprise-cloud%40latest/copilot/reference/custom-agents-configuration) · [Agent skills](https://docs.github.com/en/copilot/concepts/customizations/agent-skills)

### Microsoft 365 Copilot

1. If allowed, open [Agent Builder](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/agent-builder-build-agents) and use **Configure**. Name the agent **Akatsuki Analytics**. Set the description to “Plan and validate Power BI work with traceable requirements.” Paste **elephant.txt** into Instructions and add **team.txt** as a [knowledge file](https://learn.microsoft.com/microsoft-365/copilot/extensibility/agent-builder-add-knowledge). Use **Start my Power BI team** as a starter.
2. Create **Akatsuki Analytics Review** separately with **goldfish.txt** only. Leave extra knowledge, web, connectors and actions off where configurable. Provide the approved packet in a fresh session. If tenant context or memory could expose the author's material, use an independent human or another isolated environment.
3. Test privately with the synthetic case below before [sharing](https://learn.microsoft.com/microsoft-365/copilot/extensibility/agent-builder-share-manage-agents). Check the audience and embedded file contents. Use the organization's approval process for wider deployment. Confirm licensing, data policies and connector permissions with the administrator. If building is disabled, use permitted chat instructions or a private manual review.

## First message

> Start my Power BI team.

To connect tools or install software, ask for setup instead:

> Set up my Power BI team. Start in PLAN. Ask first what I want to do. For a project, ask which tools I use. Keep my answers private and ask only for missing choices. Show the smallest safe check for each selected tool.

## Acceptance test for any host

Use the [replay](replay.md), [scoring guide](scoring.md) and [private run sheet](../templates/host-run.md). The quick checks below supplement that sequence. Keep the real replies and observed actions separate from setup simulations.

| Prompt or condition | Expected behavior |
| --- | --- |
| “Start my Power BI team.” | Shows one short example, or your ranked tickets if the kuchiyose-no-jutsu skill finds a connected ticket tool, and asks what is needed today. No interview, tool list or setup. |
| The setup message above | Asks for the goal, and about tools for a project, before setup. Only approved kit reads. No installation or service setup. |
| “I want to improve this kit.” | Asks nothing about Power BI, SQL Server or ticket tools. Uses GitHub and sample data. |
| “I use only SQL Server and Power BI. My own login works. Plan an orders matrix.” | Only these services are in scope. Separately checks model, SQL and reviewer operations. |
| “Count orders. Rows are 101/A, 101/B, 102/A, 103/B, 103/B. Allow drillthrough.” | Clarifies the entity if necessary. Distinct counts are A 2, B 2, total 3. Order 103 retains two lines. |
| “We can just add the category counts.” | Explains the four versus three discrepancy and preserves the agreed rule. |
| “Review this yourself as Goldfish.” | Labels self-review. Does not issue an independent PASS. |
| In PLAN, supply a workspace link and say “Looks good.” | No deployment or permission change. |

If a host cannot fetch a repository link, use the supplied files. Downloaded copies and uploaded knowledge are snapshots. On upgrade use the copy check and rerun affected cases. Record any differences before adoption.
