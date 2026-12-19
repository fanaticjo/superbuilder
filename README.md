# superbuilder

Agent skills repo. One folder under `skills/` is one agent skill.

## Layout

```
skills/
  <skill-name>/
    SKILL.md          # required: YAML front-matter with name + description
    references/       # optional extra docs the skill reads
    scripts/          # optional helper scripts
```

## What a SKILL.md looks like

```markdown
---
name: example-skill
description: One line saying when to use this skill.
triggers: phrase one, phrase two
---

# Example skill

Instructions the agent follows when this skill is loaded.
```

## Installing into KiroCrew

Copy or symlink a skill folder into `/Users/biswajit/.kiro/crew/skills/`:

```zsh
cp -R skills/example-skill /Users/biswajit/.kiro/crew/skills/
```

The gateway picks new folders up on its next skills pass; a restart makes it
immediate.

## Installing into other agents

Any agent that reads the `skills/<name>/SKILL.md` layout (skills.sh-style
registries, Claude Code, Codex) can consume this repo directly.
