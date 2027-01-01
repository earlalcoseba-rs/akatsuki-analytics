# Changes

The kit is available as source and as one plugin file. There is no packaged Windows download at the moment.

## 0.6.0 · 30 December 2026

- **Continue a project:** the team keeps one page, HANDOFF.md, in the project folder and saves it before and after each step. When your usage runs out, a teammate can [pick the project up](docs/handoff.md). `/aa-save-changes` saves it at once. Approvals never carry over.
- **Updates:** add the kit to Claude once from this repository. Merged changes then reach new chats without another download. A file you upload yourself does not update, so remove it first.
- **Plugin:** the kit is now a Claude plugin, because it holds two commands.
- **Start:** one plugin and one command, `/kuchiyose-no-jutsu`. No interview, tool list or connection first. Setup questions come only when you ask to install or connect something. Kit details moved from the README to [About the kit](docs/kit.md).
- **Wording:** the front page and welcome have a light Akatsuki tone. Steps, commands and approval rules stay plain.
- **Front page:** a banner and a download button in black, red and white. The artwork is original.
- **Name:** the project, repository, Windows package and Rust helper are now called Akatsuki Analytics (`akatsuki-analytics`). Role names and guide IDs stay the same.
- **Coordinator:** looks for the real need behind a request, traces effects from source to reader, sorts extras into needed, separate or small, and proposes linked sub-tickets.
- **Approvals:** each request opens with whether it can be undone and who it affects.
- **Tickets:** ranks assigned work, checks whether a report already answers a request, follows up quiet testers and learns from reopened tickets.
- **Guides:** all 16 gained checks against mistakes that raise no error. The less obvious rules are linked in [sources](docs/sources.md).
- **Testing:** the quality analyst tries to break a draft copy, has each failure fixed, then reruns every case.
- **Code:** measures and queries carry comments that explain why, for the next person or AI agent.
- **Setup:** Confluence is a separate choice beside Jira. [IBCS](docs/ibcs.md) reporting is optional.
- **Starter pipeline:** stops on a report that would stay bound to its original published model in production.
- **Release route:** adds the app update and protects stored incremental refresh history.
- **Broken on purpose, then fixed:** the starter check catches more passwords, removed or inactive relationships, copied item IDs and merge conflicts. The Rust helper reads PowerShell text files and Power Query double brackets. Setup explains a damaged profile, an unextracted ZIP and blocked scripts. The coordinator reports hidden instructions and pasted passwords. The DAX guide covers unmatched keys and blanks.
- **Models:** [host onboarding](docs/hosts.md#choose-the-model) says which work needs the strongest one.

Moving from 0.5 needs a fresh review record. See [moving from an earlier version](docs/review.md#keep-the-kit-separate-from-the-work).

## 0.5.0 · 30 December 2026

- Setup asks for the goal before it asks about tools.
- New guides for BI DevOps, platform administration and documentation.
- One route from request to GitHub or Azure DevOps deployment, with starter pipelines.
- Wider governance and report design guides.

## 0.4.0 · 30 December 2026

- Setup in chat resumes from partial answers.
- Reviews are tied to a kit commit and instruction ID.
- Replay checks for testing each host.

## 0.3.0 · 29 December 2026

- Windows setup wizard and optional Rust helper.
