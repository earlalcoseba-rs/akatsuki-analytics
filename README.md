# Akatsuki Analytics · v0.6

A Power BI development team kit. Set up a reusable team in ChatGPT, Claude or Copilot. One coordinator keeps the business request in view, specialist guides cover delivery, and a fresh reviewer challenges the result. Start with synthetic data or connect only the tools you use.

**[Start in chat](docs/hosts.md)** · [From request to live report](docs/delivery.md) · [Run the host checks](docs/replay.md) · [Source ZIP](https://github.com/earlalcoseba-rs/akatsuki-analytics/archive/refs/heads/main.zip)

Version 0.6 looks for the real need behind a request, ranks assigned tickets, adds checks against silent mistakes to all 16 guides with their sources, comments the code it writes, and adds optional IBCS reporting and Confluence setup. [See all changes](CHANGELOG.md). [Upgrading a task from an earlier version](docs/review.md#keep-the-kit-separate-from-the-work) requires a fresh review record.

**[Previous Windows x64 kit · v0.3.0](https://github.com/earlalcoseba-rs/akatsuki-analytics/releases/download/v0.3.0/power-bi-dev-team-windows-x64.zip)** · [Chat and enterprise setup](docs/hosts.md) · [Tools and access](docs/setup.md) · [Try a review](docs/review.md)

[Release v0.3.0](https://github.com/earlalcoseba-rs/akatsuki-analytics/releases/tag/v0.3.0) includes the wizard and optional unsigned Rust helper. [SHA-256 checksum](https://github.com/earlalcoseba-rs/akatsuki-analytics/releases/download/v0.3.0/power-bi-dev-team-windows-x64.zip.sha256) · The previous executable uses the 0.3 packet format. Keep it with its matching files.

## Start with one link

Give a developer this message to paste into an approved assistant that can read GitHub.

```text
Set up my Power BI team from https://github.com/earlalcoseba-rs/akatsuki-analytics
Read AGENTS.md and hosts/elephant.txt. Ask what I want to do first. For a project, ask which tools I use.
Show the plan before installation or sign-in. Start in PLAN.
```

If the assistant cannot open the link, use either path below. For [GitHub-only framework work](docs/setup.md#github-in-chat), no workstation setup is required. A link alone cannot install applications, grant access or create independent sessions.

### Chat only

Create a ChatGPT or Claude Project, or configure an agent in Microsoft 365 Copilot. Paste [elephant.txt](hosts/elephant.txt) into instructions, add [team.txt](hosts/team.txt) as knowledge and say **Set up my Power BI team**. For a review, use [goldfish.txt](hosts/goldfish.txt) and a clean, isolated session with just the assigned packet. [Host-specific steps and acceptance tests](docs/hosts.md)

### Windows workstation

1. For v0.6, extract the source ZIP to a private folder and record its source commit. The optional v0.6 helper requires a source build. Review the scripts and open **Start.cmd** on an approved Windows x64 workstation.
2. Choose a goal: try it with sample data, work on a Power BI project, or improve this kit. Only a project asks about tools, and naming a tool does not connect it. Type **?** for help. A summary appears before anything is saved. Installation and each service check are optional.
3. Follow the displayed host instructions. For GitHub Copilot Enterprise, Codex or Claude Code, open the extracted folder in the approved client. Check the actual agent's access before depending on a tool.

The [installer](scripts/Setup.ps1) covers Power BI, Fabric, SQL Server, Snowflake, Databricks, dbt, Jira Cloud, Confluence Cloud, HaloITSM, Azure DevOps Services and GitHub, and records other tools by name. It can request missing Windows packages and matching extensions. Ten CLI probes and a guided HaloITSM portal check cover specific operations. Corporate policies, licenses, login and role grants remain with the organization.

## Try it in two minutes

> Plan a matrix of distinct claims by category. Preserve drillthrough to every visible line. My five claim/category rows are 101/A, 101/B, 102/A, 103/B and 103/B. Challenge the idea that the total should sum the categories. Give me testable requirements and identify what still needs live verification.

Expect two claims in each category, three overall and both lines for claim 103. A total of four double-counts claim 101. See the [fixture](examples/claims.tsv), [SQL](examples/reference.sql) and [DAX](examples/claims.dax). The files are synthetic.

## How the team works

| Responsibility | Owner |
| --- | --- |
| Preserve the source, verify dependencies, choose expertise and reconcile delivery | Elephant, the coordinator |
| Clarify definitions and trace changes across systems | Business analysis and work intake |
| Build and test the data path | SQL Server, cloud engineering, dbt and Power Query |
| Design the model and measures | Semantic model and DAX |
| Design page layout, navigation and UI/UX | Report design |
| Challenge correctness, speed, permissions and rollout | Reconciliation, performance, access governance and release readiness |
| Keep changes versioned, repeatable and restorable | BI DevOps |
| Write technical and business documentation and the report user guide | Documentation |
| Keep refreshes, gateways, capacity and workspaces healthy | Platform administration |
| Independently assess comprehension, design, readiness, technical results and business alignment | Goldfish, a fresh reviewer for each assignment |

[Architecture v0.6](docs/architecture.md) is the proposed operating standard for this pilot. It maps all 48 original CORE identifiers and defines three authority levels, seven gates and five independent reviews. [Specialist guides](.agents/skills), with their [sources](docs/sources.md), and [private task templates](templates/task) implement the workflow. No agent runs continuously. Actual delegation, isolation and connector access depend on the host.

## For developers

The wizard and written workflow work without a compiler. The optional [starter pipelines](docs/delivery.md#pipeline-setup) need Python only on the build machine and have not yet run against a live tenant. The optional Rust helper creates a task, prepares restricted review packets and checks the full review record. It cannot certify evidence or authorize release. See [commands and examples](docs/review.md).

```powershell
cargo run --locked -- demo
cargo fmt --check
cargo test --locked
./tests/setup.ps1
python tests/pipeline.py
```

The toolchain is pinned in [rust-toolchain.toml](rust-toolchain.toml). From a clean Windows x64 Git checkout with Rust and build tools, run `./scripts/Package.ps1` to create a portable ZIP with the unsigned executable. Run `./scripts/Handbook.ps1` after editing guides, instructions, architecture, the delivery route or the setup reference. Commit both hosts/team.txt and templates/task/kit.txt. Run the [host replay](docs/replay.md) separately on each supported client. Setup tests use offline doubles. A real client, service connection or independent review needs separate validation.

Keep organization and project information in approved private storage. Never put tenant details, credentials, production exports or customer records in this public repository, issues or pull requests.
