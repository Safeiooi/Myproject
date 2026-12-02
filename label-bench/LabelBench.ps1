param(
    [string]$InputPath,
    [string]$OutputPath,
    [switch]$NoOpen,
    [switch]$LibraryOnly
)

$ErrorActionPreference = "Stop"

function ConvertTo-HtmlText {
    param([string]$Text)
    return [System.Net.WebUtility]::HtmlEncode($Text)
}

function Import-LabelBenchCsv {
    param([string]$Path)

    $rows = @(Import-Csv -LiteralPath $Path -Encoding UTF8)
    if ($rows.Count -eq 0) { throw "ไฟล์ CSV ไม่มีแถวข้อมูล · The CSV contains no data rows." }
    $headers = @($rows[0].PSObject.Properties.Name)
    foreach ($required in @("Name", "Code", "Quantity")) {
        if ($headers -notcontains $required) {
            throw "ต้องมีคอลัมน์ Name, Code และ Quantity · Required CSV headers: Name, Code, Quantity."
        }
    }

    $labels = New-Object 'System.Collections.Generic.List[object]'
    $invalidRows = New-Object 'System.Collections.Generic.List[object]'
    for ($index = 0; $index -lt $rows.Count; $index++) {
        $row = $rows[$index]
        $rawQuantity = ([string]$row.Quantity).Trim()
        $quantity = 0
        $isPositiveInteger = ($rawQuantity -match '^\d+$') -and
            [int]::TryParse($rawQuantity, [System.Globalization.NumberStyles]::None, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$quantity) -and
            ($quantity -gt 0)
        if (-not $isPositiveInteger) {
            [void]$invalidRows.Add([pscustomobject]@{
                Line = $index + 2
                Quantity = [string]$row.Quantity
            })
            continue
        }

        $name = [string]$row.Name
        $code = [string]$row.Code
        if ([string]::IsNullOrWhiteSpace($name) -or [string]::IsNullOrWhiteSpace($code)) {
            [void]$invalidRows.Add([pscustomobject]@{
                Line = $index + 2
                Quantity = [string]$row.Quantity
                Note = "Name and Code are required."
            })
            continue
        }
        for ($copy = 0; $copy -lt $quantity; $copy++) {
            [void]$labels.Add([pscustomobject]@{ Name = $name; Code = $code })
        }
    }
    return [pscustomobject]@{
        Labels = $labels.ToArray()
        InvalidRows = $invalidRows.ToArray()
    }
}

