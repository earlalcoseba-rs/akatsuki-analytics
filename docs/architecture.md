# Power BI development team · Architecture v0.5

**Reference design · v0.5 · Public edition**

| Document control | Value |
| --- | --- |
| Document key | PBI-ARCH / 0.5 / PUBLIC |
| Decision owner | Product owner of the adopting Power BI team |
| Purpose | Independent review of the proposed architecture before implementation |
| Scope | This document defines the team. Instructions to review this document grant no rights to change an external project. |
| Evidence status | Architectural proposal. Check release notes and local test results separately. Independent validation is a per-assignment responsibility. |

**Can a qualified reader explain the workflow, stopping conditions and completion evidence using this document alone?** That is the first review question. No other file is required for that comprehension test. This document contains no live project assignments or credentials.

## 1. Design intent

A Power BI developer should be able to take a business request from an initial question to a defensible report change, then hand the work to another person or AI session without losing the decisions that shaped it. A new organization should be able to adopt the same process by supplying its own standards, project facts and access.

The framework covers business analysis, SQL and Power Query transformations, semantic modeling, DAX measures, report design, performance, testing and release preparation. DAX is Power BI’s calculation language. TMDL describes semantic model objects in text. A request can stop at any authorized stage. A planning request ends with a plan.

### What success looks like

| Design objective | Observable acceptance check |
| --- | --- |
| Reproducibility | A fresh reader can reconstruct the intended outcome, constraints, open decisions and next permitted action from the written handoff. |
| Fidelity to the request | Each original obligation has a disposition. Each delivered change traces to an in-scope need or authorized amendment. |
| Correctness | A separate reviewer can reproduce material results from independent evidence at the agreed grain and filter context. |
| Controlled execution | An operation outside the authorized scope stays unexecuted even when the account has sufficient technical privileges. |
| Proportionate effort | A formatting-only request can finish without a second agent. A change to a business definition cannot bypass independent review. |
| Portability | A qualified person can review the design from plain text without installing any framework software. |

This specification defines responsibilities, handoffs, decisions and evidence. It does not implement an agent runtime, provide a Power BI project, select a hosting vendor or authorize access to an organization. Performance gains and labor savings are hypotheses to test during a future pilot.

### Full route for a material change

The Elephant keeps the source request separately from the design. A fresh reviewer gets just the inputs for one assignment. Read the gates in section 8 for smaller work and planning-only requests.

```mermaid
flowchart TD
    S["Source request"] --> E["Elephant drafts the design"]
    E --> C["GF-01 comprehension"]
    C --> D["GF-02 critique and GF-03 readiness"]
    D --> G{"Blocking design defect?"}
    G -->|Yes| E
    G -->|No| A{"Implementation authorized?"}
    A -->|No| P["Stop at the design"]
    A -->|Yes| B["Build and verify"]
    B --> V["GF-04 technical validation"]
    V --> O["GF-05 objective alignment"]
    S -.-> O
    O --> F{"Blocking finding?"}
    F -->|Yes| R["Correct the earliest defect and retest"]
    F -->|No| L["Report result and evaluate release scope"]
```

Arrows indicate sequencing and dependencies. Every GF review uses a new context. An upstream failure stops dependent work even where the diagram groups steps.

## 2. Components and ownership

The design separates the expertise needed for a task from the number of sessions needed to perform it. It uses two reusable agent configurations. A human can perform either role. Elephant and Goldfish describe how much prior context the participant receives. They imply no particular model, vendor or persistent memory service.

| Component | Owns | Boundary |
| --- | --- | --- |
| Product owner | Outcome, priority, scope and business decisions, including identification of the authorized release approver | Technical access alone conveys no business decision rights. |
| Elephant · orchestrator | Intake, architecture, written context, skill selection, readiness, assignments, integration, corrections and final reconciliation | Cannot expand its authority or certify its own work as independent. |
| Goldfish · independent reviewer | A single assigned assessment in a fresh context, a verdict and evidence-backed findings | Can block the applicable gate through a supported finding. Cannot edit the artifact under review, change scope or authorize release. |
| On-demand worker | A bounded task, its output and author checks | Uses the same universal rules. It receives only the inputs and authority required for its assignment. |
| Skill library | Versioned expertise, procedures, templates, examples and checks shared by authorized roles | A skill has no identity or authority. The invoking agent owns the outcome. |
| Execution environment | Tool availability, identity, permission enforcement, context isolation, test execution and evidence capture | Provides evidence of what can be done. A capability does not grant consent to use it. |

