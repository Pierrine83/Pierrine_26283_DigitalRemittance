import csv
from pathlib import Path
from openpyxl import load_workbook

SOURCE = Path("data/raw/rpw_dataset_2011_2025_q3.xlsx")
OUTPUT = Path("data/processed/rpw_staging.csv")

SHEETS = {
    "Dataset (up to Q1 2016)": "HISTORICAL",
    "Dataset (from Q2 2016)": "CURRENT",
}

RAW_COLUMNS = 47

OUTPUT.parent.mkdir(parents=True, exist_ok=True)

headers = [
    "SOURCE_SHEET",
    "SOURCE_EXCEL_ROW",
]

headers.extend(
    f"RAW_COL_{i:02d}"
    for i in range(1, RAW_COLUMNS + 1)
)

wb = load_workbook(
    SOURCE,
    read_only=True,
    data_only=True
)

total_rows = 0

with OUTPUT.open(
    "w",
    newline="",
    encoding="utf-8"
) as csvfile:

    writer = csv.writer(csvfile)
    writer.writerow(headers)

    for sheet_name, source_label in SHEETS.items():

        ws = wb[sheet_name]
        sheet_rows = 0

        for excel_row, row in enumerate(
            ws.iter_rows(
                min_row=2,
                max_col=RAW_COLUMNS,
                values_only=True
            ),
            start=2
        ):

            values = []

            for value in row:
                if value is None:
                    values.append("")
                else:
                    values.append(str(value))

            writer.writerow([
                source_label,
                excel_row,
                *values
            ])

            sheet_rows += 1
            total_rows += 1

        print(f"{source_label}: {sheet_rows:,} rows")

wb.close()

print("\nCSV preparation completed.")
print(f"Total records: {total_rows:,}")
print(f"Expected records: 253,960")
print(f"CSV file: {OUTPUT}")
print(f"CSV columns: {len(headers)}")

if total_rows != 253960:
    raise ValueError(
        f"Record count mismatch: expected 253960, got {total_rows}"
    )

print("Record count verification: PASSED")
