-- SQL Server. Synthetic rows only. Read-only cross-check of the matrix.
WITH Lines AS (
    SELECT
          V.LineID
        , V.ClaimID
        , V.Category
    FROM ( VALUES
          ( 1, 101, 'A' )
        , ( 2, 101, 'B' )
        , ( 3, 102, 'A' )
        , ( 4, 103, 'B' )
        , ( 5, 103, 'B' )
    ) V ( LineID, ClaimID, Category )
)
-- The empty grouping set recounts claims for the total. Adding the category rows
-- would count claim 101 twice.
SELECT
      COALESCE( Category, 'Total' ) AS Category
    , COUNT( DISTINCT ClaimID ) AS DistinctClaims
FROM Lines
GROUP BY GROUPING SETS ( ( Category ), () )
ORDER BY GROUPING( Category ), Category;
