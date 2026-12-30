# Where the specialist rules come from

The guides in `.agents/skills` state the rules. This page lists where the less obvious ones come from, so a maintainer can recheck them. No guide depends on it, and chat hosts do not load it. Pages were read on 30 December 2026, partly as extracts. Product behavior changes, so open the page before relying on a limit, date or preview state. A rule not listed here is practitioner judgment.

| Guide | Rule | Source |
| --- | --- | --- |
| `sql-server` | Outer join filters and counts | [SQLPerformance: joins](https://sqlperformance.com/2019/06/sql-performance/t-sql-bugs-pitfalls-best-practices-joins) |
| `sql-server` | NOT IN with NULL, unqualified subquery columns | [SQLPerformance: subqueries](https://sqlperformance.com/2019/05/t-sql-queries/bugs-pitfalls-best-practices-subqueries) |
| `sql-server` | End of day and datetime rounding | [Microsoft: datetime](https://learn.microsoft.com/en-us/sql/t-sql/data-types/datetime-transact-sql) |
| `sql-server` | Default window frame | [SQLPerformance: window functions](https://sqlperformance.com/2019/08/sql-performance/t-sql-bugs-pitfalls-and-best-practices-window-functions) |
| `sql-server` | Plans for optional filters | [Microsoft: optional parameters](https://learn.microsoft.com/en-us/sql/relational-databases/performance/optional-parameter-optimization) |
| `cloud-data` | Order changes by sequence | [Databricks: CDC](https://docs.databricks.com/gcp/en/ldp/cdc) |
| `cloud-data` | Duplicate matches and unmatched inserts in MERGE | [Snowflake: MERGE](https://docs.snowflake.com/en/sql-reference/sql/merge) |
| `cloud-data` | Source time zone, key collation | [Snowflake: CONVERT_TIMEZONE](https://docs.snowflake.com/en/sql-reference/functions/convert_timezone), [Fabric: collation](https://learn.microsoft.com/en-us/fabric/data-warehouse/collation) |
| `dbt-models` | Change time, full keys, predicates, new columns | [dbt: incremental models](https://docs.getdbt.com/docs/build/incremental-models) |
| `power-query` | Refresh window and Detect data changes | [Microsoft: incremental refresh](https://learn.microsoft.com/power-bi/connect-data/incremental-refresh-overview) |
| `power-query` | Sort then remove duplicates, types from first rows | [Microsoft: common issues](https://learn.microsoft.com/en-us/power-query/common-issues) |
| `power-query` | Folding after a native query | [Microsoft: native queries](https://learn.microsoft.com/en-us/power-query/native-query-folding) |
| `power-query`, `reconciliation` | Case and trailing spaces | [Microsoft: data types](https://learn.microsoft.com/en-us/power-bi/connect-data/desktop-data-types) |
| `semantic-model` | Direct Lake types, fallback and security | [Microsoft: Direct Lake](https://learn.microsoft.com/fabric/get-started/direct-lake-overview) |
| `semantic-model` | Missing and repeated keys in Direct Lake | [SQLBI: blank rows](https://www.sqlbi.com/articles/blank-rows-and-missing-keys-in-direct-lake/) |
| `semantic-model` | Roles add up | [Microsoft: RLS guidance](https://learn.microsoft.com/en-us/power-bi/guidance/rls-guidance) |
| `semantic-model` | Calculation groups | [Microsoft: calculation groups](https://learn.microsoft.com/power-bi/transform-model/calculation-groups), [SQLBI: multiple selections](https://www.sqlbi.com/articles/controlling-empty-or-multiple-selections-in-calculation-groups/) |
| `dax-measures` | Prior year up to a date | [SQLBI: previous year](https://www.sqlbi.com/articles/previous-year-up-to-a-certain-date/) |
| `dax-measures` | The blank row for unmatched keys, blanks in counts | [SQLBI: blank row in DAX](https://www.sqlbi.com/articles/blank-row-in-dax), [Microsoft: DISTINCTCOUNT](https://learn.microsoft.com/en-us/dax/distinctcount-function-dax), [DAX Guide: COUNTROWS](https://dax.guide/countrows/) |
| `power-query` | Text joined with null, `if` on null | [Microsoft: M operators](https://learn.microsoft.com/en-us/powerquery-m/m-spec-operators), [Microsoft: M conditionals](https://learn.microsoft.com/en-us/powerquery-m/m-spec-conditionals) |
| `dax-measures` | VAL and EXPR parameters | [SQLBI: user-defined functions](https://www.sqlbi.com/articles/introducing-user-defined-functions-in-dax/) |
| `dax-measures` | Slicers on columns of one table | [Microsoft: value filter behavior](https://learn.microsoft.com/power-bi/transform-model/value-filter-behavior) |
| `performance` | Other time | [Microsoft: Performance Analyzer](https://learn.microsoft.com/power-bi/create-reports/performance-analyzer) |
| `performance` | Functions the storage engine cannot run | [SQLBI: callbacks](https://www.sqlbi.com/articles/optimizing-callbacks-in-a-sumx-iterator/) |
| `performance` | Direct Lake loading and fallback | [Microsoft: how it works](https://learn.microsoft.com/en-us/fabric/fundamentals/direct-lake-how-it-works) |
| `reconciliation` | Rows left in old partitions | [Microsoft: troubleshooting](https://learn.microsoft.com/en-us/power-bi/connect-data/incremental-refresh-troubleshoot) |
| `business-analysis` | Past follows the group then or now | [Microsoft: star schema](https://learn.microsoft.com/en-us/power-bi/guidance/star-schema) |
| `report-design` | Tooltips and text contrast | [Microsoft: accessible reports](https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-accessibility-creating-reports), [W3C: non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) |
| `report-design` | Phone layout | [Microsoft: mobile layout](https://learn.microsoft.com/en-us/power-bi/create-reports/power-bi-create-mobile-optimized-report-about) |
| `report-design` | Q&A retirement, saved filters | [Power BI blog: Q&A](https://community.fabric.microsoft.com/blog/fbc_pbiupdatesblog/deprecating-power-bi-qa/5173970), [Power BI blog: persistent filters](https://community.fabric.microsoft.com/blog/fbc_pbiupdatesblog/announcing-persistent-filters-in-the-power-bi-service/5174573) |
| `documentation` | Export limits | [Microsoft: export data](https://learn.microsoft.com/en-us/power-bi/visuals/power-bi-visualization-export-data) |
| `documentation`, `access-governance` | Who RLS restricts, limits of Test as role | [Microsoft: RLS](https://learn.microsoft.com/en-us/fabric/security/service-admin-row-level-security) |
| `bi-devops` | Partitions and publishing from Desktop | [Microsoft: XMLA and refresh](https://learn.microsoft.com/en-us/power-bi/connect-data/incremental-refresh-xmla) |
| `bi-devops` | Purge flag, reports bound by connection | [fabric-cicd: optional features](https://microsoft.github.io/fabric-cicd/latest/how_to/optional_feature/), [fabric-cicd: item types](https://microsoft.github.io/fabric-cicd/latest/reference/item_types/) |
| `bi-devops` | When deployment rules apply | [Microsoft: deployment rules](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/create-rules) |
| `release-readiness` | Updating the app | [Microsoft: apps](https://learn.microsoft.com/en-us/power-bi/collaborate-share/service-create-distribute-apps) |
| `release-readiness` | Refresh time limits | [Microsoft: refresh](https://learn.microsoft.com/en-us/power-bi/connect-data/refresh-data) |
| `platform-administration` | Smoothing, throttling and pausing | [Microsoft: throttling](https://learn.microsoft.com/en-us/fabric/enterprise/throttling) |
| `platform-administration` | Paid licence for viewers below F64 | [Microsoft: licences](https://learn.microsoft.com/en-us/fabric/enterprise/licenses) |
| `platform-administration` | Which refreshes send failure emails | [Microsoft: refresh](https://learn.microsoft.com/en-us/power-bi/connect-data/refresh-data) |
| `platform-administration` | Supported gateway versions | [Microsoft: gateway updates](https://learn.microsoft.com/en-us/data-integration/gateway/service-gateway-update) |
| `access-governance` | Row and object rules in separate roles | [Microsoft: object-level security](https://learn.microsoft.com/en-us/analysis-services/tabular-models/object-level-security) |
| `access-governance` | Permissions left after app removal | [Microsoft: build permission](https://learn.microsoft.com/en-us/power-bi/connect-data/service-datasets-build-permissions) |
| `access-governance` | What a label protects | [Microsoft: sensitivity labels](https://learn.microsoft.com/en-us/fabric/enterprise/powerbi/service-security-sensitivity-label-overview), [Microsoft: protection policies](https://learn.microsoft.com/en-us/fabric/governance/protection-policies-overview) |
| `access-governance` | Sharing a report shares its model | [Microsoft: share reports](https://learn.microsoft.com/en-us/power-bi/collaborate-share/service-share-dashboards) |
