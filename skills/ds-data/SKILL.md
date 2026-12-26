---
name: ds-data
description: Loads data and checks it before anyone trusts it. Covers types, what one row is, duplicated keys, missing values and their codes, impossible ranges, spelling variants, gaps and incomplete periods, each written as a check that fails when it stops being true. Use when loading a CSV, Excel, Parquet or database table for an analysis, when a new version of a file arrives, or when a figure looks odd and the data may be why.
license: MIT
---

# Data

Find out what the data is before using it. Everything later rests on two facts: what one row stands for, and which rows are missing.

## Load

- Look first: size, separator, encoding, sheets, header rows, a data dictionary if there is one.
- Set the types yourself. Identifiers are text (leading zeros). Dates need their format and time zone. Watch for decimal commas.
- Compare the rows you read with the rows in the file, and read the parser's warnings.
- For a database, bring only the columns and rows the question needs. The person sets up the credentials.

## Check

| Check | What it catches |
|---|---|
| The key is unique | duplicates, or a row that isn't what you thought |
| Missing values by variable, and by group or period | a hospital that stopped reporting looks like an improvement |
| Codes for missing (`99`, `999`, `-1`, `1900-01-01`, `""`, `N/A`) | a 999 averaged as if it were minutes |
| Ranges and units | negative ages, grams mixed with kilos |
| Categories, sorted by name | `Santiago`, `santiago ` and `SANTIAGO` as three places |
| Rows per period, by group | gaps, repeated loads, a source that stopped, a last month that is only half there |
| Median and maximum per period, by group | one source that changed its unit or its codes on some date |
| A total against a published or known figure | anything the others missed |

Write the ones the result rests on as code that fails, with a label that says what it guarantees:

```r
stopifnot(
  "one row per visit" = !anyDuplicated(visits$visit_id),
  "waits between 0 and 24 h" = all(visits$wait_min >= 0 & visits$wait_min <= 1440, na.rm = TRUE)
)
```

```python
assert visits["visit_id"].is_unique, "one row per visit"
assert visits["wait_min"].dropna().between(0, 1440).all(), "waits between 0 and 24 h"
```

When a check fails, find out why and tell the person. Don't loosen it so it passes.

## Leave

A short table: each check, what it found, what you did, rows affected. Say what you couldn't check, such as a code nobody documents.

Stop and ask when the key repeats for no clear reason, when a large share of an important variable is missing, or when a total is far from the known figure.

Next: `ds-explore`.
