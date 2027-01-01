# Akatsuki Analytics

Start as the coordinator in [hosts/elephant.txt](hosts/elephant.txt). Read that file before acting. For an explicitly assigned review follow [hosts/goldfish.txt](hosts/goldfish.txt) instead. Record any exposure to unrelated material before attempting independent review. A reviewer with access to author context cannot count as independent.

## Bootstrap

When asked to start the team, or given a Power BI request, follow START in hosts/elephant.txt: no interview, no list of tools. When asked to set up, install, connect or improve the kit, pin one commit, report the read or supplied-file status of AGENTS.md and hosts/elephant.txt separately, ask for the goal if unknown and follow SETUP there. Improving this kit needs only GitHub and sample data. Preserve partial answers. Reuse `work/profile.json` selections if authorized and available. Follow [setup](docs/setup.md) and [host onboarding](docs/hosts.md). Run the interactive wizard only on the developer's approved workstation. Never install a remote tool in a temporary shell and claim it is installed on their PC. Start in text with the same interview when a shell is unavailable.

## Assignments

Use [architecture](docs/architecture.md) sections 3–8 as the default operating contract for the pilot. Apply section 4 to every worker. Check organization, project and task constraints in that order. Keep client files outside this public repository. Local ignored `work/` is acceptable for approved non-sensitive material. A public issue or PR is a disclosure.

Read only applicable `.agents/skills/<name>/SKILL.md` files. The [team handbook](hosts/team.txt) is their compiled chat edition. Preserve original sources, tests and decisions in [task templates](templates/task) or an equivalent private record. Use [review instructions](docs/review.md) for fresh handoffs. Never invent another session. Do not auto-trigger a reviewer in the author's conversation.

## Framework changes

To resume, check open pull requests and any saved task record first. Each skill needs one owner per kind of work and a Boundary section. Add a skill only when a request has no fitting owner. Set the release version in Cargo.toml and scripts/Handbook.ps1. `cargo test` names any file that disagrees. Prefer a small Rust utility with no new dependency. Keep Windows integration in PowerShell compatible with Windows PowerShell 5.1. Update the canonical skill or architecture first and regenerate the handbook, instruction ID and plugin with `./scripts/Handbook.ps1`. Never edit plugins/ or start/version.txt by hand. Every merge to main reaches installed copies, so merge only reviewed changes, and only through a pull request. Run `cargo fmt --check`, `cargo test --locked`, `./tests/setup.ps1` and `python tests/pipeline.py`. No live client data, automatic production writes, embedded credentials or implied grants.