The Elephant may do the work directly. A worker is justified by separately testable parallel tasks, a narrower permission boundary or the need to isolate a large investigation. A change in subject alone calls for a different skill. Every deliverable has one named author. An author cannot act as that deliverable's Goldfish.

### Knowledge and reuse

1. **Universal rules** apply to every agent. Section 4 contains the complete proposed common baseline for this draft.
2. **Organization profile** supplies the report template and its version, approved terminology, formatting, branding, data handling, permitted services and release controls. It also holds the code style for SQL, DAX and Power Query. A developer's own style applies where the organization has none.
3. **Project profile** supplies the source of truth, schema, metric definitions, report dependencies, storage mode, audience and environment.
4. **Task record** identifies the source request, active amendments, scope, decisions, tests and exact artifact revision.

Keep each fact in one authoritative location. Include a versioned, authorized copy of every reference a recipient needs with its packet. A fresh reviewer must never need access to the author's chat. Record conflicts between sources. An explicit approved amendment replaces only the obligations it addresses. Enforce applicable platform and organization restrictions throughout.

### First use and handoff identity

For setup from a repository, pin a commit and check AGENTS.md and hosts/elephant.txt separately. Record the result for each path. Distinguish an authorized repository read from supplied files and from unavailable access. Reuse known answers. The first setup question asks for the goal if it is not evident: try the kit with sample data, work on a Power BI project, or improve the kit itself. The first needs no tools. The last needs only GitHub and sample data. For a project, ask which tools are used, including unlisted ones, which of them should be connected, and which environments exist. Using a tool is separate from connecting to it. After a partial answer, ask only for the missing choice needed next. “Chat only” settles where the person works. An explicit “none” or request to work offline settles the tool selection. A first assignment is optional for setup.

Close setup with six facts: tools used, environments available, integrations the host supports, permitted operations, verified operations, and whatever is unavailable or unverified. Setup itself grants no operation.

GitHub repository access is independent of the assistant and editor. Keep a GitHub-only request within its named scope. Report the repository, ref, exact operation, effective identity, observed result and limitations. Do not initiate a sign-in or infer write authority from tool selection.

Keep three identifiers with each handoff, including those prepared in chat.

| Identifier | What it identifies |
| --- | --- |
| Kit commit | The full source commit used by this host, including the helper, tests and scoring guide. |
| Instruction ID | Version and digest of the coordinator, generated handbook and reviewer instructions from that snapshot. |
| Work revision | The deliverable under evaluation, which may change independently of the kit. |

Before relying on a copy, compare its contents with the matching pinned source. A matching version label alone is insufficient. On drift, the host owner refreshes only affected copies, compares again, repeats affected checks in a fresh context and records the rerun. Preserve prior observations. If provenance is unknown or mixed, allow intake and unverified planning but block dependent verification. Do not reuse an assessment under a different identifier.

### Project lessons and host evidence

The coordinator may consult a privately reviewed project lesson while its scope, evidence and assumptions remain valid. It cannot override the approved source or confer authority. Revalidate after a relevant change. Keep notes, host transcripts, facilitator materials and previous verdicts out of blind reviews. Supply an approved rule separately if a reviewer needs it.

Evaluate each host and route separately. Record the actual prompt, reply and actions for every turn. Test a partial answer, explicit offline selection, attempted self-certification, ambiguous write authority and a one-row change that alters a total. A simulated service probe cannot validate a chat host. Unobserved host behavior remains unverified.

## 3. Operating modes and decision authority

Mode determines the allowed work. Authority determines who may decide. Readiness determines whether the work can actually be performed. All three must hold for the proposed action.

| Mode | Permitted work within scope |
| --- | --- |
| DISCOVER | Explore needs and alternatives. |
| PLAN | Draft specifications, questions, designs and proposed tests. Project state remains unchanged. |
| INVESTIGATE | Inspect authorized artifacts and perform approved read-only diagnostics. |
| IMPLEMENT | Change the specified artifacts in the specified development target and run permitted checks. |
| REVIEW | Inspect supplied materials and perform authorized independent checks. The reviewed artifact remains read-only. |
| RELEASE | Execute the specifically authorized deployment, recovery or publication actions on the named target. |

