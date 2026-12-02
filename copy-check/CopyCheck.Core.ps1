function Get-CopyTree {
    param([Parameter(Mandatory=$true)][string]$Root)
    $rootPath = [IO.Path]::GetFullPath($Root).TrimEnd('\')
    if ($rootPath -match '^[A-Za-z]:$') { $rootPath += '\' }
    $prefix = if ($rootPath.EndsWith('\')) { $rootPath } else { $rootPath + '\' }
    $files = @{}
    $unreadable = @()
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push($rootPath)
    while ($stack.Count -gt 0) {
        $directory = $stack.Pop()
        try {
            foreach ($entry in [IO.Directory]::EnumerateFileSystemEntries($directory)) {
                try {
                    $attributes = [IO.File]::GetAttributes($entry)
                    if (($attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
                    if (($attributes -band [IO.FileAttributes]::Directory) -ne 0) {
                        $stack.Push($entry)
                    } else {
                        $relative = $entry.Substring($prefix.Length)
                        $files[$relative] = $entry
                    }
                } catch {
                    $unreadable += [pscustomobject]@{ Path=$entry; Side='ไฟล์' }
                }
            }
        } catch {
            $unreadable += [pscustomobject]@{ Path=$directory; Side='โฟลเดอร์' }
        }
    }
    [pscustomobject]@{ Files=$files; Unreadable=$unreadable }
}

function Get-CopyFileHash {
    param([Parameter(Mandatory=$true)][string]$Path)
    $stream = $null
    $sha = $null
    try {
        $stream = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
        $sha = [Security.Cryptography.SHA256]::Create()
        $hash = $sha.ComputeHash($stream)
        return [BitConverter]::ToString($hash).Replace('-', '')
    } finally {
        if ($null -ne $sha) { $sha.Dispose() }
        if ($null -ne $stream) { $stream.Dispose() }
    }
}

function Test-CopyPathInside {
    param([Parameter(Mandatory=$true)][string]$Child, [Parameter(Mandatory=$true)][string]$Parent)
    $childPath = [IO.Path]::GetFullPath($Child).TrimEnd('\')
    $parentPath = [IO.Path]::GetFullPath($Parent).TrimEnd('\')
    if ($parentPath -match '^[A-Za-z]:$') { $parentPath += '\' }
    if ($childPath.Equals($parentPath, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    $prefix = if ($parentPath.EndsWith('\')) { $parentPath } else { $parentPath + '\' }
    return $childPath.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}

function Compare-CopyFolders {
    param(
        [Parameter(Mandatory=$true)][string]$Source,
        [Parameter(Mandatory=$true)][string]$Copy
    )
    if (-not (Test-Path -LiteralPath $Source -PathType Container)) { throw "Source folder does not exist: $Source" }
    if (-not (Test-Path -LiteralPath $Copy -PathType Container)) { throw "Copy folder does not exist: $Copy" }
    $sourceTree = Get-CopyTree -Root $Source
    $copyTree = Get-CopyTree -Root $Copy
    $unreadable = @($sourceTree.Unreadable | ForEach-Object { [pscustomobject]@{Path=$_.Path;Side='ต้นทาง'} })
    $unreadable += @($copyTree.Unreadable | ForEach-Object { [pscustomobject]@{Path=$_.Path;Side='สำเนา'} })
    $results = @()
    $keys = @($sourceTree.Files.Keys + $copyTree.Files.Keys | Sort-Object -Unique)
    foreach ($key in $keys) {
        $inSource = $sourceTree.Files.ContainsKey($key)
        $inCopy = $copyTree.Files.ContainsKey($key)
        if ($inSource -and $inCopy) {
            try {
                $sourceHash = Get-CopyFileHash -Path $sourceTree.Files[$key]
                $copyHash = Get-CopyFileHash -Path $copyTree.Files[$key]
            } catch {
                $unreadable += [pscustomobject]@{Path=$key;Side='ไฟล์'}
                continue
            }
            $status = if ($sourceHash -eq $copyHash) { 'ตรงกัน' } else { 'เนื้อหาต่างกัน' }
            $results += [pscustomobject]@{Status=$status;Path=$key;Source=$sourceTree.Files[$key];Copy=$copyTree.Files[$key]}
        } elseif ($inSource) {
            $results += [pscustomobject]@{Status='มีเฉพาะต้นทาง';Path=$key;Source=$sourceTree.Files[$key];Copy=''}
        } else {
            $results += [pscustomobject]@{Status='มีเฉพาะสำเนา';Path=$key;Source='';Copy=$copyTree.Files[$key]}
        }
    }
    $statuses = @('ตรงกัน','เนื้อหาต่างกัน','มีเฉพาะต้นทาง','มีเฉพาะสำเนา')
    $counts = @{}
    foreach ($status in $statuses) {
        $counts[$status] = @($results | Where-Object { $_.Status -eq $status }).Count
    }
    [pscustomobject]@{Results=$results;Unreadable=$unreadable;Counts=$counts}
}
