# Changelog

Versions follow [semantic versioning](https://semver.org). A new version means the skills or the way to install them changed; edits to the map alone don't need one.

## 0.1.1 - 2026-12-26

- **`dsstack` loads next to a project's own skills.** In a project with a skill for its metrics, an agent sometimes loaded that one and left `dsstack` out. Its description now says to load it with them, and the skill says who wins: the project's skill on definitions, sources and scripts, and on any point where the two disagree.
- **Checking a figure costs less than the analysis.** `ds-review` asked to compute the main figure a second way without saying how much work that deserves, and an agent could redo the whole analysis for it. Now one group or one period is enough.

## 0.1.0 - 2026-12-26

The first version people can install.

- Seven skills for R, Python and SQL: `dsstack` connects the path, and `ds-question`, `ds-data`, `ds-explore`, `ds-analyze`, `ds-review` and `ds-deliver` cover one stage each. They work with or without Corral.
- Installs as a plugin in Claude Code and Antigravity, as an extension in Gemini CLI, and with `gh skill install` in Codex, Cursor, GitHub Copilot, OpenCode and others.
- The interactive map, in English and Spanish, now links each stage to its skill and explains why data science needs its own stack.
