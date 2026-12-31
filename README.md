# laeu-agent-skills

Project-scoped DSH / Claude-compatible skill collection assembled from MIT-licensed upstream repositories.

## Contents

- `skills/` — 73 flat skill directories (`<name>/SKILL.md` plus each skill's playbooks, references, scripts, and assets). Excludes pstack `swarm` and `arena`.
- `SOURCES.md` — upstream URLs, pinned commits, license notices, inclusion/exclusion list, and naming notes.
- `LICENSE-pstack`, `LICENSE-mattpocock` — verbatim upstream MIT licenses.
- `Note.md` — personal notes on skills, tools, and workflows (includes a PR-Agent section).
- `tools/pr-agent/` — local PR-Agent review wrapper (`pip install pr-agent==0.51.0`; secrets live in `~/.pr-agent.env`, never here).

## Install for DSH project scope

For a project workspace, copy every directory in `skills/` into `<workspace>/.agents/skills/` (or `<workspace>/.dsh/skills/`). DSH scans only one level: each `<root>/<name>/SKILL.md` is a skill bundle; nested trees are not discovered.

The `tdd` name is Matt Pocock's generic red→green TDD skill; pstack's original `tdd` is installed as `tdd-regression`.
