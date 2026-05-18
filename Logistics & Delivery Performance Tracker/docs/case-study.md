# Case Study: Delivery Logistics Performance Dashboard

**Tool:** Power BI Desktop  
**Dataset:** 25,000 delivery records · 15 features · 9 partners · 5 regions  
**Analyst:** Anubhav Srivastava  

---

## The Business Problem

Logistics operations generate enormous volumes of transactional data — but without structured analysis, that data sits unused while managers make decisions based on gut feel or anecdotal reports.

The core challenge this dashboard addresses: **how do you identify what's actually driving delays and cost overruns when you have 25,000 deliveries spread across 9 courier partners, 5 regions, 4 delivery modes, and 6 weather conditions?**

Without a consolidated view, a logistics manager would need to:
- Manually compare partner performance across spreadsheets
- Guess at whether delays are regional, weather-related, or partner-specific
- Justify cost premiums (e.g. Same Day vs Standard) without delivery reliability data to back it up

This dashboard was built to eliminate that guesswork.

---

## Approach

### Data Assessment & Cleaning (Power Query)

The raw dataset required upfront triage before any modelling could begin.

Two columns — `delivery_time_hours` and `expected_time_hours` — were identified as corrupted on import: mixed data types, unparseable values, and missing entries that would have silently skewed any time-based analysis. Rather than impute or approximate, I made the deliberate call to **exclude both columns entirely** and scope the analysis to delay status, cost, ratings, and categorical breakdowns — where the data was clean and reliable.

Additional Power Query steps:
- Enforced correct data types across all 15 columns
- Created a custom `Delay Flag` column to enable CALCULATE-based filtering in DAX
- Validated row count post-transformation (25,000 records confirmed intact)

This upfront decision — to exclude corrupted fields rather than work around them — kept the analysis honest and the findings defensible.

### Data Model

Given the single-table structure of the dataset, no star schema was required. The model is a flat table with all DAX measures defined centrally, designed for readability and reuse across three report pages.

### DAX Measures

All KPIs are driven by six core measures:

```dax
Total Deliveries = COUNTROWS('Delivery_Logistics')

Delayed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "yes")

On Time Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "no")

Delay Rate = DIVIDE([Delayed Deliveries], [Total Deliveries], 0)

Failed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delivery_status] = "failed")

Avg Delivery Cost = AVERAGE('Delivery_Logistics'[delivery_cost])

Avg Rating = AVERAGE('Delivery_Logistics'[delivery_rating])
```

`DIVIDE` is used in place of a raw division operator throughout to handle zero-denominator scenarios gracefully — a small but important production habit.

### Report Design

The report is structured across three pages, each answering a distinct question a logistics manager would actually ask:

| Page | Question Answered |
|---|---|
| Operations Overview | What is our overall delivery health? Where are delays concentrated? |
| Partner & Cost Analysis | Which partners are underperforming? Is Same Day worth the premium? |
| Performance Deep Dive | Is this a regional problem or a systemic one? What does the full picture look like? |

A custom dark theme (`#1A0A2E` background, `#E91E8C` primary accent) was applied for visual consistency and readability. Conditional formatting — red/pink/green rule-based colour coding — is applied across all key visuals to make outliers immediately legible without requiring the viewer to read axis labels first.

A **custom tooltip page** was built and reused across all visuals, providing on-hover context without cluttering the canvas.

---

## Key Findings

### 1. Weather is the dominant delay driver — and it's not close

Stormy conditions produce a **41.45% delay rate**, more than 2.5× the rate seen in clear (17.43%) or cold (16.02%) weather. Rainy conditions follow at 37.35%.

**Business implication:** Weather-contingent routing protocols would have the single largest impact on delay reduction of any operational lever. Partners operating in storm-prone corridors should be evaluated on weather-adjusted performance, not raw delay rates.

---

### 2. Partner performance varies significantly — and volume doesn't explain it

Xpressbees carries a comparable delivery volume to Delhivery (~2,800 each) but posts a delay rate of **28.27%** versus Delhivery's **24.80%** — a 3.5 percentage point gap that compounds significantly at scale.

FedEx stands out as the strongest overall performer: **3.70 customer rating** (highest across all 9 partners) combined with a below-average delay rate of **25.16%**.

**Business implication:** Volume-based partner contracts may be rewarding underperforming couriers. SLA renegotiation should be data-led, with delay rate as a primary contractual metric.

---

### 3. Same Day costs 13% more with no reliability advantage

Same Day delivery averages **$930** versus **$819** for Standard — a **$111 premium per delivery**. Despite this, delay rates across modes show Express is operationally the most problematic.

Customers paying for speed are not getting proportionally better reliability.

**Business implication:** The pricing model for premium delivery tiers needs review. Either reliability must improve to justify the premium, or the price differential needs to be restructured to reflect actual performance.

---

### 4. Regional consistency points to a systemic problem — not a geographic one

All 5 regions fall within a narrow **25.80%–27.25% delay band**. This is a critical finding: it rules out geography as a root cause.

When delays are this evenly distributed across regions, the problem is structural — most likely linked to partner SLAs, package handling standards, or system-wide weather exposure. No single region represents a quick fix.

**Business implication:** Regional interventions alone will not move the needle. The fix needs to happen at the partner and process level, not the geography level.

---

## Analytical Decisions Worth Noting

| Decision | Rationale |
|---|---|
| Excluded `delivery_time_hours` and `expected_time_hours` | Both columns were corrupted on import. Imputing values would have introduced false precision into the most important metrics. |
| Used `DIVIDE` instead of `/` for all rate calculations | Prevents silent errors on zero-denominator slices (e.g. filtering to a partner with no delayed deliveries in a region) |
| Three-page report structure | Each page answers a distinct stakeholder question — avoids information overload on a single canvas |
| Conditional formatting on all key visuals | Reduces cognitive load — outliers are immediately visible without reading axis labels |
| Custom tooltip page | Reused across all visuals for consistent on-hover context without canvas clutter |

---

## Data Limitations

Being explicit about data limitations is part of responsible analysis:

- **Synthetic dataset** — findings are illustrative and should not be applied to real logistics operations without validation against live data
- **No date column** — temporal trend analysis (seasonality, week-on-week improvement) was not possible
- **Customer ratings cluster tightly** (3.61–3.70 across all partners) — insufficient spread for meaningful differentiation on this dimension
- **Corrupted time columns** — on-time performance by exact hours could not be calculated; delay status (yes/no) was used as a proxy

---

## Skills Demonstrated

- **Power Query** — data type enforcement, field exclusion decisions, custom column creation
- **DAX** — CALCULATE, DIVIDE, COUNTROWS, AVERAGE with context-aware filtering
- **Multi-page report architecture** — structured around stakeholder questions, not data availability
- **Conditional formatting** — rule-based colour coding for instant outlier identification
- **Custom tooltip pages** — reusable across all visuals
- **Data storytelling** — insight-led layout with findings written for a business audience, not a technical one
- **Analytical integrity** — explicit documentation of data limitations and methodological decisions

---

## Repository Contents

| File | Description |
|---|---|
| `Delivery_Logistics.csv` | Raw dataset (25,000 delivery records) |
| `Delivery_Logistics_Dashboard.pbix` | Power BI project file |
| `Delivery_Logistics_Dashboard.pdf` | Exported dashboard (all 3 pages) |
| `README.md` | Project overview and DAX reference |
| `case-study.md` | This file — business narrative and analytical deep dive |

---

*Built by Anubhav Srivastava · [GitHub](https://github.com/asgeek96) · [LinkedIn](https://linkedin.com/in/asgeek)*
