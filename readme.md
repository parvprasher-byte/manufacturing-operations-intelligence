# Manufacturing Operations Intelligence System

**By Parv Prasher** · B.Tech Production & Industrial Engineering (2nd Year), Punjab Engineering College (PEC), Chandigarh

An end-to-end manufacturing data analytics portfolio project converting 180 days of messy, **synthetically simulated** factory MES/ERP data across 6 normalized tables (3 production lines, 3 shifts, 9 machines, 6 SKUs) into a single connected system—answering one core operational question:

> *"Where are we losing time, speed, quality, or money—and which machines, shifts, or products need attention first?"*

> **Data Disclaimer:** All datasets in this repository are **synthetically generated** using Python for portfolio and educational purposes. They do **not** represent real factory, company, or proprietary manufacturing data.

## Tech Stack & Pipeline

```
Python (Pandas)  →  Microsoft Excel  →  MySQL  →  Power BI (DAX)
 Data Sim & ETL     Shift QA Report   Warehouse   3-Page Dashboard

```

| Stage | Tool | Purpose | 
| ----- | ----- | ----- | 
| **1. Data Simulation & Cleaning** | Python, Pandas (Google Colab) | Generate 180 days of factory logs with realistic messy-data bugs (`generate_raw_data.py`), then inspect and clean duplicates, nulls, casing, negative durations, and invalid math. | 
| **2. Shift QA & Handoff** | Microsoft Excel (`shift_qa_summary.xlsx`) | `XLOOKUP` reference columns, shift-level Availability/Performance/Quality/OEE calculations, Pivot Table, and Red–Yellow–Green conditional formatting. | 
| **3. Data Warehouse** | MySQL (`manufacturing_ops`) | Normalized 6-table relational schema with Primary/Foreign Keys and 5 reusable KPI SQL views to verify Excel metrics and run cross-table analysis. | 
| **4. Interactive BI** | Power BI Desktop (`manufacturing_ops.pbix`) | Direct connection to MySQL base tables (Star Schema) with modular DAX measures and 3 interactive, slicer-driven dashboard pages. | 

## Dataset Overview (6 Normalized Tables)

| Table | Type | Rows (Raw → Clean) | Key Cleaning Fixes | 
| ----- | ----- | ----- | ----- | 
| `dim_machines` | Dimension | 9 → 9 | Machine directory (`M-01`–`M-09`, `Line_1`–`Line_3`), ideal cycle times, maintenance intervals. | 
| `dim_products` | Dimension | 6 → 6 | Product catalog (`SKU-101`–`SKU-106`), unit cost, selling price, daily targets. | 
| `clean_production_runs` | Fact | 1,645 → 1,620 | Removed 25 duplicate `run_id`s, handled blank `operator_id`s, standardized shift/line casing & dates, fixed negative cycle times and `good_units > total_units`. | 
| `clean_downtime_logs` | Fact | 1,156 → 1,144 | Removed 12 duplicate `event_id`s, fixed 7 null and 7 negative `duration_min` values, stripped trailing spaces and standardized `downtime_reason` (`Tool_Wear`, `Sensor_Fault`). | 
| `clean_raw_quality_inspection` | Fact | 1,386 → 1,386 | Filled 22 null `scrap_cost_usd` values via merge, standardized `severity` casing and date formats. | 
| `clean_raw_inventory_movements` | Fact | 1,080 → 1,080 | Verified stock balance math (`opening + produced - shipped == closing`), standardized `stockout_flag` (`0`/`1` → `No`/`Yes`). | 

## Data Model & Table Relationships (Star Schema)

Rather than importing disconnected, pre-aggregated SQL views, Power BI and MySQL use a normalized **Star Schema** with 2 dimension tables filtering 4 fact tables (`1 → *` relationships):

