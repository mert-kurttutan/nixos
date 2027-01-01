---
name: create-skill
description: Create or update Codex skills managed by this system configuration, then install them into Codex.
---

# Create a system skill

Use this skill when creating or updating a Codex skill that should be managed by
this system configuration.

Use the available `skill-creator` skill to design, write, and validate the
requested skill. This system repository is intended to live at `~/nixos`.
Store each managed skill in its own directory under
`~/nixos/.agents/skills/` (or `.agents/skills/` relative to the checkout), with
a `SKILL.md` entrypoint and only the supporting files its workflow needs. Do
not copy the generic `skill-creator` skill into this directory.

After creating or updating the requested skill, install the repository's
managed skills into Codex with the repo installer:

```bash
nu /home/kmert/nixos/scripts/utils/install-codex-skills.nu
```

The installer copies skills from this checkout's `.agents/skills/` directory
into both `~/.codex/skills` (`codex-personal`) and `~/.codex-work/skills`
(`codex-work`), plus `$CODEX_HOME/skills` if set to another path. Pass
`--codex-home <path>` to target a single Codex home directory.

## Skill topic dispatch

- **Python:** For Python-related skill requests, update the existing skill at
  `.agents/skills/python/` relative to the checkout. Add the relevant
  guidance to its `SKILL.md` instead of creating a separate Python skill,
  unless the user explicitly requests a separate skill.
