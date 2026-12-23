# Set up my personal computer

For the Claude reading this: follow the steps in order. Speak European Portuguese with Miguel. Explain simply and briefly.

## While the old computer still works (Miguel)

- Confirm that the password manager and email open with the phone alone, and that the recovery codes are at hand.
- Export browser scripts and take a screenshot of the mouse button settings, if there are any.

## Before anything (Miguel)

1. Download this repo as a zip and put the `personal-kit` folder in the home folder (`/Users/<name>` on Mac, `C:\Users\<name>` on Windows). Do not put it on the Desktop.
2. Install Claude Code. It needs a paid personal plan.
   - Mac (Terminal): `curl -fsSL https://claude.ai/install.sh | bash`
   - Windows (PowerShell): `irm https://claude.ai/install.ps1 | iex`
   - Official page, if the command changes: https://code.claude.com/docs/en/setup
3. Close the terminal and open a new one. If `claude` is not found, run this and open another one:
   - Mac: `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc`
   - Windows: `[Environment]::SetEnvironmentVariable('PATH', [Environment]::GetEnvironmentVariable('PATH','User') + ";$env:USERPROFILE\.local\bin", 'User')`
4. Go to the folder and open Claude: `cd ~/personal-kit`, then `claude`. Sign in with the personal account and ask: "lê o ONBOARDING.md do personal-kit e segue".

## Rules for the agent

- Before changing a configuration file that already exists: ask Miguel. Exception: Miguel agreed on 23 Dec 2026 that Claude makes these changes without asking. Always copy the file first, merge, test and show what changed:
  - Claude `settings.json`: Opus model, dark theme, automatic mode, `rtk`, and the confirmation before `git commit`, `git push` and creating or merging PRs (on Windows this also needs `CLAUDE_CODE_USE_POWERSHELL_TOOL=0`).
  - VS Code `settings.json`: FiraCode font, dark theme and SQL formatter.
  - `~/.gitconfig`: `push.autoSetupRemote = true`. Keep the name and email that are there.
  - Windows Terminal `settings.json`: MesloLGS NF font, Command Prompt as the default profile and a PowerShell 7 profile.
- Make a copy first: `file.bak-YYYYMMDD`.
- Merge settings instead of replacing the whole file, when it already has content.
- Do not type passwords. Logins, licenses and permissions are done by Miguel.
- Test each step before moving to the next, and show Miguel the result. If a test fails, stop and fix it first.
- What asks for a password, a key press or a permission window is run by Miguel, in another terminal window. Give Miguel the exact command and wait.
- Claude does not see tools installed while it is open. After installing, Miguel closes Claude, opens a new terminal and runs `cd ~/personal-kit`, then `claude --continue`.

## Step 0: which system it is

`uname -s` returns `Darwin` on Mac. On Windows (PowerShell), `$env:OS` returns `Windows_NT`.

## What is in the kit

| Folder | What it has |
|---|---|
| `claude/` | `CLAUDE.md` (always-on rules) and Claude settings |
| `skills/` | 6 skills: `work-ticket-guideline`, `write-code-guideline`, `create-migration-guideline`, `manage-jira-ticket-guideline`, `caveman`, `use-rtk-guideline` |
| `setup/common/` | First run of the applications, VS Code, Git and the terminal font |
| `setup/mac/` | Mac guide and files |
| `setup/windows/` | Windows guide and files |

| Same on both | Mac only | Windows only |
|---|---|---|
| Claude (rules, skills) | Homebrew and `Brewfile` | winget and `setup.ps1` |
| VS Code, Git, SSH key | zsh, Oh My Zsh, Powerlevel10k | PowerShell, Oh My Posh, `profile.ps1` |
| MesloLGS NF font | macOS shortcuts | Windows shortcuts |

## Order

1. Follow the guide for the system: [setup/mac/MAC.md](setup/mac/MAC.md) or [setup/windows/WINDOWS.md](setup/windows/WINDOWS.md). It installs the tools, the SSH key and the terminal. On Windows, `setup.ps1` also does and tests steps A, B, C, E and F below, except what is marked "still to do".
2. Accounts, applications and small settings (Google Drive, Spotify, WhatsApp and the others): [setup/common/FIRST-RUN.md](setup/common/FIRST-RUN.md).
3. Come back here and do the common steps.