function ConvertTo-LabelBenchHtml {
    param([object[]]$Labels)

    $pageCount = [int][Math]::Ceiling($Labels.Count / 10.0)
    $pages = New-Object System.Text.StringBuilder
    for ($pageIndex = 0; $pageIndex -lt $pageCount; $pageIndex++) {
        $pageLabels = New-Object System.Text.StringBuilder
        $start = $pageIndex * 10
        $end = [Math]::Min($start + 9, $Labels.Count - 1)
        for ($labelIndex = $start; $labelIndex -le $end; $labelIndex++) {
            $name = ConvertTo-HtmlText ([string]$Labels[$labelIndex].Name)
            $code = ConvertTo-HtmlText ([string]$Labels[$labelIndex].Code)
            [void]$pageLabels.AppendLine(@"
        <article class="label">
          <div class="label-name">$name</div>
          <div class="label-code">$code</div>
        </article>
"@)
        }
        [void]$pages.AppendLine(@"
    <section class="page" aria-label="Page $($pageIndex + 1) of $pageCount">
$($pageLabels.ToString())
    </section>
"@)
    }

    $summary = "$($Labels.Count) label(s) · $pageCount page(s)"
    return @"
<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Label Bench · Print preview</title>
  <style>
    :root { color-scheme:light; --ink:#28394a; --muted:#758396; --line:#d6dce2; }
    * { box-sizing:border-box; }
    html,body { margin:0; padding:0; font-family:"Segoe UI","Leelawadee UI",Tahoma,sans-serif; color:var(--ink); }
    body { background:#e9edf0; }
    .toolbar { position:sticky; top:0; z-index:2; padding:12px 18px; border-bottom:1px solid var(--line); background:#fff; font-size:14px; }
    .toolbar strong { margin-right:12px; }
    .page { width:190mm; height:277mm; margin:16px auto; overflow:hidden; display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); grid-template-rows:repeat(5,minmax(0,1fr)); background:#fff; box-shadow:0 6px 24px rgba(31,48,64,.16); break-inside:avoid; page-break-inside:avoid; }
    .label { min-width:0; min-height:0; padding:8mm 7mm; border-right:.25mm dashed #929ba3; border-bottom:.25mm dashed #929ba3; display:flex; flex-direction:column; justify-content:center; align-items:center; text-align:center; overflow:hidden; }
    .label-name { max-width:100%; overflow-wrap:anywhere; font-size:24pt; line-height:1.2; font-weight:700; }
    .label-code { margin-top:5mm; font-family:Consolas,"Cascadia Mono",monospace; font-size:16pt; letter-spacing:.08em; }
    @page { size:A4 portrait; margin:10mm; }
    @media print {
      html,body { width:auto; background:#fff; }
      .toolbar { display:none !important; }
      .page { margin:0; box-shadow:none; break-inside:avoid; page-break-inside:avoid; }
      .page:not(:last-child) { break-after:page; page-break-after:always; }
    }
  </style>
</head>
<body>
  <header class="toolbar"><strong>LABEL BENCH · ฉลากสินค้า</strong>$summary · A4 portrait · 100% scale · Turn browser headers and footers off</header>
$($pages.ToString())
</body>
</html>
"@
}

function Format-LabelValidationErrors {
    param([object[]]$InvalidRows)
    if ($InvalidRows.Count -eq 0) { return "" }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    foreach ($row in $InvalidRows) {
        if ($row.Note) {
            [void]$lines.Add(("บรรทัด {0}: ต้องระบุชื่อและรหัสสินค้า · Line {0}: product name and code are required." -f $row.Line))
        } else {
            [void]$lines.Add(("บรรทัด {0}: จำนวน '{1}' ไม่ใช่จำนวนเต็มบวก · Line {0}: invalid quantity '{1}'" -f $row.Line, $row.Quantity))
        }
    }
    return ($lines -join "`r`n")
}

if ($LibraryOnly) {
    return
}

Add-Type -AssemblyName System.Windows.Forms

try {
    if ([string]::IsNullOrWhiteSpace($InputPath)) {
        $openDialog = New-Object System.Windows.Forms.OpenFileDialog
        $openDialog.Title = "เลือก CSV สินค้า · Choose a product CSV"
        $openDialog.Filter = "CSV (*.csv)|*.csv|ไฟล์ทั้งหมด (*.*)|*.*"
        if ($openDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $openDialog.Dispose()
            return
        }
        $InputPath = $openDialog.FileName
        $openDialog.Dispose()
    }
    $InputPath = [System.IO.Path]::GetFullPath($InputPath)
    if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) { throw "ไม่พบไฟล์ CSV · CSV file not found." }

    $imported = Import-LabelBenchCsv -Path $InputPath
    if ($imported.Labels.Count -eq 0) {
        $details = Format-LabelValidationErrors -InvalidRows $imported.InvalidRows
        throw "ไม่มีฉลากที่มีข้อมูลถูกต้อง จึงไม่สร้างหน้าว่าง · No valid labels to print.`r`n$details"
    }

    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
        $saveDialog.Title = "บันทึกหน้าตัวอย่าง HTML · Save HTML print preview"
        $saveDialog.Filter = "HTML (*.html)|*.html"
        $saveDialog.DefaultExt = "html"
        $saveDialog.AddExtension = $true
        $saveDialog.FileName = "LabelBench-preview.html"
        if ($saveDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $saveDialog.Dispose()
            return
        }
        $OutputPath = $saveDialog.FileName
        $saveDialog.Dispose()
    }
    $OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
    $html = ConvertTo-LabelBenchHtml -Labels $imported.Labels
    $encoding = New-Object System.Text.UTF8Encoding -ArgumentList $true
    [System.IO.File]::WriteAllText($OutputPath, $html, $encoding)

    if (-not $NoOpen) {
        try {
            Start-Process -FilePath "msedge.exe" -ArgumentList ('"{0}"' -f $OutputPath) -ErrorAction Stop
        } catch {
            Start-Process -FilePath $OutputPath
        }
        if ($imported.InvalidRows.Count -gt 0) {
            [System.Windows.Forms.MessageBox]::Show(
                (Format-LabelValidationErrors -InvalidRows $imported.InvalidRows),
                "Label Bench · CSV validation",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Warning
            ) | Out-Null
        }
    }
} catch {
    if (-not $NoOpen) {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Label Bench") | Out-Null
    }
    [Console]::Error.WriteLine("Label Bench failed: {0}", $_.Exception.Message)
    exit 1
}