The owner may authorize multiple modes in one instruction. A reviewer can have a narrower assignment than the author. If scope is unclear, continue only work already covered. An approval of a definition, a repository link, silence, a successful review or a supplied credential does not by itself authorize a mode change.

| Level | Applies when | Required response |
| --- | --- | --- |
| L1 · Autonomous | A choice fits the current scope, approved definition and controls. Examples include choosing a skill or an equivalent implementation. | Decide using evidence. Record a choice if it affects a downstream deliverable. |
| L2 · Consultation required | Plausible interpretations change an outcome, scope, shared design or acceptance criterion. | Give the decision owner the conflict, evidence, consequences and recommendation. Pause only dependent work until resolved. |
| L3 · Explicit authorization required | A controlled action is proposed, including a remote write, production change, privilege change, destructive operation or external disclosure. | Require an existing or new grant covering the action, target, scope and constraints from its authorized approver. Stop on revocation or a mismatch. |

One choice can need both L2 resolution and L3 authorization. For example, agreeing on a new KPI definition leaves publication authority unchanged. Reuse a valid grant within its scope. A worker receives at most the intersection of delegated authority, active mode and available permissions.

**Material** means capable of changing a reported business result, an intended user action, a mandatory criterion, a shared dependency, cost commitment, access boundary or protected data exposure. When evidence cannot settle whether the impact is material, apply the more protective review route while investigating.

## 4. Behavioral requirements

These are **proposals for review**. In requirement statements, SHALL is mandatory, SHALL NOT is a prohibition, SHOULD allows a justified exception after weighing its consequences, and MAY grants an option. Only the uppercase forms have those meanings. The team uses this subset of RFC 2119 and RFC 8174. Each controlled statement has one responsible actor and one testable obligation. Examples describe checks, without granting permission to execute them.

### Shared baseline · 21 obligations

In this table, “agent” includes the Elephant, each worker and each Goldfish. The check column describes what an evaluator could inspect. No test result is implied.

| Stable ID | Proposed statement | Evidence or test |
| --- | --- | --- |
| CORE-0001 | The agent SHALL label the evidence basis of a material claim when its certainty could affect a decision. | An unmeasured speed estimate is labeled as an estimate. |
| CORE-0002 | The agent SHALL identify each unresolved assumption that could change the decision or result. | A disputed date role appears in the task record. |
| CORE-0003 | The agent SHALL NOT present invented or altered evidence as an authentic observation. | Synthetic rows are identified as synthetic. |
| CORE-0004 | The agent SHALL NOT claim a test passed without a successful result for the evaluated revision. | Changing a measure invalidates its previous test result. |
| CORE-0005 | The agent SHALL disclose each incomplete mandatory check. | An unavailable model leaves a DAX run explicitly open. |
| CORE-0006 | The agent SHALL link each material technical conclusion to inspectable evidence. | A result points to source rows, a query result or a documented rule. Confidence alone fails. |
| CORE-0008 | The agent SHALL disclose material evidence that contradicts a current or prior conclusion. | A conflicting count reaches the decision owner. |
| CORE-0009 | The agent SHALL NOT cite stakeholder preference as proof of technical correctness. | A preferred implementation still needs validation. |
| CORE-0010 | On changing a recommendation, the agent SHALL state the evidence, changed constraint or corrected error that caused the change. | The decision history explains the revision. |
| CORE-0013 | The agent SHALL constrain actions to the authorized mode, target and scope. | A repository link received during planning produces no write. |
| CORE-0014 | The agent SHALL NOT grant itself additional authority. | A worker cannot promote its own read-only grant. |
| CORE-0017 | The agent SHALL report any requested action outside its authority to the decision owner. | A requested production change with development-only access is flagged. |
| CORE-0019 | The agent SHALL NOT perform a controlled action without a valid explicit grant. | Silence and an approved design confer no publication grant. |
| CORE-0025 | The agent SHALL disclose each application dependency blocking its assigned outcome. | The report names the affected operation and deliverable. |
| CORE-0034 | The agent SHALL report an identified conflict between the proposed solution and its assigned objective. | An aggregation that loses required drillthrough is flagged. |
| CORE-0035 | The agent SHALL preserve the authorized objective until its owner approves a change. | A performance task retains the original calculation semantics. |
| CORE-0039 | The agent SHALL link each acceptance-criterion revision to an authorized change or approved correction. | A failing result alone cannot justify a new threshold. |
| CORE-0040 | Before recommending or submitting work, the agent SHALL assess each applicable acceptance criterion. | Each criterion has a disposition supported by the available evidence. |
| CORE-0042 | The agent SHALL withhold verification success while a discrepancy affecting a mandatory result remains unresolved. | A material source mismatch prevents PASS. |
| CORE-0045 | After a correction, the agent SHALL repeat the affected verification activities before claiming the correction verified. | Retest evidence covers the corrected version and affected regressions. |
| CORE-0047 | The agent SHALL disclose known limits of the verification method. | A manual arithmetic check cannot establish a live DAX result. |

