import pandas as pd
import json
import os

FILE = "data/raw/rpw_dataset_2011_2025_q3.xlsx"

print("\n====================================")
print(" DIGITAL REMITTANCE DATASET ANALYSIS")
print("====================================\n")

excel = pd.ExcelFile(FILE)

report = {}

for sheet in excel.sheet_names:

    if not sheet.startswith("Dataset"):
        continue

    print(f"\nAnalyzing: {sheet}")

    df = pd.read_excel(FILE, sheet_name=sheet)

    # Remove completely empty rows and columns
    df = df.dropna(how="all").dropna(axis=1, how="all")

    total = len(df)

    # Missing values
    missing = df.isna().sum()

    # Placeholder values
    placeholders = df.astype(str).apply(
        lambda col: col.str.strip().eq("..").sum()
    )

    # Duplicate rows
    duplicates = int(df.duplicated().sum())

    # Repeated transaction IDs
    id_columns = [
        col for col in df.columns
        if str(col).strip().lower() in ["id", "transaction id"]
    ]

    repeated_ids = {}

    for col in id_columns:
        repeated_ids[col] = int(
            df[col].dropna().duplicated().sum()
        )

    # Empty columns after cleaning empty columns
    empty_columns = []

    for col in df.columns:
        if df[col].isna().all():
            empty_columns.append(str(col))

    report[sheet] = {
        "records": int(total),
        "columns": int(len(df.columns)),
        "column_names": [str(c) for c in df.columns],
        "missing_values": {
            str(k): int(v)
            for k, v in missing.items()
            if v > 0
        },
        "placeholder_values": {
            str(k): int(v)
            for k, v in placeholders.items()
            if v > 0
        },
        "duplicate_rows": duplicates,
        "repeated_ids": repeated_ids,
        "empty_columns": empty_columns,
        "data_types": {
            str(k): str(v)
            for k, v in df.dtypes.items()
        }
    }

    print("Records:", total)
    print("Columns:", len(df.columns))
    print("Duplicate rows:", duplicates)
    print("Missing values:", int(missing.sum()))
    print("Placeholder values:", int(placeholders.sum()))
    print("Repeated IDs:", repeated_ids)

    print("\nColumn names:")
    for col in df.columns:
        print("-", col)

os.makedirs("reports", exist_ok=True)

with open("reports/data_quality_report.json", "w") as f:
    json.dump(report, f, indent=4)

print("\n====================================")
print("ANALYSIS COMPLETED")
print("Report saved in reports/")
print("====================================")
