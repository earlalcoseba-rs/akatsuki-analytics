# Run a task and get a clean review

In a private workspace copy [templates/task](../templates/task) into a new folder for the request or run the helper below. Use approved storage for restricted material. The public repository is for the reusable kit. Git ignores **work/** but that alone offers no access protection.

## Keep the kit separate from the work

Use a clean, pinned kit. Copy the full 40-character Git commit of that kit into the private task's **kit-revision.txt** after creation. A clean checkout can supply it with `git rev-parse HEAD`. Check the source and any host copies with the [copy check](hosts.md#check-the-kit). The tracked template contains a placeholder. Fill only the private task copy. **kit.txt** carries the generated instruction ID. **revision.txt** identifies the work being reviewed. A helper-only or scoring change can leave the instruction ID unchanged while the kit commit changes.

Include all three values on manual handoffs. The helper verifies the commit's format and checks the task's instruction ID against the compiled value. It cannot authenticate a supplied commit, inspect a remote assistant or detect changed evidence under a reused ID. Preserve the snapshot and use a new work revision whenever content changes. Unresolved provenance blocks dependent verification.

**Moving from an earlier version.** Preserve the original task and its evidence. To continue under 0.6, create a new task, identify its predecessor, carry over only the authorized source and still-applicable decisions, record the new kit information and use a new work revision. Repeat affected reviews. Never relabel old predictions or copy old PASS rows into the new record.

## First task

1. Save the original request and authorized amendments in **request.md**. Preserve each source ID. Set **author.txt** to an accountable author identifier and **revision.txt** to a version token. Keep a frozen copy of each prior revision.
2. Record G0 intake, risk, scope and permitted mode. Use **capabilities.tsv** for G1. Each active row represents one required operation under one identity in this phase. Exclude inapplicable operations with the reason in the task record. Keep unresolved future dependencies visible in the design. A developer login cannot verify reviewer access.
3. Complete **design.md** as a self-contained specification. Keep one row per active mandatory obligation in **requirements.tsv**. Use stable IDs such as REQ-0001, the current evaluation revision, a source ID, ROOT or the parent requirement ID, and one observable statement. Link a test suite when multiple cases cover one requirement. Preserve the requirement's own lifecycle and change history with the design.
4. Complete the relevant design reviews. Only implement with authority. Keep project lessons and facilitator records outside packets. Keep the approved rules and independent test fixture in **reference.md**. Keep the delivered artifacts and observed evidence in **delivery.md**. Never include passwords, earlier reviewer conclusions or unapproved data.
5. Record reviewer evidence in **reviews.tsv** and dispositions in **gates.tsv**. Resolve each major or critical finding before the affected gate passes. On revision changes archive prior evidence and repeat affected checks. Record applicability of any carried evidence. Reconcile delivery to source before seeking release authority.

All TSVs use UTF-8, a header and literal tabs. Replace every bracketed field. Keep values on a single line. Reference approved external evidence by stable ID. Use a private copy of the relevant organization and project profiles when needed.

## Isolate each assignment

A fresh human reviewer or an isolated assistant receives only [goldfish.txt](../hosts/goldfish.txt), the stage, scope and the inputs below. Inspect every packet for accidental disclosures before transfer. A new role label in the author's conversation cannot establish independence.

| Stage | Supply initially | Only after recording the initial assessment |
| --- | --- | --- |
| GF-01 comprehension | Frozen design | End this review |
| GF-02 critical review | Source and design | End this review |
| GF-03 implementation readiness | Frozen design with scoped assignment, dependencies and tests | End this review |
| GF-04 technical validation | Reference rules, fixtures and test scope | Exact delivery and test evidence |
| GF-05 objective alignment | Original request and authorized amendments | Exact delivery, listed extras and evidence |

For GF-04 and GF-05 save the independent reply as **GF-04-expected.md** or **GF-05-expected.md**. Preserve the first two lines printed after the stage-one instructions exactly. Line one is the work revision. Line two binds the stage, kit commit and instruction ID. The assessment starts on line three. Empty text and placeholders such as TODO are invalid. For a manual packet use the same header and compare it before the reveal. Use the corresponding second packet in the same isolated review session. Do not substitute an author's prediction for reviewer evidence. If isolation is unavailable, retain informal feedback and mark mandatory independent review BLOCKED.

Manual example for the initial reply. Substitute the real values, remove angle brackets and preserve the reviewer’s own assessment. Use GF-05 for the alignment stage.

```text
<work revision>
GF-04 | kit <40-character commit> | instructions <contents of kit.txt>
<independent assessment>
```

For review of the framework document itself, include the identifiers above and send only [architecture.md](architecture.md) and the following assignment in an empty context.

> Perform GF-01 on PBI-ARCH / 0.6 / PUBLIC. Review only. Use only the supplied text. Disclose prior exposure and uncertain isolation. Reconstruct intent, components, authority, handoff, gates, dependencies, open decisions and next permitted action. Cite sections. Identify hidden assumptions and observable consequences. Return findings and PASS, FAIL or BLOCKED based on comprehension alone. Do not edit, browse or implement.

## Optional Rust helper

From the kit root, use the Windows package's executable or build from source with the pinned Rust toolchain and `cargo build --release --locked`. The source build outputs to **target/release/**. Alternatively substitute `cargo run --locked --` for the executable in the commands below.

```powershell
.\akatsuki-analytics.exe demo
.\akatsuki-analytics.exe new BI-123
# Fill in the source, design and evidence as each phase permits.
.\akatsuki-analytics.exe packet BI-123 GF-01
.\akatsuki-analytics.exe packet BI-123 GF-04
# After saving the independent initial assessment
.\akatsuki-analytics.exe packet BI-123 GF-04 --reveal
.\akatsuki-analytics.exe check BI-123
.\akatsuki-analytics.exe check BI-123 --tsv
```

**new** creates a fresh task under **work/** and refuses to overwrite. **packet** prints allowlisted files up to 4 MiB each. Preview locally before sharing. The CLI checks for an expectation file matching the stage, kit and work revision before the second stage. It cannot prove who created it, when it was written or whether fields contain inappropriate material.

**check** audits the full material-change route through G5. It checks headers, missing fields, unique IDs, parent references, normative verb count, revision tokens, recorded statuses and distinct reviewer instance identifiers. The status set is deliberately strict. Use manual gate assessment for smaller routes and planning-only work. A zero exit means the records passed structural checks. Independently inspect the evidence, the accuracy of claims, identity, isolation, content changes and business meaning. G6 always needs separate assessment and a specific grant.

| Exit | Meaning |
| --- | --- |
| 0 | Command succeeded or no structural issues found |
| 1 | Structural issues reported. Read the named file and line. |
| 2 | Command could not complete, for example an invalid task ID or absent required input |

## Offline demonstration

Use [the five synthetic rows](../examples/orders.tsv). A distinct-order matrix and complete drillthrough are both required. Categories A and B each have two orders. The combined total is three because order 101 is shared. Order 103 has two lines. Summing counts gives four. Dropping duplicate order lines breaks drillthrough. These are independent failure modes.

The demo computes a reference in Rust. To compare real engine results, run [the read-only SQL example](../examples/reference.sql) in an approved SQL Server context and [the DAX example](../examples/orders.dax) after importing the TSV into a development model. Test the actual detail page separately. Keep results as unexecuted until observed.
