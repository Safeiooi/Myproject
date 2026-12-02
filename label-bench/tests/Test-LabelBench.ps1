$ErrorActionPreference = "Stop"
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) "LabelBench.ps1"
. $scriptPath -LibraryOnly

function Assert-Equal {
    param($Expected, $Actual, [string]$Message)
    if ($Expected -ne $Actual) { throw "$Message (expected '$Expected', got '$Actual')" }
}
function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

$work = Join-Path $PSScriptRoot "_work"
if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
[void](New-Item -ItemType Directory -Path $work)
try {
    $csv = Join-Path $work "labels.csv"
    $csvText = "Name,Code,Quantity`r`nProduct A,001,6`r`nProduct B,002,5`r`nInvalid,003,0`r`n"
    [System.IO.File]::WriteAllText($csv, $csvText, (New-Object System.Text.UTF8Encoding -ArgumentList $true))
    $imported = Import-LabelBenchCsv -Path $csv
    Assert-Equal 11 $imported.Labels.Count "Expands counts to eleven labels"
    Assert-Equal "001" $imported.Labels[0].Code "Preserves leading zeroes in codes"
    Assert-Equal 1 $imported.InvalidRows.Count "Rejects a non-positive quantity"
    Assert-Equal 4 $imported.InvalidRows[0].Line "Reports physical CSV line number"
    Assert-True ((Format-LabelValidationErrors -InvalidRows $imported.InvalidRows).Contains("Line 4")) "Shows the invalid row number to the user"

    $html = ConvertTo-LabelBenchHtml -Labels $imported.Labels
    Assert-Equal 2 ([regex]::Matches($html, '<section class="page"').Count) "Creates exactly two populated page containers"
    Assert-Equal 11 ([regex]::Matches($html, '<article class="label">').Count) "Creates exactly eleven labels"
    $pageMatches = [regex]::Matches($html, '(?s)<section class="page"[^>]*>.*?</section>')
    Assert-Equal 10 ([regex]::Matches($pageMatches[0].Value, '<article class="label">').Count) "Places ten labels on page one"
    Assert-Equal 1 ([regex]::Matches($pageMatches[1].Value, '<article class="label">').Count) "Places one label on page two"
    Assert-True ($html.Contains('<div class="label-code">001</div>')) "Keeps the product code as displayed text"
    Assert-True ($html.Contains('.page:not(:last-child)')) "Only inserts a page break after non-final pages"
    Assert-True (-not $html.Contains('<section class="page" aria-label="Page 3')) "Does not emit a trailing blank page"
    Assert-True ($html.Contains('@page { size:A4 portrait; margin:10mm; }')) "Defines A4 portrait print layout"

    $sample = Join-Path (Split-Path -Parent $PSScriptRoot) "samples\labels.csv"
    $sampleImport = Import-LabelBenchCsv -Path $sample
    Assert-Equal 11 $sampleImport.Labels.Count "Sample CSV generates eleven labels"
    Write-Output "PASS Label Bench: counts, leading zeroes, invalid row reporting, two A4 pages, and no trailing page."
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
