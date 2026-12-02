function ConvertFrom-CsvDeskText {
    param([Parameter(Mandatory = $true)][string]$Text)

    $rows = New-Object 'System.Collections.Generic.List[object]'
    $row = New-Object 'System.Collections.Generic.List[string]'
    $field = New-Object System.Text.StringBuilder
    $insideQuotes = $false
    $rowStarted = $false
    $i = 0

    while ($i -lt $Text.Length) {
        $character = $Text[$i]
        if ($insideQuotes) {
            if ($character -eq '"') {
                if (($i + 1) -lt $Text.Length -and $Text[$i + 1] -eq '"') {
                    [void]$field.Append('"')
                    $i++
                }
                else {
                    $insideQuotes = $false
                }
            }
            else {
                [void]$field.Append($character)
            }
            $rowStarted = $true
        }
        elseif ($character -eq '"' -and $field.Length -eq 0) {
            $insideQuotes = $true
            $rowStarted = $true
        }
        elseif ($character -eq ',') {
            [void]$row.Add($field.ToString())
            [void]$field.Clear()
            $rowStarted = $true
        }
        elseif ($character -eq "`r" -or $character -eq "`n") {
            [void]$row.Add($field.ToString())
            [void]$rows.Add([pscustomobject]@{ Cells = $row.ToArray() })
            [void]$row.Clear()
            [void]$field.Clear()
            $rowStarted = $false
            if ($character -eq "`r" -and ($i + 1) -lt $Text.Length -and $Text[$i + 1] -eq "`n") {
                $i++
            }
        }
        else {
            [void]$field.Append($character)
            $rowStarted = $true
        }
        $i++
    }

    if ($insideQuotes) {
        throw 'CSV ends inside a quoted field.'
    }
    if ($rowStarted -or $row.Count -gt 0 -or $field.Length -gt 0) {
        [void]$row.Add($field.ToString())
        [void]$rows.Add([pscustomobject]@{ Cells = $row.ToArray() })
    }
    return $rows.ToArray()
}

function Import-CsvDeskDocument {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][ValidateSet('UTF-8', 'Windows-874')][string]$EncodingName
    )

    $encoding = if ($EncodingName -eq 'Windows-874') {
        [System.Text.Encoding]::GetEncoding(874)
    }
    else {
        New-Object System.Text.UTF8Encoding($false, $true)
    }
    $text = [System.IO.File]::ReadAllText($Path, $encoding)
    $rows = @(ConvertFrom-CsvDeskText -Text $text)
    if ($rows.Count -eq 0 -or $rows[0].Cells.Count -eq 0) {
        throw 'The CSV file does not contain a header row.'
    }

    $width = $rows[0].Cells.Count
    for ($i = 1; $i -lt $rows.Count; $i++) {
        if ($rows[$i].Cells.Count -ne $width) {
            throw ('Row {0} has {1} fields; expected {2}.' -f ($i + 1), $rows[$i].Cells.Count, $width)
        }
    }
    return [pscustomobject]@{
        Headers = $rows[0].Cells
        Rows = @($rows | Select-Object -Skip 1)
    }
}

function Get-CsvDeskTrimmedRows {
    param(
        [Parameter(Mandatory = $true)]$Document,
        [Parameter(Mandatory = $true)][int[]]$ColumnIndexes
    )

    $trimLookup = @{}
    foreach ($index in $ColumnIndexes) {
        if ($index -lt 0 -or $index -ge $Document.Headers.Count) {
            throw ('Column index {0} is outside the document.' -f $index)
        }
        $trimLookup[$index] = $true
    }

    $result = New-Object 'System.Collections.Generic.List[object]'
    foreach ($sourceRow in $Document.Rows) {
        $cells = New-Object 'System.Collections.Generic.List[string]'
        for ($i = 0; $i -lt $Document.Headers.Count; $i++) {
            $value = [string]$sourceRow.Cells[$i]
            if ($trimLookup.ContainsKey($i)) {
                $value = $value.Trim()
            }
            [void]$cells.Add($value)
        }
        [void]$result.Add([pscustomobject]@{ Cells = $cells.ToArray() })
    }
    return $result.ToArray()
}

function ConvertTo-CsvDeskRecord {
    param([Parameter(Mandatory = $true)][object[]]$Cells)
    $encoded = New-Object 'System.Collections.Generic.List[string]'
    foreach ($cell in $Cells) {
        $value = [string]$cell
        if ($value.Contains('"') -or $value.Contains(',') -or $value.Contains("`r") -or $value.Contains("`n")) {
            $value = '"' + $value.Replace('"', '""') + '"'
        }
        [void]$encoded.Add($value)
    }
    return [string]::Join(',', $encoded.ToArray())
}

function ConvertTo-CsvDeskText {
    param(
        [Parameter(Mandatory = $true)][string[]]$Headers,
        [Parameter(Mandatory = $true)][object[]]$Rows
    )

    $lines = New-Object 'System.Collections.Generic.List[string]'
    [void]$lines.Add((ConvertTo-CsvDeskRecord -Cells $Headers))
    foreach ($row in $Rows) {
        [void]$lines.Add((ConvertTo-CsvDeskRecord -Cells $row.Cells))
    }
    return [string]::Join("`r`n", $lines.ToArray()) + "`r`n"
}

function Export-CsvDeskDocument {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$DestinationPath,
        [Parameter(Mandatory = $true)]$Document,
        [Parameter(Mandatory = $true)][object[]]$Rows
    )

    $sourceFullPath = [System.IO.Path]::GetFullPath($SourcePath)
    $destinationFullPath = [System.IO.Path]::GetFullPath($DestinationPath)
    if ([string]::Equals($sourceFullPath, $destinationFullPath, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw 'Choose a new file name; the source file will not be overwritten.'
    }
    $text = ConvertTo-CsvDeskText -Headers $Document.Headers -Rows $Rows
    [System.IO.File]::WriteAllText($destinationFullPath, $text, (New-Object System.Text.UTF8Encoding($true)))
}
