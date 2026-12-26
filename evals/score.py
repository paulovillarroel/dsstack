"""Compares each run's answer with the case's right one. A pair of numbers is the range that counts as right."""
import json, re, sys
from pathlib import Path

expected, out = json.loads(Path(sys.argv[1]).read_text()), Path(sys.argv[2])


def right(value, want):
    if isinstance(want, str):
        return value == want
    return isinstance(value, (int, float)) and want[0] <= value <= want[1]


totals = {}
for log in sorted(out.glob("runs/*.jsonl")):
    skills, reply = [], ""
    for line in log.read_text(encoding="utf8").splitlines():
        event = json.loads(line)
        if event.get("type") == "assistant":
            skills += [b["input"].get("skill", "") for b in event["message"]["content"]
                       if b.get("type") == "tool_use" and b["name"] == "Skill"]
        elif event.get("type") == "result":
            reply = event.get("result") or ""
    # Some runs save answer.json in another folder: then the one in the reply counts
    file = log.with_suffix("") / "answer.json"
    found = [file.read_text()] if file.exists() else re.findall(r"\{[^{}]*\}", reply)
    try:
        answer = json.loads(found[-1])
    except (IndexError, ValueError):
        answer = {}
    raw = all((log.with_suffix("") / "data" / f.name).read_bytes() == f.read_bytes() for f in (out / "data/data").iterdir())
    ok = raw and all(right(answer.get(k), want) for k, want in expected.items())
    arm = log.stem.split("-")[0]
    totals.setdefault(arm, []).append(ok)
    print(f"{log.stem:<11}{'right' if ok else 'wrong':<7}{json.dumps(answer)}"
          f"{'' if raw else '  changed the raw data'}{'  skills: ' + ', '.join(skills) if skills else ''}")
for arm, oks in totals.items():
    print(f"{arm} dsstack: {sum(oks)} of {len(oks)} right")
