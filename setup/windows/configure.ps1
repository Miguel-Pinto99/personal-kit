#requires -Version 7
# Configures fonts, terminal, Claude, VS Code and Git. Each step is tested before the next one.
# Existing settings are copied to file.bak-YYYYMMDD and merged. Other existing files are never replaced.
# -CheckOnly runs only the tests and changes nothing.
param([switch]$CheckOnly)

$kit = Split-Path (Split-Path $PSScriptRoot)
$common = Join-Path $kit 'setup\common'
$claude = Join-Path $HOME '.claude'
$failed = @()
$kept = @()

function Invoke-Step($name, [scriptblock]$change, [scriptblock]$test) {
    Write-Host "`n$name"
    $problems = @()
    if (-not $CheckOnly) {
        try { & $change | Out-Null } catch { $problems += "error: $_" }
    }
    try { $problems += @(& $test) } catch { $problems += "test error: $_" }
    if ($problems.Count) {
        $problems | ForEach-Object { Write-Host "  [FAIL] $_" }
        $script:failed += $name
    } else { Write-Host '  [PASS]' }
}

function Copy-Missing($source, $target) {
    if (Test-Path -LiteralPath $target) { return }
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item -LiteralPath $source $target
    Unblock-File -LiteralPath $target
}

function Get-FilePairs($source, $target) {
    Get-ChildItem -LiteralPath $source -Recurse -File | ForEach-Object {
        [pscustomobject]@{ Source = $_.FullName; Target = Join-Path $target ([IO.Path]::GetRelativePath($source, $_.FullName)) }
    }
}

# Returns a problem when the file is missing. A different file is Miguel's own version: only noted.
function Test-Copied($source, $target) {
    if (-not (Test-Path -LiteralPath $target)) { return "missing: $target" }
    if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $target).Hash) { $script:kept += $target }
}

function Read-Json($path) {
    if (-not (Test-Path -LiteralPath $path)) { return [ordered]@{} }
    $data = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json -AsHashtable
    if ($null -eq $data) { return [ordered]@{} }
    $data
}

function Backup-File($path) {
    if (-not (Test-Path -LiteralPath $path)) { return }
    $backup = "$path.bak-$(Get-Date -Format yyyyMMdd)"
    if (Test-Path -LiteralPath $backup) { $backup += "-$(Get-Date -Format HHmmss)" }
    Copy-Item -LiteralPath $path $backup
}

function Save-Json($path, $data) {
    if ((Test-Path -LiteralPath $path) -and
        (Read-Json $path | ConvertTo-Json -Depth 30 -Compress) -eq ($data | ConvertTo-Json -Depth 30 -Compress)) { return }
    Backup-File $path
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    $data | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $path -Encoding utf8NoBOM
}

# --- Fonts ---
$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$fontKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
$mesloFiles = (Get-ChildItem "$common\fonts\*.ttf").Name
$firaFiles = 'Bold', 'Light', 'Medium', 'Regular', 'Retina', 'SemiBold' | ForEach-Object { "FiraCodeNerdFont-$_.ttf" }

function Test-Font($file) {
    $registered = (Get-ItemProperty $fontKey -ErrorAction SilentlyContinue).PSObject.Properties.Value
    (Test-Path "$fontDir\$file") -and ($registered -contains "$fontDir\$file")
}
function Install-Font($path) {
    New-Item -ItemType Directory -Force $fontDir | Out-Null
    $target = Join-Path $fontDir (Split-Path $path -Leaf)
    if (-not (Test-Path $target)) { Copy-Item -LiteralPath $path $target }
    if (-not (Test-Path $fontKey)) { New-Item $fontKey | Out-Null }
    Set-ItemProperty $fontKey -Name "$([IO.Path]::GetFileNameWithoutExtension($path)) (TrueType)" -Value $target
}

Invoke-Step 'Fonts' {
    $mesloFiles | Where-Object { -not (Test-Font $_) } | ForEach-Object { Install-Font "$common\fonts\$_" }
    $missingFira = $firaFiles | Where-Object { -not (Test-Font $_) }
    if ($missingFira) {
        # "oh-my-posh font install FiraCode" reported success without installing anything, so download it directly.
        $temp = Join-Path ([IO.Path]::GetTempPath()) "firacode-$PID"
        New-Item -ItemType Directory $temp | Out-Null
        try {
            Invoke-WebRequest 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip' -OutFile "$temp\f.zip"
            Expand-Archive "$temp\f.zip" "$temp\files"
            $missingFira | ForEach-Object { Install-Font "$temp\files\$_" }
        } finally {
            Remove-Item -Recurse -Force $temp
        }
    }
} {
    @($mesloFiles) + $firaFiles | Where-Object { -not (Test-Font $_) } | ForEach-Object { "font not installed: $_" }
}

