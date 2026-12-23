"""
Manufacturing Operations Intelligence System - Raw Data Generator
Generates 6 realistic, intentionally messy MES/ERP CSV tables for 180 days of
multi-line factory operations.
"""

import os
from datetime import datetime, timedelta
import numpy as np
import pandas as pd


def main(output_dir: str = "raw_data", seed: int = 42) -> None:
    rng = np.random.default_rng(seed)
    os.makedirs(output_dir, exist_ok=True)

    start_date = datetime(2026, 1, 1)
    num_days = 180
    dates = [start_date + timedelta(days=i) for i in range(num_days)]

    # 1. Dimension: Machines (9 machines across 3 lines)
    machines = pd.DataFrame([
        ("M-01", "CNC Lathe A1", "Line_1", "CNC_Lathe", 2021, 24.0, 150, 450),
        ("M-02", "CNC Mill B1", "Line_1", "CNC_Mill", 2020, 28.0, 128, 400),
        ("M-03", "Robotic Welder W1", "Line_1", "Welder", 2022, 22.0, 163, 500),
        ("M-04", "Hydraulic Press P1", "Line_2", "Press", 2018, 32.0, 112, 300),
        ("M-05", "Auto Assembler A2", "Line_2", "Assembler", 2021, 26.0, 138, 420),
        ("M-06", "Torque Station T1", "Line_2", "Torque_Unit", 2023, 20.0, 180, 600),
        ("M-07", "Vision Inspector V1", "Line_3", "Inspection", 2022, 18.0, 200, 550),
        ("M-08", "Case Packer C1", "Line_3", "Packer", 2019, 25.0, 144, 380),
        ("M-09", "Palletizer L1", "Line_3", "Palletizer", 2020, 21.0, 171, 480),
    ], columns=[
        "machine_id", "machine_name", "line_id", "machine_type",
        "install_year", "ideal_cycle_time_sec", "rated_hourly_capacity",
        "maintenance_interval_hrs"
    ])
    machines.to_csv(os.path.join(output_dir, "dim_machines.csv"), index=False)

    # 2. Dimension: Products (6 SKUs)
    products = pd.DataFrame([
        ("SKU-101", "Precision Axle Shaft", "Powertrain", 145.0, 82.0, 420),
        ("SKU-102", "Hydraulic Valve Body", "Hydraulics", 210.0, 118.0, 360),
        ("SKU-103", "Stamped Bracket Assembly", "Chassis", 68.0, 34.0, 520),
        ("SKU-104", "Gearbox Housing", "Powertrain", 295.0, 165.0, 300),
        ("SKU-105", "Brake Caliper Piston", "Braking", 92.0, 48.0, 480),
        ("SKU-106", "Sensor Mounting Flange", "Electronics", 54.0, 25.0, 550),
    ], columns=[
        "product_id", "product_name", "category",
        "unit_price_usd", "unit_cost_usd", "target_daily_units"
    ])
    products.to_csv(os.path.join(output_dir, "dim_products.csv"), index=False)

    shifts = ["Shift_A", "Shift_B", "Shift_C"]
    operators = [f"OP-{i:03d}" for i in range(101, 125)]
    line_to_machines = machines.groupby("line_id")["machine_id"].apply(list).to_dict()
    machine_cycle_map = machines.set_index("machine_id")["ideal_cycle_time_sec"].to_dict()

    # 3. Fact: Production Runs
    run_rows = []
    downtime_rows = []
    inspection_rows = []
    run_counter = 1
    dt_counter = 1
    insp_counter = 1

    # Pareto downtime reasons (weights sum to 1.0)
    unplanned_reasons = [
        ("Tool_Wear", 0.36),
        ("Sensor_Fault", 0.24),
        ("Material_Jam", 0.16),
        ("Hydraulic_Leak", 0.10),
        ("Overheating", 0.08),
        ("Power_Fluctuation", 0.06),
    ]
    planned_reasons = ["Preventive_Maintenance", "Changeover", "Shift_Handover_Check"]
    defect_types = [
        ("Dimensional_Out_of_Spec", 0.35),
        ("Surface_Scratch", 0.28),
        ("Burr_Edge", 0.18),
        ("Incomplete_Weld", 0.11),
        ("Packaging_Damage", 0.08),
    ]

    daily_production_by_sku = {}

    for day_idx, current_date in enumerate(dates):
        date_str = current_date.strftime("%Y-%m-%d")
        for shift in shifts:
            for line_id, m_list in line_to_machines.items():
                machine_id = rng.choice(m_list)
                product_id = rng.choice(products["product_id"].values)
                operator_id = rng.choice(operators)
                planned_time_min = 480.0  # 8-hour shift

                # Planted patterns: M-04 degrades cyclically every 30 days; Shift_C has lower efficiency
                m04_penalty = 1.35 if (machine_id == "M-04" and (day_idx % 30) > 22) else 1.0
                shift_scrap_mult = 1.28 if shift == "Shift_C" else 1.0
                shift_speed_mult = 1.08 if shift == "Shift_C" else 1.0

                # Planned downtime
                planned_dt = float(rng.choice([0, 15, 20, 30], p=[0.55, 0.20, 0.15, 0.10]))
                if planned_dt > 0:
                    downtime_rows.append({
                        "event_id": f"DT-{dt_counter:05d}",
                        "run_id": f"RUN-{run_counter:05d}",
                        "event_date": date_str,
                        "machine_id": machine_id,
                        "downtime_category": "Planned",
                        "downtime_reason": rng.choice(planned_reasons),
                        "duration_min": planned_dt,
                        "is_planned": 1,
                    })
                    dt_counter += 1

                # Unplanned downtime
                unplanned_prob = 0.28 * m04_penalty
                unplanned_dt = 0.0
                if rng.random() < min(unplanned_prob, 0.75):
                    reasons, probs = zip(*unplanned_reasons)
                    reason = rng.choice(reasons, p=probs)
                    dur = float(np.round(rng.gamma(shape=2.2, scale=18.0) * m04_penalty, 1))
                    dur = min(dur, 240.0)
                    unplanned_dt += dur
                    downtime_rows.append({
                        "event_id": f"DT-{dt_counter:05d}",
                        "run_id": f"RUN-{run_counter:05d}",
                        "event_date": date_str,
                        "machine_id": machine_id,
                        "downtime_category": "Unplanned",
                        "downtime_reason": reason,
                        "duration_min": dur,
                        "is_planned": 0,
                    })
                    dt_counter += 1

                actual_runtime_min = max(60.0, round(planned_time_min - planned_dt - unplanned_dt, 1))
                ideal_cycle = machine_cycle_map[machine_id]
                avg_cycle_sec = round(ideal_cycle * rng.uniform(1.02, 1.18) * shift_speed_mult * (1.05 if m04_penalty > 1 else 1.0), 2)

                total_units = int((actual_runtime_min * 60.0) / avg_cycle_sec)
                base_scrap_rate = rng.uniform(0.015, 0.045) * shift_scrap_mult * (1.25 if machine_id == "M-04" else 1.0)
                scrap_units = int(round(total_units * min(base_scrap_rate, 0.22)))
                good_units = max(0, total_units - scrap_units)

                run_id = f"RUN-{run_counter:05d}"
                run_rows.append({
                    "run_id": run_id,
                    "run_date": date_str,
                    "shift": shift,
                    "line_id": line_id,
                    "machine_id": machine_id,
                    "product_id": product_id,
                    "operator_id": operator_id,
                    "planned_time_min": planned_time_min,
                    "actual_runtime_min": actual_runtime_min,
                    "total_units": total_units,
                    "good_units": good_units,
                    "scrap_units": scrap_units,
                    "avg_cycle_time_sec": avg_cycle_sec,
                })

                daily_production_by_sku[(date_str, product_id)] = (
                    daily_production_by_sku.get((date_str, product_id), 0) + good_units
                )

                # Quality inspection records when scrap > 0
                if scrap_units > 0 and rng.random() < 0.85:
                    d_types, d_probs = zip(*defect_types)
                    d_type = rng.choice(d_types, p=d_probs)
                    severity = rng.choice(["Low", "Medium", "High", "Critical"], p=[0.25, 0.40, 0.25, 0.10])
                    rework_qty = int(round(scrap_units * rng.uniform(0.15, 0.45)))
                    unit_cost = float(products.loc[products["product_id"] == product_id, "unit_cost_usd"].iloc[0])
                    scrap_cost = round((scrap_units - rework_qty * 0.5) * unit_cost, 2)
                    inspection_rows.append({
                        "inspection_id": f"INSP-{insp_counter:05d}",
                        "run_id": run_id,
                        "inspection_date": date_str,
                        "product_id": product_id,
                        "defect_type": d_type,
                        "severity": severity,
                        "defect_qty": scrap_units,
                        "rework_qty": rework_qty,
                        "scrap_cost_usd": scrap_cost,
                    })
                    insp_counter += 1

                run_counter += 1

    # 4. Fact: Inventory Movements
    inv_rows = []
    inv_counter = 1
    stock_levels = {sku: int(rng.integers(600, 1100)) for sku in products["product_id"]}
    reorder_points = {
        "SKU-101": 450, "SKU-102": 420, "SKU-103": 550,
        "SKU-104": 380, "SKU-105": 480, "SKU-106": 500
    }
    for current_date in dates:
        date_str = current_date.strftime("%Y-%m-%d")
        for _, prod in products.iterrows():
            sku = prod["product_id"]
            opening = stock_levels[sku]
            produced = daily_production_by_sku.get((date_str, sku), 0)
            demand = int(rng.normal(loc=prod["target_daily_units"] * 0.65, scale=75))
            demand = max(50, demand)
            shipped = min(opening + produced, demand)
            closing = opening + produced - shipped
            stockout_flag = "Yes" if (opening + produced) < demand else "No"
            stock_levels[sku] = closing

            inv_rows.append({
                "movement_id": f"INV-{inv_counter:05d}",
                "movement_date": date_str,
                "product_id": sku,
                "opening_stock": opening,
                "produced_qty": produced,
                "shipped_qty": shipped,
                "closing_stock": closing,
                "reorder_point": reorder_points[sku],
                "lead_time_days": int(rng.choice([3, 5, 7])),
                "stockout_flag": stockout_flag,
            })
            inv_counter += 1

    df_runs = pd.DataFrame(run_rows)
    df_dt = pd.DataFrame(downtime_rows)
    df_insp = pd.DataFrame(inspection_rows)
    df_inv = pd.DataFrame(inv_rows)

    # =========================================================
    # Inject Realistic Dirty Data Anomalies for Cleaning Practice
    # =========================================================
    # A. Dirty Production Runs
    # 1) Mixed shift & line casing
    dirty_shift_idx = rng.choice(df_runs.index, size=45, replace=False)
    df_runs.loc[dirty_shift_idx[:20], "shift"] = "shift a"
    df_runs.loc[dirty_shift_idx[20:35], "shift"] = "Shift-B"
    df_runs.loc[dirty_shift_idx[35:], "shift"] = "C"

    dirty_line_idx = rng.choice(df_runs.index, size=35, replace=False)
    df_runs.loc[dirty_line_idx[:20], "line_id"] = "line 1"
    df_runs.loc[dirty_line_idx[20:], "line_id"] = "LINE_2"

    # 2) Mixed date formats (DD/MM/YYYY)
    dirty_date_idx = rng.choice(df_runs.index, size=60, replace=False)
    df_runs.loc[dirty_date_idx, "run_date"] = pd.to_datetime(
        df_runs.loc[dirty_date_idx, "run_date"]
    ).dt.strftime("%d/%m/%Y")

    # 3) Missing operator_id
    nan_op_idx = rng.choice(df_runs.index, size=30, replace=False)
    df_runs.loc[nan_op_idx, "operator_id"] = np.nan

    # 4) Impossible values (negative cycle times, good_units > total_units)
    bad_val_idx = rng.choice(df_runs.index, size=12, replace=False)
    df_runs.loc[bad_val_idx[:6], "avg_cycle_time_sec"] = -15.0
    df_runs.loc[bad_val_idx[6:], "good_units"] = df_runs.loc[bad_val_idx[6:], "total_units"] + 25

    # 5) Duplicate rows
    dup_runs = df_runs.sample(n=25, random_state=seed)
    df_runs = pd.concat([df_runs, dup_runs], ignore_index=True)

    # B. Dirty Downtime Logs
    dirty_dt_reason = rng.choice(df_dt.index, size=30, replace=False)
    df_dt.loc[dirty_dt_reason[:15], "downtime_reason"] = "Tool Wear"
    df_dt.loc[dirty_dt_reason[15:], "downtime_reason"] = "sensor fault "

    bad_dur_idx = rng.choice(df_dt.index, size=14, replace=False)
    df_dt.loc[bad_dur_idx[:7], "duration_min"] = np.nan
    df_dt.loc[bad_dur_idx[7:], "duration_min"] = -10.0

    dup_dt = df_dt.sample(n=12, random_state=seed)
    df_dt = pd.concat([df_dt, dup_dt], ignore_index=True)

    # C. Dirty Quality Inspections
    dirty_sev_idx = rng.choice(df_insp.index, size=35, replace=False)
    df_insp.loc[dirty_sev_idx[:20], "severity"] = "high"
    df_insp.loc[dirty_sev_idx[20:], "severity"] = "CRITICAL"

    nan_cost_idx = rng.choice(df_insp.index, size=22, replace=False)
    df_insp.loc[nan_cost_idx, "scrap_cost_usd"] = np.nan

    # D. Dirty Inventory Movements
    dirty_flag_idx = rng.choice(df_inv.index, size=25, replace=False)
    df_inv.loc[dirty_flag_idx[:12], "stockout_flag"] = "1"
    df_inv.loc[dirty_flag_idx[12:], "stockout_flag"] = "0"

    # Save raw CSVs
    df_runs.to_csv(os.path.join(output_dir, "raw_production_runs.csv"), index=False)
    df_dt.to_csv(os.path.join(output_dir, "raw_downtime_logs.csv"), index=False)
    df_insp.to_csv(os.path.join(output_dir, "raw_quality_inspections.csv"), index=False)
    df_inv.to_csv(os.path.join(output_dir, "raw_inventory_movements.csv"), index=False)

    print(f"Generated raw dataset in '{output_dir}':")
    print(f"  - dim_machines.csv: {len(machines)} rows")
    print(f"  - dim_products.csv: {len(products)} rows")
    print(f"  - raw_production_runs.csv: {len(df_runs)} rows")
    print(f"  - raw_downtime_logs.csv: {len(df_dt)} rows")
    print(f"  - raw_quality_inspections.csv: {len(df_insp)} rows")
    print(f"  - raw_inventory_movements.csv: {len(df_inv)} rows")


if __name__ == "__main__":
    main()