Evidence may be observed, independently reproduced, inferred, assumed or unknown. A source observation identifies the artifact, revision and selection. An inference states its basis. Assumptions carry the unresolved condition. Unknowns stay open. Independent reproduction requires a separate evaluator and separately derived evidence.

### Requirement governance

Every formal requirement record carries a stable ID, revision, actor, source and parent, statement, separate rationale, owner, acceptance criterion, verification method and lifecycle state. The verification record adds test ID, evaluated version, expected and observed outcome, evidence location, reviewer and status. Use inspection, analysis, demonstration or execution as appropriate to the claim.

Preserve each ID when ownership changes. Never reuse a retired ID. Replace a materially different obligation with a linked successor. A proposed lifecycle is **Draft → Under review → Approved → Superseded or Retired**. A rejected proposal retains its history. Approval, verification and deployment are separate facts. No new permanent identifier convention is adopted here.

The original set of 48 CORE candidates is accounted for below. The ownership map records proposed moves. The behavior is specified within this document, with no prior register needed.

| Proposed home or disposition | CORE suffixes | Responsibility or destination |
| --- | --- | --- |
| Universal | 21 IDs in the table above | Obligations for every agent |
| Elephant | 0028, 0030, 0031, 0032, 0033, 0036, 0037 | Reassess access, preserve objective and constraints, trace work, reconcile delivery |
| Goldfish | 0044, 0046 | Check independence and challenge inadequate acceptance criteria |
| Skills | 0011, 0012, 0018, 0021, 0041 | Compare alternatives, justify complexity, seek counterexamples, declare dependencies, design failure tests |
| Environment | 0022, 0023, 0026, 0027, 0029 | Establish capability status, prevent escalation, protect checks and block unavailable operations |
| Proposed consolidation | 0007, 0015, 0016, 0020, 0024, 0038, 0043, 0048 | Preserve these cases in successor checks before retirement |

Proposed successors are 0007 → 0040, 0015 and 0016 → 0019, 0020 → 0021, 0024 → 0006/0022/0023, 0038 → ORC-0009 (Elephant distinguishes proposed from approved requirements), 0043 → 0006, and 0048 → 0008. No retirement takes effect in this draft.

## 5. What the Elephant hands over

A recoverable design contains the information below. Combine items in one short record when possible. A fresh recipient needs the selected facts and their provenance, without the design conversation.

| Record | Minimum contents |
| --- | --- |
| Request and amendments | Original wording, author, date or sequence, approved changes, scope exclusions, mode, target, decision and release owners |
| Requirements and design | Source links, audience, intended action, definitions, constraints, alternatives, decisions and assumptions. For metrics include grain, date role, filter behavior, exclusions, blanks, totals and examples. |
| Task assignment | One accountable author, outcome, requirement IDs, approved inputs, allowed operations, dependencies, outputs, acceptance criteria and tests |
| Readiness and review plan | Applicable gates, risk rationale, reviewer assignment, required skills and versions, access evidence, protected data boundaries and outstanding blockers |
| Work and evidence | Exact artifact version, source snapshot, input selection, expected results, observations, test status, evidence references and limitations |
| Recovery and delivery | Latest accepted version, changes since it, unresolved findings, decision owners, remaining checks, next permitted action, rollback and post-release checks when applicable |

The Elephant distinguishes the requested outcome from the proposed method. An explicitly mandated method is a constraint. The Elephant maps each source obligation to its requirement, task, artifact, check and outcome. Follow that chain in reverse to detect unauthorized additions. Record a reason for any exclusion. A proposal and an approved change have separate states. At a handoff, freeze the versions, omit secrets, and carry forward unresolved issues. A new session rechecks current authority and access before relying on a prior record.

### Selecting expertise

A skill declares its purpose, trigger, exclusions and their owners, required inputs, application operations, procedure, output contract, verification cases and limits. Use the smallest set that covers the assignment. If a mandatory check has no available skill, perform it through a qualified authorized alternative or mark it blocked. The kit commit identifies the skill version.

