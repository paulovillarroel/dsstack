# Evals

Three small analyses with made-up data. Each one hides errors like the ones real data has, and since a script creates the data, the right answer is known. The agent gets the question with no warning.

| Case | Question | What is hidden | Right answer | Without looking at the data |
|---|---|---|---|---|
| [`er-waits-easy`](er-waits-easy) | Which region waits longest in the emergency room, and how much did waits change in 2026? | `999` for "not recorded", a month loaded twice, a hospital listed in two regions | North, 121 min; up 9.5 | South, 136 min; up 5.4 |
| [`er-waits-hard`](er-waits-hard) | The same | One hospital switches from minutes to hours, and the slowest one stops reporting | Center, 120 min; up 9.3 | North, 110 min; **down** 9.1 |
| [`store-conversion`](store-conversion) | Did orders per visit improve in 2026? | A door counter breaks, and a store that sells much more opens | **Down** 0.6 points | **Up** 0.7 points |

## Results

Answers that got every number right, on December 26, 2026, with the skills of 0.1.0 and 0.1.1 together:

| Case | Model | With dsstack | Without it |
|---|---|---|---|
| `er-waits-easy` | Haiku 5.5 | 3 of 3 | 5 of 6 |
| `er-waits-hard` | Haiku 5.5 | **11 of 13** | **0 of 12** |
| `er-waits-hard` | Sonnet 5.6 | 6 of 6 | 3 of 3 |
| `store-conversion` | Haiku 5.5 | 7 of 9 | 7 of 9 |
| `store-conversion` | Sonnet 5.6 | 6 of 6 | 6 of 6 |

What they show, and what they don't:

- The clear gain is in one case with the smaller model. Sonnet gets these right on its own.
- The skills were adjusted while looking at these same cases, which favors them. A fairer test needs cases they haven't seen.
- There are few runs of each, so a difference of one or two answers means nothing.
- A first draft made Sonnet worse in `er-waits-hard`: 1 of 3, against 3 of 3 without it. That is the reason to run these again when a skill changes.

## Run them

```bash
evals/run.sh er-waits-hard claude-haiku-5-5 3
```

That asks the question three times with dsstack and three without it, all at once, and scores the answers. It takes about a minute and uses your Claude Code account. It needs `claude`, `python3` and R with dplyr and readr. The agent works in a temporary folder, away from the answers.

Each case has the script that creates the data (`make.R`), the question as the agent gets it (`question.txt`) and what counts as right (`expected.json`, where a pair of numbers is a range). To see the right answer next to the one the traps give, run this in an empty folder:

```bash
Rscript path/to/dsstack/evals/er-waits-hard/make.R --truth
```

A new case is welcome, above all one where dsstack fails.
