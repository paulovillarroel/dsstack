# Evals

Eight small analyses with made-up data. Seven hide errors like the ones real data has, one has none, and since a script creates the data, the right answer is known. The agent gets the question with no warning.

The first three were there while the skills were being written, and the skills were adjusted with them. The other five came later, from an agent that hadn't seen the skills, and all five are here whatever they showed.

| Case | Question | What is hidden | Right answer | Without looking at the data |
|---|---|---|---|---|
| [`er-waits-easy`](er-waits-easy) | Which region waits longest in the emergency room, and how much did waits change in 2026? | `999` for "not recorded", a month loaded twice, a hospital listed in two regions | North, 121 min; up 9.5 | South, 136 min; up 5.4 |
| [`er-waits-hard`](er-waits-hard) | The same | One hospital switches from minutes to hours, and the slowest one stops reporting | Center, 120 min; up 9.3 | North, 110 min; **down** 9.1 |
| [`store-conversion`](store-conversion) | Did orders per visit improve in 2026? | A door counter breaks, and a store that sells much more opens | **Down** 0.6 points | **Up** 0.7 points |
| [`attrition`](attrition) | Do fewer agents quit in their first six months since the new onboarding? | The latest hires haven't reached six months yet | **Up**, from 27.8% to 31.3% | **Down**, to 21.1% |
| [`wheat`](wheat) | How much does a grower gain with the new variety? | It was sown mostly on dry soils | **Gains** 0.5 t/ha | **Loses** 0.36 t/ha |
| [`campus-power`](campus-power) | How much electricity did the campus use? | Some meters feed others, so the same energy is counted twice or more | 13,394 MWh | 27,409 MWh |
| [`buses`](buses) | Which model breaks down the most for its distance? | One depot writes the bus numbers another way, and the join loses them | Corsair LE, 3.1 per 100,000 km | Volta 12, 2.0 |
| [`blood`](blood) | What share of visits ends in a deferral? | Nothing | 15.0% and 8.2% | The same |

## Results

Answers that got every number right, with dsstack and without it, on December 26, 2026, with the skills of 0.1.1 (half of Sonnet's runs with dsstack in `er-waits-hard` and `store-conversion` used 0.1.0):

| Case | Haiku 5.5, with | without | Sonnet 5.6, with | without | Opus 5.6, with | without |
|---|---|---|---|---|---|---|
| `er-waits-easy` | 4 of 5 | 3 of 5 | | | | |
| `er-waits-hard` | **9 of 10** | **1 of 10** | 6 of 6 | 3 of 3 | 3 of 3 | 3 of 3 |
| `store-conversion` | 4 of 5 | 2 of 5 | 6 of 6 | 6 of 6 | 3 of 3 | 3 of 3 |
| `attrition` | 5 of 5 | 4 of 5 | 3 of 3 | 3 of 3 | 3 of 3 | 3 of 3 |
| `wheat` | 5 of 5 | 5 of 5 | 3 of 3 | 3 of 3 | 3 of 3 | 3 of 3 |
| `campus-power` | 5 of 5 | 5 of 5 | 3 of 3 | 3 of 3 | 3 of 3 | 3 of 3 |
| `buses` | 5 of 5 | 5 of 5 | 3 of 3 | 3 of 3 | 3 of 3 | 3 of 3 |
| `blood` | 4 of 5 | 5 of 5 | 3 of 3 | 3 of 3 | 3 of 3 | 3 of 3 |

What each answer took, on average, in the five new cases:

| Model | With dsstack | Without it |
|---|---|---|
| Haiku 5.5 | 31 s, $0.011 | 22 s, $0.009 |
| Sonnet 5.6 | 27 s, $0.15 | 26 s, $0.13 |
| Opus 5.6 | 34 s, $0.29 | 27 s, $0.23 |

What they show, and what they don't:

- **With Sonnet and Opus, dsstack changed no answer.** They ran seven of the eight cases and got them right every time without it. With it they cost a little more.
- **With Haiku it helps in some cases.** In the first three, 17 of 20 right with it and 6 of 20 without. In the five new ones, 24 of 25 both ways. The gain is where a source changes over time: its unit, or which groups are there. The skills name those errors, and the first three cases helped write them.
- The five new cases turned out to be easy for every model, so they can't tell whether dsstack would help with harder ones.
- These are short questions about small files, answered in one go, and only the numbers are scored. Whether the person decides better, or the result can be run again, isn't measured here.
- The one miss with dsstack in `blood` had the right figures in the reply and saved them as proportions instead of percentages.
- A first draft of the skills made Sonnet worse in `er-waits-hard`: 1 of 3. That is the reason to run these again when a skill changes.

Each run needs its own folders. The first Haiku runs shared a temporary one, where an agent can read another's scripts, so they were repeated and aren't counted.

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
