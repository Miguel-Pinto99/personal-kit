# Runs the whole Windows setup in order and stops at the first step that fails its tests.
# Safe to run again after fixing a problem. -Optional also installs the optional applications.
param([switch]$Optional)

function Stop-OnFailure($step) {
    if ($LASTEXITCODE -ne 0) { Write-Host "`nStopped at: $step. Fix what failed and run setup.ps1 again."; exit 1 }
}

& "$PSScriptRoot\install.ps1" -Optional:$Optional
Stop-OnFailure 'install.ps1'
pwsh -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\configure.ps1"
Stop-OnFailure 'configure.ps1'
& "$PSScriptRoot\github-ssh.ps1"
Stop-OnFailure 'github-ssh.ps1'
Write-Host "`nSetup finished. Close Claude and this terminal, and open new ones."
