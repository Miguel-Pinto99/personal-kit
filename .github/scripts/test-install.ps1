# Runs install.ps1 against a throwaway folder: first run, second run and an old copy in the way.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) "test-install-$PID"
$target = Join-Path $work 'claude\skills'
$install = Join-Path $root 'install.ps1'
$skills = Get-ChildItem (Join-Path $root 'skills') -Directory

function Assert($condition, $message) { if (-not $condition) { throw $message } }

New-Item -ItemType Directory -Force (Join-Path $target 'manage-jira-ticket-guideline') | Out-Null
Set-Content (Join-Path $target 'manage-jira-ticket-guideline\old.txt') 'old'

& $install -Target $target
$second = & $install -Target $target 6>&1 | Out-String
foreach ($skill in $skills) {
    Assert (Test-Path (Join-Path $target "$($skill.Name)\SKILL.md")) "$($skill.Name): not linked"
    Assert ($second -match "$($skill.Name): already linked") "$($skill.Name): linked again"
}
Assert (Test-Path "$work\claude\skills-backup-*\manage-jira-ticket-guideline\old.txt") 'the old copy was not kept'

# A target that is a link to the repo folder keeps the skills where they are.
New-Item -ItemType Junction -Path "$work\linked" -Target (Join-Path $root 'skills') | Out-Null
& $install -Target "$work\linked"
Assert (-not (Get-Item (Join-Path $root 'skills\manage-jira-ticket-guideline')).LinkType) 'a repo skill was moved'

# Remove the links first, so that deleting the folder never reaches the repo.
Get-ChildItem $target, $work -Force | Where-Object LinkType | ForEach-Object { [IO.Directory]::Delete($_.FullName) }
Remove-Item -Recurse -Force $work
Write-Host 'install.ps1: passed'
