# superbuilder

A repo-local autonomous spec-writing agent: research first, ask only material
questions, understand any codebase through a real graph, write
requirements/design/tasks from templates, pass review gates, then implement
with tests. Everything superbuilder needs lives in this repository.

## Repo map

| Path | Holds |
|---|---|
| `.kiro/specs/superbuilder-agent/` | this agent's own spec: requirements (EARS), design (with `## Tradeoffs` and `## Review log`), tasks |
| `templates/` | artifact shapes every new spec copies: requirements, design, tasks, bugfix |
| `skills/spec-writer/` | the pipeline skill an agent loads to run superbuilder end to end |
| `skills/codebase-creation/` | scaffolding skill for new codebases created from approved tasks |
| `skills/example-skill/`, `skills/kiro-spec-best-practices/` | starter skill shape; distilled Kiro spec best practices |
| `agents/superbuilder.json` | main agent definition: load this in Kiro Crew or Claude to run the pipeline |
| `agents/sr-engineer.json` | senior-engineer reviewer agent definition used by the review gate |
| `scripts/fetch-deps.sh` | clones or pulls every external source into gitignored `.deps/`, syncs used skills into the crew store, installs the graphify CLI |
| `scripts/graphify_runner.py` | thin runner over the installed graphify engine |
| `.deps/` (gitignored) | external clones: graphify, ponytail suite, thermo-nuclear skills, Matt Pocock skills used here, asd-ste100, AWS Agent Toolkit |
| `docs/aws-context.md` | AWS Agent Toolkit MCP context and prescriptive-guidance links |
| `docs/adr/` | decision records backing the design's tradeoff rows |
| `GLOSSARY.md`, `AGENTS.md` | shared vocabulary; agent operating rules |
| `tests/` | unit and integration coverage for the runner |

## Pipeline

```
research -> follow-up questions -> graphify -> spec from templates
        -> review gates (grill-with-docs, sr-engineer, ponytail, asd-ste100)
        -> approval -> implementation with unit + integration tests
        -> ponytail + thermo-nuclear code-quality passes
```

## Commands

```zsh
sh scripts/fetch-deps.sh             # clone or pull external sources; sync skills; install graphify CLI
python3 scripts/graphify_runner.py . # build graphify-out/ for this repo
python3 -m pytest                    # unit + integration tests
```

## External sources

Nothing third-party is copied into this repository. `scripts/fetch-deps.sh`
maintains them: Graphify-Labs/graphify (engine, installed from PyPI as
`graphifyy`), the ponytail suite, the thermo-nuclear review skills, the Matt
Pocock skills this pipeline uses, asd-ste100, and the AWS Agent Toolkit
context clone. Re-run it to refresh; upstream commits are the changelog.

## Installing and using superbuilder

**Quick start:**

```bash
git clone https://github.com/fanaticjo/superbuilder.git
cd superbuilder
sh scripts/fetch-deps.sh
kirocrew agent create superbuilder --from agents/superbuilder.json
kirocrew chat --agent superbuilder
```

Then in the chat: `Load the spec-writer skill and write a spec for [your project].`

See `INSTALL.md` for detailed installation steps, dashboard setup, troubleshooting, and team onboarding.

## Installing skills elsewhere

Copy or link a folder under `skills/` into `/Users/biswajit/.kiro/crew/skills/`
to use it in KiroCrew; any skills.sh-style consumer can read this layout
directly.
