---
name: ds-explore
description: Cleans, joins, summarizes and plots data without changing its meaning by accident, and brings the person the decision about who is in the analysis. Covers joins that repeat or lose rows, averages of rates, totals that hide opposite groups, outliers and exclusions. Use when merging tables, aggregating, making exploratory plots, handling outliers or missing values, or defining a cohort or sample.
---

# Exploration

Here the data gets its shape, and most silent errors get in. After each step, compare the rows and one total with what they were.

## Clean

Do the routine steps and name each one with its effect: "recoded 14 spellings of region into 9; 3 rows without a date dropped".

Missing values are information. Check whether they concentrate in a group or a period before you drop any. Remember what drops them without a word: `filter()` in R, `WHERE` in SQL, `na.rm = TRUE`, pandas' `groupby()` and `mean()`.

## Join

Before: is the key unique on each side, and which relationship do you expect? After: rows, one total, and what didn't match on either side. Let the tool enforce it:

```r
visits |> anti_join(hospitals, by = "hospital_id")   # visits with no hospital: expect none
visits |> left_join(hospitals, by = "hospital_id", relationship = "many-to-one")   # stops if a hospital repeats
```

```python
visits.merge(hospitals, on="hospital_id", how="left", validate="many_to_one", indicator=True)
```

In SQL, count before and after: a repeated key on the right side multiplies the rows on the left.

## Summarize

- **Rates**: divide the sums. An average of group rates gives a small group the same weight as a large one.
- **Totals that hide groups**: look at the main comparison within each group too. The direction can reverse.
- **Skewed values** (waits, costs, stays): the median and percentiles next to the mean.
- **Every rate with its n**. A group of 6 will top or close any ranking.
- **Changes over time**: the same groups, in the same months, on both sides. A slow hospital that stops reporting looks like an improvement; a new store with high sales looks like growth.

## Plot

The distribution first, then by group, then over time. Look at each plot before you describe it. Start the axis of bars at zero, and write the unit and the n.

## Outliers

Separate typing errors, which are fixed or set to missing with a reason, from real extreme cases, which stay. Give the result with and without the real ones. Dropping them is the person's decision.

## Leave

A flow of who is in, with the rows at each step:

```
12,480  visits in the file
12,341  after dropping 139 repeated loads
11,902  adults (439 minors out)
11,655  with a recorded wait (247 without: 201 are from one hospital)
```

**The person decides** who is in. Show them the flow, what each exclusion does to the answer, and the alternative. Then back it with a check that tests both sides: who is in, and who is out. In Corral, `corral decide` keeps the decision for later reviews, when the installed version has it.

What you notice here was found by looking at this data. Report it as something to confirm.

Next: `ds-analyze`.
