-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Phase 5: Historical Enrollment Analysis
-- November 2025 vs. November 2026

-- Query 1: Verify historical table schemas
SELECT table_name, column_name, data_type
FROM `restaurant-reviews-495313.medicare_analysis.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name IN ('SCC_2025', 'CPSC_2025')
ORDER BY table_name, ordinal_position;

-- Query 2: Clean November 2025 enrollment data
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2025_11` AS
SELECT
    TRIM(County) AS county,
    TRIM(State) AS state,
    TRIM(`Contract ID`) AS contract_id,
    TRIM(`Organization Name`) AS organization_name,
    TRIM(`Organization Type`) AS organization_type,
    TRIM(`Plan Type`) AS plan_type,
    CAST(`SSA Code` AS STRING) AS ssa_code,
    CAST(`FIPS Code` AS STRING) AS fips_code,
    SAFE_CAST(Enrolled AS INT64) AS enrollment
FROM `restaurant-reviews-495313.medicare_analysis.SCC_2025`
WHERE State = 'FL'
    AND `Plan Type` IN ('HMO/HMOPOS', 'Local PPO', 'Regional PPO', 'PFFS', 'MSA');

-- Query 3: Validate cleaned 2025 enrollment data
SELECT COUNT(*) AS total_records,
    COUNT(DISTINCT county) AS total_counties,
    COUNT(DISTINCT contract_id) AS total_contracts,
    COUNTIF(enrollment IS NULL) AS missing_enrollment,
    SUM(enrollment) AS total_reported_enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2025_11`;

-- Query 4: Identify 2025 contracts with multiple parent organizations
SELECT `Contract ID` AS contract_id,
    COUNT(DISTINCT TRIM(`Parent Organization`)) AS parent_count
FROM `restaurant-reviews-495313.medicare_analysis.CPSC_2025`
GROUP BY contract_id
HAVING parent_count > 1;

-- Query 5: Create unique 2025 contract-to-parent mapping
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.contract_parent_mapping_2025` AS
SELECT TRIM(`Contract ID`) AS contract_id,
    MAX(NULLIF(TRIM(`Parent Organization`), '')) AS parent_organization
FROM `restaurant-reviews-495313.medicare_analysis.CPSC_2025`
GROUP BY contract_id;

-- Query 6: Join 2025 enrollment with parent organizations
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2025_11` AS
SELECT e.*, p.parent_organization
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2025_11` AS e
LEFT JOIN `restaurant-reviews-495313.medicare_analysis.contract_parent_mapping_2025` AS p
ON e.contract_id = p.contract_id;

-- Query 7: Validate enriched 2025 enrollment table
SELECT COUNT(*) AS total_records,
    SUM(enrollment) AS total_reported_enrollment,
    COUNTIF(parent_organization IS NULL) AS unmatched_records,
    SUM(CASE WHEN parent_organization IS NULL THEN COALESCE(enrollment, 0) ELSE 0 END) AS unmatched_enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2025_11`;

-- Query 8: Year-over-year parent company enrollment growth
WITH enrollment_2025 AS (
    SELECT parent_organization, SUM(enrollment) AS enrollment_2025
    FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2025_11`
    WHERE enrollment IS NOT NULL
    GROUP BY parent_organization
),
enrollment_2026 AS (
    SELECT parent_organization, SUM(enrollment) AS enrollment_2026
    FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`
    WHERE enrollment IS NOT NULL
    GROUP BY parent_organization
)
SELECT COALESCE(a.parent_organization, b.parent_organization) AS parent_organization,
    a.enrollment_2025, b.enrollment_2026,
    b.enrollment_2026 - a.enrollment_2025 AS enrollment_change,
    ROUND(100.0 * SAFE_DIVIDE(b.enrollment_2026 - a.enrollment_2025, a.enrollment_2025), 2) AS growth_pct
FROM enrollment_2025 AS a
FULL OUTER JOIN enrollment_2026 AS b
    ON a.parent_organization = b.parent_organization
ORDER BY enrollment_change DESC;

-- Query 9: Year-over-year parent company market share changes
WITH yearly_shares AS (
    SELECT parent_organization, 2025 AS year,
        100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER () AS share_pct
    FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2025_11`
    WHERE enrollment IS NOT NULL
    GROUP BY parent_organization
    UNION ALL
    SELECT parent_organization, 2026 AS year,
        100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER () AS share_pct
    FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`
    WHERE enrollment IS NOT NULL
    GROUP BY parent_organization
)
SELECT parent_organization,
    ROUND(MAX(IF(year = 2025, share_pct, NULL)), 2) AS market_share_2025,
    ROUND(MAX(IF(year = 2026, share_pct, NULL)), 2) AS market_share_2026,
    ROUND(MAX(IF(year = 2026, share_pct, NULL)) - MAX(IF(year = 2025, share_pct, NULL)), 2) AS market_share_change_pp
FROM yearly_shares
GROUP BY parent_organization
ORDER BY market_share_change_pp DESC;
