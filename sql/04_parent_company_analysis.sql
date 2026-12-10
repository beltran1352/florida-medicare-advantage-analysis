-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Phase 4: Parent Company Analysis
-- Dataset: CMS November 2026

-- Query 1: Identify contracts with multiple parent organizations
SELECT
  `Contract ID` AS contract_id,
  COUNT(DISTINCT TRIM(`Parent Organization`)) AS parent_count
FROM `restaurant-reviews-495313.medicare_analysis.contract_info_raw_2026_11`
GROUP BY contract_id
HAVING parent_count > 1;

-- Query 2: Create unique contract-to-parent mapping
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.contract_parent_mapping` AS
SELECT
  TRIM(`Contract ID`) AS contract_id,
  MAX(NULLIF(TRIM(`Parent Organization`), '')) AS parent_organization
FROM `restaurant-reviews-495313.medicare_analysis.contract_info_raw_2026_11`
WHERE `Contract ID` IS NOT NULL
GROUP BY contract_id
HAVING COUNT(DISTINCT NULLIF(TRIM(`Parent Organization`), '')) = 1;

-- Query 3: Join enrollment with parent organizations
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11` AS
SELECT e.*, p.parent_organization
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11` AS e
LEFT JOIN `restaurant-reviews-495313.medicare_analysis.contract_parent_mapping` AS p
  ON e.contract_id = p.contract_id;

-- Query 4: Validate enriched enrollment table
SELECT
  COUNT(*) AS total_records,
  SUM(enrollment) AS total_reported_enrollment,
  COUNTIF(parent_organization IS NULL) AS unmatched_records,
  SUM(IF(parent_organization IS NULL, enrollment, 0)) AS unmatched_enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`;

-- Query 5: Parent company market share in Florida
SELECT
  parent_organization,
  SUM(enrollment) AS total_enrollment,
  COUNT(DISTINCT contract_id) AS reporting_contracts,
  ROUND(100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER (), 2) AS market_share_pct
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`
WHERE enrollment IS NOT NULL
GROUP BY parent_organization
ORDER BY total_enrollment DESC
LIMIT 10;

-- Query 6: Parent company market share in Miami-Dade
SELECT
  parent_organization,
  SUM(enrollment) AS total_enrollment,
  ROUND(100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER (), 2) AS market_share_pct
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`
WHERE county = 'Miami-Dade'
  AND enrollment IS NOT NULL
GROUP BY parent_organization
ORDER BY total_enrollment DESC
LIMIT 10;
