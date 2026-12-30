### 🚚 Delivery Logistics Performance Dashboard

<p align="center">
  <a href="https://github.com/asgeek96/delivery-logistics-powerbi-dashboard">
    <img width="900" alt="Delivery Logistics Performance Dashboard" src="https://github.com/asgeek96/delivery-logistics-powerbi-dashboard/blob/main/Logistics%20%26%20Delivery%20Performance%20Tracker/Screenshot/Operations%20Overview.png">
  </a>
</p>

An end-to-end logistics analytics project built with **SQL Server, SSIS and Power BI**. The solution uses a dedicated SQL Server database and a separate SSIS ETL package to process source data before reporting and analysis in Power BI.

The 3-page dashboard analyses **25,000 deliveries** across 9 partners, 5 regions, 6 weather conditions and 4 delivery modes.

**DAX measures:** Delay Rate, Average Delivery Cost, Average Rating, Failed Deliveries and On-Time Deliveries.

**Key findings:** Stormy conditions show a 41.45% delay rate (around 2.5× the clear-weather rate). Same Day delivery costs approximately 13% more than Standard in this dataset, without a corresponding reliability advantage.

🔗 [View Project](https://github.com/asgeek96/delivery-logistics-powerbi-dashboard) · 📖 [Read Case Study](https://github.com/asgeek96/delivery-logistics-powerbi-dashboard/blob/main/Logistics%20%26%20Delivery%20Performance%20Tracker/docs/case-study.md)

---

## End-to-End Data Pipeline

```text
Source data (CSV / Excel)
        |
        v
SSIS ETL package
(Extract, transform and load)
        |
        v
Dedicated SQL Server database
        |
        v
Power BI data model and reports
```

The project has its own SQL Server database and SSIS package. The pipeline prepares source data for reporting, while Power BI is used for data modelling, DAX calculations, visual analysis and interactive exploration.

## Dashboard Pages

### Page 1 — Operations Overview
High-level KPIs and delivery performance breakdown by weather condition and delivery status.

### Page 2 — Partner & Cost Analysis
Partner-level delay rates, average delivery costs by mode, and a summary comparing all 9 partners across key metrics.

### Page 3 — Performance Deep Dive
Regional delay analysis, vehicle type breakdown, package cost comparison, and interactive filtering by region and weather condition.

## Key Findings

1. **Weather and delays:** Stormy conditions show a 41.45% delay rate — more than 2.5× the rate seen in clear (17.43%) or cold (16.02%) weather. Rainy conditions follow at 37.35%.
2. **Partner performance:** Xpressbees has a 28.27% delay rate, compared with 24.80% for Delhivery. FedEx has the highest customer rating (3.70) and a 25.16% delay rate in this dataset.
3. **Delivery mode and cost:** Same Day delivery costs an average of $930 versus $819 for Standard. The higher price does not show a clear reliability advantage in this dataset.
4. **Regional comparison:** The five regions have delay rates within a relatively narrow 25.80%–27.25% band.

## Data Limitations

- Dataset is synthetic; findings are illustrative and do not represent a real logistics operation.
- `delivery_time_hours` and `expected_time_hours` columns were corrupted on import and excluded from analysis.
- Customer ratings cluster tightly between 3.61–3.70.
- No date column is available, so temporal trend analysis could not be performed.

## Files in This Repository

| File | Description |
|---|---|
| `Delivery_Logistics.csv` | Source dataset (25,000 delivery records) |
| `Delivery_Logistics_Dashboard.pbix` | Power BI project file |
| `Delivery_Logistics_Dashboard.pdf` | Exported dashboard (all 3 pages) |
| `README.md` | Project overview and documentation |

## DAX Measures Used

```DAX
Total Deliveries = COUNTROWS('Delivery_Logistics')
Delayed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "yes")
On Time Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delayed] = "no")
Delay Rate = DIVIDE([Delayed Deliveries], [Total Deliveries], 0)
Failed Deliveries = CALCULATE([Total Deliveries], 'Delivery_Logistics'[delivery_status] = "failed")
Avg Delivery Cost = AVERAGE('Delivery_Logistics'[delivery_cost])
Avg Rating = AVERAGE('Delivery_Logistics'[delivery_rating])
```

## Tools & Skills Demonstrated

- **SQL Server:** dedicated project database for the reporting pipeline
- **SSIS:** separate ETL package for extracting, transforming and loading source data
- **Power BI Desktop:** multi-page report design, data modelling and DAX
- **Power Query:** data type validation, data preparation and removal of unusable fields
- Conditional formatting, custom tooltip page and interactive slicers
- Data analysis and insight-led reporting

## Dataset Source

Delivery Logistics dataset — available on [Kaggle](https://www.kaggle.com).
