Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'ThaiCsvDesk.Core.ps1')

[System.Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Thai CSV Desk — โต๊ะตรวจไฟล์ CSV ภาษาไทย'
$form.StartPosition = 'CenterScreen'
$form.MinimumSize = New-Object System.Drawing.Size(900, 600)
$form.Size = New-Object System.Drawing.Size(1180, 760)

$layout = New-Object System.Windows.Forms.TableLayoutPanel
$layout.Dock = 'Fill'
$layout.ColumnCount = 1
$layout.RowCount = 3
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::AutoSize)))
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute, 92)))
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))
$form.Controls.Add($layout)

$toolbar = New-Object System.Windows.Forms.FlowLayoutPanel
$toolbar.Dock = 'Fill'
$toolbar.AutoSize = $true
$toolbar.Padding = New-Object System.Windows.Forms.Padding(10)
$toolbar.WrapContents = $true
$layout.Controls.Add($toolbar, 0, 0)

$encodingLabel = New-Object System.Windows.Forms.Label
$encodingLabel.Text = 'Encoding / ชุดอักขระ:'
$encodingLabel.AutoSize = $true
$encodingLabel.Margin = New-Object System.Windows.Forms.Padding(3, 9, 3, 3)
$toolbar.Controls.Add($encodingLabel)
$encodingBox = New-Object System.Windows.Forms.ComboBox
$encodingBox.DropDownStyle = 'DropDownList'
$encodingBox.Width = 130
[void]$encodingBox.Items.Add('UTF-8')
[void]$encodingBox.Items.Add('Windows-874')
$encodingBox.SelectedIndex = 0
$toolbar.Controls.Add($encodingBox)

$openButton = New-Object System.Windows.Forms.Button
$openButton.Text = 'Open CSV / เปิดไฟล์'
$openButton.AutoSize = $true
$toolbar.Controls.Add($openButton)
$saveButton = New-Object System.Windows.Forms.Button
$saveButton.Text = 'Save new UTF-8 CSV / บันทึกไฟล์ใหม่'
$saveButton.AutoSize = $true
$saveButton.Enabled = $false
$toolbar.Controls.Add($saveButton)
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = 'Choose an encoding, then open a local CSV file.'
$statusLabel.AutoSize = $true
$statusLabel.Margin = New-Object System.Windows.Forms.Padding(8, 9, 3, 3)
$toolbar.Controls.Add($statusLabel)

$trimList = New-Object System.Windows.Forms.CheckedListBox
$trimList.Dock = 'Fill'
$trimList.CheckOnClick = $true
$trimList.HorizontalScrollbar = $true
$trimList.IntegralHeight = $false
$trimList.Margin = New-Object System.Windows.Forms.Padding(10, 4, 10, 4)
$trimList.Items.Add('Trim whitespace / เลือกคอลัมน์ที่จะตัดช่องว่าง:') | Out-Null
$layout.Controls.Add($trimList, 0, 1)

$split = New-Object System.Windows.Forms.SplitContainer
$split.Dock = 'Fill'
$split.Orientation = 'Vertical'
$split.Size = New-Object System.Drawing.Size(1120, 620)
$split.Panel1MinSize = 250
$split.Panel2MinSize = 250
$split.SplitterDistance = 570
$split.Padding = New-Object System.Windows.Forms.Padding(10)
$layout.Controls.Add($split, 0, 2)

function New-PreviewPanel {
    param([string]$Title)
    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = 'Fill'
    $grid = New-Object System.Windows.Forms.DataGridView
    $grid.Dock = 'Fill'
    $grid.ReadOnly = $true
    $grid.AllowUserToAddRows = $false
    $grid.AllowUserToDeleteRows = $false
    $grid.AutoSizeColumnsMode = 'DisplayedCells'
    $grid.RowHeadersVisible = $false
    $panel.Controls.Add($grid)
    $heading = New-Object System.Windows.Forms.Label
    $heading.Text = $Title
    $heading.Dock = 'Top'
    $heading.Height = 26
    $heading.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $panel.Controls.Add($heading)
    return ,@($panel, $grid)
}

$beforePanel = New-PreviewPanel 'Before / ก่อนแก้ไข'
$afterPanel = New-PreviewPanel 'After / หลังแก้ไข — changed cells underlined'
$split.Panel1.Controls.Add($beforePanel[0])
$split.Panel2.Controls.Add($afterPanel[0])
$beforeGrid = $beforePanel[1]
$afterGrid = $afterPanel[1]
$script:currentPath = $null
$script:currentDocument = $null
$script:currentRows = @()
$script:isLoadingColumns = $false

