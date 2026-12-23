# Mac

Commands run inside the `personal-kit` folder. "Miguel" = a step for Miguel, in a second Terminal window opened in the same folder: `cd ~/personal-kit`.

## 1. Homebrew (Miguel)
Claude cannot run this one: it asks for the Mac password and Enter. It also installs the Apple command line tools and takes several minutes.

`/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`

At the end, the installer shows 2 or 3 lines that add `brew` to the terminal (`~/.zprofile`). Run those lines.
Check: `brew --version`.

Until Claude is restarted (end of step 2), it does not find `brew`. It can start its commands with `eval "$(/opt/homebrew/bin/brew shellenv)"` (`/usr/local/bin/brew` on an Intel Mac).

## 2. Tools and applications (Miguel)
1. `brew bundle --file=setup/mac/Brewfile` (long; asks for the Mac password)
2. Sign in to the App Store, then `brew bundle --file=setup/mac/Brewfile.appstore`

   An application already installed by hand may give an error: ignore that one.
   Check: `brew bundle check --file=setup/mac/Brewfile` and `rtk gain`.
3. Close Claude, open a new Terminal window and go back: `cd ~/personal-kit && claude --continue`.
4. Sign in to the applications: [FIRST-RUN](../common/FIRST-RUN.md), sections 1 to 5.

## 3. SSH key and GitHub (Miguel)
`ssh-keygen -t ed25519` and then `gh auth login` (choose SSH).
The first time it asks whether to trust GitHub: answer `yes`.
If the key has a password, macOS asks for it at each use, unless it is saved with `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`.
Check: `ssh -T git@github.com` answers with the user name. It returns exit code 1 even when it works.

## 4. Oh My Zsh, theme and plugins
```sh
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
C="$HOME/.oh-my-zsh/custom"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$C/themes/powerlevel10k"
git clone https://github.com/zsh-users/zsh-autosuggestions "$C/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting "$C/plugins/zsh-syntax-highlighting"
git clone https://github.com/zsh-users/zsh-completions "$C/plugins/zsh-completions"
```

## 5. Terminal
After Oh My Zsh, which creates its own `.zshrc`. Keep a copy of what exists and copy:
- `setup/mac/zshrc` → `~/.zshrc`
- `setup/mac/p10k.zsh` → `~/.p10k.zsh`

Check: open a new terminal; the colored prompt appears and `type gacp` answers.

The Mac prompt is Powerlevel10k. Oh My Posh is used on Windows.

## 6. Fonts
- MesloLGS NF (terminal): `mkdir -p ~/Library/Fonts && cp setup/common/fonts/*.ttf ~/Library/Fonts/`
- FiraCode Nerd Font (VS Code): already in the `Brewfile`.

## 7. iTerm2 (Miguel: close iTerm and use the Terminal app)
`defaults import com.googlecode.iterm2 setup/mac/iterm2.plist`

Check: open iTerm → Settings → Profiles → Text: font MesloLGS NF, size 13.

## 8. Rectangle
With the app closed: `defaults import com.knollsoft.Rectangle setup/mac/rectangle.plist`, then `open -a Rectangle`.
Miguel: Definições do Sistema → Privacidade e Segurança → Acessibilidade → turn on Rectangle.
Check: Ctrl+Option+left arrow snaps the window to the left. If not, look at the shortcuts in Rectangle's settings.

## 9. Keyboard shortcuts
Save the current ones: `defaults export com.apple.symbolichotkeys ~/shortcuts-before.plist`
`defaults import com.apple.symbolichotkeys setup/mac/macos-shortcuts.plist`
Miguel: log out and log back in.

## 10. Keyboard and Dock
- Miguel: Definições do Sistema → Teclado → Fontes de entrada → Editar → add "Português".
- Dock: `defaults write com.apple.dock tilesize -int 52 && killall Dock`

## 11. Python 3.11.8
`pyenv install 3.11.8 && pyenv global 3.11.8`
Check: `~/.pyenv/versions/3.11.8/bin/python --version`.

The `.zshrc` does not activate pyenv (like on the old computer), so `python3` is still a different one. If Miguel wants 3.11.8 by default, add to `~/.zshrc`: `eval "$(pyenv init - zsh)"`.

## 12. VS Code
Open VS Code once first: that creates the settings folder. The `code` command comes with the Homebrew installation.
- Settings folder: `~/Library/Application Support/Code/User/`
- Extensions: `while read e; do code --install-extension "$e"; done < setup/common/vscode-extensions.txt`

## 13. By hand (Miguel)
- App Store or website: Keepa. If it is not in the App Store, use the Chrome extension.
- Optional, only with a confirmed license: DataGrip, PyCharm, IntelliJ, Microsoft Office (commented lines in the `Brewfile`).
- Accounts, small settings and system: [FIRST-RUN](../common/FIRST-RUN.md).

Next: the common steps in [ONBOARDING](../../ONBOARDING.md).
