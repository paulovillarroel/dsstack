---
name: ds-analyze
description: Chooses, fits and tests a statistical or predictive model with evidence that it suits the question and the data. Covers assumptions and diagnostics, uncertainty, data leakage, multiple comparisons and sensitivity to reasonable alternatives. Use when comparing groups, running a test, fitting a regression, survival, time series or machine learning model, or judging whether a model's result can be trusted.
license: MIT
---

# Analysis

Any method returns a number. The work is to show that this method answers this question with this data.

## Choose

Start from the goal in `ds-question`, the type of outcome, and whether the rows are independent. If a count, a rate or a plot answers it, stop there.

| Outcome | Start with | Check |
|---|---|---|
| Continuous | linear regression, Welch's t-test | residuals, constant variance, influential points |
| Count or rate | Poisson with an offset | overdispersion, then negative binomial |
| Yes or no | logistic regression | events per variable, separation, calibration |
| Time to an event | Kaplan-Meier, Cox | proportional hazards, what censoring means, competing events |
| Repeated or clustered | mixed model or GEE | convergence, number of clusters |
| Over time | plot, then a model with season | autocorrelation left in the residuals |
| Prediction | a simple baseline first | validation on unseen data, leakage, calibration |

For a method that isn't here, name its assumptions and check them the same way.

## Fit

- Set a seed when chance plays a part.
- Give the effect in the question's unit with its interval, next to any p-value: "8 minutes longer (95% CI 5 to 11)".
- Statistically significant and large enough to matter are two different claims. Compare with the difference the person named in the question.
- Keep count of every model and test you ran, and report the number. When several test one question, correct for it (Holm, Benjamini-Hochberg).
- From observational data, write "is associated with". Keep "causes" for a design that supports it.

## Leakage, in a predictive model

A performance that looks too good usually has one of these:

- scaling, imputing or selecting variables before splitting the data;
- the same person or place in training and test;
- a random split when the use is to predict the future;
- a variable that is recorded after the outcome, or because of it.

## Test the result

Choose two or three reasonable alternatives before you see their results: another specification, a robust method, the data without the most influential cases. Report them all in one table. If the answer changes, that is part of the answer.

## Leave

For each model: why this one, which assumptions you checked, how, what you saw, and which ones you couldn't check.

**The person decides** whether the method changes. When an assumption fails, show which one, how much it matters and what each alternative would answer. Then wait: another model answers another question.

Next: `ds-review`.
