# dsstack

English · [Español](README.es.md)

My data science stack: the path from a question to an approved result, with an AI agent that does the work and a person who decides.

**Interactive map: https://paulovillarroel.github.io/dsstack/**

[![The dsstack map: six stages joined by arrows, from Question to Delivery](dsstack.png)](https://paulovillarroel.github.io/dsstack/)

## Why data science needs its own stack

When software breaks, something usually shows it: a test fails, a page doesn't load. When an analysis breaks, it still returns a number. A filter that leaves out the wrong people, a join that repeats rows or a month with only half its data give a result as tidy as the correct one.

The answer also depends on choices that careful people make differently. In [one study](https://doi.org/10.1177/2515245917747646), 29 teams got the same data and the same question, and their estimates went from 0.89 to 2.93 (odds ratios, where 1 means no effect). In machine learning, [a survey](https://doi.org/10.1016/j.patter.2023.100804) found data leakage in 17 fields, affecting 294 papers.

[pstack](https://github.com/cursor/plugins/tree/main/pstack), [gstack](https://github.com/garrytan/gstack) and [superpowers](https://github.com/obra/superpowers) were made to build software, and some of their habits carry over, like asking for proof that something works. dsstack starts where the proof has to come from the data.

| | Software stack | Data science stack |
|---|---|---|
| It starts from | a feature or a bug | a question |
| An error looks like | a failed test, a crash | a believable number |
| Correct means | it does what the spec says | it answers the question, with its limits stated |
| The evidence | tests that pass | checks on the data, tested assumptions, a second route to the figure |
| A review looks at | the change in the code | the choices: who is in, the denominator, the method |
| What goes out | code that keeps running | a result tied to its data and its script |
| The person decides | the design and the merge | who is in, the method, the conclusion |

## The skills

| Stage | Skill | Leaves | The person decides |
|---|---|---|---|
| All | [`dsstack`](skills/dsstack/SKILL.md) | the path, sized to the question | |
| Question | [`ds-question`](skills/ds-question/SKILL.md) | a clear question and what you expect | How much control? |
| Data | [`ds-data`](skills/ds-data/SKILL.md) | tables with checked keys, ranges and gaps | |
| Exploration | [`ds-explore`](skills/ds-explore/SKILL.md) | a defined population | Who is in? |
| Analysis | [`ds-analyze`](skills/ds-analyze/SKILL.md) | a result with its evidence | Change the method? |
| Review | [`ds-review`](skills/ds-review/SKILL.md) | concerns answered, limits stated | Your conclusion? |
| Delivery | [`ds-deliver`](skills/ds-deliver/SKILL.md) | a result that reruns from scratch | Does it go out? |

They work with R, Python and SQL, and the agent answers in your language.

## How to use it

In Claude Code, install the plugin:

```
/plugin install dsstack --marketplace paulovillarroel/dsstack
```

Then ask your question, or call the skill by name:

```
/dsstack:dsstack Did emergency room waits get worse this year?
```

### Other agents

| Agent | Install | Update |
|---|---|---|
| Claude Code | the line above | `claude plugin update dsstack@dsstack` |
| Antigravity | `agy plugin install https://github.com/paulovillarroel/dsstack` | the same line |
| Gemini CLI | `gemini extensions install https://github.com/paulovillarroel/dsstack` | `gemini extensions update dsstack` |
| Codex, Cursor, GitHub Copilot, OpenCode and others | `gh skill install paulovillarroel/dsstack --all --scope user --agent codex` | `gh skill update --all` |

The last row uses [GitHub CLI](https://cli.github.com), where `gh skill` is in preview. Change `codex` to `cursor`, `github-copilot`, `opencode` or any agent in `gh skill install --help`. Without `--scope user`, the skills stay in the current project.

What changed in each version is in the [changelog](CHANGELOG.md).

## Does it help?

It depends on the model. In eight [test cases](evals/README.md) with a known answer, seven of them with hidden errors:

- **Sonnet 5.6 and Opus 5.6** ran seven of the eight and answered right every time, with dsstack and without it. For questions like these they don't need it.
- **Haiku 5.5** improved in the three cases used while writing the skills, from 6 of 20 answers right to 17 of 20. In five new cases it got 24 of 25 both ways.

The test scores the numbers in short questions about small files. It doesn't measure the rest of the path: what the person decides, and a result that can be run again.

## With Corral or without it

[Corral](https://corral-term.dev) is a data science environment for the terminal. The person and the agent share the same R or Python session, with SQL on DuckDB. Corral applies the rules, keeps the record of what ran and reviews the work before it goes out. The skills don't need it: they use the R, Python or SQL you already have. With Corral open, they work in that shared session.

The commands in the map are those of Corral 0.5.0.

The map is a single page, `index.html`, with nothing to build. Its texts are in the `TEXT` constant, in English and Spanish.

## Credits

The idea of drawing a stack as a map comes from pstack, by [poteto](https://x.com/poteto), and from Eric Tech's [pstack map](https://erictechpro.github.io/super-board/pstack/).

## License

[MIT](LICENSE).
