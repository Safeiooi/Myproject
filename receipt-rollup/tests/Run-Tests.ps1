$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'ReceiptRollup.Core.ps1')

function Assert-Equal($Actual, $Expected, [string]$Message) {
    if ($Actual -ne $Expected) {
        throw "$Message (expected '$Expected', got '$Actual')"
    }
}

$output = Join-Path $PSScriptRoot ('test-run-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $output | Out-Null
try {
    $sample = Join-Path $root 'sample-data\receipts.csv'
    $before = (Get-FileHash -LiteralPath $sample -Algorithm SHA256).Hash
    $fixture = Join-Path $output 'receipts-with-invalid.csv'
    Copy-Item -LiteralPath $sample -Destination $fixture
    [IO.File]::AppendAllText($fixture, "broken,row`nnot-a-date,Other,10.00`n2026-11-25,Other,not-money`n", (New-Object Text.UTF8Encoding($false)))

    $imported = Import-ReceiptCsv -Path $fixture
    Assert-Equal $imported.ErrorMessage $null 'CSV header is accepted'
    Assert-Equal $imported.Rows.Count 5 'Five valid records are parsed'
    Assert-Equal $imported.Unreadable 3 'Malformed rows are counted'
    Assert-Equal ($imported.Months -join ',') '2026-11,2026-12' 'Months are discovered'

    $november = Get-ReceiptSummary -Rows $imported.Rows -Month '2026-11'
    $food = @($november.Categories | Where-Object Category -eq 'อาหาร')[0]
    $travel = @($november.Categories | Where-Object Category -eq 'เดินทาง')[0]
    Assert-Equal $food.Amount ([decimal]200.00) 'November food uses exact decimal arithmetic'
    Assert-Equal $travel.Amount ([decimal]50.00) 'November travel includes refund'
    Assert-Equal $november.Total ([decimal]250.00) 'November total'

    $december = Get-ReceiptSummary -Rows $imported.Rows -Month '2026-12'
    Assert-Equal $december.Total ([decimal]100.00) 'December is isolated from November'
    Assert-Equal (Get-FileHash -LiteralPath $sample -Algorithm SHA256).Hash $before 'Original CSV remains unchanged'
    Write-Output 'PASS Receipt Rollup parsing, invalid rows, month totals, decimals, and source protection'
} finally {
    Remove-Item -LiteralPath $output -Recurse -Force -ErrorAction SilentlyContinue
}