# --- PowerShell ---
Invoke-Step 'PowerShell profile and theme' {
    Copy-Missing "$PSScriptRoot\theme.omp.json" "$HOME\.poshthemes\theme.omp.json"
    Copy-Missing "$PSScriptRoot\profile.ps1" $PROFILE
} {
    Test-Copied "$PSScriptRoot\theme.omp.json" "$HOME\.poshthemes\theme.omp.json"
    Test-Copied "$PSScriptRoot\profile.ps1" $PROFILE
    $found = pwsh -NoLogo -Command '(Get-Command gacp, gaamendp -ErrorAction SilentlyContinue).Name'
    foreach ($name in 'gacp', 'gaamendp') { if ($found -notcontains $name) { "a new PowerShell does not have $name" } }
}

# --- Windows Terminal ---
$terminal = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
$pwshGuid = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'
$cmdGuid = '{0caa0dad-35be-5f56-a8ff-afceeeaa6101}'
$pwshPath = '%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe'
Invoke-Step 'Windows Terminal' {
    if (-not (Test-Path $terminal)) { throw 'open Windows Terminal once, then run this again' }
    $data = Read-Json $terminal
    if (-not $data.profiles.defaults) { $data.profiles.defaults = [ordered]@{} }
    if (-not $data.profiles.defaults.font) { $data.profiles.defaults.font = [ordered]@{} }
    $data.profiles.defaults.font.face = 'MesloLGS NF'
    $entry = $data.profiles.list | Where-Object { $_.guid -eq $pwshGuid }
    if (-not $entry) {
        # An explicit path works even when Terminal was open before PowerShell 7 was installed.
        $data.profiles.list = @($data.profiles.list) + [ordered]@{
            guid = $pwshGuid; hidden = $false; name = 'PowerShell 7'; commandline = $pwshPath
        }
    }
    $data.defaultProfile = $cmdGuid
    $otherKeys = @($data.keybindings | Where-Object { $_ -and @($_.keys) -notcontains 'ctrl+a' })
    $data.keybindings = @([ordered]@{ id = 'Terminal.SelectAll'; keys = 'ctrl+a' }) + $otherKeys
    Save-Json $terminal $data
} {
    $data = Read-Json $terminal
    if ($data.profiles.defaults.font.face -ne 'MesloLGS NF') { 'the font is not MesloLGS NF' }
    if ($data.defaultProfile -ne $cmdGuid) { 'Command Prompt is not the default' }
    $selectAll = $data.keybindings | Where-Object { $_.id -eq 'Terminal.SelectAll' -and @($_.keys) -contains 'ctrl+a' }
    if (-not $selectAll) { 'Ctrl+A does not select all' }
    $entry = $data.profiles.list | Where-Object { $_.guid -eq $pwshGuid }
    if (-not $entry) { 'there is no PowerShell 7 profile' }
    elseif ($entry.commandline -and -not (Get-Command ([Environment]::ExpandEnvironmentVariables($entry.commandline)) -ErrorAction SilentlyContinue)) {
        "not found: $($entry.commandline)"
    }
}

