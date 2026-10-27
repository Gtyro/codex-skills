# codex-skills

English | [简体中文](README.zh-CN.md)

Reusable Codex skills managed as a standalone Git repository.

## Repository Layout

```
codex-skills/
├── Makefile
├── install-skills.cmd
├── export-skills.cmd
├── skills/
└── scripts/
    ├── copy_skills.ps1
    ├── list_skills.sh
    ├── install_to_codex_home.sh
    ├── export_from_codex_home.sh
    └── release_tag.sh
```

## Day-to-Day Workflow

1. Add or modify skills.
2. Commit and push changes.
3. Create a release tag:
   - `./scripts/release_tag.sh v0.1.0`

## Copy Skills Locally

On Linux and macOS, these commands require GNU Make, Bash, and `rsync`. They use
`${CODEX_HOME:-~/.codex}/skills` and skip destinations that already exist.
Run `make help` for a command summary.

Install all repository skills:

```bash
make install
```

Install or update one skill:

```bash
make install SKILL=prepare-commit FORCE=1
```

Copy an edited installed skill back into this repository:

```bash
make export SKILL=prepare-commit FORCE=1
```

Copy back all skills already managed by this repository:

```bash
make export FORCE=1
```

Set `SKILL=name` to copy one skill; omit it to copy all repository skills. Use
`FORCE=1` to overwrite existing destinations. A named installed skill that is
not yet in this repository can be imported with `make export SKILL=name`.

On Windows, use the repository-root commands in Command Prompt or PowerShell.
They require only the built-in Windows PowerShell and use `%CODEX_HOME%\skills`,
or `%USERPROFILE%\.codex\skills` when `CODEX_HOME` is unset:

```bat
.\install-skills.cmd
.\install-skills.cmd -Skill prepare-commit -Force
.\export-skills.cmd
.\export-skills.cmd -Skill prepare-commit -Force
```

Omit `-Skill` to copy all repository-managed skills. A named installed skill
that is new to the repository can be imported with `.\export-skills.cmd -Skill name`.
Use `-Help` to see the command options.

## Use From Any Project

Install directly from GitHub (no local `git clone` required):

```bash
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-installer/scripts/install-skill-from-github.py" \
  --repo Gtyro/codex-skills \
  --path skills/prepare-commit
```

Install multiple skills from the same repository in one command by adding more paths:

```bash
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-installer/scripts/install-skill-from-github.py" \
  --repo Gtyro/codex-skills \
  --path skills/prepare-commit skills/another-skill-name
```

This keeps skills decoupled from application repositories and reusable across projects, without keeping a separate local checkout.