| Parent Table (1) | Child Table (\*) | Join Key | Purpose | 
| ----- | ----- | ----- | ----- | 
| `dim_machines` | `clean_production_runs` | `machine_id` | Links production output & runtime to each machine and line (`Line_1`–`Line_3`). | 
| `dim_machines` | `clean_downtime_logs` | `machine_id` | Links breakdown events to machines so `MTBF` filters **both** runtime and breakdowns together. | 
| `dim_products` | `clean_production_runs` | `product_id` | Links SKU unit cost and targets to shift production runs. | 
| `dim_products` | `clean_raw_quality_inspection` | `product_id` | Enables SKU-level scrap cost & defect analysis. | 
| `dim_products` | `clean_raw_inventory_movements` | `product_id` | Enables SKU-level closing stock & stockout tracking. | 
| `clean_production_runs` | `clean_downtime_logs` | `run_id` | Connects unplanned breakdowns to the exact shift run (used in SQL `vw_machine_reliability`). | 
| `clean_production_runs` | `clean_raw_quality_inspection` | `run_id` | Connects inspection defect logs to the exact shift run. | 

## OEE Calculation & Weighting Methodology

OEE (Overall Equipment Effectiveness) is calculated from its three standard components:

* **Availability** = `actual_runtime_min / planned_time_min`

* **Performance** = `(total_units × ideal_cycle_time_sec) / (60 × actual_runtime_min)`

* **Quality** = `good_units / total_units`

* **OEE** = `Availability × Performance × Quality`

### Reliability Metrics (Unplanned Breakdowns Only: `is_planned = 0`)
- **MTBF (Mean Time Between Failures, hrs)** = `SUM(actual_runtime_min) / (unplanned_breakdowns × 60)` *(average hours a machine runs before breaking down — higher is better)*
- **MTTR (Mean Time To Repair, min)** = `SUM(unplanned_duration_min) / unplanned_breakdowns` *(average minutes to repair a breakdown — lower is better)*
  
### Weighting Approach (Ratio of Sums vs. Simple Averages)

* **Weighted (Power BI DAX — Source of Truth):** Every card and visual computes **ratio of sums** across the active filter context (using `SUMX` for row-by-row `total_units * ideal_cycle_time_sec` before dividing by `60 * SUM(actual_runtime_min)`). This prevents short runs from carrying the same weight as full shifts and avoids the `SUM(A) × SUM(B)` multiplication trap. **Result: 82.28% plant-wide OEE.**

* **Unweighted (SQL `vw_oee_summary` / Excel quick check):** Row-level ratios averaged by shift and line (`AVG(...)`) produce a close directional check (**82.23%** overall in MySQL), which validates the underlying math while confirming why Power BI uses weighted DAX for exact totals.

* **Note on Scrap Cost Granularity:** Run-level scrap cost (`clean_production_runs`: **\$4,441,043**) multiplies every scrapped unit by SKU unit cost, while inspection-level scrap cost (`clean_raw_quality_inspection`: **\$3.21M**) sums logged quality inspection events.

## Key Operational Findings

### 1. Executive OEE (`vw_oee_summary` & Power BI Page 1)

* **Plant-wide OEE:** **82.28%** (Availability: **96.04%** · Performance: **88.60%** · Quality: **96.69%**)

* **Shift Breakdown:**

  * `Shift_A`: **84.71% OEE** (`90.93%` Performance)

  * `Shift_B`: **84.20% OEE** (`90.46%` Performance)

  * `Shift_C`: **77.87% OEE** (`84.37%` Performance) — lowest cell: `Line_2` / `Shift_C` (**77%**)

* **Root Cause:** Availability and Quality stay nearly flat across shifts; the \~6–7 point OEE drop on **Shift C** is driven almost entirely by **Performance (speed loss)**.

### 2. Machine Reliability & Downtime Pareto (`vw_machine_reliability`, `vw_downtime_pareto` & Power BI Page 2)

