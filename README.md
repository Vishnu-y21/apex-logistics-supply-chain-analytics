# Apex Logistics — End-to-End Supply Chain & Delivery Performance Analytics

> **Portfolio Case Study Disclaimer:** *Apex Logistics is a conceptual brand built on a synthetic logistics & supply chain dataset (10,000 simulated shipments, FY 2024–25) to demonstrate an end-to-end Data Analytics & Business Intelligence workflow.*

## Executive Overview

**Apex Logistics** operates a nationwide multi-modal freight network connecting **2,000 customer accounts** across **50 regional warehouses** and **25 carriers** (Air, Rail, and Surface). Between August 2024 and July 2025, the network moved **10,000 shipments** representing **\$92.88M** in total freight spend.

This project transforms raw multi-table operational data into an executive decision suite—moving seamlessly from **Excel data preparation and exploratory analysis**, through **SQL Server (SSMS 22) validation and deep-dive querying**, into an interactive **5-page dark-mode Power BI dashboard** designed in **Figma**.

### Headline KPIs (Anchored to Reference Date: `2025-07-31`)

| Metric | Value | Business Context | 
| ----- | ----- | ----- | 
| **Total Shipments** | **10,000** | 84.72% Delivered · 10.42% Delayed · 4.86% Cancelled | 
| **Total Freight Spend** | **\$92.88M** | Avg \$9,288 / shipment · North & South drive 48% ($44.55M) | 
| **Avg Delivery Time** | **5.53 Days** | 2,930 shipments (29.3%) exceed 7 days in transit | 
| **Network Return Rate** | **10.41%** | 1,041 returned orders (\~\$9.7M outbound freight exposure) | 
| **Median Cost / kg** | **\$347.04** | vs. \$919/kg Mean (2.6× skew from lightweight long-haul outliers) | 
| **Avg Carrier On-Time %** | **83.80%** | Only 4 of 25 carriers exceed the 95% SLA benchmark | 
| **180-Day Churn Risk** | **182 Accounts** | 167 inactive >180 days + 15 never ordered (9.1% of customer base) | 

## End-to-End Analytics Architecture

```
Raw Multi-Table Dataset (Excel)
        │
        ▼
[1] Microsoft Excel — Data Cleaning, Lookups, Pivot Tables & 18 Analytical Tasks
        │  (Exported clean CSVs to preserve single source of truth)
        ▼
[2] SQL Server (SSMS 22) — Relational Schema Ingestion, Cross-Tool Validation & 13 Deep-Dive Queries
        │  (Verified row counts, NULLs, edge cases, CTEs, DENSE_RANK)
        ▼
[3] Power BI Desktop — Star Schema Data Model, 15+ DAX Measures & Synced Button Slicers
        │  (1:Many single-direction relationships + Dim_Date + _Measures)
        ▼
[4] Figma UI/UX — Dark-Mode Glassmorphic 1920×1080 Canvas & Custom 3D Fleet Home Page
        │
        ▼
[5] Business Insights, Cross-Tool Validation & Executive Recommendations

```

## Data Model & Technical Highlights

* **Star Schema Design:** `shipments` (Fact, 10,000 rows at 1 row = 1 shipment) linked via single-direction `1:*` relationships to `customers` (2,000), `warehouse` (50), `carriers` (25), and `Dim_Date`.

* **Key DAX Engineering (`_Measures`):**

  * Time Intelligence anchored deterministically to `2025-07-31` (`Active Customers (Last 30D)`, `Return Rate Recent 6M`, `Churn Risk Customers (180D+)`).

  * Statistical robustness: `Median Cost per kg` (`MEDIANX`) to counter the 2.6× outlier skew exposed in the Weight vs. Cost scatter analysis.

  * Composite KPI: `Carrier Efficiency Score` (`60% On-Time % + 40% Cost Efficiency`).

  * Dynamic `fx` conditional formatting measures (`Top5 Carrier Color`, `Efficiency Bar Color`, `Warehouse Return Color`, `Customer Tier Color`, `Recency Bucket Color`) and custom inline percentage data labels (`1,818 (90.9%)`).

* **Interactive UX:** Globally synced **Button Slicers** (`Region`, `Delivery Mode`, `Loyalty Tier`) + **Clear All Slicers** reset + seamless **Home Page** module navigation.

## Dashboard Showcase

> *Tip: Place your exported high-resolution PNG screenshots inside an `/images` folder using the filenames below so they render automatically on GitHub.*

### 0. Executive Home Page
![Home Page](Images/home_page.png)
*Custom dark-mode landing experience featuring 3D multi-modal Apex Logistics fleet visuals and one-click navigation into all four analytical modules.*

### 1. Executive Overview
![Executive Overview](Images/executive_overview.png)
*Tracks top-level network KPIs (`10,000` shipments, `$92.88M` spend, `5.53` avg days, `10.41%` returns, `2,930` >7D delays), monthly Dispatch vs. Delivery trends, status breakdown donut, and regional outcomes.*

### 2. Carrier & Delivery Performance
![Carrier & Delivery Performance](Images/carrier_delivery_performance.png)
*Benchmarks all 25 carriers (`83.80%` avg on-time), highlights high-volume SLA bottleneck **`CR021` (`76.0%` on-time)**, ranks composite efficiency leaders (**`CR010` at `92.74`**), and tracks transit duration by mode over time.*

