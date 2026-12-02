param(
    [string]$FolderPath,
    [string]$OutputPath,
    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms

function ConvertTo-HtmlText {
    param([string]$Text)
    return [System.Net.WebUtility]::HtmlEncode($Text)
}

function Get-FolderFootprint {
    param([string]$Path)

    $rootItem = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if (-not $rootItem.PSIsContainer) {
        throw "The selected path is not a folder."
    }

    $rootPath = $rootItem.FullName
    $groups = @{}
    $unreadableCount = 0
    $stack = New-Object "System.Collections.Generic.Stack[object]"
    $stack.Push([pscustomobject]@{
        Path = $rootPath
        GroupKey = $null
        IsRoot = $true
    })

    while ($stack.Count -gt 0) {
        $directory = $stack.Pop()
        try {
            $entries = @(Get-ChildItem -LiteralPath $directory.Path -Force -ErrorAction Stop)
        } catch {
            $unreadableCount++
            continue
        }

        foreach ($entry in $entries) {
            try {
                if (($entry.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                    continue
                }

                if ($entry.PSIsContainer) {
                    if ($directory.IsRoot) {
                        $groupKey = $entry.FullName
                        $groupName = $entry.Name
                    } else {
                        $groupKey = $directory.GroupKey
                        $groupName = $directory.GroupName
                    }
                    $stack.Push([pscustomobject]@{
                        Path = $entry.FullName
                        GroupKey = $groupKey
                        GroupName = $groupName
                        IsRoot = $false
                    })
                    continue
                }

                if ($directory.IsRoot) {
                    $groupKey = "::root-files::"
                    $groupName = "Files at selected folder root · ไฟล์ระดับบนสุด"
                } else {
                    $groupKey = $directory.GroupKey
                    $groupName = $directory.GroupName
                }

                $bytes = [long]$entry.Length
                if (-not $groups.ContainsKey($groupKey)) {
                    $groups[$groupKey] = [pscustomobject]@{
                        Name = $groupName
                        Count = 0
                        Bytes = [long]0
                    }
                }
                $groups[$groupKey].Count++
                $groups[$groupKey].Bytes += $bytes
            } catch {
                $unreadableCount++
            }
        }
    }

    $sortedGroups = @($groups.Values | Sort-Object -Property `
        @{ Expression = { $_.Bytes }; Descending = $true },
        @{ Expression = { $_.Name }; Descending = $false })
    $totalBytes = [long]0
    $fileCount = 0
    foreach ($group in $sortedGroups) {
        $totalBytes += [long]$group.Bytes
        $fileCount += [int]$group.Count
    }

    return [pscustomobject]@{
        RootPath = $rootPath
        Groups = $sortedGroups
        TotalBytes = $totalBytes
        FileCount = $fileCount
        UnreadableCount = $unreadableCount
    }
}

function Format-ByteSize {
    param([long]$Bytes)

    $units = @("B", "KiB", "MiB", "GiB", "TiB")
    $size = [double]$Bytes
    $unitIndex = 0
    while ($size -ge 1024 -and $unitIndex -lt ($units.Length - 1)) {
        $size /= 1024
        $unitIndex++
    }
    if ($unitIndex -eq 0) {
        return ("{0:N0} {1}" -f $size, $units[$unitIndex])
    }
    return ("{0:N2} {1}" -f $size, $units[$unitIndex])
}

function New-FolderFootprintHtml {
    param($Report)

    $rows = New-Object System.Text.StringBuilder
    foreach ($group in $Report.Groups) {
        if ($Report.TotalBytes -gt 0) {
            $percent = [Math]::Round(($group.Bytes * 100.0 / $Report.TotalBytes), 0)
        } else {
            $percent = 0
        }
        $name = ConvertTo-HtmlText $group.Name
        $size = Format-ByteSize $group.Bytes
        $fileLabel = if ($group.Count -eq 1) { "1 file" } else { "$($group.Count) files" }
        $barLabel = "$($group.Name): $size, $($group.Count) files, $percent percent"
        $escapedLabel = ConvertTo-HtmlText $barLabel
        $rowHtml = @"
        <li class="group-row">
          <div class="group-heading"><strong>$name</strong><span>$size · $($group.Count) ไฟล์ · $fileLabel · $percent%</span></div>
          <div class="bar-track" role="img" aria-label="$escapedLabel"><span class="bar-fill" style="width:$percent%"></span></div>
        </li>
"@
        [void]$rows.AppendLine($rowHtml)
    }

    if ($Report.Groups.Count -eq 0) {
        [void]$rows.AppendLine('<li class="empty">ไม่พบไฟล์ในโฟลเดอร์นี้ · No files found.</li>')
    }

    $generatedAt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $rootPath = ConvertTo-HtmlText $Report.RootPath
    $unreadableNote = if ($Report.UnreadableCount -eq 0) {
        "อ่านรายการที่ตรวจได้ครบ · All scanned entries were readable."
    } else {
        "อ่านไม่ได้ $($Report.UnreadableCount) รายการ · $($Report.UnreadableCount) entries could not be read; accessible files are included in these totals."
    }
    $encodedNote = ConvertTo-HtmlText $unreadableNote
    $totalSize = Format-ByteSize $Report.TotalBytes

    return @"
<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Folder Footprint · รายงานพื้นที่โฟลเดอร์</title>
  <style>
    :root { color-scheme: light; --ink:#233349; --muted:#758399; --line:#dce4ec; --accent:#4b7897; --paper:#fffefa; }
    * { box-sizing:border-box; }
    body { margin:0; padding:32px 18px; color:var(--ink); background:#edf2f6; font:15px/1.5 "Segoe UI",Tahoma,sans-serif; }
    .report-body { width:min(820px,100%); margin:0 auto; padding:28px; border:1px solid var(--line); border-radius:18px; background:var(--paper); box-shadow:0 16px 42px rgba(34,58,80,.08); }
    .eyebrow { margin:0 0 7px; color:var(--accent); font-size:11px; font-weight:800; letter-spacing:.14em; text-transform:uppercase; }
    h1 { margin:0; font-size:clamp(25px,4vw,36px); letter-spacing:-.03em; }
    .summary { margin:22px 0 26px; display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
    .metric { padding:14px; border:1px solid var(--line); border-radius:11px; background:#f7f9fb; }
    .metric span,.metric strong { display:block; }
    .metric span { color:var(--muted); font-size:11px; }
    .metric strong { margin-top:5px; font-size:21px; font-variant-numeric:tabular-nums; }
    h2 { margin:0 0 14px; font-size:17px; }
    .group-list { margin:0; padding:0; display:grid; gap:17px; list-style:none; }
    .group-heading { margin-bottom:7px; display:flex; justify-content:space-between; gap:14px; }
    .group-heading strong { min-width:0; overflow-wrap:anywhere; }
    .group-heading span { flex:none; color:var(--muted); font-size:12px; text-align:right; }
    .bar-track { height:13px; overflow:hidden; border-radius:99px; background:#e9edf2; }
    .bar-fill { height:100%; min-width:0; display:block; border-radius:inherit; background:linear-gradient(90deg,#547f9d,#78a8a6); }
    .empty { padding:25px 0; color:var(--muted); text-align:center; }
    .meta { margin:24px 0 0; padding-top:14px; border-top:1px solid var(--line); color:var(--muted); font-size:11px; overflow-wrap:anywhere; }
    .read-errors { margin:12px 0 0; padding:10px 12px; border-radius:9px; color:#765a31; background:#faf3e6; font-size:12px; }
    @media(max-width:560px) { body{padding:16px 10px}.report-body{padding:20px 15px}.summary{grid-template-columns:1fr}.metric{padding:10px 12px}.group-heading{align-items:flex-start;flex-direction:column;gap:2px}.group-heading span{text-align:left} }
  </style>
</head>
<body>
  <main class="report-body">
    <p class="eyebrow">STORAGE OVERVIEW · สรุปการใช้พื้นที่</p>
    <h1>พื้นที่ตามโฟลเดอร์ชั้นแรก</h1>
    <section class="summary" aria-label="Scan summary">
      <div class="metric"><span>ขนาดรวม · Total size</span><strong>$totalSize</strong></div>
      <div class="metric"><span>ไฟล์ที่ตรวจ · Files scanned</span><strong>$($Report.FileCount)</strong></div>
      <div class="metric"><span>รายการที่อ่านไม่ได้ · Unreadable</span><strong>$($Report.UnreadableCount)</strong></div>
    </section>
    <section aria-labelledby="group-title">
      <h2 id="group-title">กลุ่มโฟลเดอร์ · เรียงจากใช้พื้นที่มากที่สุด</h2>
      <ul class="group-list">
$($rows.ToString())
      </ul>
    </section>
    <p class="meta">โฟลเดอร์ · Folder: $rootPath<br>สร้างเมื่อ · Generated: $generatedAt<br>$encodedNote<br>อ่านอย่างเดียว · Source files were not moved, renamed, or deleted.</p>
  </main>
</body>
</html>
"@
}

try {
    if ([string]::IsNullOrWhiteSpace($FolderPath)) {
        $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $folderDialog.Description = "เลือกโฟลเดอร์ที่ต้องการตรวจ · Choose a folder to measure"
        $folderDialog.ShowNewFolderButton = $false
        if ($folderDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            return
        }
        $FolderPath = $folderDialog.SelectedPath
        $folderDialog.Dispose()
    }

    $report = Get-FolderFootprint -Path $FolderPath
    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
        $saveDialog.Title = "บันทึกรายงาน Folder Footprint"
        $saveDialog.Filter = "รายงาน HTML (*.html)|*.html"
        $saveDialog.DefaultExt = "html"
        $saveDialog.AddExtension = $true
        $saveDialog.FileName = "FolderFootprint-report-{0}.html" -f (Get-Date -Format "yyyyMMdd-HHmmss")
        $saveDialog.InitialDirectory = [Environment]::GetFolderPath("MyDocuments")
        if ($saveDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $saveDialog.Dispose()
            return
        }
        $OutputPath = $saveDialog.FileName
        $saveDialog.Dispose()
    }

    $OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
    $html = New-FolderFootprintHtml -Report $report
    $encoding = New-Object System.Text.UTF8Encoding -ArgumentList $true
    [System.IO.File]::WriteAllText($OutputPath, $html, $encoding)

    if (-not $NoOpen) {
        [System.Windows.Forms.MessageBox]::Show(
            "บันทึกแล้ว · $($report.FileCount) ไฟล์ · $(Format-ByteSize $report.TotalBytes) · อ่านไม่ได้ $($report.UnreadableCount) รายการ",
            "Folder Footprint",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
        Start-Process -FilePath $OutputPath
    }
} catch {
    if (-not $NoOpen) {
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "ไม่สามารถสร้างรายงาน Folder Footprint ได้",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
    [Console]::Error.WriteLine("Folder Footprint failed: {0}", $_.Exception.Message)
    exit 1
}
