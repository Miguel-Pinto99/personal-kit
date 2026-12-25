# Windows

Commands in PowerShell, inside the `personal-kit` folder. "Miguel" = a step for Miguel, in another PowerShell window opened in the same folder.

Each script tests its own steps and prints `[PASS]` or `[FAIL]`. It stops when something fails: fix that and run it again. What is already done is skipped.

## 1. Run the setup (Miguel)
Needs `winget` ("App Installer", from the Microsoft Store). Open Windows Terminal and VS Code once first if they are already installed: that creates their settings.

```powershell
Get-ChildItem -Recurse . | Unblock-File
powershell -ExecutionPolicy Bypass -File .\setup\windows\setup.ps1
```

It is long. Stay at the computer to accept the permission windows. It runs these three scripts, which also work one by one:

| Script | What it does | What it tests before going on |
|---|---|---|
| `install.ps1` | Installs the applications | Each tool answers with its version |
| `configure.ps1` | Fonts, PowerShell, Windows Terminal, Claude, VS Code, Git | See the table below |
| `github-ssh.ps1` | SSH key, GitHub login, sends the public key | The key has a passphrase; GitHub answers with the user name |

| Step of `configure.ps1` | Test |
|---|---|
| Fonts | The 4 MesloLGS NF and 6 FiraCode files are installed and registered |
| PowerShell profile and theme | A new PowerShell has `gacp` and `gaamendp` |
| Windows Terminal | MesloLGS NF font; PowerShell 7 is the default, because Oh My Posh is only set up there; Ctrl+A selects all |
| Window and Mac shortcuts | The two AutoHotkey files are in the Startup folder and are running |
| Touchpad gestures | Swipe with 3 fingers switches desktop, with 4 switches app; tap with 3 does nothing |
| Claude rules and skills | Every file is there. Files that differ from the kit are listed and kept |
| Claude settings | The confirmation appears for commit, push and creating or merging PRs, with and without `jq`, and not for `git status`; `rtk` rewrites a command |
| VS Code | Extensions, shortcuts, font, theme and SQL formatter |
| Git | `push.autoSetupRemote`, name and email |

- On a new computer it stops at Git, because the name and email are missing. Ask Miguel for the personal email and run the two commands it shows. The GitHub user is `dr-pintas`.
- Before the SSH key: sign in to Bitwarden and create the passphrase there. Nothing shows while typing it. The passphrase is asked for at each use of the key.
- The GitHub code is already copied: paste it in the browser and approve.

