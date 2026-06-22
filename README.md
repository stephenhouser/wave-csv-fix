# Wave CSV Import Sucks!

Tools for fixing bank CSV exports before importing them into [Wave](https://www.waveapps.com/) accounting. Wave expects a single **Amount** column, but many banks export separate **Withdrawal** and **Deposit** columns. These tools merge those two columns into one.

---

## merge-csv.html

A self-contained, browser-based tool. No installation required — just open the file in any modern browser.

**How to use:**

1. Open `merge-csv.html` in a browser.
2. Drop a CSV file onto the drop zone (or click to choose one).
3. The CSV is displayed as a table. Click the **column header** for the withdrawal column (money going out).
4. Click the **column header** for the deposit column (money coming in).
5. Click **Merge & Download** — the merged CSV is saved as `yourfile_merged.csv`.

The two selected columns are combined into one: if both have a value they are joined with a space; otherwise whichever is non-empty is used.

---

## wave_fix.py

A command-line Python 3 script that always merges **columns 4 and 5** (1-based) into a single column. Useful for batch processing or when the column positions are always the same.

**Requirements:** Python 3 (no third-party packages needed)

**Usage:**

```bash
python3 wave_fix.py input.csv
```

- Processes one or more CSV files passed as arguments.
- Blank rows are stripped automatically.
- Output is written to `input_merged.csv` in the same directory as the source file.
- Exits with an error if the file has fewer than 5 columns.

**Example:**

```bash
python3 wave_fix.py export-20260622.csv
# → saves export-20260622_merged.csv
```

---

## Which tool should I use?

| Situation | Tool |
|---|---|
| One-off fix, prefer a UI | `merge-csv.html` |
| Columns to merge vary per file | `merge-csv.html` |
| Always merging columns 4 & 5 | `wave_fix.py` |
| Batch / scripted processing | `wave_fix.py` |