* **Total Unplanned Downtime:** **448 breakdowns** · **16,995.60 min (17.00K)** · Plant MTBF: **27.78 hrs** · Plant MTTR: **37.94 min**

* **Machine Reliability (MTBF / MTTR):**

  * Worst MTBF: **`M-04`** (**24.61 hrs** MTBF · **42.81 min** MTTR)

  * Best MTBF: **`M-03`** (**35.13 hrs** MTBF · **42.97 min** MTTR — runs \~43% longer between failures than `M-04`)

  * Fastest MTTR: **`M-02`** (**32.38 min** MTTR · **29.77 hrs** MTBF)

* **Pareto 80/20 Breakdown — Just 3 causes drive 79.65% of all unplanned downtime:**

  1. `Tool_Wear`: **6,189.65 min** (**36.42%**)

  2. `Sensor_Fault`: **4,393.55 min** (**25.85%**)

  3. `Material_Jam`: **2,953.10 min** (**17.38%**)

### 3. Quality, Cost of Poor Quality & Inventory Risk (`vw_defect_cost`, `vw_inventory_risk` & Power BI Page 3)

* **Scrap Volume & Cost:** **56,214 total scrap units** · **\$4,441,043** run-level scrap cost · **\$3.21M** logged inspection defect cost. *(Note: raw unit costs are denominated in USD; some local Excel/Power BI screenshots display system currency formatting.)*

* **Top Cost Driver:** **Gearbox Housing (`SKU-104`, \$165/unit)** — `Surface_Scratch` (**\$338,415.00**, 2,411 defects), followed by `Dimensional_Out_of_Spec` (**\$314,242.50**, 2,227 defects). High unit cost—not just defect volume—drives scrap spend.

* **Highest Single Defect Volume:** **Precision Axle Shaft (`SKU-101`)** — `Dimensional_Out_of_Spec` (**3,420 defects**).

* **Inventory & Stockout Risk (12 total stockout days):**

  * **`SKU-101` (`Precision Axle Shaft`):** Most stockout days (**3**).

  * **`SKU-104` (`Gearbox Housing`):** Lowest daily demand (**202.13 units/day**) yet holds **113,709 avg units**.

  * **`SKU-106` (`Sensor Mounting Flange`):** Fastest-moving SKU (**353.10 units/day**) with the tightest buffer (**90,514 avg units**).

## SQL Views Built (`manufacturing_ops`)

| View Name | Analytical Purpose | 
| ----- | ----- | 
| `vw_oee_summary` | Verifies shift- and line-level Availability, Performance, Quality, and OEE against Excel. | 
| `vw_machine_reliability` | Calculates total operating time, unplanned breakdowns, and repair minutes per machine (`M-01`–`M-09`) for MTBF & MTTR. | 
| `vw_downtime_pareto` | Ranks unplanned downtime reasons with event counts, minutes lost, and window-function running totals for Pareto 80/20 analysis. | 
| `vw_defect_cost` | Breaks down defect quantity, rework quantity, and total scrap cost by product and defect type. | 
| `vw_inventory_risk` | Summarizes average closing stock, average daily shipments, and stockout days by SKU. | 

## Power BI Dashboard (`manufacturing_ops.pbix`)

### Page 1 — Executive OEE

Shift Tile slicer, 4 weighted KPI cards (`OEE`, `Performance`, `Quality`, `Availability`), conditional-formatted Line × Shift matrix, and Shift OEE vs. Performance column chart.

### Page 2 — Downtime & Bottlenecks

Line Tile slicer, 4 modular KPI cards (`Unplanned Breakdowns`, `Unplanned Repair Time`, `MTBF`, `MTTR`), machine-level MTBF chart (sliced via `dim_machines`), and downtime reason Pareto chart.

### Page 3 — Quality & Inventory

Product SKU slicer, 3 KPI cards (`Total Scrap Cost`, `Total Scrap Units`, `Total Stockout Days`), and SKU-level comparisons of scrap cost, scrap units, and stockout days.