# --- Window and Mac shortcuts ---
$startup = [Environment]::GetFolderPath('Startup')
$shortcutFiles = 'window-shortcuts.ahk', 'mac-shortcuts.ahk'
function Test-ShortcutsRunning($file) {
    [bool](Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" | Where-Object { $_.CommandLine -like "*$file*" })
}
Invoke-Step 'Window and Mac shortcuts' {
    foreach ($file in $shortcutFiles) {
        Copy-Missing "$PSScriptRoot\$file" "$startup\$file"
        if (-not (Test-ShortcutsRunning $file)) { Start-Process "$startup\$file"; Start-Sleep 3 }
    }
} {
    foreach ($file in $shortcutFiles) {
        Test-Copied "$PSScriptRoot\$file" "$startup\$file"
        if (-not (Test-ShortcutsRunning $file)) { "$file is not running" }
    }
}

# --- Touchpad gestures ---
$touchpad = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PrecisionTouchPad'
# Swipes: 1 switches apps, 2 switches desktops. Taps: 0 does nothing.
$gestures = [ordered]@{ ThreeFingerSlideEnabled = 2; FourFingerSlideEnabled = 1; ThreeFingerTapEnabled = 0 }
Invoke-Step 'Touchpad gestures' {
    if (-not (Test-Path $touchpad)) { New-Item $touchpad -Force }
    foreach ($name in $gestures.Keys) { New-ItemProperty $touchpad -Name $name -PropertyType DWord -Value $gestures[$name] -Force }
} {
    $data = Get-ItemProperty $touchpad -ErrorAction SilentlyContinue
    foreach ($name in $gestures.Keys) { if ($data.$name -ne $gestures[$name]) { "$name is not $($gestures[$name])" } }
}

# --- Claude ---
$claudeFiles = @([pscustomobject]@{ Source = "$kit\claude\CLAUDE.md"; Target = "$claude\CLAUDE.md" })
$claudeFiles += Get-FilePairs "$kit\skills" "$claude\skills"
Invoke-Step 'Claude rules and skills' {
    $claudeFiles | ForEach-Object { Copy-Missing $_.Source $_.Target }
} {
    $claudeFiles | ForEach-Object { Test-Copied $_.Source $_.Target }
}

Invoke-Step 'Claude settings, rtk and commit confirmation' {
    $source = Read-Json "$kit\claude\settings.windows.json"
    $data = Read-Json "$claude\settings.json"
    $data.model = $source.model
    $data.theme = $source.theme
    foreach ($group in 'permissions', 'env', 'hooks') { if (-not $data.$group) { $data.$group = [ordered]@{} } }
    $data.permissions.defaultMode = $source.permissions.defaultMode
    $data.env.CLAUDE_CODE_USE_POWERSHELL_TOOL = $source.env.CLAUDE_CODE_USE_POWERSHELL_TOOL
    # Drop older copies of the kit's own hooks and keep any other hook.
    $others = @(foreach ($group in $data.hooks.PreToolUse) {
        $group.hooks = @($group.hooks | Where-Object { $_.command -notmatch 'rtk hook claude|Blocked by guard' })
        if ($group.hooks.Count) { $group }
    })
    $data.hooks.PreToolUse = @($others) + @($source.hooks.PreToolUse)
    Save-Json "$claude\settings.json" $data
} {
    $data = Read-Json "$claude\settings.json"
    if ($data.env.CLAUDE_CODE_USE_POWERSHELL_TOOL -ne '0') { 'the PowerShell tool is on: commits made there are not confirmed' }
    $hooks = @($data.hooks.PreToolUse.hooks.command)
    $guard = $hooks | Where-Object { $_ -match 'Blocked by guard' } | Select-Object -First 1
    if ($hooks -notcontains 'rtk hook claude') { 'the rtk hook is missing' }
    if (-not $guard) { return 'the commit confirmation is missing' }

    $bash = Join-Path (git --exec-path) '..\..\..\bin\bash.exe' -Resolve
    $script = [IO.Path]::GetTempFileName()
    Set-Content -LiteralPath $script $guard -Encoding utf8NoBOM
    $unixPath = $script -replace '\\', '/'
    $cases = [ordered]@{
        'git commit -m x' = $true; 'git push' = $true; 'gh pr create' = $true; 'gh pr merge 1' = $true
        "cd x`ngit commit -m x" = $true; 'git status' = $false
    }
    foreach ($command in $cases.Keys) {
        $json = @{ tool_name = 'Bash'; tool_input = @{ command = $command } } | ConvertTo-Json -Compress
        $withJq = [bool]($json | & $bash $unixPath)
        $withoutJq = [bool]($json | & $bash -c 'PATH=/usr/bin:/bin; . "$0"' $unixPath)
        if ($withJq -ne $cases[$command]) { "confirmation wrong for: $command" }
        if ($withoutJq -ne $cases[$command]) { "confirmation wrong without jq for: $command" }
    }
    Remove-Item -LiteralPath $script
    $json = '{"hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git status"}}'
    if (-not (($json | rtk hook claude) -match 'rtk git status')) { 'rtk does not rewrite commands' }
}

# --- VS Code ---
$codeUser = Join-Path $env:APPDATA 'Code\User'
$extensions = Get-Content "$common\vscode-extensions.txt" | Where-Object { $_ }
if (-not (Get-Command go -ErrorAction SilentlyContinue)) { $extensions = $extensions | Where-Object { $_ -ne 'golang.go' } }
$codeKeys = 'editor.fontFamily', 'workbench.colorTheme', '[sql]'
Invoke-Step 'VS Code' {
    $installed = code --list-extensions
    $extensions | Where-Object { $installed -notcontains $_ } | ForEach-Object { code --install-extension $_ }
    Copy-Missing "$common\vscode-keybindings.json" "$codeUser\keybindings.json"
    $source = Read-Json "$common\vscode-settings.json"
    $data = Read-Json "$codeUser\settings.json"
    foreach ($key in $codeKeys) { $data[$key] = $source[$key] }
    Save-Json "$codeUser\settings.json" $data
} {
    $installed = code --list-extensions
    $extensions | Where-Object { $installed -notcontains $_ } | ForEach-Object { "extension missing: $_" }
    Test-Copied "$common\vscode-keybindings.json" "$codeUser\keybindings.json"
    $data = Read-Json "$codeUser\settings.json"
    foreach ($key in $codeKeys) { if (-not $data[$key]) { "setting missing: $key" } }
}

# --- Git ---
Invoke-Step 'Git' {
    if ((git config --global push.autoSetupRemote) -ne 'true') {
        Backup-File (Join-Path $HOME '.gitconfig')
        git config --global push.autoSetupRemote true
    }
    Copy-Missing "$common\gitignore" "$HOME\.config\git\ignore"
} {
    if ((git config --global push.autoSetupRemote) -ne 'true') { 'push.autoSetupRemote is off' }
    foreach ($key in 'user.name', 'user.email') {
        if (-not (git config --global $key)) { "ask Miguel, then: git config --global $key `"...`"" }
    }
    Test-Copied "$common\gitignore" "$HOME\.config\git\ignore"
}

if ($kept.Count) {
    Write-Host "`nDifferent from the kit, left as they are:"
    $kept | ForEach-Object { Write-Host "  $_" }
}
if ($failed.Count) { Write-Host "`nFailed: $($failed -join '; ')"; exit 1 }
Write-Host "`nAll tests passed."
exit 0
