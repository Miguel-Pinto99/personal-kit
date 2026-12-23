# personal-kit

My computer setup and Claude Code skills, for Windows and Mac.

[![CI](https://github.com/Miguel-Pinto99/personal-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/Miguel-Pinto99/personal-kit/actions/workflows/ci.yml)
[![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?logo=gnometerminal&logoColor=white)](setup/windows/WINDOWS.md)
[![Zsh](https://img.shields.io/badge/Zsh-F15A24?logo=zsh&logoColor=white)](setup/mac/MAC.md)
[![Claude Code](https://img.shields.io/badge/Claude_Code-skills-D97757?logo=claude&logoColor=white)](skills)

## Quick start

```
gh repo clone Miguel-Pinto99/personal-kit "$HOME/repos/personal-kit"
```

- **Skills:** run `install.ps1` (Windows) or `install.sh` (Mac, Linux). It links `skills/` to Claude, so keep this folder in place. An older copy with the same name is moved to a backup folder.
- **New computer:** follow [ONBOARDING.md](ONBOARDING.md).
- **Update:** `git pull`. Run the script again if there is a new skill.

## Skills

| Skill | What it is for |
| --- | --- |
| [work-ticket-guideline](skills/work-ticket-guideline/SKILL.md) | Work a ticket in 7 phases, from context to closing |
| [write-code-guideline](skills/write-code-guideline/SKILL.md) | Naming, comments and lint rules for Python and SQL |
| [create-migration-guideline](skills/create-migration-guideline/SKILL.md) | Append-only rules for Alembic migrations |
| [manage-jira-ticket-guideline](skills/manage-jira-ticket-guideline/SKILL.md) | Create, search and manage Jira tickets |
| [use-rtk-guideline](skills/use-rtk-guideline/SKILL.md) | Command reference for the RTK command line proxy |
| [caveman](skills/caveman/README.md) | Very short answers, on request |

## What else is here

| Folder | Content |
| --- | --- |
| `claude/` | Rules and settings for Claude Code, with a hook that asks before a commit, push or pull request |
| `setup/windows/` | Scripts that install, configure and test a new Windows computer |
| `setup/mac/` | Guide, Brewfile and settings for a new Mac |
| `setup/common/` | Terminal font, Git and VS Code settings |

## Tests and CI

Run `uvx pytest` for the tests. Every pull request runs them and checks the shell and PowerShell scripts, the settings files, the skills, the links between documents and the commit hook. It also runs both install scripts, twice each, on a throwaway folder.

No passwords or personal data here.