To repeat only the tests, without changing anything:
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\setup\windows\configure.ps1 -CheckOnly
```

## 2. Restart Claude and look (Miguel)
Close Claude, open a new terminal, go back to the `personal-kit` folder and run `claude --continue`. Until then Claude does not find `rtk` and `jq`.

These need eyes, so no script tests them:
- [ ] In a PowerShell 7 tab (arrow next to the tabs), the prompt is colored, with icons and no squares. The theme is the closest to the Mac one, not identical.
- [ ] VS Code is dark and the Ctrl+] shortcut works. The key may be different on the Windows keyboard.
- [ ] In a test repository, ask Claude for a `git commit`: it must ask for confirmation.

If `rtk` breaks commands, remove the block with `rtk hook claude` from `~/.claude/settings.json`.

## 3. Applications and accounts (Miguel)
Sign in: [FIRST-RUN](../common/FIRST-RUN.md).

- Window shortcuts (instead of Rectangle): `window-shortcuts.ahk` has the same keys as the Mac and opens at login. Use the left Ctrl and the left Alt. They do not work on windows opened as administrator. After changing the file, copy it to the Startup folder (Win+R, `shell:startup`) and open it.
- Mac shortcuts: `mac-shortcuts.ahk` makes the left Alt work like Cmd: C, V, X, Z, A, S, F, T, W, Q (close) and left and right (start and end of the line). Search is on left Ctrl+Space, so VS Code no longer gets that key for suggestions. It opens at login and is updated the same way. Alt+left and Alt+right no longer go back and forward in the browser.
- Touchpad: `configure.ps1` sets the gestures. If they do not change, open Settings → Bluetooth & devices → Touchpad and, for the 3 and 4 finger swipes, choose "Nothing" and then the right option again.
- FancyZones (optional): PowerToys → FancyZones. Only for custom zones with the mouse.
- Awake (instead of Amphetamine): PowerToys → Awake → turn on when needed.
- Keyboard: Definições → Hora e idioma → Idioma e região → add "Português (Portugal)".

## 4. Optional: only what Miguel asks for
- Go, Node, Python 3.12, Docker, Claude application, DBeaver, Logi Options+ and ChatGPT: run `install.ps1 -Optional`. Docker may ask to install WSL 2 and restart the computer: accept.
- Python tools: `uv python install 3.11`, `uv tool install poetry`, `uv tool install pre-commit`, `uv tool update-shell`. Test in a new terminal: `uv python list`, `poetry --version`, `pre-commit --version`.
- Needs Node: `npm install -g ccusage`. Test: `ccusage --version`.
- Microsoft Store or website: Shazam.
- Only with a confirmed license: DataGrip, PyCharm, IntelliJ, Microsoft Office.

## Keep Windows and drivers up to date (Miguel)
Do this now and then. No script here does it.

Before a BIOS update: plug in the charger, save the BitLocker recovery key outside the computer ([account.microsoft.com/devices/recoverykey](https://account.microsoft.com/devices/recoverykey)) and let other installs finish.

1. **Windows Update** (Settings → Windows Update): Windows, most drivers, and the BIOS when the computer maker publishes it there. Keyboard, mouse and camera normally use Microsoft drivers from here. The processor has no single driver: its fixes come through the BIOS and Windows.
2. **The computer maker's app** (on ASUS: MyASUS → System Update): sound, chipset and touchpad.
3. **NVIDIA App**, for an NVIDIA graphics card: choose the Studio driver (tested mostly with creative apps) or Game Ready (tuned for new games). Both work for either use. Restart afterwards.
4. **Intel Driver & Support Assistant**, for Intel graphics. For the other drivers, prefer the versions from the computer maker.
5. **Applications:** `winget upgrade` lists the updates and `winget upgrade --all` installs them. If winget says "Installer hash does not match", do not bypass it: wait, or get the installer from the maker's site and check its signature (right click the file → Properties → Digital Signatures).

Do not use other apps that promise to update every driver.

## Shortcuts: Mac → Windows

| Action | Mac | Windows |
|---|---|---|
| Copy, paste, cut | Cmd+C, V, X | Ctrl+C, V, X |
| Copy in the terminal | Cmd+C | Ctrl+Shift+C |
| Undo | Cmd+Z | Ctrl+Z |
| Search and open apps | Cmd+Space | Windows key |
| Switch app | Cmd+Tab | Alt+Tab |
| Close tab | Cmd+W | Ctrl+W |
| Close app | Cmd+Q | Alt+F4 |
| Capture part of the screen | Cmd+Shift+4 | Win+Shift+S |
| Lock the screen | Ctrl+Cmd+Q | Win+L |
| Force quit | Option+Cmd+Esc | Ctrl+Shift+Esc |
| File manager | Finder | Win+E |
| Start or end of the line | Cmd+left, right | Win+left, right (or Home, End) |
| Previous or next word | Option+left, right | Ctrl+left, right |
| Window: halves | Ctrl+Option+arrows | Ctrl+Alt+arrows |
| Window: corners | Ctrl+Option+U, I, J, K | Ctrl+Alt+U, I, J, K |
| Window: thirds | Ctrl+Option+D, F, G | Ctrl+Alt+D, F, G |
| Window: two thirds | Ctrl+Option+E, R, T | Ctrl+Alt+E, R, T |
| Window: maximize | Ctrl+Option+Enter | Ctrl+Alt+Enter |
| Window: full height | Ctrl+Option+Shift+up arrow | Ctrl+Alt+Shift+up arrow |
| Window: center | Ctrl+Option+C | Ctrl+Alt+C |
| Window: smaller, larger | Ctrl+Option+-, = | Ctrl+Alt+-, = |
| Window: previous size | Ctrl+Option+Delete | Ctrl+Alt+Backspace |
| Window: other screen | Ctrl+Option+Cmd+left, right | Ctrl+Alt+Win+left, right |
| @ character (PT keyboard) | Option+2 | AltGr+2 |

Next: the steps in [ONBOARDING](../../ONBOARDING.md) that the scripts do not do.
