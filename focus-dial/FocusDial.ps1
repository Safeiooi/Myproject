Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'FocusDial.Core.ps1')

[System.Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Focus Dial — นาฬิกาจับเวลาบนโต๊ะ'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object System.Drawing.Size(440, 590)
$form.MinimumSize = New-Object System.Drawing.Size(440, 590)
$form.MaximizeBox = $false

$layout = New-Object System.Windows.Forms.TableLayoutPanel
$layout.Dock = 'Fill'
$layout.ColumnCount = 1
$layout.RowCount = 3
$layout.Padding = New-Object System.Windows.Forms.Padding(12)
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute, 74)))
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100)))
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute, 66)))
$form.Controls.Add($layout)

$settings = New-Object System.Windows.Forms.FlowLayoutPanel
$settings.Dock = 'Fill'
$settings.WrapContents = $true
$settings.Padding = New-Object System.Windows.Forms.Padding(3)
$layout.Controls.Add($settings, 0, 0)

$minutesLabel = New-Object System.Windows.Forms.Label
$minutesLabel.Text = 'Minutes / นาที'
$minutesLabel.AutoSize = $true
$minutesLabel.Margin = New-Object System.Windows.Forms.Padding(2, 8, 2, 2)
$settings.Controls.Add($minutesLabel)
$minutesInput = New-Object System.Windows.Forms.NumericUpDown
$minutesInput.Minimum = 0
$minutesInput.Maximum = 999
$minutesInput.Width = 58
$minutesInput.Value = 5
$settings.Controls.Add($minutesInput)

$secondsLabel = New-Object System.Windows.Forms.Label
$secondsLabel.Text = 'Seconds / วินาที'
$secondsLabel.AutoSize = $true
$secondsLabel.Margin = New-Object System.Windows.Forms.Padding(5, 8, 2, 2)
$settings.Controls.Add($secondsLabel)
$secondsInput = New-Object System.Windows.Forms.NumericUpDown
$secondsInput.Minimum = 0
$secondsInput.Maximum = 59
$secondsInput.Width = 58
$secondsInput.Value = 0
$settings.Controls.Add($secondsInput)

$topmostCheck = New-Object System.Windows.Forms.CheckBox
$topmostCheck.Text = 'Always on top / วางไว้ด้านบน'
$topmostCheck.AutoSize = $true
$topmostCheck.Margin = New-Object System.Windows.Forms.Padding(8, 7, 2, 2)
$settings.Controls.Add($topmostCheck)
$soundCheck = New-Object System.Windows.Forms.CheckBox
$soundCheck.Text = 'System sound at end / เล่นเสียงเมื่อครบ'
$soundCheck.AutoSize = $true
$soundCheck.Margin = New-Object System.Windows.Forms.Padding(4, 4, 2, 2)
$settings.Controls.Add($soundCheck)

$dial = New-Object System.Windows.Forms.Panel
$dial.Dock = 'Fill'
$dial.BackColor = [System.Drawing.Color]::White
$layout.Controls.Add($dial, 0, 1)

$timeLabel = New-Object System.Windows.Forms.Label
$timeLabel.Dock = 'None'
$timeLabel.Size = New-Object System.Drawing.Size(280, 82)
$timeLabel.Location = New-Object System.Drawing.Point(68, 105)
$timeLabel.TextAlign = 'MiddleCenter'
$timeLabel.Font = New-Object System.Drawing.Font('Segoe UI', 42, [System.Drawing.FontStyle]::Bold)
$timeLabel.Text = '05:00'
$dial.Controls.Add($timeLabel)

$stateLabel = New-Object System.Windows.Forms.Label
$stateLabel.Dock = 'None'
$stateLabel.Size = New-Object System.Drawing.Size(280, 34)
$stateLabel.Location = New-Object System.Drawing.Point(68, 187)
$stateLabel.TextAlign = 'MiddleCenter'
$stateLabel.Font = New-Object System.Drawing.Font('Segoe UI', 15, [System.Drawing.FontStyle]::Regular)
$stateLabel.Text = 'พร้อม / Ready'
$dial.Controls.Add($stateLabel)

$buttons = New-Object System.Windows.Forms.FlowLayoutPanel
$buttons.Dock = 'Fill'
$buttons.FlowDirection = 'LeftToRight'
$buttons.WrapContents = $false
$buttons.Padding = New-Object System.Windows.Forms.Padding(4, 10, 4, 4)
$layout.Controls.Add($buttons, 0, 2)

$startButton = New-Object System.Windows.Forms.Button
$startButton.Text = 'เริ่ม / Start'
$startButton.Size = New-Object System.Drawing.Size(90, 38)
$buttons.Controls.Add($startButton)
$pauseButton = New-Object System.Windows.Forms.Button
$pauseButton.Text = 'พัก / Pause'
$pauseButton.Size = New-Object System.Drawing.Size(90, 38)
$pauseButton.Enabled = $false
$buttons.Controls.Add($pauseButton)
$resumeButton = New-Object System.Windows.Forms.Button
$resumeButton.Text = 'ทำต่อ / Resume'
$resumeButton.Size = New-Object System.Drawing.Size(100, 38)
$resumeButton.Enabled = $false
$buttons.Controls.Add($resumeButton)
$resetButton = New-Object System.Windows.Forms.Button
$resetButton.Text = 'เริ่มใหม่ / Reset'
$resetButton.Size = New-Object System.Drawing.Size(100, 38)
$buttons.Controls.Add($resetButton)