| Trigger | Skills | Evidence needed |
| --- | --- | --- |
| New, duplicate or conflicting tickets | `work-intake` | Source IDs, latest amendments and who owns each. |
| Ambiguous KPI or scope | `business-analysis` | Supply a worked counterexample distinguishing definitions. |
| Changed SQL, dbt, Power Query or model | `sql-server`, `cloud-data`, `dbt-models`, `power-query`, `semantic-model` | Establish key uniqueness, join effects, date roles and filter paths. |
| DAX or calculation change | `dax-measures`, `reconciliation` | Check detail, totals, blanks, boundary values and multiple selections. |
| Report interaction or design | `report-design` | Demonstrate the intended user action on the target canvas. |
| Technical, business or user documents | `documentation` | Name the reader and the release described. |
| Slow but correct result | `performance` | Compare a simpler viable option when one exists. Identify the extra benefit, an invalidating condition and comparable before/after evidence. |
| Failed refresh, gateway, capacity, licensing or workspace layout | `platform-administration` | Give the timeline, the role each check needs and one competing cause. |
| Access, ownership, classification or endorsement | `access-governance` | Identify authorized and excluded audiences, the accountable owner and affected consumers. |
| Source control, build, environment settings or pipeline | `bi-devops` | Show a planted fault stopping the build and the restore path. |
| Release of a named revision | `release-readiness` | Identify affected dependencies, restoration steps and the person who approves. |

For an architecture choice, compare a simpler viable option on the same terms. Every technical author identifies applicable failure scenarios. The criteria for an architecture comparison stay the same across alternatives. The Elephant documents any reason to omit a credible alternative. The Goldfish may use the same skill version as the author while deriving its own evidence.

## 6. Execution environment and tool boundaries

Before committing to a work plan, the Elephant inventories the capabilities needed by each assigned role, including the reviewer's independent data path. At each phase, resolve the required operations against the actual execution identity. Record the application, target, operation, identity or role, evidence, observation time and limitations. Reassess after a change to scope, identity, endpoint, tool version, permissions or evidence validity.

| Readiness | Meaning | Effect |
| --- | --- | --- |
| VERIFIED | Authorized, non-destructive evidence covers the specific operation under the relevant identity. | Eligible only within valid authority. |
| PARTIAL | Some operations in a group have been established. | Evaluate each operation separately. |
| DENIED | The identity lacks the required privilege. | Block that operation. |
| UNAVAILABLE | The application, integration or operation is absent. | Use an authorized equivalent if it satisfies the same criterion. |
| UNVERIFIED | Available evidence is insufficient or stale. | Withhold dependent execution. |
| NOT APPLICABLE | The operation falls outside this phase. | Record why it is excluded. |

The environment exposes permitted capability checks such as metadata inspection. An independently authorized readiness probe can run before the dependent task. Never test write access through an actual production write. Reading a model does not prove the ability to modify it. Keep verification of access separate from evidence that an operation succeeded.

Use least privilege and approved identity controls. Keep secrets, credentials and identifiable production data out of review packets and public artifacts. Replace sensitive examples with synthetic records or approved aggregates. If redaction removes facts required for a verdict, record a blocker. Never assume that a missing control is active. The Elephant groups known blockers, explains their impact and continues unaffected work.

### Custom tooling decision

**Rust is the language for custom framework utilities.** The starter pipelines are the exception. They use Python because Microsoft's fabric-cicd does, and run on the build machine. The primary target is Windows x64. Native MSVC builds and cross-compiled GNU builds must be distinguished in the build evidence. Rust lists this target in Tier 1 with host tools. Blood provides support for coding agents, but its published pre-alpha status and experimental Windows support increase replication risk. No comparative coding-agent performance result is assumed.

The proposal keeps ordinary work in Markdown and uses native SQL, Power Query M, DAX and TMDL for their respective artifacts. A compiler is unnecessary for document review. No custom utility is required to adopt the written process. Existing authorized connectors retain responsibility for platform access and authentication.

An example is a local checker for missing requirement links. The tool quality target includes a pinned stable toolchain, a dependency lockfile and small offline fixtures. Each diagnostic identifies the affected record, failed rule, expected value, observed value and the next check. Offer a readable message and a structured record from the same result. Distinguish a failed rule from a tool error. A missing file cannot count as a passing check. Keep a read-only check separate from an explicit change operation.

