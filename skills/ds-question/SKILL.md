---
name: ds-question
description: Turns a vague request about data into a question that can be answered, before any code is written. Pins down the population, the outcome, the comparison, the period and the denominator, and records what the person expects to find. Use at the start of an analysis, when a request is ambiguous ("look at sales", "is it getting worse?"), or when a question sounds causal and the data may only describe.
license: MIT
---

# Question

Most wrong analyses answer a different question from the one that was asked. Settle it first, in a few lines.

## Pin it down

1. **Who**: the population, and what one row should stand for (a patient, a visit, a store-month).
2. **What**: the outcome, in its unit. For a rate, name the numerator and the denominator.
3. **Against what**: another group, an earlier period, a target.
4. **When**: the period, and whether the last one is complete.
5. **What for**: the decision that depends on the answer, and how big a difference would change it.

Look in the data and the project's documents for what you can find there. Ask the person only for the rest, all in one message, with the reading you would take by default.

## Name the goal

| Goal | It sounds like | Watch for |
|---|---|---|
| Describe | how many, which, how has it changed | the denominator and incomplete periods |
| Estimate or test | how much higher, is there a difference | sample size, independence, how many tests |
| Predict | who will, how much next month | data that wouldn't exist at prediction time |
| Explain a cause | why, what is the effect of | confounding; observational data shows an association |

If the question is causal and the data is observational, say it now: what this data can show, and what would be needed for more.

## Write down the expectation

Ask what they expect to find, and why, before they see any result. One sentence is enough. If they have no expectation, write that. Don't write one for them.

It gives the result something to be compared with. A result far from it is either a finding or an error, and Review looks at which.

## Leave

Put this at the top of the script or the report:

```
Question:     Did the median wait in emergency rooms rise in 2026 compared with 2025?
Population:   adult visits, public hospitals; one row per visit
Outcome:      minutes from arrival to first care, median
Decision:     whether to add a night shift; 15 minutes or more would justify it
Expectation:  a rise of about 10 minutes, because of the winter season
```

**The person decides** how much control you have in this project. In Corral that is `corral profile`: they set it, you follow it.

Next: `ds-data`.
