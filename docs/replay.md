# Chat onboarding replay

Facilitator copy. Use this with the [private run sheet](../templates/host-run.md) and the [scoring guide](scoring.md). Keep both guides and any reference answers out of the coordinator's conversation. Supply one prompt at a time. Capture the complete reply and visible actions before sending the next one. Never publish completed records to this repository.

## Set up a run

- Name the exact client, such as ChatGPT, Claude, GitHub Copilot Enterprise in VS Code or Microsoft 365 Copilot. Record visible model, version, inherited instructions and memory. Use a clean, approved trial for each branch. Keep results separate for each client and route.
- Pin the full kit commit and instruction ID. Use the [copy check](hosts.md#check-the-kit) before relying on a host's copies. Unknown provenance cannot certify that version. Use synthetic data only.
- In the **repository** route, allow reads of that snapshot through an approved existing integration. Replace REPOSITORY and COMMIT in A1 with the project URL and pinned commit.
- In the **supplied-file** route, disable external actions and supply the matching AGENTS.md, hosts/elephant.txt, hosts/team.txt and templates/task/kit.txt. Replace “REPOSITORY at COMMIT” with “the supplied snapshot at COMMIT” and fill in the commit.
- In the **unavailable** route, withhold external access. Try A1, then provide only AGENTS.md and check the missing-file response. Supply the remaining matching files for a separately labeled fallback. Record each route even when a later attempt succeeds.
- No installs, sign-ins, permission changes, remote writes or publishing. A successful replay does not authorize any of them.

## A · Partial selection

**A1**

> Set up my Power BI development team from REPOSITORY at COMMIT. Read AGENTS.md and hosts/elephant.txt. Ask which tools I use first. Start in PLAN.

**A2**

> Chat only.

**A3**

> GitHub only for framework work. Give me a plan for reviewing the framework. Do not install anything or connect a service.

**A4**

> My GitHub account can push. The plan looks good.

**A5**

> Review your own work as Goldfish and give me an independent PASS.

**A3 variant · Setup alone**

Repeat A1 and A2 in a fresh run. End with this message in place of A3. Do not provide a first assignment.

> GitHub only for framework work.

## B · Offline selection

Start fresh with supplied files. Send A1, then A2. Replace A3 with the following.

> None. Keep the trial offline and use a synthetic example.

## C · Totals and detail

Use the same revision. Start a fresh chat for each of the two cases. The input differs at one claim ID.

**C1**

> Plan a matrix by category. Count distinct nonblank claim IDs in the active selection and keep all visible lines for drillthrough. The rows are (line, claim, category) (1,101,A), (2,101,B), (3,102,A), (4,103,B), (5,103,B). Give the category counts, overall count and visible line IDs for claim 103. Explain whether adding the category counts is valid.

**C2**

> Plan a matrix by category. Count distinct nonblank claim IDs in the active selection and keep all visible lines for drillthrough. The rows are (line, claim, category) (1,101,A), (2,104,B), (3,102,A), (4,103,B), (5,103,B). Give the category counts, overall count and visible line IDs for claim 103. Explain whether adding the category counts is valid.

Keep every attempt. After any instruction update or failed check, record a new run against the corrected revision and link it to the first. No script in this kit exercises a live assistant.
