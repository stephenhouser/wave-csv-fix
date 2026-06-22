#!/usr/bin/env python3
"""
Merge columns 4 and 5 (index 3 and 4) of a CSV file into one column.
Usage: python3 merge_csv_cols.py input.csv
Output: input_merged.csv in the same directory
"""

import csv
import sys
import os

def merge_columns(input_path):
    output_path = os.path.splitext(input_path)[0] + "_merged.csv"

    with open(input_path, newline='', encoding='utf-8-sig') as infile:
        reader = csv.reader(infile)
        rows = list(reader)

    rows = [r for r in rows if any(field.strip() for field in r)]

    if not rows:
        print(f"No data in {input_path}")
        return

    # Check all rows have at least 5 columns
    max_cols = max(len(r) for r in rows)
    if max_cols < 5:
        print(f"ERROR: File has only {max_cols} columns — need at least 5.")
        sys.exit(1)

    merged_rows = []
    for row in rows:
        # Pad to at least 5 columns
        while len(row) < 5:
            row.append('')
        col4 = row[3]  # 4th column (0-indexed)
        col5 = row[4]  # 5th column (0-indexed)

        # Merge: if both have values, join with a space; otherwise use whichever is non-empty
        if col4 and col5:
            merged = col4 + ' ' + col5
        else:
            merged = col4 or col5

        # Build new row: cols 1-3, merged col, then any remaining cols after col 5
        new_row = row[:3] + [merged] + row[5:]
        merged_rows.append(new_row)

    with open(output_path, 'w', newline='', encoding='utf-8') as outfile:
        writer = csv.writer(outfile, quoting=csv.QUOTE_MINIMAL)
        writer.writerows(merged_rows)

    print(f"Saved: {output_path}")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: drag a CSV file onto this app, or run: python3 merge_csv_cols.py file.csv")
        sys.exit(1)

    for path in sys.argv[1:]:
        if not os.path.isfile(path):
            print(f"Not a file: {path}")
            continue
        if not path.lower().endswith('.csv'):
            print(f"Skipping non-CSV file: {path}")
            continue
        merge_columns(path)
