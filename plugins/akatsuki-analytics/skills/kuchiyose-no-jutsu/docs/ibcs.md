# IBCS reports in Power BI

Use this page only when the organization adopts [IBCS](https://www.ibcs.com/standards/), the International Business Communication Standards. Otherwise follow the house standard. IBCS covers the whole report: what it says, how it is organized and how each number looks. The charts here use standard Power BI visuals and DAX measures, so nobody installs anything.

Agree on terms, abbreviations and colours once. Record them in the private organization profile. Where this page differs from a specialist guide, this page wins for an IBCS report. Accessibility, security and the approved text size still apply.

This page restates IBCS 2.0 in our own words for Power BI. It leaves out many rules, so use the [original](https://www.ibcs.com/resources/) to settle a question.

## The seven areas

IBCS calls them SUCCESS. The first specialist listed owns the result.

| Area | Ask | Specialist |
| --- | --- | --- |
| Say | What is the message, and who needs it? | `business-analysis`, then `report-design` |
| Unify | Does the same thing always look and read the same? | `report-design`, with terms from `documentation` |
| Condense | Can the reader see the whole situation on one page? | `report-design` |
| Check | Do the charts show true proportions? | `report-design`, with a fresh reviewer |
| Express | Is this the right chart, with a comparison and a cause? | `report-design` |
| Simplify | What can be removed without losing meaning? | `report-design` |
| Structure | Are the parts consistent, separate and complete? | `business-analysis`, then `semantic-model` |

## Say: start from the message

1. Record what the author wants and what the reader needs: to be informed, to understand a cause or to decide.
2. Write the reader's question and answer it in one full sentence. Say what happened, why, or what to do next. Include the number. Avoid "significant" and "relevant".
3. Put that sentence in the same place on every page, apart from the title. Support it with the visuals below it and highlight the figures that prove it.
4. Name the data source. Number any comments and link each to the figure it explains.

A fixed sentence becomes false when someone changes a filter. Build it with a measure that follows the filters, or limit it to a page with fixed filters and state its date. A measure can state what happened. A person must confirm why.

## Structure: organize the content

1. Keep items in a list or group of the same kind, in the same wording style.
2. Leave no overlap. Do not list Nordics beside Sweden, or material cost beside cost of goods sold as if they add up. Mark a detail row as "of which".
3. Leave no gaps. Categories must add to the total. Collect the small ones in a separate "Other" row and exclude it from ranks and averages.
4. Go from the answer to its reasons, then to detail. Show that order in page names, navigation and table levels.

The modeler proves points 2 and 3 with a total that reconciles. Unknown members stay visible.

## Unify: one look for each meaning

| Data | Look | Standard visual setting |
| --- | --- | --- |
| Actual (AC) | Solid dark fill | Dark series colour |
| Previous year (PY) | Solid lighter fill | Lighter shade, only when compared with another scenario |
| Plan (PL) or budget (BU) | Outline, empty inside | White fill with a dark border |
| Forecast (FC) | Hatched | No hatch setting was found in the documentation. Use a pale fill, dark border and FC label, and record the deviation |

- **Difference.** Name it by what is subtracted: ΔPL is actual minus plan, ΔPL% is the same as a share of plan. Show + on positive differences. Between two percentages, use percentage points (pp).
- **Good and bad.** Green is good, red is bad and blue is neither. Higher cost is bad even though it is positive. Use a bright blue-green and a dark red so they also differ in grey. Do not use these colours for products or regions.
- **Title.** Who, what and when, with no opinion. For example: *Northwind, all regions. **Net sales** in thousand USD. 2026-01..2026-06, AC, PL and ΔPL.* Show active filters.
- **Order.** For different years, put the earlier one first: PY, then PL, FC and AC. Within one period use PL, FC, AC.
- **Direction.** Time runs left to right. Products, regions and other structures run top to bottom.
- **Bar width.** Wide bars for amounts, narrow ones for ratios. Keep the same width for the same kind of chart.
- **Terms and numbers.** One glossary, one date style, one negative style. At most three digits in charts and four in tables where the decision allows it. Keep exact values available where people need them.

## Express: choose the visual

| To show | Use |
| --- | --- |
| Exact values | Table or matrix |
| A few periods | Columns |
| Many periods or a trend | Line, with at most three crossing lines |
| Categories in one period | Bars, sorted for the question |
| Actual against plan or previous year | Overlapping bars or columns |
| What caused a change | Waterfall, or a tree of the measures behind the result |
| A link between two measures | Scatter |

Always add a plan or previous year when one exists, and show the difference. Replace pies, rings, gauges, radar and funnel charts with bars. Replace a tangle of lines with small multiples. A red or green light suits only a yes or no status.

For overlapping bars, use a clustered chart with [Overlap](https://community.fabric.microsoft.com/blog/fbc_pbiupdatesblog/additional-enhancements-for-columns-bars-and-ribbons/5174536) on. Actual or forecast goes in front. If plan covers it, try the option that flips the overlap.

## Condense: show more of the situation

1. Put the difference in units and in percent beside the comparison, with the same categories in the same order.
2. Compare many products or regions with small multiples on one shared scale.
3. Add earlier periods, small charts inside tables and short explanations before adding pages.
4. Use narrow margins and small visuals, but never go below the approved text size. Group only related charts on a page. Each visual adds load time, so check the target.

## Simplify: remove the rest

Remove decorative backgrounds, borders, shadows, 3D, icons and colours without a meaning. Label values directly, then remove the gridlines, value axes and legends that repeat them. Remove words that every label repeats. Keep alt text, keyboard order and any control the reader needs.

## Check: keep proportions true

1. Start bars at zero. Never cut a bar or an axis. Avoid logarithmic axes. IBCS allows rare, clearly marked exceptions, such as an index close to 100%.
2. Use the same scale for the same unit on a page. Fix the axis start and end, or say on the chart that its scale differs. A fixed axis can cut off later data, so test it with the largest expected value.
3. Do not colour map areas by an amount or a ratio such as margin, because large areas look important. Colour suits only figures per area, such as population density. Otherwise use bars or bubbles.
4. State whether money is adjusted for inflation or currency when that changes the message.

## Small charts inside a table

`dax-measures` writes and tests these measures, and any message measure. `report-design` places them.

They return an SVG image. For each one set **Data category** to **Image URL** and add it to a table or matrix. Set the image height to 24 and the width to 240 in the visual's [format settings](https://learn.microsoft.com/power-bi/visuals/power-bi-visualization-matrix-visual-format-settings).

Add a Description to each measure. Replace `[Actual]`, `[Plan]` and `'Product'[Category]` with your own names and apply your own code style.

- **Only actual against plan or budget.** A comparison with previous year needs a solid lighter bar and a single solid lighter axis line. A forecast needs hatched bars and pin heads. Change the drawing, not only the measure names.
- **Same scale on every row.** In the first two charts the scale comes from the largest visible row. Use one row field and no column field, because other fields create separate scales. If the row field is sorted by another column of that table, add that column inside ALLSELECTED.
- **The difference has its own scale.** This keeps small differences readable, but IBCS asks for one scale per unit. Tell the reader in the column header, for example *ΔPL (own scale)*. To follow IBCS exactly, copy `_max` from the first measure into the second and change 230 to 55 in the first. This assumes no negative values.
- **No chart on totals.** A total would need another scale.
- **No difference without both numbers.** A missing actual or plan is unknown, not zero.
- **Numbers beside the chart.** Keep the real values in their own columns for sorting, export and screen readers.
- **Colours.** Write `%23` in place of `#`. A plain `#` breaks the image.

### Actual against plan

Solid bar for actual, outline for plan. It returns nothing when both are missing, either is negative or no visible row is above zero. A missing value, a zero and a very small value look the same here, so read the number beside the chart.

```dax
AC and PL chart =
// Purpose: draw actual over plan as one small image per row.
// Filters: every visible row shares one scale. Totals and negative values return blank.
VAR _ac = [Actual]
VAR _pl = [Plan]
VAR _max =
    MAXX (
        // ALLSELECTED keeps one scale. VALUES here would give each row its own scale.
        ALLSELECTED ( 'Product'[Category] ),
        MAX ( [Actual], [Plan] )
    )
VAR _acWidth = ROUND ( DIVIDE ( _ac, _max, 0 ) * 230, 0 )
VAR _plWidth = ROUND ( DIVIDE ( _pl, _max, 0 ) * 230, 0 )
VAR _hasData = NOT ( ISBLANK ( _ac ) && ISBLANK ( _pl ) )
VAR _result =
    IF (
        ISINSCOPE ( 'Product'[Category] ) && _hasData && _max > 0 && _ac >= 0 && _pl >= 0,
        "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 24'>"
            & "<rect x='1' y='3' width='" & _plWidth & "' height='13' fill='white' stroke='%23404040' stroke-width='1.5'/>"
            & "<rect x='1' y='8' width='" & _acWidth & "' height='13' fill='%23404040'/>"
            & "</svg>"
    )
RETURN
    _result
```

### Difference in units

Bars start from a double line, which marks plan as the reference. Set `_goodSign` to 1 when higher is good, -1 when higher is bad and 0 when it is neither.

```dax
Delta PL chart =
// Purpose: draw actual minus plan as a bar to the right (above plan) or left (below).
// Filters: scaled to the largest visible difference. Totals and missing values return blank.
VAR _goodSign = 1
VAR _hasBoth = NOT ISBLANK ( [Actual] ) && NOT ISBLANK ( [Plan] )
VAR _delta = [Actual] - [Plan]
VAR _max =
    MAXX (
        ALLSELECTED ( 'Product'[Category] ),
        IF (
            NOT ISBLANK ( [Actual] ) && NOT ISBLANK ( [Plan] ),
            ABS ( [Actual] - [Plan] )
        )
    )
VAR _width = ROUND ( DIVIDE ( ABS ( _delta ), _max, 0 ) * 55, 0 )
VAR _barX = IF ( _delta < 0, 118 - _width, 122 )
VAR _textX = IF ( _delta < 0, 114 - _width, 126 + _width )
VAR _anchor = IF ( _delta < 0, "end", "start" )
VAR _colour =
    SWITCH (
        SIGN ( _delta * _goodSign ),
        1, "%23009E86",
        -1, "%23B71C1C",
        "%231565C0"
    )
VAR _result =
    IF (
        ISINSCOPE ( 'Product'[Category] ) && _hasBoth,
        "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 24'>"
            & "<rect x='" & _barX & "' y='5' width='" & _width & "' height='13' fill='" & _colour & "'/>"
            & "<path d='M118 0V24M122 0V24' stroke='%23404040'/>"
            & "<text x='" & _textX & "' y='16' font-family='Segoe UI' font-size='11' text-anchor='" & _anchor & "'>"
            & FORMAT ( _delta, "+#,0;-#,0;0" )
            & "</text></svg>"
    )
RETURN
    _result
```

Use thousands or millions to keep labels to three digits where the decision allows it. The space fits about nine characters. When you scale the measure, add decimals to the format, such as `+#,0.0;-#,0.0;0.0`. Otherwise a small difference is labelled 0.

### Difference in percent

A thin pin with a dark head for actual. The scale is fixed, so it does not change with filters. Set `_cap` to the largest difference you expect. Beyond it a triangle replaces the head, so that one outlier does not flatten the rest. Use that only when the outlier does not matter to the decision. A missing, zero or negative plan shows N/A. For differences under 1%, add a decimal to the format, such as `+0.0;-0.0;0.0`.

```dax
Delta PL % chart =
// Purpose: draw the difference as a share of plan.
// Filters: fixed scale, so rows and filters never change it. Totals and missing actuals return blank.
VAR _goodSign = 1
VAR _pl = [Plan]
// Differences beyond the cap end in a triangle, so one outlier does not flatten the rest.
VAR _cap = 0.5
VAR _delta = DIVIDE ( [Actual] - _pl, _pl )
VAR _length = ROUND ( DIVIDE ( MIN ( ABS ( _delta ), _cap ), _cap ) * 55, 0 )
VAR _side = IF ( _delta < 0, -1, 1 )
VAR _start = 120 + _side * 2
VAR _end = _start + _side * _length
VAR _tip = _end + _side * 6
VAR _textX = _end + _side * 9
VAR _anchor = IF ( _delta < 0, "end", "start" )
VAR _colour =
    SWITCH (
        SIGN ( _delta * _goodSign ),
        1, "%23009E86",
        -1, "%23B71C1C",
        "%231565C0"
    )
VAR _head =
    IF (
        ABS ( _delta ) > _cap,
        "<polygon points='" & _end & ",7 " & _end & ",17 " & _tip & ",12' fill='" & _colour & "'/>",
        "<rect x='" & MIN ( _end, _tip ) & "' y='9' width='6' height='6' fill='%23404040'/>"
    )
VAR _pin =
    IF (
        _pl > 0,
        "<line x1='" & _start & "' y1='12' x2='" & _end & "' y2='12' stroke='" & _colour & "' stroke-width='3'/>"
            & _head
            & "<text x='" & _textX & "' y='16' font-family='Segoe UI' font-size='11' text-anchor='" & _anchor & "'>"
            & FORMAT ( _delta * 100, "+0;-0;0" )
            & "%25</text>",
        "<text x='128' y='16' font-family='Segoe UI' font-size='11'>N/A</text>"
    )
VAR _result =
    IF (
        ISINSCOPE ( 'Product'[Category] ) && NOT ISBLANK ( [Actual] ),
        "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 24'>"
            & _pin
            & "<path d='M118 0V24M122 0V24' stroke='%23404040'/></svg>"
    )
RETURN
    _result
```

## Check before accepting

1. Compare three rows with the source numbers: the largest, the smallest and one where actual is below plan.
2. Filter out the largest row. The first two charts should rescale on all rows together. The message must still be true.
3. Test a zero plan, a blank plan, a blank actual, a negative value and a measure where higher is bad.
4. Add up the categories and compare them with the total.
5. View the page in grey. The reader must still tell actual, plan and forecast apart and see the sign.
6. Ask someone new to the page for the message, what is above plan and what they would do next.
7. Publish to a development workspace. Check the images, row selection, export and mobile view there.

The three measures were drawn in a browser from the text above with synthetic numbers. They have **not been run in Power BI**.

## Not used

[tidycharts](https://mi2datalab.github.io/tidycharts/) is an R package that draws IBCS-style charts. It would need an R visual. Microsoft [retires R and Python visuals in May 2027](https://community.fabric.microsoft.com/blog/fbc_pbiupdatesblog/announcing-the-retirement-of-r-and-python-visuals-in-power-bi/5400748), and published reports that use them stop working. The package is also absent from the [list supported in the service](https://learn.microsoft.com/power-bi/connect-data/service-r-packages-support), and an [R visual](https://learn.microsoft.com/power-bi/visuals/service-r-visuals) is a static image. Checked on 30 December 2026.

## Source and licence

Based on *International Business Communication Standards*, version 2.0, by the IBCS Association, [ibcs.com](https://www.ibcs.com/), licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The rules were shortened, reworded and applied to Power BI. This page is shared under the same licence. IBCS is a registered trademark. This project is not affiliated with or certified by the IBCS Association, and following this page is not certification.
