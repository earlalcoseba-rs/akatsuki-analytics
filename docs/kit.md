# About the kit

For maintainers, reviewers and anyone who wants the detail. To use the team, the [README](../README.md) is enough.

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

[Architecture v0.6](architecture.md) is the proposed operating standard for this pilot. It maps all 48 original CORE identifiers and defines three authority levels, seven gates and five independent reviews. [Specialist guides](../.agents/skills), with their [sources](sources.md), and [private task templates](../templates/task) implement the workflow. No agent runs continuously. Actual delegation, isolation and connector access depend on the host.

## Build and test

The wizard and written workflow work without a compiler. The optional [starter pipelines](delivery.md#pipeline-setup) need Python only on the build machine and have not yet run against a live tenant. The optional Rust helper creates a task, prepares restricted review packets and checks the full review record. It cannot certify evidence or authorize release. See [commands and examples](review.md).

```powershell
cargo run --locked -- demo
cargo fmt --check
cargo test --locked
./tests/setup.ps1
python tests/pipeline.py
```

The toolchain is pinned in [rust-toolchain.toml](../rust-toolchain.toml). From a clean Windows x64 Git checkout with Rust and build tools, run `./scripts/Package.ps1` to create a portable ZIP with the unsigned executable. Run `./scripts/Handbook.ps1` after editing guides, instructions, architecture, the delivery route, the setup reference, [start/SKILL.md](../start/SKILL.md), the [commands](../start/commands) or any file the plugin contains. Commit everything it writes: hosts/team.txt, templates/task/kit.txt and the plugin in [plugins](../plugins/akatsuki-analytics), start/kuchiyose-no-jutsu.zip, start/plugin.json, start/version.txt and the version at the top of README.md. It raises the plugin version with every change, because installed copies compare versions. After merging main into your branch, take main's version first with `git checkout origin/main -- start/plugin.json start/version.txt`, then run it again. The checks fail if the plugin is out of date. Run the [host replay](replay.md) separately on each supported client. Setup tests use offline doubles. A real client, service connection or independent review needs separate validation.

## Workstation setup, optional

The Windows wizard helps install and check tools such as Power BI Desktop, DAX Studio and SQL Server clients. The team works without it. For v0.6, extract the [source ZIP](https://github.com/earlalcoseba-rs/akatsuki-analytics/archive/refs/heads/main.zip) and open **Start.cmd**. The optional v0.6 helper requires a source build. See [tools and access](setup.md).
