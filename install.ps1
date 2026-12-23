# Links every skill in this repo into ~/.claude/skills.
param([string]$Target = (Join-Path $env:USERPROFILE '.claude\skills'))

$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'skills'
# .NET calls below resolve relative paths against another folder, so make the path absolute.
$Target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Target)
# Backups stay outside the skills folder, or Claude would load them as skills.
$backup = Join-Path (Split-Path $Target -Parent) ('skills-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

# Stop if the target is the repo folder itself, or a link to it, so the skills are not moved away.
$existing = Get-Item -LiteralPath $Target -Force -ErrorAction SilentlyContinue
if ($Target -eq $source -or ($existing -and $existing.LinkType -and @($existing.Target)[0] -eq $source)) {
    Write-Host "$Target is already the skills folder of this repo: nothing to do"
    exit 0
}

New-Item -ItemType Directory -Force -Path $Target | Out-Null

foreach ($skill in Get-ChildItem -LiteralPath $source -Directory) {
    $link = Join-Path $Target $skill.Name
    $current = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue

    if ($current -and $current.LinkType) {
        if (@($current.Target)[0] -eq $skill.FullName) {
            Write-Host "$($skill.Name): already linked"
            continue
        }
        # Deletes the link only, never the folder it points to.
        [System.IO.Directory]::Delete($link)
    }
    elseif ($current) {
        New-Item -ItemType Directory -Force -Path $backup | Out-Null
        Move-Item -LiteralPath $link -Destination $backup
        Write-Host "$($skill.Name): old copy moved to $backup"
    }

    # A junction needs no administrator rights; a symbolic link does.
    New-Item -ItemType Junction -Path $link -Target $skill.FullName | Out-Null
    Write-Host "$($skill.Name): linked"
}
