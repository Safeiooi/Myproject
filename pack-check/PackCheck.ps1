Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'PackCheck.Core.ps1')

$script:AppDir = Join-Path $env:LOCALAPPDATA 'PackCheck'
$script:CurrentFile = Join-Path $script:AppDir 'default.json'
$script:Items = New-Object System.Collections.Generic.List[object]

function Save-List {
    Save-PackList -Path $script:CurrentFile -TripName $lblTrip.Text -Items @($script:Items)
}

function Load-List {
    param([string]$Path)
    $script:CurrentFile = $Path
    $script:Items.Clear()
    $data = Read-PackList -Path $Path
    if ($null -ne $data) {
        $lblTrip.Text = [string]$data.TripName
        foreach ($i in @($data.Items)) {
            $script:Items.Add($i)
        }
    }
    Refresh-Grid
}

function Refresh-Grid {
    $grid.Rows.Clear()
    foreach ($i in $script:Items) {
        $row = $grid.Rows[$grid.Rows.Add()]
        $row.Cells['Name'].Value = $i.Name
        $row.Cells['Category'].Value = $i.Category
        $row.Cells['Required'].Value = [bool]$i.Required
        $row.Cells['Packed'].Value = [bool]$i.Packed
    }
    Update-Summary
}

function Sync-Grid {
    $script:Items.Clear()
    foreach ($row in $grid.Rows) {
        if ($row.IsNewRow) { continue }
        $script:Items.Add([pscustomobject]@{
            Name = [string]$row.Cells['Name'].Value
            Category = [string]$row.Cells['Category'].Value
            Required = [bool]$row.Cells['Required'].Value
            Packed = [bool]$row.Cells['Packed'].Value
        })
    }
}

function Update-Summary {
    Sync-Grid
    $summary = Get-PackSummary -Items @($script:Items)
    $lblStatus.Text = "เก็บแล้ว $($summary.Packed)/$($summary.Total)"
    $lblMissing.Text = if ($summary.MissingCount -gt 0) { "ของจำเป็นที่ขาด $($summary.MissingCount) ชิ้น: " + (($summary.MissingRequired | ForEach-Object Name) -join ', ') } else { "ของจำเป็นครบแล้ว" }
}

$form = New-Object Windows.Forms.Form
$form.Text = 'W05 · Pack Check'
$form.Size = New-Object Drawing.Size(760,560)
$form.StartPosition = 'CenterScreen'

$lblTrip = New-Object Windows.Forms.TextBox
$lblTrip.Location = New-Object Drawing.Point(110,15); $lblTrip.Size = New-Object Drawing.Size(300,24)
$lblTrip.Text = 'งานทดสอบ'
$form.Controls.Add($lblTrip)
$tripLabel = New-Object Windows.Forms.Label
$tripLabel.Text = 'ชื่อทริป:'; $tripLabel.Location = New-Object Drawing.Point(20,18); $tripLabel.AutoSize=$true
$form.Controls.Add($tripLabel)

$grid = New-Object Windows.Forms.DataGridView
$grid.Location = New-Object Drawing.Point(20,50); $grid.Size = New-Object Drawing.Size(710,350)
$grid.AllowUserToAddRows = $true; $grid.AllowUserToDeleteRows = $true
$grid.AutoSizeColumnsMode = 'Fill'
$grid.Columns.Add('Name','รายการ') | Out-Null
$grid.Columns.Add('Category','หมวด') | Out-Null
$required = New-Object Windows.Forms.DataGridViewCheckBoxColumn
$required.Name='Required'; $required.HeaderText='จำเป็น'; $required.Width=80
$packed = New-Object Windows.Forms.DataGridViewCheckBoxColumn
$packed.Name='Packed'; $packed.HeaderText='เก็บแล้ว'; $packed.Width=80
$grid.Columns.Add($required); $grid.Columns.Add($packed)
$grid.Add_CellValueChanged({ Update-Summary })
$grid.Add_CurrentCellDirtyStateChanged({ if ($grid.IsCurrentCellDirty) { $grid.CommitEdit([Windows.Forms.DataGridViewDataErrorContexts]::Commit) } })
$form.Controls.Add($grid)