function Set-GridRows {
    param($Grid, [string[]]$Headers, [object[]]$Rows, [object[]]$CompareRows)
    $Grid.Columns.Clear()
    $Grid.Rows.Clear()
    for ($columnIndex = 0; $columnIndex -lt $Headers.Count; $columnIndex++) {
        $column = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $column.Name = 'Column' + $columnIndex
        $column.HeaderText = [string]$Headers[$columnIndex]
        [void]$Grid.Columns.Add($column)
    }
    for ($rowIndex = 0; $rowIndex -lt $Rows.Count; $rowIndex++) {
        $cells = New-Object 'System.Collections.Generic.List[object]'
        foreach ($value in $Rows[$rowIndex].Cells) { [void]$cells.Add([string]$value) }
        $gridRowIndex = $Grid.Rows.Add($cells.ToArray())
        if ($null -ne $CompareRows) {
            for ($columnIndex = 0; $columnIndex -lt $Headers.Count; $columnIndex++) {
                if ([string]$Rows[$rowIndex].Cells[$columnIndex] -cne [string]$CompareRows[$rowIndex].Cells[$columnIndex]) {
                    $cell = $Grid.Rows[$gridRowIndex].Cells[$columnIndex]
                    $cell.Style.Font = New-Object System.Drawing.Font($Grid.Font, [System.Drawing.FontStyle]::Underline)
                }
            }
        }
    }
}

function Update-Preview {
    if ($null -eq $script:currentDocument) { return }
    $selected = New-Object 'System.Collections.Generic.List[int]'
    for ($i = 0; $i -lt $trimList.Items.Count; $i++) {
        if ($trimList.GetItemChecked($i)) { [void]$selected.Add($i) }
    }
    $script:currentRows = @(Get-CsvDeskTrimmedRows -Document $script:currentDocument -ColumnIndexes $selected.ToArray())
    Set-GridRows -Grid $beforeGrid -Headers $script:currentDocument.Headers -Rows $script:currentDocument.Rows
    Set-GridRows -Grid $afterGrid -Headers $script:currentDocument.Headers -Rows $script:currentRows -CompareRows $script:currentDocument.Rows
    $saveButton.Enabled = $true
}

$openButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Filter = 'CSV files (*.csv)|*.csv|All files (*.*)|*.*'
    $dialog.Title = 'Open a local CSV file'
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    try {
        $document = Import-CsvDeskDocument -Path $dialog.FileName -EncodingName ([string]$encodingBox.SelectedItem)
        $script:currentPath = $dialog.FileName
        $script:currentDocument = $document
        $script:isLoadingColumns = $true
        $trimList.Items.Clear()
        for ($i = 0; $i -lt $document.Headers.Count; $i++) {
            $caption = 'Column {0}: {1}' -f ($i + 1), [string]$document.Headers[$i]
            [void]$trimList.Items.Add($caption, $false)
        }
        $script:isLoadingColumns = $false
        Update-Preview
        $statusLabel.Text = ('Loaded {0} data row(s). Choose columns to trim.' -f $document.Rows.Count)
    }
    catch {
        $script:isLoadingColumns = $false
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Cannot open CSV', 'OK', 'Error') | Out-Null
    }
})

$trimList.Add_ItemCheck({
    if (-not $script:isLoadingColumns) {
        $form.BeginInvoke([Action]{ Update-Preview }) | Out-Null
    }
})

$encodingBox.Add_SelectedIndexChanged({
    if ($null -ne $script:currentPath) {
        $statusLabel.Text = 'Encoding changed. Reopen the CSV to apply it.'
        $saveButton.Enabled = $false
    }
})

$saveButton.Add_Click({
    if ($null -eq $script:currentDocument) { return }
    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Filter = 'CSV files (*.csv)|*.csv'
    $dialog.Title = 'Save a new UTF-8 CSV file'
    $dialog.FileName = [System.IO.Path]::GetFileNameWithoutExtension($script:currentPath) + '.cleaned.csv'
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    try {
        Export-CsvDeskDocument -SourcePath $script:currentPath -DestinationPath $dialog.FileName -Document $script:currentDocument -Rows $script:currentRows
        $statusLabel.Text = 'Saved a new UTF-8 CSV file with BOM.'
        [System.Windows.Forms.MessageBox]::Show('Saved without changing the source file.', 'Export complete', 'OK', 'Information') | Out-Null
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Cannot save CSV', 'OK', 'Error') | Out-Null
    }
})

[void]$form.ShowDialog()
