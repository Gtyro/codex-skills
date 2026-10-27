# codex-skills

[English](README.md) | 简体中文

本仓库独立管理可复用的 Codex 技能。

## 仓库结构

```text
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

## 日常维护

1. 新增或修改技能。
2. 提交并推送改动。
3. 需要发布版本时运行 `./scripts/release_tag.sh v0.1.0` 创建标签。

## 本地复制技能

在 Linux 和 macOS 上，这些命令需要 GNU Make、Bash 和 `rsync`。默认使用 `${CODEX_HOME:-~/.codex}/skills`；目标目录已存在时默认跳过。运行 `make help` 可查看命令摘要。

安装仓库管理的全部技能：

```bash
make install
```

安装或更新单个技能：

```bash
make install SKILL=prepare-commit FORCE=1
```

如果修改了已安装的技能，可将其复制回本仓库：

```bash
make export SKILL=prepare-commit FORCE=1
```

将本仓库已管理的所有技能从安装目录复制回来：

```bash
make export FORCE=1
```

设置 `SKILL=名称` 可指定单个技能；不设置时处理本仓库已管理的全部技能。覆盖现有目标目录需要 `FORCE=1`。安装目录中的新技能也可以通过 `make export SKILL=名称` 导入本仓库。

在 Windows 命令提示符或 PowerShell 中，可直接运行仓库根目录的命令。只需系统自带的 Windows PowerShell；默认使用 `%USERPROFILE%\.codex\skills`，设置 `CODEX_HOME` 后则使用 `%CODEX_HOME%\skills`：

```bat
.\install-skills.cmd
.\install-skills.cmd -Skill prepare-commit -Force
.\export-skills.cmd
.\export-skills.cmd -Skill prepare-commit -Force
```

不指定 `-Skill` 时处理本仓库已管理的全部技能。可通过 `.\export-skills.cmd -Skill 名称` 导入尚未纳入仓库的已安装技能。`-Force` 覆盖现有目录，`-Help` 查看命令选项。

## 从其他项目安装

无需克隆本仓库，可以直接从 GitHub 安装单个技能：

```bash
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-installer/scripts/install-skill-from-github.py" \
  --repo Gtyro/codex-skills \
  --path skills/prepare-commit
```

一次安装多个技能时，可在 `--path` 后列出多个技能目录：

```bash
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-installer/scripts/install-skill-from-github.py" \
  --repo Gtyro/codex-skills \
  --path skills/prepare-commit skills/another-skill-name
```

技能与具体应用仓库分开管理，可在不同项目中复用。
