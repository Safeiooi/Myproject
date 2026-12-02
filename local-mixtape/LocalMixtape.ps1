param(
    [switch]$NoOpen,
    [switch]$LibraryOnly
)

$ErrorActionPreference = "Stop"

function Get-NormalizedTrackPath {
    param([string]$Path)

    $fullPath = [System.IO.Path]::GetFullPath($Path)
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        throw "ไม่พบไฟล์เพลง · Audio file not found: $fullPath"
    }
    if ([System.IO.Path]::GetExtension($fullPath) -notmatch '^\.(mp3|wav|flac)$') {
        throw "รองรับเฉพาะ MP3, WAV และ FLAC · Only MP3, WAV, and FLAC are supported."
    }
    return $fullPath
}

function Add-UniqueTracks {
    param(
        [System.Collections.Generic.List[string]]$Tracks,
        [string[]]$Paths
    )

    $existing = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($track in $Tracks) {
        [void]$existing.Add([System.IO.Path]::GetFullPath($track))
    }
    $added = 0
    foreach ($path in $Paths) {
        $normalized = Get-NormalizedTrackPath -Path $path
        if ($existing.Add($normalized)) {
            [void]$Tracks.Add($normalized)
            $added++
        }
    }
    return $added
}

function Move-PlaylistTrack {
    param(
        [System.Collections.Generic.List[string]]$Tracks,
        [int]$Index,
        [int]$Delta
    )

    $newIndex = $Index + $Delta
    if ($Index -lt 0 -or $Index -ge $Tracks.Count -or $newIndex -lt 0 -or $newIndex -ge $Tracks.Count) {
        return $Index
    }
    $track = $Tracks[$Index]
    $Tracks.RemoveAt($Index)
    $Tracks.Insert($newIndex, $track)
    return $newIndex
}

