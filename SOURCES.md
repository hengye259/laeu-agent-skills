# Sources / Third-party skills

This project-level skill collection was assembled from two MIT-licensed upstream repositories on 2026-12-29. The upstream files and attribution are preserved.

## pstack — Lauren Tan (poteto)

- Upstream: https://github.com/cursor/plugins (directory `pstack/`)
- Commit: `515153c48278e228906827ef27ff4b20584603b8`
- License: MIT — Copyright (c) 2026 Lauren Tan
- License copy: [LICENSE-pstack](./LICENSE-pstack)
- Included: 58 skill directories from `pstack/skills/`
- Excluded by owner request: `swarm`, `arena` (the two multi-agent skills; references inside `poteto-mode` to these are intentionally left upstream and those skills are not installed)
- Renamed for conflict resolution: pstack `tdd` is installed as `tdd-regression` (directory + SKILL.md frontmatter name); its prose/meaning is unchanged.

## Matt Pocock — mattpocock/skills

- Upstream: https://github.com/mattpocock/skills
- Commit: `558baad362af1352fb24c7998d758ba15ed8d581`
- License: MIT — Copyright (c) 2026 Matt Pocock
- License copy: [LICENSE-mattpocock](./LICENSE-mattpocock)
- Included (15 directories copied from their category folders into flat skill names):
  - `productivity/grill-me`
  - `productivity/handoff`
  - `engineering/to-tickets`
  - `engineering/implement-spec`
  - `engineering/diagnosing-bugs`
  - `engineering/grill-with-docs`
  - `engineering/domain-modeling`
  - `engineering/prototype`
  - `engineering/to-spec`
  - `engineering/code-review`
  - `engineering/research`
  - `engineering/setup-matt-pocock-skills`
  - `engineering/tdd` (installed as `tdd`; preferred over pstack's conflicting `tdd` because `implement-spec` calls `tdd` for the generic red→green loop)
  - `engineering/codebase-design` (added 2026-12-31: shared deep-module vocabulary; dependency of `improve-codebase-architecture`)
  - `engineering/improve-codebase-architecture` (added 2026-12-31: scan a codebase for deepening opportunities → HTML report → grill through one)
- Excluded: `productivity/grilling` (already present in user-level skills and not overwritten), `productivity/teach` (name conflict with pstack `teach`), and all other Matt skills outside the owner's selected list.

## Naming / scope notes

- Installed with owner confirmation into this project's `.dsh/skills/` (via the workbench Host tool) and `.agents/skills/`, and user-wide under `~/.agents/skills/`. Existing user-level skills such as `grilling` were left untouched.
- `disable-model-invocation`, `user-invocable` and other upstream frontmatter keys are preserved as shipped. pstack `poteto-mode`, `in-your-own-words`, `reframe`, `sharpen`, `ketchup`, `recall`, `correct` and related skills keep their original behavior and attachments.
- `setup-pstack` and `setup-matt-pocock-skills` are installed but not configured automatically; run them if you want to configure model roles / issue tracker integration.
