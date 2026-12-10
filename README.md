# Florida Medicare Advantage Market Analysis | 2025–2026

An interactive healthcare analytics project examining Medicare Advantage enrollment, competitive market share, plan types and geographic trends across Florida.

**[Explore the interactive Tableau dashboard](https://public.tableau.com/views/FL_Medicare_Project/FloridaMAMarketOverview)**

![Florida Medicare Advantage dashboard](dashboard.webp)

## Business objective

Understand how Florida's Medicare Advantage market changed between November 2025 and November 2026, and identify opportunities for further analysis of carrier performance and county-level competition.

## Tools and data

- **Data source:** Centers for Medicare & Medicaid Services (CMS) enrollment data
- **SQL:** Google BigQuery
- **Visualization:** Tableau Public
- **Scope:** Florida, November 2025 and November 2026 enrollment snapshots

## Key findings

| Metric | Result |
| --- | ---: |
| November 2026 enrollment | 3,072,100 |
| Year-over-year enrollment growth | 2.64% |
| Florida counties covered | 67 |
| Humana market share | 37.96% |

Enrollment increased from 2,993,184 to 3,072,100, a net increase of 78,916. Humana represents a substantial share of the analyzed market.

## Methodology

1. Prepare CMS enrollment data for the two comparison periods.
2. Use BigQuery SQL to analyze enrollment by year, carrier, plan type and county.
3. Calculate market share and year-over-year enrollment growth.
4. Build an interactive Tableau dashboard with KPI cards, carrier market share, annual enrollment, plan-type distribution, county mapping and carrier growth comparisons.

## Business applications

- Compare carrier performance and competitive positioning.
- Explore geographic differences using the interactive county filter.
- Identify markets and plan segments that warrant deeper investigation.

## Limitations

- Two monthly snapshots do not capture seasonal or intra-year enrollment changes.
- Enrollment counts do not establish profitability, member satisfaction or the causes of growth.
- Market share reflects the enrollment included in this analysis, rather than all Medicare beneficiaries.

## About the author

Jonathan Beltran — data analytics portfolio project combining Medicare industry experience with SQL, business analysis and data visualization.

## Repository files

- [SQL scripts](sql/) — six phases of the original BigQuery workflow (24 queries).
- [Prepared enrollment dataset](medicare_advantage_2025_2026.csv)
- [Tableau packaged workbook](FL_Medicare_Project.twbx)

Run the SQL phases in numerical order after importing the original CMS source tables into BigQuery. Replace the project and dataset identifiers with your own. The prepared CSV is the dashboard input, not a replacement for the original raw tables.

Missing enrollment values are excluded from reported totals; company growth comparisons require reported enrollment in both years. The historical mapping uses MAX to select a parent per contract, so ambiguous historical mappings warrant review before reuse.
