function ConvertTo-PackListItem {
    param([Parameter(Mandatory=$true)]$Item)
    [pscustomobject]@{
        Name = [string]$Item.Name
        Category = [string]$Item.Category
        Required = [bool]$Item.Required
        Packed = [bool]$Item.Packed
    }
}

function Save-PackList {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string]$TripName,
        [Parameter(Mandatory=$true)][AllowEmptyCollection()][object[]]$Items
    )
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $payload = [pscustomobject]@{
        tripName = $TripName
        items = @($Items | ForEach-Object { ConvertTo-PackListItem $_ })
    }
    $json = ConvertTo-Json -InputObject $payload -Depth 5
    [IO.File]::WriteAllText($Path, $json, (New-Object Text.UTF8Encoding($false)))
}

function Read-PackList {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $null
    }
    try {
        $data = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
        $items = @($data.items | ForEach-Object {
            [pscustomobject]@{
                Name = [string]$_.name
                Category = [string]$_.category
                Required = [bool]$_.required
                Packed = [bool]$_.packed
            }
        })
        return [pscustomobject]@{ TripName = [string]$data.tripName; Items = $items }
    } catch {
        return $null
    }
}

function Get-PackSummary {
    param([Parameter(Mandatory=$true)][AllowEmptyCollection()][object[]]$Items)
    $packedItems = @($Items | Where-Object { [bool]$_.Packed })
    $missing = @($Items | Where-Object { [bool]$_.Required -and -not [bool]$_.Packed })
    [pscustomobject]@{
        Total = $Items.Count
        Packed = $packedItems.Count
        Required = @($Items | Where-Object { [bool]$_.Required }).Count
        MissingRequired = $missing
        MissingCount = $missing.Count
    }
}
