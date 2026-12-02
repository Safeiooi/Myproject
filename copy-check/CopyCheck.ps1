Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'CopyCheck.Core.ps1')

$form=New-Object Windows.Forms.Form
$form.Text='W07 · Copy Check'; $form.Size=New-Object Drawing.Size(900,620); $form.StartPosition='CenterScreen'

$sourceLabel=New-Object Windows.Forms.Label
$sourceLabel.Text='โฟลเดอร์ต้นทาง:'; $sourceLabel.Location=New-Object Drawing.Point(20,18); $sourceLabel.AutoSize=$true
$form.Controls.Add($sourceLabel)
$txtSource=New-Object Windows.Forms.TextBox
$txtSource.Location=New-Object Drawing.Point(140,15); $txtSource.Size=New-Object Drawing.Size(610,24)
$form.Controls.Add($txtSource)
$btnSource=New-Object Windows.Forms.Button
$btnSource.Text='เลือก'; $btnSource.Location=New-Object Drawing.Point(760,13); $btnSource.Size=New-Object Drawing.Size(100,30)
$form.Controls.Add($btnSource)

$copyLabel=New-Object Windows.Forms.Label
$copyLabel.Text='โฟลเดอร์สำเนา:'; $copyLabel.Location=New-Object Drawing.Point(20,58); $copyLabel.AutoSize=$true
$form.Controls.Add($copyLabel)
$txtCopy=New-Object Windows.Forms.TextBox
$txtCopy.Location=New-Object Drawing.Point(140,55); $txtCopy.Size=New-Object Drawing.Size(610,24)
$form.Controls.Add($txtCopy)
$btnCopy=New-Object Windows.Forms.Button
$btnCopy.Text='เลือก'; $btnCopy.Location=New-Object Drawing.Point(760,53); $btnCopy.Size=New-Object Drawing.Size(100,30)
$form.Controls.Add($btnCopy)

$btnRun=New-Object Windows.Forms.Button
$btnRun.Text='เปรียบเทียบ'; $btnRun.Location=New-Object Drawing.Point(20,95); $btnRun.Size=New-Object Drawing.Size(140,35)
$form.Controls.Add($btnRun)
$lblStats=New-Object Windows.Forms.Label
$lblStats.Location=New-Object Drawing.Point(175,102); $lblStats.Size=New-Object Drawing.Size(680,28)
$form.Controls.Add($lblStats)

$grid=New-Object Windows.Forms.DataGridView
$grid.Location=New-Object Drawing.Point(20,140); $grid.Size=New-Object Drawing.Size(840,380)
$grid.ReadOnly=$true; $grid.AllowUserToAddRows=$false; $grid.AutoSizeColumnsMode='Fill'
$grid.Columns.Add('Status','สถานะ')|Out-Null; $grid.Columns.Add('Path','พาธสัมพัทธ์')|Out-Null
$grid.Columns.Add('Source','ต้นทาง')|Out-Null; $grid.Columns.Add('Copy','สำเนา')|Out-Null
$form.Controls.Add($grid)

$btnExport=New-Object Windows.Forms.Button
$btnExport.Text='บันทึกรายงาน HTML'; $btnExport.Location=New-Object Drawing.Point(20,530); $btnExport.Size=New-Object Drawing.Size(180,38)
$form.Controls.Add($btnExport)

$script:Results=@(); $script:Unreadable=@(); $script:Source=$null; $script:Copy=$null

function Choose-Folder([Windows.Forms.TextBox]$Target) {
    $dlg=New-Object Windows.Forms.FolderBrowserDialog
    $dlg.Description='เลือกโฟลเดอร์'
    if($dlg.ShowDialog() -eq 'OK'){ $Target.Text=$dlg.SelectedPath }
}
$btnSource.Add_Click({ Choose-Folder $txtSource })
$btnCopy.Add_Click({ Choose-Folder $txtCopy })

