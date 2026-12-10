-- MEDICARE ADVANTAGE MARKET ANALYSIS
-- Phase 6: Tableau Data Preparation
-- Query 1: Combine historical enrollment data

CREATE OR REPLACE TABLE `restaurant-reviews-495313.medicare_analysis.tableau_enrollment` AS
SELECT 2025 AS year, county, contract_id, organization_name,
    parent_organization, plan_type, enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2025_11`
UNION ALL
SELECT 2026 AS year, county, contract_id, organization_name,
    parent_organization, plan_type, enrollment
FROM `restaurant-reviews-495313.medicare_analysis.enrollment_enriched_2026_11`;