### 3. Cost & Returns Deep Dive
![Cost & Returns Deep Dive](Images/cost_returns_deep_dive.png)
*Identifies **`WH048` (`17.84%`)** as the #1 return hotspot, reveals zero weight-to-cost correlation (`r = -0.005`) with outlier `SHP17722` (`0.56 kg | $28.4K`), compares mode return rates (`Rail` highest at `11.15%`), and breaks down regional freight spend.*

### 4. Customer Loyalty & Churn
![Customer Loyalty & Churn](Images/customer_loyalty_churn.png)
*Surfaces top-spending Silver accounts (`Katherine Smith — $157.1K`, `Amanda Simmons — $145.3K`, `Jennifer Wiggins — $140.8K`), compares tier spend vs. return rate, lists **206 frequent returners** (`2+` returns), and segments **182 churn-risk accounts**.*

## Key Business Insights & Strategic Recommendations

1. **Fix the High-Volume Carrier Bottleneck (`CR021`):**

   * *Finding:* `CR021` handles #4 network volume (`428` shipments, `$4.18M`) at just `76.0%` on-time (`-7.8 pp` below average), while `CR010` (`92.74`) and `CR002` (`91.75`) deliver top composite efficiency.

   * *Action:* Put `CR021` on a 60-day SLA remediation plan and shift 20–30% of volume to `CR010`, `CR002`, and `CR016`.

2. **Eliminate Reverse-Logistics Hotspots (`WH048` & Rail Mode):**

   * *Finding:* `WH048` (Central) records a `17.84%` return rate (`+7.43 pp` over average), and `Rail` leads return rates at `11.15%` with no speed advantage over Surface (`5.52d`, `10.08%`).

   * *Action:* Audit QA/packaging at the top 5 return hubs (`WH048, WH032, WH030, WH031, WH009`) and shift fragile freight off Rail.

3. **Restructure Lightweight Long-Haul Tariffs:**

   * *Finding:* Zero weight-cost correlation (`r = -0.005`) creates extreme outliers (`SHP17722`: `0.56 kg`, `$28.4K`), inflating mean cost/kg (`$919`) to 2.6× the median (`$347.04`).

   * *Action:* Track Median Cost/kg as the finance benchmark and negotiate a dedicated `<5 kg` parcel rate tier.

4. **Automate Loyalty Upgrades & Win-Back Campaigns:**

   * *Finding:* Top 3 individual spenders (`$443K+` combined) remain in Silver tier; return rates are flat across tiers (`10.3%–10.5%`); `182` accounts are at 180-day churn risk (`167` lapsed + `15` never ordered).

   * *Action:* Implement spend-triggered tier upgrades, establish a VIP carrier lane for Gold/Platinum accounts, and launch win-back outreach for the `182` at-risk accounts.

## Data Quality & Analytical Notes

* **Intentional NULLs Preserved:** `486` cancelled shipments (`4.86%`) contain `NULL` `Delivery_Date` values—left blank intentionally so average transit time (`5.53` days) reflects only the `9,514` delivered/delayed shipments.

* **Synthetic Address Artifact:** SQL cross-check confirmed `0` exact matches between `customers.City` (1,846 unique) and `shipments.Customer_City` (7,739 unique); documented transparently as a synthetic data artifact rather than silently altered.

* **Duplicate Customer Names Handled:** All customer-level charts group by `Customer_Name (Customer_ID)` to prevent merging distinct individuals sharing the same name.

* **Cross-Tool Integrity:** Cleaned Excel tabs were exported to CSV and loaded directly into SQL Server (`SSMS 22`) and Power BI—ensuring 100% metric alignment across all three tools.

* ## Repository Structure

```text
apex-logistics-supply-chain-analytics/
├── Data/
│   ├── Clean Data/
│   │   ├── Logistics_Working_Excel.xlsx        
│   │   ├── carriers.csv                        
│   │   ├── customers.csv                       
│   │   ├── shipments.csv                      
│   │   └── warehouse.csv                       
│   └── Raw Data/
│       └── Logistics_SupplyChain_Analysis_Ready.xlsx
├── Images/
│   ├── Apex Logistics Airliner Cutout.png     
│   ├── Apex Logistics Ship and Truck.png       
│   ├── home_page.png                           
│   ├── executive_overview.png                  
│   ├── carrier_delivery_performance.png        
│   ├── cost_returns_deep_dive.png              
│   └── customer_loyalty_churn.png              
├── Power BI/
│   ├── Theme.json.json                         
│   └── logistics_analytics_power_bi.pbix       
├── SQL/
│   └── Logistics_SQL_Analysis.sql              
├── Apex Logistics Business Analysis Report.pdf 
├── Project Brief.pdf                          
└── README.md
```

## 

**Vishnu Yadav**

 Data & Business Intelligence Analyst

*Tools:* Microsoft Excel · SQL Server (SSMS) · Power BI (DAX) · Tableau · Python · Figma

*If you found this end-to-end analytics project helpful, feel free to star the repository or connect on LinkedIn!*
