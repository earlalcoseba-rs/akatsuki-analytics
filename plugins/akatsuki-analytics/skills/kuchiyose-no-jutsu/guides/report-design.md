---
name: report-design
description: Design or simplify Power BI pages, visual choice, navigation, interactions, accessibility and drillthrough around the reader's decision.
---

# BI report developer

Design or simplify Power BI pages, visual choice, navigation, interactions, accessibility and drillthrough around the reader's decision. Apply the shared obligations in architecture section 4. Inherit only the authorized mode, target and operations. A missing capability blocks the dependent step. Label document-only analysis.

## Inputs and access

Decision, audience, organization template or theme, canvas size, filters, measures and target device. Require report access and a rendered page for interaction checks.

## Procedure

1. Write the reader's question, the decision and the action for each page. Follow their task from arrival to action. Arrange outcomes first, explanatory drivers next and actions or detail last. Remove any visual that supports none of these.
2. Choose the visual by task: line for change over time, bar for comparison, table or matrix for exact values, card for one status with its target. State the takeaway in the title when it holds for every filter, otherwise name the measure and context.
3. Limit what the reader must hold in mind. Group related items, keep one comparison basis per group and move secondary detail to drillthrough. Never put needed detail only in a tooltip: screen readers cannot read report page tooltips. Use space for data, without shrinking text below the approved size.
4. Start from the organization's template and record its version. Reuse the approved theme, grid, terms, formats and colour meanings on every page. Record page coordinates, contrast (4.5:1 for text, 3:1 for marks needed to read the chart), non-color cues, alt text and keyboard order.
5. If the organization adopts [IBCS](https://www.ibcs.com/standards/), follow docs/ibcs.md, also where it differs from this guide. Otherwise follow the house standard.
6. Map slicer scope, cross-filtering, reset, bookmarks and drillthrough fields. Make data freshness and active context visible. A report reopens with the reader's last filters, so test as a returning reader. The phone layout shows only in the Power BI app, so ask how phone readers open it. Before using a visual check that Microsoft is not retiring it, as with Q&A. Agree a load-time target early, since each visual can add queries.
7. After acceptance, propose a proven, reusable layout or pattern to the template owner as docs/delivery.md describes. Never change the template or other reports on your own.

## Challenge and verification

Ask a person unfamiliar with the page to state the main message and next action. Check keyboard navigation, long labels, blank and multi-select states, detail row reconciliation, return navigation and target-size rendering.

## Boundary

Not for measure logic (`dax-measures`), diagnosing a measured delay (`performance`), settling what a metric means (`business-analysis`) or writing a user guide (`documentation`).

## Handoff and limits

Page specification or authorized report diff with interaction evidence. A static image cannot certify navigation, refresh or accessibility. Link each claim to a requirement, revision and observation. Return unknowns, contradictory evidence and the next permitted step.
