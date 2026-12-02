$ErrorActionPreference = "Stop"
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) "LocalMixtape.ps1"
. $scriptPath -LibraryOnly

function Assert-Equal {
    param($Expected, $Actual, [string]$Message)
    if ($Expected -ne $Actual) { throw "$Message (expected '$Expected', got '$Actual')" }
}

$work = Join-Path $PSScriptRoot "_work"
if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
[void](New-Item -ItemType Directory -Path $work)
try {
    $tracksDir = Join-Path $work "เพลง ซ้อม"
    [void](New-Item -ItemType Directory -Path $tracksDir)
    $first = Join-Path $tracksDir "เพลง แรก.mp3"
    $second = Join-Path $tracksDir "เพลง สอง.wav"
    $third = Join-Path $tracksDir "เพลง สุดท้าย.flac"
    foreach ($file in @($first, $second, $third)) { [System.IO.File]::WriteAllBytes($file, [byte[]]@()) }

    $tracks = New-Object 'System.Collections.Generic.List[string]'
    Assert-Equal 3 (Add-UniqueTracks -Tracks $tracks -Paths @($first, $second, $third)) "Adds all mock tracks"
    Assert-Equal 0 (Add-UniqueTracks -Tracks $tracks -Paths @($first.ToUpperInvariant())) "Skips duplicate full paths"
    $newIndex = Move-PlaylistTrack -Tracks $tracks -Index 2 -Delta -2
    Assert-Equal 0 $newIndex "Moves last track to first"
    Assert-Equal ([System.IO.Path]::GetFullPath($third)) $tracks[0] "Track order matches the list"

    $playlist = Join-Path $work "dance-set.m3u8"
    Write-LocalMixtape -Tracks $tracks.ToArray() -PlaylistPath $playlist
    $lines = [System.IO.File]::ReadAllLines($playlist, [System.Text.Encoding]::UTF8)
    $entries = @($lines | Where-Object { $_ -and -not $_.StartsWith("#") })
    Assert-Equal 3 $entries.Count "Writes three track entries"
    Assert-Equal "เพลง ซ้อม/เพลง สุดท้าย.flac" $entries[0] "First relative entry follows the reordered list"
    foreach ($entry in $entries) {
        $resolved = Join-Path $work ($entry -replace '/', '\')
        Assert-Equal $true (Test-Path -LiteralPath $resolved -PathType Leaf) "Every playlist entry resolves to an existing file"
    }
    Assert-Equal "D:\music\outside.mp3" (Get-PlaylistEntry -TrackPath "D:\music\outside.mp3" -PlaylistPath $playlist) "Uses a full path for a different drive"
    Write-Output "PASS Local Mixtape: Thai paths, spaces, duplicate path, reorder, and M3U8 resolution."
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
