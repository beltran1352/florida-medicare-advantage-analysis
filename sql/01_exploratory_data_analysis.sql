-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Dataset: CMS November 2026
-- Phase 1: Exploratory Data Analysis

-- Query 1: Examine Florida enrollment records
SELECT *
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_raw_2026_11`
WHERE state = 'FL'
LIMIT 100;

-- Query 2: Identify missing and nonnumeric enrollment values
SELECT
    COUNT(*) AS total_records,
    COUNTIF(enrolled = '.') AS period_values,
    COUNTIF(enrolled IS NULL) AS null_values,
    COUNTIF(SAFE_CAST(enrolled AS INT64) IS NOT NULL) AS numeric_records
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_raw_2026_11`
WHERE state = 'FL';

-- Query 3: Identify available plan types
SELECT organization_type, plan_type, COUNT(*) AS total_records
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_raw_2026_11`
WHERE state = 'FL'
GROUP BY organization_type, plan_type
ORDER BY total_records DESC;
