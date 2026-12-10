-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Phase 3: Market Share Analysis
-- Dataset: CMS November 2026

-- Query 1: Top 10 organizations by reported enrollment
SELECT organization_name, SUM(enrollment) AS total_enrollment,
    ROUND(100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER (), 2) AS market_share_pct
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11`
WHERE enrollment IS NOT NULL
GROUP BY organization_name
ORDER BY total_enrollment DESC
LIMIT 10;

-- Query 2: Top 10 Florida counties by reported enrollment
SELECT county, SUM(enrollment) AS total_enrollment,
    COUNT(DISTINCT contract_id) AS reporting_contracts
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11`
WHERE enrollment IS NOT NULL
GROUP BY county
ORDER BY total_enrollment DESC
LIMIT 10;

-- Query 3: Medicare Advantage enrollment by plan type
SELECT plan_type, SUM(enrollment) AS total_enrollment,
    ROUND(100.0 * SUM(enrollment) / SUM(SUM(enrollment)) OVER (), 2) AS market_share_pct
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_clean_2026_11`
WHERE enrollment IS NOT NULL
GROUP BY plan_type
ORDER BY total_enrollment DESC;
