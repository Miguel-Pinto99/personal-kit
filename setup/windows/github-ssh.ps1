# Creates the SSH key, signs in to GitHub, uploads the public key and tests the connection.
# Safe to run again: it never replaces an existing key.

$sshDir = Join-Path $HOME '.ssh'
$key = Join-Path $sshDir 'id_ed25519'
$knownHosts = Join-Path $sshDir 'known_hosts'

foreach ($tool in 'ssh', 'ssh-keygen', 'gh') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "$tool is missing. Run install.ps1 first, then open a new terminal."
        exit 1
    }
}

Write-Host "`n1/4 SSH key"
New-Item -ItemType Directory -Force $sshDir | Out-Null
if (Test-Path $key) {
    Write-Host "Already exists, keeping it: $key"
} else {
    Write-Host 'Choose a passphrase and save it in Bitwarden. Nothing shows while you type.'
    ssh-keygen -t ed25519 -f $key
    if ($LASTEXITCODE -ne 0) { Write-Host 'The key was not created.'; exit 1 }
}
if (-not (Test-Path "$key.pub")) {
    Write-Host "The public key is missing: $key.pub"
    exit 1
}

# ssh-keygen accepts an empty passphrase and still reports success, so test the key itself.
function Test-EmptyPassphrase {
    cmd /c "ssh-keygen -y -P `"`" -f `"$key`" >nul 2>nul"
    $LASTEXITCODE -eq 0
}
for ($try = 1; (Test-EmptyPassphrase) -and $try -le 3; $try++) {
    Write-Host "`nThe key has no passphrase. Type one twice (nothing shows while you type)."
    ssh-keygen -p -f $key
}
if (Test-EmptyPassphrase) { Write-Host '[FAIL] The key still has no passphrase.'; exit 1 }
Write-Host '[PASS] The key has a passphrase.'

Write-Host "`n2/4 GitHub login (in the browser)"
gh auth status --hostname github.com
if ($LASTEXITCODE -ne 0) {
    gh auth login --hostname github.com --git-protocol ssh --web --clipboard --skip-ssh-key --scopes admin:public_key
    if ($LASTEXITCODE -ne 0) { Write-Host 'The GitHub login failed.'; exit 1 }
}

Write-Host "`n3/4 Upload the public key"
gh ssh-key add "$key.pub" --title $env:COMPUTERNAME
if ($LASTEXITCODE -ne 0) {
    # An older login may not have permission to manage keys.
    gh auth refresh --hostname github.com --scopes admin:public_key
    gh ssh-key add "$key.pub" --title $env:COMPUTERNAME
    if ($LASTEXITCODE -ne 0) { Write-Host 'The key was not uploaded.'; exit 1 }
}

Write-Host "`n4/4 Test the connection"
$known = (Test-Path $knownHosts) -and (Select-String -Path $knownHosts -Pattern '^github\.com ' -Quiet)
if (-not $known) {
    # GitHub's official host keys, read over HTTPS, so ssh does not have to ask whether to trust it.
    try {
        $hostKeys = (Invoke-RestMethod 'https://api.github.com/meta' -ErrorAction Stop).ssh_keys
        if (-not $hostKeys) { throw 'no host keys in the answer' }
        if (Test-Path $knownHosts) {
            Copy-Item -LiteralPath $knownHosts "$knownHosts.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
            # End the last line first, or the first new key is glued to it.
            $text = Get-Content -LiteralPath $knownHosts -Raw
            if ($text -and -not $text.EndsWith("`n")) { Add-Content -Path $knownHosts -Value '' -Encoding ascii }
        }
        $hostKeys | ForEach-Object { "github.com $_" } | Add-Content -Path $knownHosts -Encoding ascii
    } catch {
        Write-Host 'Could not read the GitHub host keys. If ssh asks whether to trust GitHub, answer yes.'
    }
}
ssh -T git@github.com
# GitHub closes this session with exit code 1 even when the login works.
if ($LASTEXITCODE -ne 1) { Write-Host 'The connection to GitHub failed.'; exit 1 }
Write-Host "`nGitHub is ready."
exit 0
