$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'PackCheck.Core.ps1')

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "$Message (expected '$Expected', got '$Actual')"
    }
}

$output = Join-Path $PSScriptRoot ('test-run-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $output | Out-Null
try {
    $sample = Get-Content -LiteralPath (Join-Path $root 'sample-data\pack-check.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $summary = Get-PackSummary -Items @($sample.items)
    Assert-Equal $summary.Total 5 'Five sample items'
    Assert-Equal $summary.Required 3 'Three required items'
    Assert-Equal $summary.Packed 3 'Three packed items'
    Assert-Equal $summary.MissingCount 1 'One required item is missing'
    Assert-Equal $summary.MissingRequired[0].Name 'บัตรประชุม' 'Missing item name'

    $path = Join-Path $output 'persisted.json'
    Save-PackList -Path $path -TripName $sample.tripName -Items @($sample.items)
    $loaded = Read-PackList -Path $path
    Assert-Equal $loaded.TripName $sample.tripName 'Trip name survives reload'
    Assert-Equal $loaded.Items.Count 5 'All items survive reload'
    $reloaded = Get-PackSummary -Items @($loaded.Items)
    Assert-Equal $reloaded.Packed 3 'Packed state survives reload'
    Assert-Equal $reloaded.MissingRequired[0].Name 'บัตรประชุม' 'Missing item survives reload'
    Write-Output 'PASS Pack Check persistence and counts'
} finally {
    Remove-Item -LiteralPath $output -Recurse -Force -ErrorAction SilentlyContinue
}
