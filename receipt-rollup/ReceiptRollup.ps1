Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'ReceiptRollup.Core.ps1')

$script:Rows = @()
$script:Unreadable = 0
$script:SourcePath = ''

$form=New-Object Windows.Forms.Form
$form.Text='W06 · Receipt Rollup'; $form.Size=New-Object Drawing.Size(760,520); $form.StartPosition='CenterScreen'

$btn=New-Object Windows.Forms.Button
$btn.Text='เลือกไฟล์ CSV'; $btn.Location=New-Object Drawing.Point(20,15); $btn.Size=New-Object Drawing.Size(140,35)
$form.Controls.Add($btn)
$lblFile=New-Object Windows.Forms.Label
$lblFile.Location=New-Object Drawing.Point(170,22); $lblFile.Size=New-Object Drawing.Size(560,25)
$form.Controls.Add($lblFile)

$monthLabel=New-Object Windows.Forms.Label
$monthLabel.Text='เดือน:'; $monthLabel.Location=New-Object Drawing.Point(20,58); $monthLabel.AutoSize=$true
$form.Controls.Add($monthLabel)
$month=New-Object Windows.Forms.ComboBox
$month.Location=New-Object Drawing.Point(70,55); $month.Size=New-Object Drawing.Size(160,24); $month.DropDownStyle='DropDownList'
$form.Controls.Add($month)

$grid=New-Object Windows.Forms.DataGridView
$grid.Location=New-Object Drawing.Point(20,90); $grid.Size=New-Object Drawing.Size(710,300)
$grid.ReadOnly=$true; $grid.AllowUserToAddRows=$false; $grid.AutoSizeColumnsMode='Fill'
$grid.Columns.Add('Category','หมวด')|Out-Null; $grid.Columns.Add('Amount','ยอด (บาท)')|Out-Null
$grid.Columns.Add('Rows','จำนวนแถว')|Out-Null
$form.Controls.Add($grid)

$lblStats=New-Object Windows.Forms.Label
$lblStats.Location=New-Object Drawing.Point(20,400); $lblStats.Size=New-Object Drawing.Size(710,25)
$form.Controls.Add($lblStats)

$export=New-Object Windows.Forms.Button
$export.Text='ส่งออก HTML'; $export.Location=New-Object Drawing.Point(20,440); $export.Size=New-Object Drawing.Size(150,35)
$form.Controls.Add($export)

function Load-Csv([string]$Path) {
    $imported=Import-ReceiptCsv -Path $Path
    $script:Rows=@($imported.Rows); $script:Unreadable=$imported.Unreadable; $script:SourcePath=$Path
    if($imported.ErrorMessage){$lblStats.Text=$imported.ErrorMessage;return}
    $month.Items.Clear()
    foreach($m in $imported.Months){[void]$month.Items.Add($m)}
    if($month.Items.Count -gt 0){$month.SelectedIndex=0}
    Refresh-Summary
}

function Refresh-Summary {
    $grid.Rows.Clear()
    if($month.SelectedItem -eq $null){$lblStats.Text="แถวอ่านไม่ได้: $($script:Unreadable)"; return}
    $selected=[string]$month.SelectedItem
    $summary=Get-ReceiptSummary -Rows @($script:Rows) -Month $selected
    foreach($group in $summary.Categories){
        $grid.Rows.Add($group.Category,$group.Amount.ToString('0.00',[Globalization.CultureInfo]::InvariantCulture),$group.Count)|Out-Null
    }
    $lblStats.Text="จำนวนแถวที่ใช้: $($summary.UsedCount)  |  เลขแถวที่อ่านไม่ได้: $($script:Unreadable)  |  รวม: $($summary.Total.ToString('0.00',[Globalization.CultureInfo]::InvariantCulture)) บาท"
}

$month.Add_SelectedIndexChanged({ Refresh-Summary })
$btn.Add_Click({
    $dlg=New-Object Windows.Forms.OpenFileDialog
    $dlg.Filter='CSV (*.csv)|*.csv'
    if($dlg.ShowDialog() -eq 'OK'){
        $lblFile.Text=$dlg.FileName
        Load-Csv $dlg.FileName
    }
})

$export.Add_Click({
    if($month.SelectedItem -eq $null){[Windows.Forms.MessageBox]::Show('กรุณาเลือกไฟล์และเดือน','Receipt Rollup');return}
    $dlg=New-Object Windows.Forms.SaveFileDialog
    $dlg.Filter='HTML (*.html)|*.html'; $dlg.FileName=('ReceiptRollup-'+[string]$month.SelectedItem+'.html')
    if($dlg.ShowDialog() -eq 'OK'){
        $selected=[string]$month.SelectedItem
        $summary=Get-ReceiptSummary -Rows @($script:Rows) -Month $selected
        $used=$summary.Rows
        $totals=@{}
        foreach($group in $summary.Categories){$totals[$group.Category]=[decimal]$group.Amount}
        $grand=$summary.Total
        $max=([decimal](($totals.Values|Sort-Object -Descending|Select-Object -First 1)))
        if($max -lt 0){$max=-$max}
        if($max -eq 0){$max=[decimal]1}
        $bars=''
        foreach($k in ($totals.Keys|Sort-Object)){
            $sum=[decimal]$totals[$k]
            $width=[Math]::Round(([Math]::Abs([double]$sum)/[double]$max)*100,2)
            $bars+="<tr><td>$([Net.WebUtility]::HtmlEncode([string]$k))</td><td><div class='track'><div class='bar' style='width:$width%'></div></div></td><td>$($sum.ToString('0.00',[Globalization.CultureInfo]::InvariantCulture)) บาท</td></tr>"
        }
        $html=@"
<!doctype html><html lang="th"><head><meta charset="utf-8"><title>Receipt Rollup $selected</title>
<style>body{font-family:'Segoe UI',Tahoma,sans-serif;margin:30px}.track{height:22px;background:#eee}.bar{height:22px;background:#3b82f6}table{border-collapse:collapse;width:100%}td{border-bottom:1px solid #ddd;padding:8px}</style></head>
<body><h1>สรุปใบเสร็จ - $selected</h1><p>แถวที่ใช้: $($used.Count) | แถวอ่านไม่ได้: $($script:Unreadable)</p><p><strong>รวม $($grand.ToString('0.00',[Globalization.CultureInfo]::InvariantCulture)) บาท</strong></p>
<table><tbody>$bars</tbody></table></body></html>
"@
        [IO.File]::WriteAllText($dlg.FileName,$html,[Text.UTF8Encoding]::new($false))
        [Windows.Forms.MessageBox]::Show('ส่งออกแล้ว','Receipt Rollup')
    }
})

[void]$form.ShowDialog()
