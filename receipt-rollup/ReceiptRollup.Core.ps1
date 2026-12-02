function Get-ReceiptMonthKey {
    param([string]$DateText)
    $date = [DateTime]::MinValue
    if ([DateTime]::TryParseExact(
        $DateText,
        'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::None,
        [ref]$date
    )) {
        return $date.ToString('yyyy-MM')
    }
    return $null
}

function Import-ReceiptCsv {
    param([Parameter(Mandatory=$true)][string]$Path)
    $rows = New-Object System.Collections.Generic.List[object]
    $unreadable = 0
    $content = [IO.File]::ReadAllLines($Path, [Text.Encoding]::UTF8)
    if ($content.Count -eq 0) {
        return [pscustomobject]@{ Rows=@(); Unreadable=0; Months=@(); ErrorMessage='ไม่มีข้อมูล' }
    }
    $header = $content[0].Split(',') | ForEach-Object { $_.Trim().Trim('"').TrimStart([char]0xFEFF).ToLowerInvariant() }
    $dateIndex = [Array]::IndexOf($header, 'date')
    $categoryIndex = [Array]::IndexOf($header, 'category')
    $amountIndex = [Array]::IndexOf($header, 'amount')
    if ($dateIndex -lt 0 -or $categoryIndex -lt 0 -or $amountIndex -lt 0) {
        return [pscustomobject]@{ Rows=@(); Unreadable=0; Months=@(); ErrorMessage='อ่านหัวตารางไม่ได้: ต้องมี date, category, amount' }
    }
    $lastIndex = [Math]::Max($dateIndex, [Math]::Max($categoryIndex, $amountIndex))
    for ($lineIndex = 1; $lineIndex -lt $content.Count; $lineIndex++) {
        $line = $content[$lineIndex]
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $parts = [Text.RegularExpressions.Regex]::Split($line, ',(?=(?:[^"]*"[^"]*")*[^"]*$)')
        if ($parts.Count -le $lastIndex) {
            $unreadable++
            continue
        }
        $dateText = $parts[$dateIndex].Trim().Trim('"')
        $category = $parts[$categoryIndex].Trim().Trim('"')
        $amountText = $parts[$amountIndex].Trim().Trim('"')
        $monthKey = Get-ReceiptMonthKey $dateText
        $amount = [decimal]0
        $styles = [Globalization.NumberStyles]::AllowLeadingSign -bor [Globalization.NumberStyles]::AllowDecimalPoint
        if ($null -eq $monthKey -or [string]::IsNullOrWhiteSpace($category) -or
            -not [decimal]::TryParse($amountText, $styles, [Globalization.CultureInfo]::InvariantCulture, [ref]$amount)) {
            $unreadable++
            continue
        }
        $rows.Add([pscustomobject]@{ Month=$monthKey; Category=$category; Amount=$amount })
    }
    $months = @($rows | Select-Object -ExpandProperty Month -Unique | Sort-Object)
    return [pscustomobject]@{ Rows=@($rows.ToArray()); Unreadable=$unreadable; Months=$months; ErrorMessage=$null }
}

function Get-ReceiptSummary {
    param(
        [Parameter(Mandatory=$true)][AllowEmptyCollection()][object[]]$Rows,
        [Parameter(Mandatory=$true)][string]$Month
    )
    $selected = @($Rows | Where-Object { $_.Month -eq $Month })
    $groups = @()
    $total = [decimal]0
    foreach ($group in @($selected | Group-Object Category)) {
        $sum = [decimal]0
        foreach ($row in $group.Group) {
            $sum += [decimal]$row.Amount
        }
        $total += $sum
        $groups += [pscustomobject]@{ Category=$group.Name; Amount=$sum; Count=$group.Count }
    }
    [pscustomobject]@{ Month=$Month; Rows=$selected; UsedCount=$selected.Count; Categories=$groups; Total=$total }
}
