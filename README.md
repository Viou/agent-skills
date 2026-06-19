# Agent Skills

Portable copy of the custom skills from `~/.agents/skills`.

## Layout

- `skills/` contains the skill directories.
- `install.sh` links these skills into `~/.agents/skills` and `~/.claude/skills` on a machine.

The `omarchy` skill is intentionally not included here because the local entry is a symlink into the Omarchy installation:

```text
~/.agents/skills/omarchy -> ~/.local/share/omarchy/default/omarchy-skill
```

Install Omarchy on the target machine to get that skill.

## Install On Another Machine

Clone this repo, then run:

```sh
./install.sh
```

By default, the installer creates symlinks from `~/.agents/skills/<skill>` and `~/.claude/skills/<skill>` to this repo. If a skill directory already exists in either target, it is moved into a sibling timestamped backup directory, such as `~/.agents/skills_20260619123456_bak/<skill>`, before the symlink is created.

## Updating This Repo From The Current Machine

From this repo:

```sh
rsync -a --delete --exclude omarchy ~/.agents/skills/ ./skills/
git status
```
