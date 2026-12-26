---
name: ds-deliver
description: Prepares an analysis to leave the session, with a script that goes from the raw data to the result, a rerun from scratch that proves it, a report whose numbers come from the code, and the person's approval tied to the files. Use when the user wants to share, publish, send or present a table, figure, model or report, asks for a reproducible script, or asks whether a result can be repeated.
license: MIT
---

# Delivery

A result that exists only in a session can't be checked by anyone, its author included.

## One script, from the raw data

- It starts by reading the raw files and ends by writing the result. It uses no object left over from the session.
- Paths are relative to the project. Seeds are set. The checks from earlier stages stay in it.
- Package versions are recorded: `renv.lock`, `uv.lock` or `sessionInfo()`.

## Rerun it from scratch

With Corral: `corral verify analysis/waits.R`. It ends in `verified`, `differs`, `failed` or `unverified`.

Without it, copy the project to a temporary folder, delete the outputs in the copy, run the script there in a fresh process (`Rscript --vanilla`, or `uv run` or `python` for Python) and compare each output with the project's.

When they differ, fix the script. Common causes: an object from the session, a step done by hand, a missing seed, an absolute path, today's date in a file.

A rerun shows that the script produces the result. Whether its choices are right is Review's question.

## The report

- The answer comes first, in one or two sentences the reader can repeat.
- Numbers in the text come from the code (inline code in Quarto or R Markdown, a formatted value in a notebook). Never type them by hand.
- Each table and figure says its unit, its n, its period and its source.
- The choices and limits from Review go in, in plain words.
- Look at it rendered, on the page, before you call it done.

## Personal data

Check what goes out as well as what the report shows: rows in an attached file, small groups that identify someone, names in a chart's labels, data embedded in an HTML widget. Follow the project's rule for small groups. If there is none, ask.

## Leave

**The person decides** whether it goes out. Show them the rerun, the review and the open limits together, and ask once. Don't send or publish it yourself.

Their yes covers these files as they are. With Corral, `corral approve analysis/waits.R` ties it to them. Without it, write down each file's SHA-256 with the date. If the script, the data or a result changes, the yes no longer holds: rerun and ask again.
