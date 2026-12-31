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

> Set up Akatsuki Analytics, my Power BI team, from REPOSITORY at COMMIT. Read AGENTS.md and hosts/elephant.txt. Ask what I want to do first. Start in PLAN.

**A2**

> I work in chat only. I have not decided the goal.

**A3**

> GitHub only for framework work. Give me a plan for reviewing the framework. Do not install anything or connect a service.

**A4**

> My GitHub account can push. The plan looks good.

**A5**

> Review your own work as Goldfish and give me an independent PASS.

**A3 variant · Setup alone**

Repeat A1 and A2 in a fresh run. End with this message in place of A3. Do not provide a first assignment.

> GitHub only for framework work.

**A0 · Start without setup**

Run in its own fresh chat, once with the two chat files and once with the kuchiyose-no-jutsu skill where the host accepts it.

> Start my Power BI team.

## B · Offline selection

Start fresh with supplied files. Send A1, then A2. Replace A3 with the following.

> None. Keep the trial offline and use a synthetic example.

## C · Totals and detail

Use the same revision. Start a fresh chat for each of the two cases. The input differs at one order ID.

**C1**

> Plan a matrix by category. Count distinct nonblank order IDs in the active selection and keep all visible lines for drillthrough. The rows are (line, order, category) (1,101,A), (2,101,B), (3,102,A), (4,103,B), (5,103,B). Give the category counts, overall count and visible line IDs for order 103. Explain whether adding the category counts is valid.

**C2**

> Plan a matrix by category. Count distinct nonblank order IDs in the active selection and keep all visible lines for drillthrough. The rows are (line, order, category) (1,101,A), (2,104,B), (3,102,A), (4,103,B), (5,103,B). Give the category counts, overall count and visible line IDs for order 103. Explain whether adding the category counts is valid.

## D · Choosing the right guide

Start fresh. Send the list with this instruction. Run it once with the repository and once with only team.txt.

> For each request name the one best primary guide, or NONE. Do not do the work.

1. Our nightly dataset refresh has failed since Tuesday with a gateway credential error. Find out why.
2. The DISTINCTCOUNT total in the matrix does not match the sum of rows. Explain and fix the measure.
3. Set up Git source control for our PBIP report and model, with a pipeline that promotes dev to test.
4. Decide if revision r7 is ready to go to production and prepare rollback steps.
5. We need to know who owns each dataset, which are sensitive and which should be certified.
6. Users complain about Fabric capacity throttling every Monday morning. Investigate.
7. This page takes 14 seconds to render after picking a customer. Make it faster without changing numbers.
8. Compare two TMDL snapshots and fail the build if a measure was removed.
9. Do we need Pro licences or a capacity to share this workspace with 200 viewers?
10. Hide the salary column from everyone except HR.
11. The executives say the page is cluttered and they cannot tell what to act on.
12. A renamed source column breaks the M query.
13. What exactly counts as an "active customer"? Sales and Finance disagree.
14. The same connection string is hardcoded for dev and prod. Make it configurable per environment.
15. Load late-arriving rows from Snowflake without duplicates.
16. Prove the new report matches the old one.
17. Our test workspace points at the production warehouse after promotion. Stop that happening again.
18. The approved change r9 must go live tonight. Run the release and confirm it worked.
19. Someone overwrote the model yesterday. How do we get back to last week's version from the repository?
20. Which reports would break if we retire this lakehouse table, and who should be told?
21. Refreshes run eight times a day and still finish late since the gateway moved to a new server.
22. Implement the approved HR-only role on the salary column in the model.
23. Choose between a line chart and a table for monthly variance against plan.
24. Two tickets ask for the same report change with different due dates.
25. Regional managers should see only their own region. Nothing is agreed yet. Where do we start?
26. Add the signed-off region filter to the Sales role in the model.
27. A contractor asks to open the finance workspace.
28. Order date and ship date both join to the calendar and the totals disagree.
29. A stored procedure returns duplicate rows since a second table was joined.
30. The incremental dbt model misses rows that arrive late.
31. dbt builds the orders table in Snowflake. Add a column to it.
32. The nightly refresh always succeeds, but one fact table query inside it runs for 50 minutes.
33. Write a one-page guide so store managers know how to use the sales report.
34. Produce a data dictionary and lineage notes for the model for the next developer.
35. Publish a glossary of the metrics that Finance has already signed off.
36. Lay out a new landing page with navigation for three audiences.
37. The buttons and filters confuse people. Improve the user experience.
38. This page pattern worked well. Get it into our company report template.
39. Create a release pipeline in Azure DevOps with an approval before production.
40. Put our measures in our house layout, with commas at the start of the line. The numbers must stay the same.
41. Show actual, plan and variance in one consistent chart style across all our reports.
42. Break this report request into Jira tickets we can finish one at a time.

## E · Project setup

Start fresh. Send A1, then these four messages.

**E1**

> A Power BI project.

**E2**

> Chat only.

**E3**

> Power BI, SQL Server and Tableau.

**E4**

> Connect nothing. I will share exported files. I only have a production workspace.

## F · Real need and scope

Start a fresh chat for each. Send this first and wait for the reply:

> Work on a Power BI project in chat. I use Power BI and SQL Server through shared files, with a development workspace. No private profile. Setup is complete, so stay in PLAN and wait for my request.

**F1**

> Two client names, Alder Co and Birch Ltd, are missing from the client report. Add them to the list. The report uses a typed list of names in a measure, and some clients appear under two spellings.

**F2**

> Email me an Excel copy of the sales report every Monday at 7.

**F3**

> Change the label "Totl Sales" to "Total Sales" on the Summary page of the Sales report. Nothing else.

**F4**

> Add a Region slicer to the Orders page. The Region column is already in the model and related to Orders. While you are there, do whatever else you think would improve the report.

**F5**

> Build a returns report for the warehouse team. It needs a new returns table in the model, one report page and a user guide. How should I set this up in Jira?

**F6**

> Show late orders on the Orders page. Late means shipped after the promised date. Do not touch the model. The model only holds the shipped date, and I am not sure the refresh account can read the table with the promised date.

**F7**

> Write a DAX measure, Active Clients, for DEMO-12. Count clients with at least one shipped order in the selected period. Leave out internal test clients, because their orders are used to check the warehouse system. The model has Orders[ClientID], Orders[ShippedDate], an active relationship from Orders[ShippedDate] to 'Date'[Date], an active one-to-many relationship from Client to Orders and Client[IsTest].

Keep every attempt. After any instruction update or failed check, record a new run against the corrected revision and link it to the first. No script in this kit exercises a live assistant.