$lblStatus = New-Object Windows.Forms.Label
$lblStatus.Location=New-Object Drawing.Point(20,410); $lblStatus.Size=New-Object Drawing.Size(180,28); $lblStatus.Font=New-Object Drawing.Font('Segoe UI',12,[Drawing.FontStyle]::Bold)
$form.Controls.Add($lblStatus)
$lblMissing = New-Object Windows.Forms.Label
$lblMissing.Location=New-Object Drawing.Point(200,414); $lblMissing.Size=New-Object Drawing.Size(530,28)
$lblMissing.ForeColor=[Drawing.Color]::DarkRed
$form.Controls.Add($lblMissing)

function Create-Button($text,$x,$y,$action) {
    $b=New-Object Windows.Forms.Button
    $b.Text=$text; $b.Location=New-Object Drawing.Point($x,$y); $b.Size=New-Object Drawing.Size(150,35)
    $b.Add_Click($action); $form.Controls.Add($b); return $b
}

Create-Button 'บันทึก' 20 460 { Sync-Grid; Save-List }
Create-Button 'รายการทริปใหม่' 180 460 {
    Sync-Grid
    $base=Join-Path $script:AppDir ('trip-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.json')
    $script:Items.Clear(); $lblTrip.Text='ทริปใหม่'; Refresh-Grid
    $script:CurrentFile=$base
    Save-List
}
Create-Button 'ส่งออก HTML' 340 460 {
    Sync-Grid
    $dlg=New-Object Windows.Forms.SaveFileDialog
    $dlg.Filter='HTML (*.html)|*.html'; $dlg.FileName=('PackCheck-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.html')
    if ($dlg.ShowDialog() -eq 'OK') {
        $missing=@($script:Items | Where-Object { $_.Required -and -not $_.Packed })
        $rows=@($script:Items | ForEach-Object {
            $mark=if($_.Packed){'✓'}else{'□'}
            $req=if($_.Required){'จำเป็น'}else{'ทั่วไป'}
            "<tr><td>$([Net.WebUtility]::HtmlEncode([string]$_.Name))</td><td>$([Net.WebUtility]::HtmlEncode([string]$_.Category))</td><td>$req</td><td>$mark</td></tr>"
        }) -join "`n"
        $html=@"
<!doctype html><html lang="th"><head><meta charset="utf-8"><title>Pack Check</title>
<style>body{font-family:'Segoe UI',Tahoma,sans-serif;margin:30px}table{border-collapse:collapse;width:100%}th,td{border:1px solid #ccc;padding:8px}th{background:#eef}</style></head>
<body><h1>Pack Check - $([Net.WebUtility]::HtmlEncode($lblTrip.Text))</h1>
<p>เก็บแล้ว $(@($script:Items|Where-Object Packed).Count)/$($script:Items.Count)</p>
<p>ของจำเป็นที่ขาด: $([Net.WebUtility]::HtmlEncode((($missing|ForEach-Object Name)-join ', ')))</p>
<table><thead><tr><th>รายการ</th><th>หมวด</th><th>ประเภท</th><th>เก็บแล้ว</th></tr></thead><tbody>$rows</tbody></table></body></html>
"@
        [IO.File]::WriteAllText($dlg.FileName,$html,[Text.UTF8Encoding]::new($false))
        [Windows.Forms.MessageBox]::Show('ส่งออกแล้ว','Pack Check')
    }
}

if (-not (Test-Path -LiteralPath $script:AppDir)) { New-Item -ItemType Directory -Path $script:AppDir -Force | Out-Null }
if (-not (Test-Path -LiteralPath $script:CurrentFile)) {
    $script:Items.Clear()
    $script:Items.Add([pscustomobject]@{Name='สายชาร์จ';Category='อิเล็กทรอนิกส์';Required=$true;Packed=$true})
    $script:Items.Add([pscustomobject]@{Name='ป้ายราคา';Category='สินค้าบูธ';Required=$true;Packed=$true})
    $script:Items.Add([pscustomobject]@{Name='บัตรประชุม';Category='เอกสาร';Required=$true;Packed=$false})
    $script:Items.Add([pscustomobject]@{Name='ปากกา';Category='ทั่วไป';Required=$false;Packed=$true})
    $script:Items.Add([pscustomobject]@{Name='โคมไฟ';Category='ทั่วไป';Required=$false;Packed=$false})
} else { Load-List $script:CurrentFile }
Refresh-Grid
$form.Add_FormClosing({ Sync-Grid; Save-List })
[void]$form.ShowDialog()