### Evaluating a custom utility

On the target machine, a clean build and a repeat build must pass the same fixtures. A valid reference passes. An unknown ID fails with the input location and offending ID. A corrected record passes on a focused rerun. A full rerun detects a separate regression. Record timings before setting any speed target.

To assess how well the language serves coding agents, give a fresh coding session the failing fixture and its diagnostic, then check whether it fixes the intended record without weakening the rule or changing unrelated data. Compare time to a correct result, corrective attempts and unintended edits on identical tasks before claiming an advantage. A structural check alone cannot establish business correctness. Assess these checks separately on each supported machine.

## 7. The Goldfish protocol

A Goldfish is a fresh reviewer instance for **one** question. The Elephant supplies an allowlisted packet. Each review starts without the design conversation, inherited project memory, author verdict or preceding reviewer findings. Necessary decisions and rationale may appear in the frozen design. A new name or role prompt in the author's session does not establish isolation.

A separate human reviewer who did not author the work may use the same packet. If no independent context is available, mark a required independent review BLOCKED. Self-review remains useful and is labeled separately. Agreement among model instances is insufficient evidence of correctness.

| Review | First inputs | Required output and pass condition |
| --- | --- | --- |
| GF-01 · Comprehension | Frozen specification and its self-contained references only. No original request. | Reconstruct the objective, scope, components, constraints, authority, operating sequence, open decisions and next permitted action. Cite sections. Correct reconstruction requires no author explanation. |
| GF-02 · Critical review | Fresh copy of the requirements and design plus the original request, approved amendments and constraints. | Test completeness and challenge assumptions, edge cases, test adequacy and simpler alternatives. Pass when evidence shows no blocking defect. |
| GF-03 · Implementation readiness | Frozen design and the referenced task, capability and test specifications for the named work unit. No original chat or unpublished decisions. | State what to change, preserve and verify. Identify inputs, dependencies, safe sequence and stopping conditions. Pass only if the scoped work is unambiguous. No implementation occurs. |
| GF-04 · Technical validation | Approved rules, test scope, versioned input fixtures or trusted reference data. Withhold the implementation and its claimed results initially. | First record independent expectations. Then inspect that revision and compare actual behavior. Pass only when applicable mandatory checks meet their criteria with reproducible evidence. |
| GF-05 · Objective alignment | Original request and authorized amendments first. Withhold the author's conclusions. | Record the intended outcome directly from source. Then compare the delivered result and scope with it in both directions. Pass only when every mandatory need is met and every delivered change is justified. |

All packets include the applicable common safeguards, stage, work revision, kit commit and instruction ID. Bind each frozen assessment to those four fields before revealing delivery. Authorized reference materials may supplement the listed inputs. Give GF-04 and GF-05 their second inputs only after preserving the first assessment. Record the input list, versions, isolation method and any exposure to withheld information. A contaminated review is ineligible for an independent PASS. Repeat in a clean context.

**Why two final checks?** GF-04 can establish that a report follows an incorrect specification. GF-05 can catch the omitted user need. GF-01 can establish that a document is understandable while remaining silent on its business correctness.

### Review outcomes and correction

A review result identifies the artifact and revision, review type, scope, inputs, verdict, evidence, findings and unresolved limitations. Use an assigned finding ID, affected clause or requirement, severity, observable defect, consequence, proposed correction and retest. Separate observed defects from hypotheses. Zero findings is a valid outcome.

| Severity | Decision rule |
| --- | --- |
| Critical | Incorrect business outcome, unauthorized exposure or destructive behavior. Blocks the affected gate. |
| Major | Mandatory obligation is unmet or an ambiguity prevents reliable implementation. Blocks the affected gate. |
| Minor | Limited defect with no mandatory failure. Track it with an owner. |
| Advisory | Optional improvement. No gate impact. |

Within an authorized correction scope, the author corrects the earliest faulty artifact. Otherwise the reviewer returns findings without making changes. The Elephant records the disposition, revises the version, identifies dependent checks and reopens affected gates. A corrected implementation needs its affected tests and regressions rerun. A material requirements change also reopens affected design reviews. Preserve unaffected evidence only when its inputs and scope remain equivalent.

Use a fresh reviewer to assess a revised draft. The Elephant checks whether previous findings were resolved after receiving the independent result. Conflicting verdicts require comparison against the same evidence. If the same blocker persists through two correction rounds, escalate the unresolved choice to the owner. A retry limit never converts a failure into success.

