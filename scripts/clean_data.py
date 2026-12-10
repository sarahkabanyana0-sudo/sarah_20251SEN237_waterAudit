import csv
import re
from datetime import datetime
from pathlib import Path

src = Path("data/raw/water_leakage_meter_audit_raw.csv")
dst = Path("data/processed/water_leakage_cleaned.csv")
dst.parent.mkdir(parents=True, exist_ok=True)

def parse_date(val: str) -> str:
    s = val.strip()
    for fmt in ("%Y-%m-%d", "%d/%m/%Y", "%m/%d/%Y"):
        try:
            return datetime.strptime(s, fmt).strftime("%Y-%m-%d")
        except ValueError:
            pass
    return s

def clean_cell(val: str, col_name: str = "") -> str:
    if val is None:
        return ""
    s = val.strip().strip('"').strip("'")
    if "date" in col_name.lower():
        return parse_date(s)
    if col_name.lower() in {"district_name", "zone_name"} and s:
        # Fix all-lowercase or inconsistent casing while preserving acronyms
        if s.islower() or s.isupper():
            s = s.title()
    # Clean stray quotes or extra spaces around numbers/codes
    s = re.sub(r"\s+", " ", s)
    return s

with src.open("r", encoding="utf-8", errors="replace", newline="") as f_in:
    reader = csv.reader(f_in)
    rows = list(reader)

if not rows:
    raise SystemExit("CSV is empty")

header = [h.strip() for h in rows[0]]
cleaned_rows = [header]

for row in rows[1:]:
    if not any(cell.strip() for cell in row):
        continue
    # Pad or trim row to match header length if a stray comma shifted fields
    if len(row) < len(header):
        row = row + [""] * (len(header) - len(row))
    cleaned = [clean_cell(cell, header[i] if i < len(header) else "") for i, cell in enumerate(row[:len(header)])]
    cleaned_rows.append(cleaned)

with dst.open("w", encoding="utf-8", newline="") as f_out:
    writer = csv.writer(f_out)
    writer.writerows(cleaned_rows)

print(f"Wrote {len(cleaned_rows) - 1} cleaned rows to {dst}")
