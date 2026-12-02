$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\ThaiCsvDesk.Core.ps1')

$samplePath = Join-Path $PSScriptRoot '..\samples\retail-sample.csv'
$outputPath = Join-Path $PSScriptRoot 'retail-sample-output.csv'
$sourceBefore = (Get-FileHash -LiteralPath $samplePath -Algorithm SHA256).Hash
try {
    $document = Import-CsvDeskDocument -Path $samplePath -EncodingName 'Windows-874'
    if ($document.Rows.Count -ne 1) { throw 'Expected exactly one sample data row.' }
    $sourceRow = $document.Rows[0]
    if ([string]$sourceRow.Cells[0] -cne '0012') { throw 'Product code lost its leading zeroes.' }
    if ([string]$sourceRow.Cells[1] -cne 'ชาไทย, เย็น') { throw 'Quoted Thai product name was not parsed as one cell.' }
    if ([string]$sourceRow.Cells[2] -cne '  ร้านริมคลอง  ') { throw 'Sample seller whitespace was not preserved on import.' }

    $trimmed = Get-CsvDeskTrimmedRows -Document $document -ColumnIndexes @(2)
    if ([string]$trimmed[0].Cells[0] -cne '0012') { throw 'Product code changed during trim.' }
    if ([string]$trimmed[0].Cells[1] -cne 'ชาไทย, เย็น') { throw 'Product name changed during trim.' }
    if ([string]$trimmed[0].Cells[2] -cne 'ร้านริมคลอง') { throw 'Selected seller column was not trimmed.' }

    Export-CsvDeskDocument -SourcePath $samplePath -DestinationPath $outputPath -Document $document -Rows $trimmed
    $bytes = [System.IO.File]::ReadAllBytes($outputPath)
    if ($bytes.Length -lt 3 -or $bytes[0] -ne 0xEF -or $bytes[1] -ne 0xBB -or $bytes[2] -ne 0xBF) {
        throw 'Export is missing the UTF-8 BOM.'
    }
    $roundTrip = Import-CsvDeskDocument -Path $outputPath -EncodingName 'UTF-8'
    if ([string]$roundTrip.Rows[0].Cells[0] -cne '0012' -or
        [string]$roundTrip.Rows[0].Cells[1] -cne 'ชาไทย, เย็น' -or
        [string]$roundTrip.Rows[0].Cells[2] -cne 'ร้านริมคลอง') {
        throw 'UTF-8 export did not round-trip the expected values.'
    }
    if ((Get-FileHash -LiteralPath $samplePath -Algorithm SHA256).Hash -cne $sourceBefore) {
        throw 'The source sample was modified.'
    }
    try {
        Export-CsvDeskDocument -SourcePath $samplePath -DestinationPath $samplePath -Document $document -Rows $trimmed
        throw 'Export unexpectedly allowed overwriting the source.'
    }
    catch {
        if ($_.Exception.Message -notlike '*source file will not be overwritten*') { throw }
    }
    Write-Output 'PASS Thai CSV: Windows-874, quoted commas, leading zeroes, selected trim, UTF-8 BOM, round-trip, source protection.'
}
finally {
    if (Test-Path -LiteralPath $outputPath) { Remove-Item -LiteralPath $outputPath -Force }
}
