$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'CopyCheck.Core.ps1')

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "$Message (expected '$Expected', got '$Actual')"
    }
}

function Get-FolderSnapshot([string]$Path) {
    $snapshot = @{}
    Get-ChildItem -LiteralPath $Path -File -Recurse | ForEach-Object {
        $relative = $_.FullName.Substring($Path.Length).TrimStart('\')
        $snapshot[$relative] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
    return $snapshot
}

$source = Join-Path $root 'sample-data\source'
$copy = Join-Path $root 'sample-data\copy'
$sourceBefore = Get-FolderSnapshot $source
$copyBefore = Get-FolderSnapshot $copy

$sourceDifferent = Get-Item -LiteralPath (Join-Path $source 'different.txt')
$copyDifferent = Get-Item -LiteralPath (Join-Path $copy 'different.txt')
Assert-Equal $sourceDifferent.Length $copyDifferent.Length 'Different-content sample files have equal lengths'

$comparison = Compare-CopyFolders -Source $source -Copy $copy
Assert-Equal $comparison.Counts['ตรงกัน'] 1 'One matching file'
Assert-Equal $comparison.Counts['เนื้อหาต่างกัน'] 1 'One same-path different-content file'
Assert-Equal $comparison.Counts['มีเฉพาะต้นทาง'] 1 'One source-only file'
Assert-Equal $comparison.Counts['มีเฉพาะสำเนา'] 1 'One copy-only file'
Assert-Equal $comparison.Unreadable.Count 0 'No sample files are unreadable'
Assert-Equal (Test-CopyPathInside (Join-Path $source 'report.html') $source) $true 'Reports inside source are rejected'
Assert-Equal (Test-CopyPathInside (Join-Path (Split-Path -Parent $source) 'report.html') $source) $false 'Report outside source is allowed'

$sourceAfter = Get-FolderSnapshot $source
$copyAfter = Get-FolderSnapshot $copy
Assert-Equal ($sourceAfter | ConvertTo-Json -Compress) ($sourceBefore | ConvertTo-Json -Compress) 'Source files remain unchanged'
Assert-Equal ($copyAfter | ConvertTo-Json -Compress) ($copyBefore | ConvertTo-Json -Compress) 'Copy files remain unchanged'
Write-Output 'PASS Copy Check four statuses and read-only input protection'
