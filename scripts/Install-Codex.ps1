Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$userProfileDir = [Environment]::GetFolderPath('UserProfile')

function Install-Junction {
    param(
        [Parameter(Mandatory = $true)][string]$Link,
        [Parameter(Mandatory = $true)][string]$Target
    )

    $targetPath = (Resolve-Path -LiteralPath $Target).Path
    $existing = Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue
    if ($null -ne $existing) {
        if ($existing.LinkType -in @('Junction', 'SymbolicLink') -and (@($existing.Target) -contains $targetPath)) {
            Write-Host "OK   $Link -> $targetPath"
            return
        }
        throw "SKIP: existing path is not this junction: $Link"
    }

    New-Item -ItemType Directory -Path (Split-Path -Parent $Link) -Force | Out-Null
    try {
        New-Item -ItemType Junction -Path $Link -Target $targetPath -ErrorAction Stop | Out-Null
        Write-Host "JUNCTION $Link -> $targetPath"
    }
    catch {
        if (Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue) {
            throw
        }
        New-Item -ItemType SymbolicLink -Path $Link -Target $targetPath -ErrorAction Stop | Out-Null
        Write-Host "SYMLINK $Link -> $targetPath"
    }
}

foreach ($name in @('explain-it', 'task-dispatch', 'run-reclaim', 'tmp-cleanup')) {
    Install-Junction -Link (Join-Path $userProfileDir ".agents\skills\$name") -Target (Join-Path $repoRoot "skills\personal-ai\$name")
}

foreach ($name in @('grill-me', 'grilling', 'handoff', 'teach', 'to-questionnaire', 'wait-what', 'writing-for-agents')) {
    Install-Junction -Link (Join-Path $userProfileDir ".codex\skills\$name") -Target (Join-Path $repoRoot "skills\matt-pocock\$name")
}

Install-Junction -Link (Join-Path $userProfileDir '.codex\agents') -Target (Join-Path $repoRoot 'agents\codex')