function Get-PlaylistEntry {
    param(
        [string]$TrackPath,
        [string]$PlaylistPath
    )

    $track = [System.IO.Path]::GetFullPath($TrackPath)
    $playlistDirectory = [System.IO.Path]::GetDirectoryName([System.IO.Path]::GetFullPath($PlaylistPath))
    $trackRoot = [System.IO.Path]::GetPathRoot($track)
    $playlistRoot = [System.IO.Path]::GetPathRoot($playlistDirectory)

    if ([string]::Equals($trackRoot, $playlistRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        $baseDirectory = $playlistDirectory.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
        $baseUri = New-Object System.Uri -ArgumentList $baseDirectory
        $trackUri = New-Object System.Uri -ArgumentList $track
        return [System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($trackUri).ToString())
    }
    return $track
}

function Write-LocalMixtape {
    param(
        [string[]]$Tracks,
        [string]$PlaylistPath
    )

    if ($Tracks.Count -eq 0) {
        throw "เพิ่มเพลงก่อนบันทึกเพลย์ลิสต์ · Add at least one track before saving."
    }
    $playlist = [System.IO.Path]::GetFullPath($PlaylistPath)
    $lines = New-Object 'System.Collections.Generic.List[string]'
    [void]$lines.Add("#EXTM3U")
    foreach ($track in $Tracks) {
        [void]$lines.Add((Get-PlaylistEntry -TrackPath $track -PlaylistPath $playlist))
    }
    $encoding = New-Object System.Text.UTF8Encoding -ArgumentList $false
    [System.IO.File]::WriteAllLines($playlist, $lines.ToArray(), $encoding)
}

if ($LibraryOnly) {
    return
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "Local Mixtape"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(760, 560)
$form.MinimumSize = New-Object System.Drawing.Size(680, 480)
$form.BackColor = [System.Drawing.Color]::FromArgb(242, 235, 218)
$form.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$form.Tag = New-Object 'System.Collections.Generic.List[string]'

$header = New-Object System.Windows.Forms.Panel
$header.Dock = "Top"
$header.Height = 105
$header.BackColor = [System.Drawing.Color]::FromArgb(45, 54, 51)
$form.Controls.Add($header)

$title = New-Object System.Windows.Forms.Label
$title.Text = "LOCAL MIXTAPE  ·  จัดชุดเพลงของคุณ"
$title.ForeColor = [System.Drawing.Color]::FromArgb(247, 231, 173)
$title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
$title.Location = New-Object System.Drawing.Point(24, 18)
$title.AutoSize = $true
$header.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "เรียงเพลงก่อนบันทึกเป็น M3U8  ·  MP3  /  WAV  /  FLAC"
$subtitle.ForeColor = [System.Drawing.Color]::WhiteSmoke
$subtitle.Location = New-Object System.Drawing.Point(28, 62)
$subtitle.AutoSize = $true
$header.Controls.Add($subtitle)

$tape = New-Object System.Windows.Forms.Panel
$tape.BackColor = [System.Drawing.Color]::FromArgb(229, 174, 80)
$tape.Location = New-Object System.Drawing.Point(645, 20)
$tape.Size = New-Object System.Drawing.Size(78, 64)
$tape.Anchor = "Top,Right"
$header.Controls.Add($tape)

$reelLeft = New-Object System.Windows.Forms.Label
$reelLeft.Text = "●"
$reelLeft.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 22)
$reelLeft.ForeColor = [System.Drawing.Color]::FromArgb(45, 54, 51)
$reelLeft.Location = New-Object System.Drawing.Point(8, 10)
$reelLeft.AutoSize = $true
$tape.Controls.Add($reelLeft)
$reelRight = New-Object System.Windows.Forms.Label
$reelRight.Text = "●"
$reelRight.Font = New-Object System.Drawing.Font("Segoe UI Symbol", 22)
$reelRight.ForeColor = [System.Drawing.Color]::FromArgb(45, 54, 51)
$reelRight.Location = New-Object System.Drawing.Point(44, 10)
$reelRight.AutoSize = $true
$tape.Controls.Add($reelRight)

$list = New-Object System.Windows.Forms.ListBox
$list.Location = New-Object System.Drawing.Point(24, 128)
$list.Size = New-Object System.Drawing.Size(700, 300)
$list.Anchor = "Top,Bottom,Left,Right"
$list.Font = New-Object System.Drawing.Font("Consolas", 10)
$list.IntegralHeight = $false
$form.Controls.Add($list)

$hint = New-Object System.Windows.Forms.Label
$hint.Text = "เลือกเพลงเพื่อย้ายลำดับ · Select a track, then move it up or down."
$hint.Location = New-Object System.Drawing.Point(26, 436)
$hint.Size = New-Object System.Drawing.Size(700, 24)
$hint.Anchor = "Bottom,Left,Right"
$hint.ForeColor = [System.Drawing.Color]::FromArgb(98, 91, 77)
$form.Controls.Add($hint)

$addButton = New-Object System.Windows.Forms.Button
$addButton.Text = "＋ เพิ่มเพลง · Add tracks"
$addButton.Location = New-Object System.Drawing.Point(24, 472)
$addButton.Size = New-Object System.Drawing.Size(190, 38)
$addButton.Anchor = "Bottom,Left"
$form.Controls.Add($addButton)

$upButton = New-Object System.Windows.Forms.Button
$upButton.Text = "↑ ขึ้น · Up"
$upButton.Location = New-Object System.Drawing.Point(224, 472)
$upButton.Size = New-Object System.Drawing.Size(112, 38)
$upButton.Anchor = "Bottom,Left"
$form.Controls.Add($upButton)

$downButton = New-Object System.Windows.Forms.Button
$downButton.Text = "↓ ลง · Down"
$downButton.Location = New-Object System.Drawing.Point(346, 472)
$downButton.Size = New-Object System.Drawing.Size(112, 38)
$downButton.Anchor = "Bottom,Left"
$form.Controls.Add($downButton)

$saveButton = New-Object System.Windows.Forms.Button
$saveButton.Text = "บันทึก M3U8 · Save"
$saveButton.Location = New-Object System.Drawing.Point(528, 472)
$saveButton.Size = New-Object System.Drawing.Size(196, 38)
$saveButton.Anchor = "Bottom,Right"
$saveButton.BackColor = [System.Drawing.Color]::FromArgb(45, 93, 82)
$saveButton.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($saveButton)

$refreshList = {
    $selected = $list.SelectedIndex
    $list.BeginUpdate()
    $list.Items.Clear()
    for ($i = 0; $i -lt $form.Tag.Count; $i++) {
        $name = [System.IO.Path]::GetFileName($form.Tag[$i])
        [void]$list.Items.Add(("{0:00}  ·  {1}" -f ($i + 1), $name))
    }
    $list.EndUpdate()
    if ($form.Tag.Count -gt 0) {
        $list.SelectedIndex = [Math]::Min([Math]::Max($selected, 0), $form.Tag.Count - 1)
    }
}

$addButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "เลือกเพลง · Choose audio tracks"
    $dialog.Filter = "ไฟล์เสียง MP3, WAV, FLAC (*.mp3;*.wav;*.flac)|*.mp3;*.wav;*.flac"
    $dialog.Multiselect = $true
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $added = Add-UniqueTracks -Tracks $form.Tag -Paths $dialog.FileNames
            & $refreshList
            $hint.Text = "เพิ่ม $added เพลง · Added $added track(s); duplicate paths were skipped."
        } catch {
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Local Mixtape") | Out-Null
        }
    }
    $dialog.Dispose()
})

$upButton.Add_Click({
    $newIndex = Move-PlaylistTrack -Tracks $form.Tag -Index $list.SelectedIndex -Delta -1
    & $refreshList
    if ($newIndex -ge 0 -and $form.Tag.Count -gt 0) { $list.SelectedIndex = $newIndex }
})
$downButton.Add_Click({
    $newIndex = Move-PlaylistTrack -Tracks $form.Tag -Index $list.SelectedIndex -Delta 1
    & $refreshList
    if ($newIndex -ge 0 -and $form.Tag.Count -gt 0) { $list.SelectedIndex = $newIndex }
})
$saveButton.Add_Click({
    if ($form.Tag.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("เพิ่มเพลงก่อนบันทึก · Add tracks before saving.", "Local Mixtape") | Out-Null
        return
    }
    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Title = "บันทึกเพลย์ลิสต์ · Save playlist"
    $dialog.Filter = "M3U8 playlist (*.m3u8)|*.m3u8"
    $dialog.DefaultExt = "m3u8"
    $dialog.AddExtension = $true
    $dialog.FileName = "LocalMixtape.m3u8"
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            Write-LocalMixtape -Tracks $form.Tag.ToArray() -PlaylistPath $dialog.FileName
            $hint.Text = "บันทึกแล้ว · Saved: $($dialog.FileName)"
            if (-not $NoOpen) {
                [System.Windows.Forms.MessageBox]::Show("บันทึกเพลย์ลิสต์แล้ว · Playlist saved.", "Local Mixtape") | Out-Null
            }
        } catch {
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Local Mixtape") | Out-Null
        }
    }
    $dialog.Dispose()
})

[void]$form.ShowDialog()
$form.Dispose()