function Get-MonotonicMilliseconds {
    return [double][System.Diagnostics.Stopwatch]::GetTimestamp() * 1000.0 / [System.Diagnostics.Stopwatch]::Frequency
}

function Get-SelectedDurationMilliseconds {
    return ([double]$minutesInput.Value * 60.0 + [double]$secondsInput.Value) * 1000.0
}

$script:timerState = New-FocusDialState -DurationMilliseconds (Get-SelectedDurationMilliseconds)
$drawTimer = New-Object System.Windows.Forms.Timer
$drawTimer.Interval = 100

function Update-DialDisplay {
    $now = Get-MonotonicMilliseconds
    $remaining = Get-FocusDialRemainingMilliseconds -State $script:timerState -NowMilliseconds $now
    $completedNow = Update-FocusDialTimer -State $script:timerState -NowMilliseconds $now
    if ($completedNow -and $soundCheck.Checked) {
        [System.Media.SystemSounds]::Exclamation.Play()
    }
    $remaining = Get-FocusDialRemainingMilliseconds -State $script:timerState -NowMilliseconds $now
    $seconds = [int][Math]::Ceiling($remaining / 1000.0)
    $timeLabel.Text = '{0:D2}:{1:D2}' -f [Math]::Floor($seconds / 60), ($seconds % 60)
    switch ($script:timerState.Status) {
        'Running' { $stateLabel.Text = 'กำลังจับเวลา / Running' }
        'Paused' { $stateLabel.Text = 'พัก / Paused' }
        'Completed' { $stateLabel.Text = 'ครบเวลา / Time is up' }
        default { $stateLabel.Text = 'พร้อม / Ready' }
    }
    $startButton.Enabled = $script:timerState.Status -eq 'Ready'
    $pauseButton.Enabled = $script:timerState.Status -eq 'Running'
    $resumeButton.Enabled = $script:timerState.Status -eq 'Paused'
    $canEdit = $script:timerState.Status -eq 'Ready' -or $script:timerState.Status -eq 'Completed'
    $minutesInput.Enabled = $canEdit
    $secondsInput.Enabled = $canEdit
    $dial.Invalidate()
}

$dial.Add_Paint({
    param($sender, $eventArgs)
    $graphics = $eventArgs.Graphics
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $diameter = [Math]::Max(100, [Math]::Min($sender.ClientSize.Width, $sender.ClientSize.Height) - 48)
    $left = [int](($sender.ClientSize.Width - $diameter) / 2)
    $top = [int](($sender.ClientSize.Height - $diameter) / 2)
    $bounds = New-Object System.Drawing.Rectangle($left, $top, $diameter, $diameter)
    $backgroundPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Gainsboro, 14)
    $progressPen = New-Object System.Drawing.Pen([System.Drawing.Color]::DarkSlateBlue, 14)
    $graphics.DrawArc($backgroundPen, $bounds, 0, 360)
    $remaining = Get-FocusDialRemainingMilliseconds -State $script:timerState -NowMilliseconds (Get-MonotonicMilliseconds)
    $fraction = if ($script:timerState.TotalMilliseconds -gt 0) {
        [Math]::Max(0.0, [Math]::Min(1.0, $remaining / $script:timerState.TotalMilliseconds))
    }
    else { 0.0 }
    if ($fraction -gt 0) { $graphics.DrawArc($progressPen, $bounds, -90, [single](360.0 * $fraction)) }
    $backgroundPen.Dispose()
    $progressPen.Dispose()
})

$topmostCheck.Add_CheckedChanged({ $form.TopMost = $topmostCheck.Checked })
$startButton.Add_Click({
    $duration = Get-SelectedDurationMilliseconds
    if ($duration -lt 1000) {
        [System.Windows.Forms.MessageBox]::Show('Set at least one second.', 'Focus Dial', 'OK', 'Warning') | Out-Null
        return
    }
    $script:timerState = New-FocusDialState -DurationMilliseconds $duration
    Start-FocusDialTimer -State $script:timerState -NowMilliseconds (Get-MonotonicMilliseconds)
    $drawTimer.Start()
    Update-DialDisplay
})
$pauseButton.Add_Click({
    Pause-FocusDialTimer -State $script:timerState -NowMilliseconds (Get-MonotonicMilliseconds)
    Update-DialDisplay
})
$resumeButton.Add_Click({
    Resume-FocusDialTimer -State $script:timerState -NowMilliseconds (Get-MonotonicMilliseconds)
    $drawTimer.Start()
    Update-DialDisplay
})
$resetButton.Add_Click({
    $duration = Get-SelectedDurationMilliseconds
    if ($duration -lt 1000) {
        [System.Windows.Forms.MessageBox]::Show('Set at least one second.', 'Focus Dial', 'OK', 'Warning') | Out-Null
        return
    }
    $drawTimer.Stop()
    Reset-FocusDialTimer -State $script:timerState -DurationMilliseconds $duration
    Update-DialDisplay
})
$drawTimer.Add_Tick({ Update-DialDisplay })
$form.Add_FormClosed({ $drawTimer.Stop(); $drawTimer.Dispose() })
[void]$form.ShowDialog()
