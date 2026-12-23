# Installs the applications with winget and tests the command line tools.
# Safe to run again: what is already installed is skipped.
param([switch]$Optional)

$packages = @(
    'Git.Git', 'GitHub.cli', 'astral-sh.uv', 'jqlang.jq', 'rtk-ai.rtk',
    'Microsoft.PowerShell', 'Microsoft.WindowsTerminal', 'Microsoft.PowerToys', 'JanDeDobbeleer.OhMyPosh',
    'Microsoft.VisualStudioCode', 'Google.Chrome', 'Google.GoogleDrive', 'Bitwarden.Bitwarden', 'Spotify.Spotify',
    'AutoHotkey.AutoHotkey'
)
$storePackages = @('9NKSQGP7F2NH') # WhatsApp
if ($Optional) {
    $packages += 'GoLang.Go', 'OpenJS.NodeJS.LTS', 'Python.Python.3.12', 'Docker.DockerDesktop', 'Anthropic.Claude',
        'DBeaver.DBeaver.Community', 'Stremio.Stremio', 'Logitech.OptionsPlus'
    $storePackages += '9PLM9XGG6VKS' # ChatGPT
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget is missing. Install "App Installer" from the Microsoft Store.'
    exit 1
}

$failures = @()
function Install-App($id, $source) {
    winget list --id $id --exact --source $source --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -eq 0) { Write-Host "[PASS] $id already installed"; return }
    winget install --id $id --exact --source $source --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -eq 0) { Write-Host "[PASS] $id"; return }
    Write-Host "[FAIL] $id"
    $script:failures += $id
}
foreach ($id in $packages) { Install-App $id 'winget' }
foreach ($id in $storePackages) { Install-App $id 'msstore' }

# New programs are not in the PATH of a terminal that was already open.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

Write-Host "`nTest: each tool answers"
$missing = @()
foreach ($tool in 'git', 'gh', 'uv', 'jq', 'rtk', 'pwsh', 'code', 'oh-my-posh') {
    $version = $null
    if (Get-Command $tool -ErrorAction SilentlyContinue) { $version = & $tool --version | Select-Object -First 1 }
    if ($version) { Write-Host "[PASS] $tool $version" } else { Write-Host "[FAIL] $tool"; $missing += $tool }
}

if ($failures.Count) { Write-Host "`nNot installed: $($failures -join ', ')" }
if ($missing.Count) { Write-Host "Tools that do not answer: $($missing -join ', ')"; exit 1 }
exit 0