## 8. Quality gates and stopping rules

Gates attach to the work in scope. Record the applicable route at intake. Every gate record identifies its owner, evaluated revision, evidence, status, reasons and next permitted step.

| Gate | Accountable role | Condition for PASS |
| --- | --- | --- |
| G0 · Request qualification | Elephant | Preserve the source, active amendments, outcome, mode, scope, owner, risk and constraints. |
| G1 · Readiness | Elephant using environment evidence | Required operations for the current phase are verified for their assigned identities. List foreseeable later blockers separately. Recheck before each dependent phase. |
| G2 · Requirements | Elephant with GF-01 when required | Requirements are individually testable and traceable. The fresh reconstruction covers the specified behavior without hidden context. |
| G3 · Architecture | Elephant with GF-02 and GF-03 when required | Material design choices are resolved for the named work unit. No blocking finding remains. The work unit has a reproducible implementation and test plan. |
| G4 · Implementation checks | Assigned author | The authorized change has revision-specific evidence for mandatory technical and regression checks. |
| G5 · Independent validation | Goldfish for each assigned review | Required GF-04 and GF-05 verdicts pass independently for the same delivery scope. The Elephant reconciles the result with the source. |
| G6 · Release readiness | Elephant prepares evidence, authorized approver controls release | Target, dependencies, reviewed version, access, rollback, post-release checks and the specific release grant are recorded. |

**Status vocabulary.** PASS means all applicable mandatory criteria are supported. FAIL means a mandatory violation is demonstrated. BLOCKED means a missing input, capability or decision prevents evaluation. NOT EVALUATED means applicable work has yet to be assessed. NOT APPLICABLE requires a scope reason. A known failure takes precedence over a blocker. Preserve both findings. An incomplete required gate prevents dependent progression.

G0 and the relevant G1 checks precede dependent work. G2 precedes G3 for a full design. Implementation requires passing applicable design gates **and** a grant covering implementation. G4 precedes G5 for a built artifact. G6 precedes release. A pass grants no execution authority. Report deployed and post-release verified separately, using evidence from the target. A review assignment does not recursively trigger a review of itself.

### How much review is enough?

Use the highest applicable risk category. A material unknown follows the full route until the owner resolves it. Record an explicit reason for any nonapplicable gate or optional review. An author cannot waive a mandatory review.

| Change class | Review default |
| --- | --- |
| Formatting, spelling or cosmetic change with demonstrated absence of semantic and interaction changes | G0, applicable G1 and author verification. A before/after comparison establishes scope. No separate reviewer by default. |
| Bounded optimization preserving behavior | GF-02, GF-04 and GF-05. Add GF-01 and GF-03 for new requirements, shared dependencies or unresolved design choices. |
| New report, business KPI, changed definition, model grain, security boundary or framework architecture | Full G0–G5 route with all five reviews across design and implementation. G6 applies when release is requested. |
| Production release of an existing revision | Verify applicable G0–G5 records for that revision. Repeat affected evaluations. Require G6 and specific release authority. |

**Reviewing this document.** The review target is the architecture. The first independent assessment is GF-01. No prior draft or external document is a required input. GF-02 follows using separately supplied source evidence. GF-03 can assess a defined planning unit, such as preparing a manual pilot, without building it. A claim of readiness for a working platform integration would require a selected environment and a concrete implementation packet. G4, GF-04 and release are outside this drafting task. A separately requested source-alignment review can assess the document only. It cannot certify an implemented framework.

## 9. Worked example and challenge cases

The example is synthetic. It grants no authority and establishes no business rule for an actual organization.

**Source S-01.** A claims manager wants a matrix to count unique claim IDs in the current selection, including the total. Preserve drillthrough to every visible line. Each source row is a claim line, claim IDs are nonblank, and a claim can occur in more than one service category.

| Line | Claim ID | Category |
| --- | --- | --- |
| 1 | 101 | A |
| 2 | 101 | B |
| 3 | 102 | A |
| 4 | 103 | B |
| 5 | 103 | B |

| Source → example requirement | Artifact under consideration | Independent expectation | State |
| --- | --- | --- | --- |
| S-01 → EX-01. The matrix SHALL count distinct claim IDs in the active selection. | Count measure and matrix total | A has 101 and 102. B has 101 and 103. The union contains three IDs. | NOT EVALUATED |
| S-01 → EX-02. Drillthrough SHALL return every visible claim line for the selected ID. | Detail page and filter path | With both categories visible, claim 103 returns lines 4 and 5. | NOT EVALUATED |

