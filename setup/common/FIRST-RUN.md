# First run: accounts, apps and small settings

After the applications are installed. Almost everything here is done by Miguel. Claude goes through it with Miguel one line at a time, and marks what is done.

## 1. Sign in, in this order

1. **Bitwarden**: the other passwords are there.
2. **Apple ID** (Mac) or **Microsoft account** (Windows).
3. **Google**, personal account: Google Drive, Chrome, Gmail.
4. **Claude**, personal account. Then **GitHub** (Mac: step 3 of the guide; Windows: done by `setup.ps1`).
5. **Spotify, WhatsApp, Docker, ChatGPT, Logitech**, and JetBrains if there is a license.

## 2. Google Drive

1. Open Google Drive and sign in with the personal account.
2. Mac: accept the permission requests. Windows: choose drive letter `G:`.
3. Settings → choose **Stream files**. Files stay in the cloud and download when opened.
4. Do not add folders of this computer to the backup.
5. Turn on opening at login.
6. For folders needed without internet: right click → Offline access → Available offline.
7. Check: Drive appears in Finder or File Explorer, and a file opens.


## 3. iCloud and OneDrive

These can send the Desktop and Documents folders to the cloud without it being obvious.

- **Mac**: Definições do Sistema → Apple ID → iCloud. Turn on Keychain (Porta-chaves: also brings back the Wi-Fi passwords), Contacts, Calendar, Reminders, Notes and Safari. In Drive, Miguel decides about "Desktop and Documents folders". If it is on, whatever is on the Desktop goes to iCloud.
- **Windows**: OneDrive → Settings → Sync and backup → Manage backup. Turn off Desktop and Documents, unless Miguel wants them there.

## 4. Each application

| Application | What to do |
|---|---|
| Bitwarden | Sign in. Turn on the browser extension. Unlock with Touch ID (Mac) or Windows Hello |
| Chrome | Sign in to the personal profile and turn on sync. Confirm the extensions in section 5 |
| Safari (Mac) | Settings → Extensions: turn on Bitwarden and AdBlock |
| Spotify | Sign in. Settings: choose whether it opens at login, and the audio quality. Offline downloads do not carry over: download again |
| WhatsApp | Phone → Linked devices → Link a device → scan the QR code |
| Docker | Open it once and accept the license. Check: `docker run --rm hello-world` |
| Claude (application) | Sign in. Turn on the Gmail and Google Drive connectors |
| ChatGPT | Sign in |
| Logi Options+ | Connect the mouse or keyboard and set the buttons and scrolling. An old device may need the old Logi Options |
| iTerm2 (Mac) | iTerm2 menu → Make iTerm2 Default Term |
| Rectangle (Mac) | Accessibility permission. Confirm that it opens at login |
| Amphetamine (Mac) | Open it and allow notifications |
| PowerToys (Windows) | Turn on opening at login and Awake |

## 5. Chrome extensions

Chrome sync should bring them. If not, install from the Chrome Web Store: Bitwarden, Claude, Tampermonkey, Cookie-Editor, Google Translate, Google Docs Offline, Keepa, AdBlock, Shazam.

- Tampermonkey: import the scripts exported from the old computer, if there are any.

## 6. System

| Setting | Mac | Windows |
|---|---|---|
| Language | Português (Portugal), then English (UK). Region: Portugal | The same |
| Appearance | Dark | Dark |
| Default browser | Ask | Ask |
| Unlock | Touch ID | Windows Hello |
| Disk encryption | FileVault on | BitLocker or Device encryption on |
| Open at login | Google Drive, Rectangle | Google Drive, PowerToys, window shortcuts (automatic) |
| Notifications | WhatsApp, Bitwarden, Claude | The same |
| Dock or taskbar | Safari, Spotify, WhatsApp, VS Code, Claude, Bitwarden, Downloads | Chrome, Spotify, WhatsApp, VS Code, Claude, Bitwarden |
| Finder or Explorer | List view; external disks on the Desktop | List view; show file name extensions |
| Printer | Add by hand, if there is one at home | The same |

Keep the disk encryption recovery key outside this computer.
