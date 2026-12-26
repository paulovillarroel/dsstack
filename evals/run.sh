#!/usr/bin/env bash
# Asks an agent one case several times, with dsstack and without it, and scores the answers.
#   evals/run.sh CASE [MODEL] [RUNS]     evals/run.sh er-waits-hard claude-haiku-5-5 3
# It uses your Claude Code account. Needs claude, Rscript with dplyr and readr, and python3.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
case=${1:?which case: a folder in evals/}; model=${2:-claude-haiku-5-5}; runs=${3:-3}
[ -f "$here/$case/make.R" ] || { echo "error: no case named $case" >&2; exit 1; }

# The agent works outside this repository, where it can't find the answers
out=$(mktemp -d "${TMPDIR:-/tmp}/dsstack-evals.XXXXXX")
mkdir -p "$out/plugin" "$out/data" "$out/bin"
cp -r "$here/../.claude-plugin" "$here/../skills" "$out/plugin/"
(cd "$out/data" && Rscript --vanilla "$here/$case/make.R")
# Corral, if it is installed, stays out of the comparison
printf '#!/bin/sh\necho "corral: command not found" >&2\nexit 127\n' > "$out/bin/corral"
chmod +x "$out/bin/corral"
limit=$(command -v timeout > /dev/null && echo "timeout 600" || true)   # macOS doesn't have it

# Each run gets its own folder and its own TMPDIR: with a shared one, an agent can read or overwrite another's scripts
one() {
  local arm=$1 dir=$out/runs/$1-$2 log=$out/logs/$1-$2 plugin=()
  mkdir -p "$out/logs" "$dir/tmp"
  cp -r "$out/data" "$dir/project"
  [ "$arm" = without ] || plugin=(--plugin-dir "$out/plugin")
  (cd "$dir/project" && PATH="$out/bin:$PATH" TMPDIR="$dir/tmp" $limit claude -p --model "$model" ${plugin[@]+"${plugin[@]}"} \
    --setting-sources project --strict-mcp-config --no-session-persistence --max-budget-usd 2 \
    --output-format stream-json --verbose --permission-mode acceptEdits \
    --allowedTools "Bash(Rscript:*)" "Bash(ls:*)" "Bash(head:*)" "Bash(wc:*)" "Bash(cat:*)" "Bash(cp:*)" \
      "Bash(mkdir:*)" "Bash(mktemp:*)" "Bash(diff:*)" "Bash(cd:*)" Read Write Edit Glob Grep Skill Agent \
    < "$here/$case/question.txt" > "$log.jsonl" 2> "$log.err") || echo "$arm-$2 ended with an error: $log.err" >&2
}
for n in $(seq "$runs"); do one with "$n" & one without "$n" & done
wait
python3 -I "$here/score.py" "$here/$case/expected.json" "$out"
echo "answers and transcripts: $out"
