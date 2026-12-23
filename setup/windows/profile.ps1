if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$HOME\.poshthemes\theme.omp.json" | Invoke-Expression
}

if (-not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History
}

function gacp {
    param([Parameter(Mandatory)][string]$Message)
    git add .
    if ($LASTEXITCODE -ne 0) { return }
    git commit -m $Message
    if ($LASTEXITCODE -ne 0) { return }
    git push
}

function gaamendp {
    git add .
    if ($LASTEXITCODE -ne 0) { return }
    git commit --amend --no-edit
    if ($LASTEXITCODE -ne 0) { return }
    git push --force-with-lease
}
