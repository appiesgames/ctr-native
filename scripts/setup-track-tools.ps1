<# Installs/verifies local track tools. No game data or patches are downloaded. #>
[CmdletBinding()]
param(
    [string] $Assets = '',
    [string] $Cache = '',
    [switch] $VerifyOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if ($Assets -eq '') { $Assets = Join-Path $repo 'assets' }
if ($Cache -eq '') { $Cache = Join-Path $repo '.cache/track-tools' }
$tools = Join-Path $Assets 'tools'
$readme = Join-Path $repo 'packaging/TRACK_TOOLS.txt'

# Pin installed files as well as downloads: a warm build verifies everything
# offline, and missing or damaged files can be repaired from the download cache.
$files = [ordered]@{
    'xdelta3.exe' = 'a86251ad67ca4972ea6423612fa154a35eccd6c5c2e9ad847b8a8afc2d9d53ac'
    'xdelta-LICENSE.txt' = '6cf63d87586c7c25c3ab8e62eef5c75bbaa982b0a6f9c00c59e2720255aac9ec'
    'README.txt' = (Get-FileHash -LiteralPath $readme -Algorithm SHA256).Hash
}

function Test-VerifiedFile([string] $Path, [string] $Hash) {
    return (Test-Path -LiteralPath $Path -PathType Leaf) -and
        (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -eq $Hash
}

function Test-Installation([string] $Directory) {
    foreach ($entry in $files.GetEnumerator()) {
        if (-not (Test-VerifiedFile (Join-Path $Directory $entry.Key) $entry.Value)) { return $false }
    }
    return $true
}

if (Test-Installation $tools) {
    Write-Host 'Track tools verified: xdelta3 3.2.2 (no download needed)'
    return
}
if ($VerifyOnly) { throw "Track tools are missing or invalid in $tools. Build the Windows game first." }

$scratch = Join-Path ([IO.Path]::GetTempPath()) ('ctr-track-tools-' + [guid]::NewGuid())

function Get-VerifiedDownload([string] $Url, [string] $Hash, [string] $Name) {
    $cached = Join-Path $Cache $Name
    if (Test-VerifiedFile $cached $Hash) { return $cached }
    $temporary = Join-Path $scratch $Name
    Write-Host "Downloading $Name"
    Invoke-WebRequest $Url -OutFile $temporary
    if (-not (Test-VerifiedFile $temporary $Hash)) { throw "Checksum mismatch: $Name" }
    Move-Item -LiteralPath $temporary -Destination $cached -Force
    return $cached
}

try {
    New-Item -ItemType Directory -Path $scratch -Force | Out-Null
    New-Item -ItemType Directory -Path $Cache -Force | Out-Null
    $xdeltaZip = Get-VerifiedDownload `
        'https://github.com/jmacd/xdelta/releases/download/v3.2.2/xdelta3-3.2.2-windows-x86.zip' `
        '42429a6719795bb486e91d8928d5bbdba2cead8b2bc8515f812d3cf2f7b3dd55' 'xdelta3-3.2.2-windows-x86.zip'
    Expand-Archive -LiteralPath $xdeltaZip -DestinationPath (Join-Path $scratch 'xdelta')
    $prepared = Join-Path $scratch 'prepared'
    New-Item -ItemType Directory -Path $prepared -Force | Out-Null
    $decoder = Get-ChildItem (Join-Path $scratch 'xdelta') -Filter 'xdelta3.exe' -Recurse | Select-Object -First 1
    if ($null -eq $decoder) { throw 'xdelta3.exe not found in release archive' }
    Copy-Item -LiteralPath $decoder.FullName -Destination (Join-Path $prepared 'xdelta3.exe')
    $license = Get-VerifiedDownload 'https://raw.githubusercontent.com/jmacd/xdelta/v3.2.2/xdelta3/LICENSE' `
        $files['xdelta-LICENSE.txt'] 'xdelta-LICENSE.txt'
    Copy-Item -LiteralPath $license -Destination (Join-Path $prepared 'xdelta-LICENSE.txt')
    Copy-Item -LiteralPath $readme -Destination (Join-Path $prepared 'README.txt')
    if (-not (Test-Installation $prepared)) { throw 'Prepared track tools failed verification' }
    foreach ($entry in $files.GetEnumerator()) {
        $target = Join-Path $tools $entry.Key
        New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $prepared $entry.Key) -Destination $target -Force
    }
    Write-Host "Installed xdelta3 3.2.2 in $tools"
}
finally {
    if (Test-Path -LiteralPath $scratch) { Remove-Item -LiteralPath $scratch -Recurse -Force }
}