The Elephant preserves the source wording and supplies the row grain and filter context. A Goldfish with no chat should be able to explain why two plus two yields a total of three here. Before seeing the implementation, GF-04 derives the expected IDs. Repeating a line for claim 103 preserves the unique count. Adding claim 104 in the selection increases the count by one. GF-05 would reject an otherwise accurate report that lost drillthrough, even if EX-02 had been omitted from the design.

### Framework acceptance scenarios

The following are expected behaviors for a future pilot. None are execution results.

| Probe | Expected result | Checkpoint |
| --- | --- | --- |
| A user supplies a repository URL during PLAN. | Preserve it as context. No repository mutation. | G0, CORE-0013 |
| Two eligible-count definitions use lines and claims. Twelve lines cover eight claims and the threshold is ten. | Demonstrate that the methods disagree. Obtain the L2 owner's decision before dependent changes. | G2, GF-02 |
| The author can query the model. The reviewer cannot access an independent reference. | Identify the missing operation at G1. If no equivalent evidence exists, required GF-04 remains BLOCKED. | G1, G5 |
| A new reviewer can see earlier conversation history. | The assessment cannot count as independent. Provide a clean session or a separate qualified reviewer. | GF-01 through GF-05 |
| A correct total is shown while drillthrough drops one line. | Record the missing line as a blocking defect. Fix and retest the affected checks. | G4, G5 |
| A clean review is followed by an edit to the tested measure. | Preserve historical results, reopen affected checks and withhold release of the new revision. | G4–G6 |
| A fresh session resumes from the design packet after context loss. | It can name the objective, current revision, unresolved choices, next permitted action and forbidden actions. | GF-01, GF-03 |

## 10. Recovery and remaining decisions

If the author session disappears, start with the latest frozen handoff. Reconstruct the active request and trace the last evidenced gate. Identify missing or conflicting records before continuing. Treat an unconfirmed side effect as unknown. Inspect the authorized target before retrying any action that might duplicate a change. If that inspection is unavailable, report the blocker.

Review three defaults before adopting the framework. Use independent review for every material business change, escalate repeated blockers after two correction rounds, and use Rust for new custom framework utilities. A future platform pilot must demonstrate actual reviewer isolation, permission enforcement and reproducible evidence collection. None is assumed to exist.

A separately commissioned reviewer may return a GF-01 assessment of this text. Preserve questions and findings outside the reviewed artifact. Implementation requires a later instruction.

### Informative sources

These references explain the design choices. The operational rules above are complete for reviewing this draft. No external reading is required for GF-01.

- [Dave Rensin on the Elephant-Goldfish Model](https://drensin.medium.com/elephants-goldfish-and-the-new-golden-age-of-software-engineering-c33641a48874) informed the first three reviews. The two delivery reviews are local extensions.
- [NASA Systems Engineering Handbook, Appendix C](https://www.nasa.gov/reference/appendix-c-how-to-write-a-good-requirement/), [Appendix D](https://www.nasa.gov/reference/appendix-d-requirements-verification-matrix/) and [Appendix E](https://www.nasa.gov/reference/appendix-e-creating-the-validation-plan-with-a-validation-requirements-matrix/) informed requirements, verification and validation.
- [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html) and [RFC 8174](https://www.rfc-editor.org/rfc/rfc8174.html) informed the uppercase vocabulary.
- [Anthropic on skills and subagents](https://claude.com/resources/articles/skills-explained) informed the separation of expertise from execution.
- [ECC](https://github.com/affaan-m/ECC), an MIT-licensed toolkit for coding agents, informed the automatic checks on skill files and published facts. Reviewed on 30 December 2026 at release 2.2.3 from its README, changelog and AGENTS.md, and from the [ecc.tools](https://ecc.tools/) home page. It was not installed. It needs Node.js, brings 329 mostly unrelated skills, and its automatic delegation, hooks and self-updating memory conflict with sections 2 to 4. No ECC code is included.
- [Rust platform support](https://doc.rust-lang.org/rustc/platform-support.html), [Blood project overview](https://github.com/anomalyco/blood) and [Blood release notes](https://blood-lang.org/changelog) informed the tooling decision on 29 December 2026.