$btnRun.Add_Click({
    $script:Results=@(); $script:Unreadable=@(); $grid.Rows.Clear()
    $script:Source=$txtSource.Text.Trim(); $script:Copy=$txtCopy.Text.Trim()
    if(-not (Test-Path -LiteralPath $script:Source -PathType Container) -or -not (Test-Path -LiteralPath $script:Copy -PathType Container)){
        [Windows.Forms.MessageBox]::Show('กรุณาเลือกโฟลเดอร์ต้นทางและสำเนา','Copy Check');return
    }
    try {
        $comparison=Compare-CopyFolders -Source $script:Source -Copy $script:Copy
    } catch {
        [Windows.Forms.MessageBox]::Show($_.Exception.Message,'Copy Check');return
    }
    $script:Results=@($comparison.Results)
    $script:Unreadable=@($comparison.Unreadable)
    foreach($r in $script:Results){[void]$grid.Rows.Add($r.Status,$r.Path,$r.Source,$r.Copy)}
    $counts=$comparison.Counts
    $lblStats.Text="ตรงกัน $($counts['ตรงกัน']) | เนื้อหาต่างกัน $($counts['เนื้อหาต่างกัน']) | เฉพาะต้นทาง $($counts['มีเฉพาะต้นทาง']) | เฉพาะสำเนา $($counts['มีเฉพาะสำเนา']) | อ่านไม่ได้ $($script:Unreadable.Count)"
})

$btnExport.Add_Click({
    if($script:Results.Count -eq 0){[Windows.Forms.MessageBox]::Show('กรุณาเปรียบเทียบก่อน','Copy Check');return}
    $dlg=New-Object Windows.Forms.SaveFileDialog
    $dlg.Filter='HTML (*.html)|*.html'; $dlg.FileName=('CopyCheck-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.html')
    if($dlg.ShowDialog() -eq 'OK'){
        $out=[IO.Path]::GetFullPath($dlg.FileName)
        if((Test-CopyPathInside $out $script:Source) -or (Test-CopyPathInside $out $script:Copy)){
            [Windows.Forms.MessageBox]::Show('ห้ามบันทึกรายงานภายในโฟลเดอร์ที่กำลังเปรียบเทียบ','Copy Check');return
        }
        $rows=@($script:Results|ForEach-Object{
            $icon=@{'ตรงกัน'='✓';'เนื้อหาต่างกัน'='≠';'มีเฉพาะต้นทาง'='→';'มีเฉพาะสำเนา'='←'}[$_.Status]
            "<tr><td>$icon $([Net.WebUtility]::HtmlEncode([string]$_.Status))</td><td>$([Net.WebUtility]::HtmlEncode([string]$_.Path))</td><td>$([Net.WebUtility]::HtmlEncode([string]$_.Source))</td><td>$([Net.WebUtility]::HtmlEncode([string]$_.Copy))</td></tr>"
        })-join "`n"
        $unreadable=@($script:Unreadable|ForEach-Object{"<li>$([Net.WebUtility]::HtmlEncode([string]$_.Side)): $([Net.WebUtility]::HtmlEncode([string]$_.Path))</li>"})-join "`n"
        $counts=@{}
        foreach($status in 'ตรงกัน','เนื้อหาต่างกัน','มีเฉพาะต้นทาง','มีเฉพาะสำเนา'){$counts[$status]=@($script:Results|Where-Object Status -eq $status).Count}
        $html=@"
<!doctype html><html lang="th"><head><meta charset="utf-8"><title>Copy Check</title>
<style>body{font-family:'Segoe UI',Tahoma,sans-serif;margin:24px}.sides{display:grid;grid-template-columns:1fr 1fr;gap:16px}table{border-collapse:collapse;width:100%}th,td{border:1px solid #ccc;padding:7px;vertical-align:top}th{background:#eef}h2{margin:8px 0}</style></head>
<body><h1>Copy Check</h1><p>ต้นทาง: $([Net.WebUtility]::HtmlEncode($script:Source)) &nbsp; | &nbsp; สำเนา: $([Net.WebUtility]::HtmlEncode($script:Copy))</p>
<p>✓ ตรงกัน $($counts['ตรงกัน']) | ≠ เนื้อหาต่างกัน $($counts['เนื้อหาต่างกัน']) | → มีเฉพาะต้นทาง $($counts['มีเฉพาะต้นทาง']) | ← มีเฉพาะสำเนา $($counts['มีเฉพาะสำเนา'])</p>
<table><thead><tr><th>สถานะ</th><th>พาธสัมพัทธ์</th><th>ต้นทาง</th><th>สำเนา</th></tr></thead><tbody>$rows</tbody></table>
<h2>พาธที่อ่านไม่ได้</h2><ul>$unreadable</ul></body></html>
"@
        [IO.File]::WriteAllText($out,$html,[Text.UTF8Encoding]::new($false))
        [Windows.Forms.MessageBox]::Show('บันทึกรายงานนอกโฟลเดอร์ที่เปรียบเทียบแล้ว','Copy Check')
    }
})

[void]$form.ShowDialog()
