### 🚚 Delivery Logistics Performance Dashboard
<p align="center">
  <a href="https://github.com/asgeek96/delivery-logistics-powerbi-dashboard">
    <img width="900" alt="Delivery Logistics Performance Dashboard" src="https://github.com/asgeek96/delivery-logistics-powerbi-dashboard/blob/main/Logistics%20%26%20Delivery%20Performance%20Tracker/Screenshot/Operations%20Overview.png" width="900">
  </a>
</p>
3-page Power BI dashboard analysing 25,000 deliveries across 9 partners, 5 regions, 6 weather conditions & 4 delivery modes  
**DAX:** Delay Rate, Avg Delivery Cost, Avg Rating, Failed Deliveries, On Time Deliveries  
**Key Finding:** Stormy conditions drive 41.45% delay rate — 2.5× clear weather; Same Day costs 13% more with no reliability advantage  
Conditional formatting, custom tooltip page, rule-based colour coding, interactive region & weather slicers

🔗 [View Project](https://github.com/asgeek96/delivery-logistics-powerbi-dashboard) · 📖 [Read Case Study](https://github.com/asgeek96/delivery-logistics-powerbi-dashboard/blob/e7ba4069e6206fd98eefd166044b72b668ba1f95/Logistics%20%26%20Delivery%20Performance%20Tracker/docs/case-study.md)

---

## Dashboard Pages

### Page 1 — Operations Overview
High-level KPIs and delivery performance breakdown by weather condition and delivery status.

### Page 2 — Partner & Cost Analysis
Partner-level delay rates, average delivery costs by mode, and a full summary table comparing all 9 partners across key metrics.

### Page 3 — Performance Deep Dive
Regional delay analysis, vehicle type breakdown, package cost comparison, and interactive filtering by region and weather condition.

---

## Key Findings

**1. Weather is the strongest delay driver**
Stormy conditions produce a 41.45% delay rate — more than 2.5× the rate seen in clear (17.43%) or cold (16.02%) weather. Rainy conditions follow closely at 37.35%. Recommendation: logistics teams should build weather-contingent routing protocols for stormy and rainy conditions.

**2. Xpressbees has the highest delay rate despite similar volume**
At 28.27%, Xpressbees delays outpace the best-performing partner Delhivery (24.80%) by 3.5 percentage points across comparable delivery volumes (~2,800 each). FedEx leads on customer rating (3.70) while also maintaining a below-average delay rate (25.16%) — making it the strongest overall performer.

**3. Same Day delivery costs 13% more than Standard with no reliability advantage**
Same Day costs an average of $930 vs $819 for Standard — a $111 premium. Despite the higher cost, delay rates across modes show Express is the most problematic operationally. Customers paying a premium for speed are not getting proportionally better reliability.

**4. Regional delay rates are remarkably consistent — pointing to systemic issues**
All 5 regions fall within a narrow 25.80%–27.25% delay band, suggesting the delay problem is not geographic but structural — likely linked to partner SLAs, package handling, or weather exposure across all regions equally. No single region stands out as a quick fix.

---

## Data Limitations

- Dataset is synthetic — findings are illustrative and not based on a real logistics operation
- `delivery_time_hours` and `expected_time_hours` columns were corrupted on import and excluded from analysis
- Customer ratings are on a 1–5 scale but cluster tightly between 3.61–3.70, limiting differentiation
- No date column available — temporal trend analysis could not be performed

---

## Files in This Repository

| File | Description |
|---|---|
| `Delivery_Logistics.csv` | Raw dataset (25,000 delivery records) |
| `Delivery_Logistics_Dashboard.pbix` | Power BI project file |
| `Delivery_Logistics_Dashboard.pdf` | Exported dashboard (all 3 pages) |
| `README.md` | This file |

---

## DAX Measures Used

```
Total Deliveries = COUNTROWS('Delivery_Logistics')

Delayed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "yes")

On Time Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "no")

Delay Rate = DIVIDE([Delayed Deliveries], [Total Deliveries], 0)

Failed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delivery_status] = "failed")

Avg Delivery Cost = AVERAGE('Delivery_Logistics'[delivery_cost])

Avg Rating = AVERAGE('Delivery_Logistics'[delivery_rating])
```

---

## Tools & Skills Demonstrated

- Power BI Desktop (multi-page report design, dark theme, DAX)
- Power Query (data type fixes, custom columns, removing corrupted fields)
- Conditional formatting (rule-based color coding — red/pink/green across charts)
- DAX measures (CALCULATE, DIVIDE, AVERAGE, COUNTROWS)
- Custom tooltip page (reusable across all visuals)
- Interactive slicers (region and weather filtering across full page)
- Data storytelling (insight-led layout, analyst brief)

---

## Design Theme

This dashboard uses a custom dark purple theme inspired by modern BI design:
- Background: `#1A0A2E`
- Visual cards: `#2D1B4E`
- Primary accent: `#E91E8C` (hot pink)
- Secondary accent: `#00BCD4` (cyan)
- Success color: `#00E676` (green)
- Danger color: `#EF233C` (red)

---

## Dataset Source

Delivery Logistics dataset — available on [Kaggle](https://www.kaggle.com)
