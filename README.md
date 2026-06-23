# Olist E-Commerce — RFM Customer Segmentation Analysis

*An end-to-end RFM customer segmentation project analyzing 99,441 orders from a Brazilian e-commerce platform, using SQL, Python, and Power BI.*
![Executive Summary](dashboard_screenshots/page1_executive_overview.png)

---

## Table of Contents

- [Overview](#overview)
- [Problem Statement](#problem-statement)
- [Dataset](#dataset)
- [Tools & Tech](#tools--tech)
- [Project Structure](#project-structure)
- [Methods](#methods)
- [Key Analytical Decisions](#key-analytical-decisions)
- [Key Insights](#key-insights)
- [Dashboard Overview](#dashboard-overview)
- [Results & Conclusion](#results--conclusion)
- [Limitations](#limitations)
- [Future Work](#future-work)
- [Author & Contact](#author--contact)

---

## Overview

This project segments Olist's customers using RFM (Recency, Frequency, Monetary) analysis to answer five concrete business questions about revenue, churn risk, marketing priority, geographic risk, and product performance.

The work follows a full analytics pipeline: raw data is queried and aggregated in SQL, validated and visualized in Python, exported as clean datasets, and presented in an interactive 4-page Power BI dashboard. The goal is not just to segment customers, but to turn the segmentation into decisions a business can act on.

---

## Problem Statement

Olist is a Brazilian e-commerce marketplace connecting small and medium sellers to larger platforms. With nearly 100,000 orders but limited insight into customer behavior, the business needs to know **who its customers are, which ones drive revenue, and which ones are leaving.**

This project answers five questions:

1. Which customer groups generate the majority of revenue for the company?
2. Which customer segments face risk of churn?
3. Where should the marketing team focus their efforts to receive the highest possible return on investment?
4. Which Brazilian states have the highest concentration of at-risk customers?
5. Which product categories are most associated with high-value customers?

---

## Dataset

**Source:** [Olist Brazilian E-Commerce Public Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

| Attribute | Detail |
|---|---|
| Orders | 99,441 |
| Unique customers | 94,989 |
| Time period | 2016–2018 |
| Geography | 27 Brazilian states |
| Product categories | 71 |
| RFM reference date | October 17, 2018 |
| Currency | Brazilian Real (R$) |

Data quality: no missing values in key fields (order ID, customer ID, order date, payment value).

---

## Tools & Tech

- **SQL:** MySQL 8.0 — RFM calculation, segmentation, business-question queries
- **Python:** pandas, numpy, matplotlib, seaborn, SQLAlchemy — validation, exploratory visuals, CSV export
- **Power BI Desktop:** interactive 4-page dashboard
- **Git & GitHub:** version control
- **VS Code:** documentation and editing

---

## Project Structure

```
olist_rfm_segmentation/
├── README.md                       # Project documentation
├── dashboard_screenshots/          # PNG previews of all 4 dashboard pages
│   ├── page1_executive_overview.png
│   ├── page2_marketing_priority.png
│   ├── page3_regional_analysis.png
│   └── page4_product_categories.png
├── sql/
│   └── olist_rfm_analysis.sql       # RFM queries and 5 business questions
├── python/
│   └── olist_rfm_analysis.ipynb     # Validation, visuals, CSV export
└── power_bi/
    ├── olist_rfm_dashboard.pbix     # Interactive dashboard (4 pages)
    ├── rfm_segments.csv             # Customer-level RFM data
    ├── q3_marketing_priority.csv    # Segment priority rankings
    ├── q4_regional_atrisk.csv       # State-level at-risk metrics
    └── q5_product_categories.csv    # Category-level high-value metrics
├── insights.md                     # Findings and recommendations

```

---

## Methods

**RFM Segmentation**

Each customer was scored on three dimensions:

- **Recency** — days since last purchase (relative to Oct 17, 2018)
- **Frequency** — total number of orders
- **Monetary** — total spend in R$

Each dimension was scored 1–5, and customers were grouped into **8 segments** based on their score combinations: Champions, Loyal Customers, Promising New Customers, At Risk Loyal, Need Attention, New Customers, Lost, and Lost High-Value.

**Pipeline**

1. **SQL (MySQL):** load raw tables, calculate RFM values, assign segments, answer all 5 business questions
2. **Python:** independently validate SQL results, create exploratory visuals, export 4 clean CSV datasets
3. **Power BI:** import the CSVs and build a 4-page interactive dashboard

Numbers were cross-checked across all three tools to confirm accuracy (total revenue reconciles to R$15.74M everywhere).

---

## Key Analytical Decisions

- Reference date set to the last order date (Oct 17, 2018), not the
  current date. Using today would mark every customer as churned and
  make recency meaningless.

- Frequency scored with manual thresholds, not quintiles. 97% of
  customers ordered exactly once, so NTILE(5) would have crushed almost
  everyone into one bin. Manual cutoffs (1, 2, 3, 4+) preserve the small
  but important repeat-buyer signal.

- Cancelled and unavailable orders excluded from RFM. These do not
  represent real purchase behavior and would inflate frequency.

- Reviews table excluded. Review scores measure satisfaction, not
  purchase behavior, which is what RFM models. Flagged as a future
  satisfaction-vs-segment analysis instead.

- 8 segments, not the standard 11. Several standard segments had near-zero
  customers in this dataset. Merging them improved readability without
  losing signal.

- Categories with fewer than 200 customers excluded from Q5. Smaller
  groups produced repeat-buyer rates based on a handful of customers,
  which is statistically meaningless.

---

## Key Insights

- **Revenue is concentrated:** Two segments — Promising New Customers and Lost High-Value — generate ~55% of total revenue (R$8.8M of R$15.74M).
- **Half the revenue is at risk:** 47% of revenue (R$7.42M) sits in at-risk segments (Lost, Lost High-Value, At Risk Loyal, Need Attention).
- **Churn is structural, not cosmetic:** 97% of customers purchase exactly once. This is a platform-wide problem, not a segment-specific one.
- **Products don't fix it:** Even the strongest category reaches only a 10.7% repeat-buyer rate (home_appliances). The repeat-purchase problem is consistent across all categories.
- **Marketing should be focused:** Promising New Customers carries the largest estimated revenue impact at R$888K (20% win-back rate on R$4.4M segment revenue), followed by Lost High-Value at R$346K (8% rate, reflecting harder win-back conversion).
- **Geographic variation exists:** At-risk customer share ranges from ~25% to ~43% across states; São Paulo and Rio de Janeiro hold the largest absolute at-risk revenue.

---


## Dashboard Overview

A 4-page interactive Power BI dashboard covering executive revenue overview, marketing priority, regional at-risk analysis, and product category performance.

![Dashboard Preview](dashboard_screenshots/page1_executive_overview.png)
![Dashboard Preview](dashboard_screenshots/page2_marketing_priority.png)
![Dashboard Preview](dashboard_screenshots/page3_regional_analysis.png)
![Dashboard Preview](dashboard_screenshots/page4_product_categories.png)

---

## Results & Conclusion

The analysis shows Olist's revenue depends heavily on two segments and that nearly half of all revenue is exposed to churn. The most important finding is structural: with 97% of customers buying only once, the business cannot grow sustainably through segmentation tweaks alone.

The recommended strategy is to:
 (1) prioritize a win-back campaign for Lost High-Value customers for the largest revenue impact, 
 (2) run repeat-purchase campaigns to convert Promising New Customers into loyal buyers, and (3) treat the one-time-buyer problem as the central challenge to solve.

The dashboard turns this analysis into a decision tool: leadership can see where revenue comes from, where it is leaking, and where to spend to protect it.

---

## Limitations

- **No satisfaction data:** The analysis cannot explain *why* customers don't return — product quality, pricing, or delivery experience are unobserved.
- **Historical scope:** Data covers 2016–2018; current behavior may differ.
- **Sampling filter:** Product categories with fewer than 200 unique customers were excluded to avoid misleading percentages.
- **Currency:** All values are in Brazilian Real (R$); USD equivalents vary with exchange rates.

---

## Future Work

- Merge customer review/satisfaction scores with RFM segments to investigate the root cause of one-time buying.
- Track real campaign results against the estimated revenue impact from the marketing priority analysis.
- Build a churn-prediction model to flag at-risk customers before they leave.
- Extend the analysis to recent data to test whether the patterns still hold.

---

## Author & Contact

**Nishita Jangra**

- Email: nishitajangra15@gmail.com
- LinkedIn: [nishitajangra](https://www.linkedin.com/in/nishitajangra/)
- GitHub: [nishitajangra](https://github.com/nishitajangra)

*Full SQL, Python validation, and Power BI dashboard files are included in this repository*