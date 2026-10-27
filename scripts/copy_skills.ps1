[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Install', 'Export')]
    [string]$Mode,
    [string]$Skill,
    [switch]$Force,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

function Show-Usage {
    $command = if ($Mode -eq 'Install') { 'install-skills.cmd' } else { 'export-skills.cmd' }
    Write-Output "Usage: $command [-Skill name] [-Force] [-Help]"
    Write-Output 'Omit -Skill to copy all skills already managed by this repository.'
    Write-Output 'Use -Force to replace existing destination directories.'
}

function Assert-NoReparsePoints([string]$Root) {
    $pending = New-Object 'System.Collections.Generic.Stack[string]'
    $pending.Push($Root)
    while ($pending.Count -gt 0) {
        foreach ($item in (Get-ChildItem -LiteralPath $pending.Pop() -Force)) {
            if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                throw "Refusing to copy a link or reparse point: $($item.FullName)"
            }
            if ($item.PSIsContainer) {
                $pending.Push($item.FullName)
            }
        }
    }
}

try {
    if ($Help) {
        Show-Usage
        exit 0
    }

    if ($PSBoundParameters.ContainsKey('Skill') -and $Skill -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
        throw "Invalid skill name: $Skill"
    }

    $repoRoot = Split-Path -Parent $PSScriptRoot
    $repoSkills = Join-Path $repoRoot 'skills'
    $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
    $installedSkills = Join-Path $codexHome 'skills'
    $sourceRoot = if ($Mode -eq 'Install') { $repoSkills } else { $installedSkills }
    $destinationRoot = if ($Mode -eq 'Install') { $installedSkills } else { $repoSkills }

    if ($PSBoundParameters.ContainsKey('Skill')) {
        $names = @($Skill)
    } else {
        $names = @(Get-ChildItem -LiteralPath $repoSkills -Directory -Force |
            Where-Object { (Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf) } |
            Sort-Object Name |
            ForEach-Object { $_.Name })
    }

    foreach ($name in $names) {
        $source = Join-Path $sourceRoot $name
        $destination = Join-Path $destinationRoot $name
        $sourceItem = Get-Item -LiteralPath $source -Force -ErrorAction SilentlyContinue
        $manifest = Get-Item -LiteralPath (Join-Path $source 'SKILL.md') -Force -ErrorAction SilentlyContinue
        if ($null -eq $sourceItem -or -not $sourceItem.PSIsContainer -or
            ($sourceItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
            $null -eq $manifest -or $manifest.PSIsContainer) {
            if ($PSBoundParameters.ContainsKey('Skill')) {
                throw "No regular skill directory found at $source"
            }
            Write-Output "Skip ${name}: no regular skill directory at $source"
            continue
        }

        $destinationItem = Get-Item -LiteralPath $destination -Force -ErrorAction SilentlyContinue
        if ($null -ne $destinationItem) {
            if (($destinationItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
                -not $destinationItem.PSIsContainer) {
                throw "Refusing to replace a link, reparse point, or file: $destination"
            }
            if (-not $Force) {
                Write-Output "Skip ${name}: already exists at $destination (use -Force to overwrite)"
                continue
            }
        }

        Assert-NoReparsePoints $source
        if ($null -ne $destinationItem) {
            Remove-Item -LiteralPath $destination -Recurse -Force
        }
        New-Item -ItemType Directory -Path $destinationRoot -Force | Out-Null
        Copy-Item -LiteralPath $source -Destination $destination -Recurse -Force
        $verb = if ($Mode -eq 'Install') { 'Installed' } else { 'Exported' }
        Write-Output "$verb $name -> $destination"
    }
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
