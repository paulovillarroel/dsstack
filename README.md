# dsstack

English · [Español](README.es.md)

My data science stack: the path from a question to an approved result, with an AI agent that does the work and a person who decides.

**Interactive map: https://paulovillarroel.github.io/dsstack/**

[![The dsstack map: six stages joined by arrows, from Question to Delivery](dsstack.png)](https://paulovillarroel.github.io/dsstack/)

## The six stages

| Stage | What happens | What the person decides |
|---|---|---|
| Question | What you want to know and what you expect to find | How much control? |
| Data | Loading, a first look and quality checks | |
| Exploration | Cleaning, joins, plots and outliers | Who is in? |
| Analysis | Method, model, assumptions and sensitivity | Change the method? |
| Review | Checks, a second agent and the record | Your conclusion? |
| Delivery | Script, report and a rerun from scratch | Does it go out? |

On the map, each card shows who acts (person, agent or Corral) and opens the details, most with an example.

## What it is made with

[Corral](https://corral-term.dev) is a data science environment for the terminal. The person and the agent share the same R or Python session, with SQL on DuckDB. Corral applies the rules, keeps the record of what ran and reviews the work before it goes out.

The map uses commands from Corral 0.4.12. The exception is `corral decide`, labeled "Next version".

## Running it locally

It is a single page, with nothing to install or build. Download the repository and open `index.html`. The texts are in the `TEXT` constant of that file, in English and Spanish.

## Credits

The idea of drawing a stack as a map comes from pstack, by [poteto](https://x.com/poteto), and from Eric Tech's [pstack map](https://erictechpro.github.io/super-board/pstack/).
