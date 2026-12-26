---
name: ds-review
description: Reviews a data analysis for the errors that raise no error, such as wrong filters, joins that repeat rows, wrong denominators, dropped missing values, half periods, leakage and overclaiming. Uses a second agent with a clean context, recomputes the main figure another way, and closes with a summary of choices and limits. Use before telling someone a result, when the user asks whether an analysis or a number is right, or to review someone else's notebook, script or query.
license: MIT
---

# Review

Whoever wrote the filter sees a filter that looks right. This stage brings someone who didn't write it.

## A reader with a clean context

- **With Corral**, a second agent reviews the turn on its own, and its concerns arrive as a message that starts with `[corral]`. Don't start another one for the same work.
- **Without it**, or in a project marked `sensitive`, where that review doesn't run, start a subagent. Give it the question in the person's words, the code, and the rows and columns of each table. Leave out your summary and your reasons. With sensitive data, leave out values too.

Ask it, for each decision in the code: what does this do to who is in or to the number, does it fit the question, and what check would settle it?

If you can't start a subagent, reread the code against the list below, and say in the summary that nobody else reviewed it.

## The errors that raise no error

1. The filter leaves out, or lets in, people the question is about.
2. A join repeated or lost rows.
3. The denominator isn't the population in the question.
4. Rates were averaged, or a total hides groups that go opposite ways.
5. Missing values disappeared, or a code such as 999 was used as a value.
6. The last period is incomplete, or the source changed how it records.
7. Dates moved with the time zone, or units are mixed.
8. The subgroup, threshold or model was chosen after seeing results.
9. The model saw information it wouldn't have.
10. The text claims a cause, or more than the interval allows.

## A second route to the main figure

Compute the figure people will quote in another way, with far less work than the analysis took: one group or one period is enough, with another tool or by hand. If the two differ, find out why before going on.

## Answer each concern

Fix it, or say why the decision holds, with a short check when there is a doubt. A fix in the data means running the analysis again from there.

## Leave

```
Answer:        one or two sentences, in the question's terms
Expected:      what they wrote at the start, and how this compares
Choices:       each one, with rows affected and what it changes
Checks:        what was tested and held; what failed and what you did
Review:        who reviewed, each concern, and its fix or reason
Limits:        what couldn't be checked, what this can't say
Open:          decisions that are waiting for the person
```

A result far from what they expected deserves one more look at the data before it is called a finding.

**The person decides** what to conclude.

Next: `ds-deliver` when the result goes out, or `ds-question` when it opens another question.