## Actionable Recommendations

1. **Close the Shift C speed gap:** Audit staffing, changeover practices, and machine speed settings on **Shift C** (`84.37%` Performance vs. `90–91%` on Shifts A/B) to lift plant OEE from **82.28%**.

2. **Prioritize preventive maintenance on `M-04`:** Schedule targeted inspections on `M-04` (worst MTBF at **24.61 hrs**).

3. **Attack the top 3 downtime modes:** Standardize tool-replacement intervals, sensor calibration, and jam-clearing SOPs to address **79.65%** of unplanned downtime.

4. **Reduce high-value cosmetic scrap:** Investigate handling/packaging defects causing `Surface_Scratch` on **Gearbox Housing (`SKU-104`)**—the single largest defect cost driver (**\$338,415**).

5. **Rebalance buffer stock:** Add safety stock for **`SKU-101`** (3 stockout days) and monitor **`SKU-106`** (fastest mover, tightest buffer), while reviewing excess stock tied up in slow-moving **`SKU-104`**.

## How to Reproduce This Project

### Prerequisites

* Python 3.9+ (`pandas`, `numpy`) or Google Colab

* Microsoft Excel (365 / 2021+ for `XLOOKUP`)

* MySQL Server 8.0+ & MySQL Workbench

* Power BI Desktop (with MySQL Connector/NET installed)

### Step-by-Step Setup

1. **Clone the repository**

   ```
   git clone <your-repo-url>
   cd manufacturing-operations-intelligence
   
   ```

2. **Generate & clean the data (Python / Colab)**

   * Run `scripts/generate_raw_data.py` to regenerate the 6 raw CSVs under `data/raw/`.

   * Open `scripts/etl_clean.ipynb` in Google Colab (or Jupyter) to produce the 6 cleaned CSVs in `data/clean/`.

3. **Open the Excel QA report**

   * Open `excel/shift_qa_summary.xlsx` and click **Data → Refresh All** to verify the Shift-by-Line Pivot Table.

4. **Build the MySQL warehouse**

   * Create a database named `manufacturing_ops` in MySQL Workbench.

   * Run `sql/schema.sql` to create all 6 tables with Primary/Foreign Keys.

   * Import the 6 cleaned CSVs from `data/clean/` (ensure date columns stay in `yyyy-mm-dd` format before importing to avoid MySQL Error 1292).

   * Run `sql/kpi_views.sql` to build all 5 analytical views.

5. **Launch the Power BI dashboard**

   * Open `powerbi/manufacturing_ops.pbix` in Power BI Desktop.

   * Go to **Transform data → Data source settings**, update the MySQL server/database credentials to point to your local `manufacturing_ops` instance, and click **Refresh**.

## Repository Structure

```
manufacturing-operations-intelligence/
├── data/
│   ├── raw/                     # 6 simulated raw CSVs
│   └── clean/                   # 6 cleaned CSVs loaded into Excel & MySQL
├── scripts/
│   ├── generate_raw_data.py     # Synthetic MES/ERP factory data generator
│   └── etl_clean.ipynb          # Google Colab / Pandas cleaning notebook
├── excel/
│   └── shift_qa_summary.xlsx    # Shift QA workbook with XLOOKUP & Pivot Table
├── sql/
│   ├── schema.sql               # 6-table DDL with PK/FK constraints
│   └── kpi_views.sql            # 5 analytical SQL views
├── powerbi/
│   └── manufacturing_ops.pbix   # 3-page interactive Power BI dashboard
├── docs/
│   ├── screenshots/             # Exported Power BI PNGs embedded above
│   │   ├── page1_executive_oee.png
│   │   ├── page2_downtime_bottlenecks.png
│   │   └── page3_quality_inventory.png
│   └── Manufacturing_Operations_Intelligence_System.pdf
└── README.md

```

## 