## Common steps

`~` is the home folder (`/Users/<name>` on Mac, `C:\Users\<name>` on Windows).

### A. Claude: rules and settings
- First confirm that `rtk` and `jq` are installed: the settings use both.
- Copy `claude/CLAUDE.md` to `~/.claude/CLAUDE.md`. Claude reads it by itself at the start of each session.
- Windows, still to do: the three "Miguel" lines and the first check below.
- Merge `claude/settings.mac.json` or `claude/settings.windows.json` into `~/.claude/settings.json`.
- Check: in a new Claude, ask "what are your rules?". It must list the ones in `CLAUDE.md`.
- Check: in a test repository, ask for a `git commit`. It must ask for confirmation.
- `defaultMode` is `auto`: Claude does many things without asking. That is on purpose.
- Miguel: in Claude, run `/plugin install feature-dev@claude-plugins-official`.
- The settings ask for the Opus model. If the personal plan does not include it, choose another with `/model`.

### B. Skills
- Windows, still to do: the check and the tables below.
- Repositories live in `~/repos`. Clone `Miguel-Pinto99/personal-kit` to `~/repos/personal-kit` and run `install.ps1` (Windows) or `install.sh` (Mac). It links the skills into `~/.claude/skills/`.
- Check: in a new Claude, `/caveman` exists. It only works when Miguel asks for it.
- The skills `work-ticket-guideline`, `write-code-guideline`, `create-migration-guideline` and `manage-jira-ticket-guideline` carry nothing from any company. Before the first ticket, fill in with Miguel:
  - the domains table in `work-ticket-guideline/SKILL.md`, section 2 (template: `work-ticket-guideline/references/domains/EXAMPLE.md`);
  - the credentials map in `work-ticket-guideline/references/credentials.md` (where each one is, never the value);
  - the tickets folder setting in `work-ticket-guideline/SKILL.md`;
  - the instance table in `manage-jira-ticket-guideline/SKILL.md` (cloud id, site, project, issue types);
  - the Jira and Confluence connector (Atlassian), or the one for whatever tools the new job uses.

### C. Context
- Personal notes and scheduled tasks are not here: they are in a separate private repo.

### D. Files
- Nothing to copy: personal documents are not in this repo.

### E. VS Code
- Settings: `setup/common/vscode-settings.json` and `setup/common/vscode-keybindings.json` (as `keybindings.json`).
- Extensions: the list is in `setup/common/vscode-extensions.txt`. The command is in each system's guide.
- Check: the editor uses the FiraCode Nerd Font and the extensions appear.

### F. Git
- Windows, still to do: the `insteadOf` rule, only if Miguel wants it.
- Only after the new SSH key is on GitHub and the themes and plugins are cloned (the `insteadOf` rule switches all GitHub addresses to SSH).
- Merge `setup/common/gitconfig` into `~/.gitconfig`. Ask Miguel for the personal email and replace `FILL_IN_PERSONAL_EMAIL`.
- Copy `setup/common/gitignore` to `~/.config/git/ignore`. If it exists, add the line.
- Check: `git config --global user.email` and `ssh -T git@github.com`.

## What is NOT in the kit, on purpose

| What | How to get it back |
|---|---|
| SSH keys | Windows: `setup/windows/github-ssh.ps1`. Mac: `ssh-keygen -t ed25519`, then `gh ssh-key add ~/.ssh/id_ed25519.pub` or GitHub → Settings → SSH and GPG keys |
| GitHub login | `gh auth login` (Miguel) |
| Passwords and tokens | Bitwarden (Miguel) |
| Terminal history and Claude conversations | Cannot be recovered |
| Company tools, access and files | Do not go in the kit |

## Final list

The tests are inside each step. This is only what no step tests by itself:

- [ ] Windows: `configure.ps1 -CheckOnly` ends with "All tests passed"
- [ ] Mac: `rtk gain`, `type gacp` and `ssh -T git@github.com` answer
- [ ] Bitwarden, Google Drive, Chrome, Spotify, WhatsApp and the others in FIRST-RUN signed in
- [ ] Google Drive in "Stream files" mode, and the iCloud or OneDrive decision made
- [ ] Disk encryption on and backup decided
- [ ] Tell Miguel what failed or was left undone
