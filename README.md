# Netflix Content & Customers Analytics Dashboard

## Business Problem & Project Purpose
Streaming platforms face a dual strategic challenge: **optimizing content acquisition and licensing budgets** across a massive global catalog while **reducing subscriber churn** in a competitive market. 

This Power BI analytics solution bridges catalog metadata (**8,807 titles**), H1 2023 global viewing engagement (**93.46 billion hours**), and subscriber behavioral data (**1,000 customer records**) into a decision-support dashboard designed for content strategists, retention teams, and business leadership.

---

## Core Business Insights

* **Catalog Mix vs. Viewing Demand:** Movies make up **69.61%** of the catalog (**6,131 titles**) compared to **30.39%** for TV Shows (**2,676 titles**), yet episodic series drive major engagement peaks at the top of H1 2023 viewing hours.
* **Global Footprint:** Catalog titles span **127 countries**—led by the United States, India, and the United Kingdom—with strong concentration in International Movies, Dramas, and Comedies.
* **Engagement Linkage & Data Gaps:** Normalizing bilingual titles (`//` separator) linked **2,848 catalog titles (32.34%)** to H1 2023 viewing hours, while highlighting metadata gaps (such as missing directors and countries) that affect catalog discoverability and reporting completeness.
* **Systemic Churn Across Segments:** Overall sample churn stands at **53.9%** (**95% Wilson CI: 50.8%–57.0%**). Churn remains relatively consistent across subscription plans (**Basic: 54.86%**, **Premium: 53.50%**, **Standard: 53.41%**) and regions (**50.25% to 55.67%**), signaling a broad retention challenge rather than one isolated to a single tier or geography.
* **Statistical Guardrails for Decision-Making:** Automated **95% Wilson Confidence Intervals** and **Noise Flags** prevent teams from over-reacting to small filtered customer segments where sample sizes are too low to draw reliable conclusions.

---

## Key Business Recommendations

1. **Balance Catalog Volume with High-Retention Series:** Invest selectively in multi-season series and high-appeal international genres rather than relying solely on high movie volume.
2. **Focus on Broad Retention & Value Delivery:** Because churn is fairly uniform across plans and regions, retention efforts should target overall user satisfaction, onboarding, and content relevance rather than narrow plan-specific fixes.
3. **Standardize Title IDs & Metadata Governance:** Enforcing consistent title identifiers and complete country/director metadata at ingestion will improve engagement attribution and content portfolio planning.

---

## Analytical Architecture & Dashboard Structure

To prevent data distortion and cross-multiplication errors, the model separates **Content & Engagement** (a Star Schema centered on `FACT_CONTENT` with country, genre, rating, type, year, and director dimensions) from **Subscribers** (`CUSTOMERS` modeled as an independent analytical domain with 10 segmentation bands and 57+ DAX measures).

* **Landing Page:** Executive overview, dataset scope, and guided navigation.
* **Overview:** Catalog growth, format split, top countries, audience ratings, and top-10% viewing hour concentration.
* **Explorer:** Title-level search and ranking across release year, genre, country, and hours viewed.
* **Churn:** Churn rate (**53.9%**), retention rate (**46.1%**), confidence intervals, noise alerts, and segment breakdowns.
* **Customers:** Demographic and behavioral profiles across plans, regions, devices, tenure, and satisfaction.

---

## How to Open & Refresh

1. Open `Netflix_Data_Model 1,2.pbix` in **Microsoft Power BI Desktop**.
2. Go to **Transform Data > Data Source Settings** and point the source paths to your local files (`netflix_titles.xlsx`, `What_We_Watched_A_Netflix_Engagement_Report_2023Jan-Jun.csv`, and `netflix_large_user_data.xlsx`).
3. Click **Refresh** to update all visuals across the five report pages.
