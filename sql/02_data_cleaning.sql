-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Phase 2: Data Cleaning
-- Dataset: CMS November 2026

-- Query 1: Create cleaned Florida enrollment table
CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11` AS
SELECT
    TRIM(county) AS county,
    TRIM(state) AS state,
    TRIM(contract_id) AS contract_id,
    TRIM(organization_name) AS organization_name,
    TRIM(organization_type) AS organization_type,
    TRIM(plan_type) AS plan_type,
    TRIM(ssa_code) AS ssa_code,
    LPAD(TRIM(fips_code), 5, '0') AS fips_code,
    SAFE_CAST(TRIM(enrolled) AS INT64) AS enrollment,
    TRIM(enrolled) = '.' AS enrollment_undisclosed,
    DATE '2026-11-01' AS report_month
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_raw_2026_11`
WHERE state = 'FL'
    AND plan_type IN ('HMO/HMOPOS', 'Local PPO', 'Regional PPO', 'PFFS', 'MSA');

-- Query 2: Validate cleaned enrollment data
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT county) AS total_counties,
    COUNT(DISTINCT contract_id) AS total_contracts,
    COUNTIF(enrollment IS NULL) AS missing_enrollment,
    SUM(enrollment) AS total_reported_enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11`;
