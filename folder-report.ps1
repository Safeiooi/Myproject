param(
    [string]$FolderPath,
    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"

function Format-ByteSize {
    param([long]$Bytes)

    $units = @("B", "KB", "MB", "GB", "TB")
    $size = [double]$Bytes
    $unitIndex = 0
    while ($size -ge 1024 -and $unitIndex -lt ($units.Length - 1)) {
        $size = $size / 1024
        $unitIndex++
    }

    if ($unitIndex -eq 0) {
        return ("{0:N0} {1}" -f $size, $units[$unitIndex])
    }
    return ("{0:N2} {1}" -f $size, $units[$unitIndex])
}

try {
    if ([string]::IsNullOrWhiteSpace($FolderPath)) {
        $FolderPath = Read-Host "Enter the full folder path to scan"
    }

    $FolderPath = $FolderPath.Trim()
    if ($FolderPath.Length -ge 2 -and $FolderPath.StartsWith('"') -and $FolderPath.EndsWith('"')) {
        $FolderPath = $FolderPath.Substring(1, $FolderPath.Length - 2)
    }
    if ([string]::IsNullOrWhiteSpace($FolderPath)) {
        throw "No folder path was provided."
    }

    $folder = Get-Item -LiteralPath $FolderPath -Force -ErrorAction Stop
    if (-not $folder.PSIsContainer) {
        throw "The supplied path is not a folder: $FolderPath"
    }

    $folderPathFull = $folder.FullName
    $files = @(Get-ChildItem -LiteralPath $folderPathFull -File -Recurse -Force -ErrorAction Stop)
    $totalBytes = [long]0
    $groups = @{}

    foreach ($file in $files) {
        $totalBytes += [long]$file.Length
        $extension = $file.Extension.ToLowerInvariant()
        if ([string]::IsNullOrEmpty($extension)) {
            $extension = "[no extension]"
        }

        if (-not $groups.ContainsKey($extension)) {
            $groups[$extension] = [pscustomobject]@{
                Extension = $extension
                Count = 0
                Bytes = [long]0
            }
        }
        $groups[$extension].Count++
        $groups[$extension].Bytes += [long]$file.Length
    }

    $sortedGroups = @($groups.Values | Sort-Object -Property `
        @{ Expression = { $_.Bytes }; Descending = $true },
        @{ Expression = { $_.Extension }; Descending = $false })
    $largestFiles = @($files | Sort-Object -Property `
        @{ Expression = { $_.Length }; Descending = $true },
        @{ Expression = { $_.FullName }; Descending = $false } |
        Select-Object -First 5)

    $generatedAt = Get-Date
    $reportName = "folder-report-{0}.txt" -f $generatedAt.ToString("yyyyMMdd-HHmmss-fff")
    $reportPath = Join-Path -Path $PSScriptRoot -ChildPath $reportName
    $lines = New-Object "System.Collections.Generic.List[string]"
    $lines.Add("FOLDER REPORT")
    $lines.Add("=============")
    $lines.Add("Folder: $folderPathFull")
    $lines.Add("Generated: $($generatedAt.ToString('yyyy-MM-dd HH:mm:ss'))")
    $lines.Add("Files found: $($files.Count)")
    $lines.Add("Total size: $(Format-ByteSize $totalBytes) ($('{0:N0}' -f $totalBytes) bytes)")
    $lines.Add("")
    $lines.Add("BY EXTENSION (largest total size first)")
    $lines.Add("---------------------------------------")

    if ($sortedGroups.Count -eq 0) {
        $lines.Add("No files found.")
    } else {
        $lines.Add(("  {0,-22} {1,8} {2,16}" -f "Extension", "Files", "Total bytes"))
        foreach ($group in $sortedGroups) {
            $lines.Add(("  {0,-22} {1,8} {2,16:N0} ({3})" -f `
                $group.Extension, $group.Count, $group.Bytes, (Format-ByteSize $group.Bytes)))
        }
    }

    $lines.Add("")
    $lines.Add("LARGEST FILES (up to 5)")
    $lines.Add("-----------------------")
    if ($largestFiles.Count -eq 0) {
        $lines.Add("No files to list.")
    } else {
        for ($index = 0; $index -lt $largestFiles.Count; $index++) {
            $file = $largestFiles[$index]
            $lines.Add(("{0}. {1} - {2:N0} bytes ({3})" -f `
                ($index + 1), $file.FullName, $file.Length, (Format-ByteSize $file.Length)))
        }
    }

    $lines.Add("")
    $lines.Add("Source files were only read; no source files were moved, renamed, or deleted.")
    Set-Content -LiteralPath $reportPath -Value ($lines.ToArray()) -Encoding UTF8

    Write-Host "Report saved to: $reportPath"
    if (-not $NoOpen) {
        Start-Process -FilePath $reportPath
    }
} catch {
    [Console]::Error.WriteLine("Folder Report failed: {0}", $_.Exception.Message)
    exit 1
}
