$ErrorActionPreference = "Stop"
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) "MarkdownLens.ps1"
. $scriptPath -LibraryOnly

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

$markdown = @'
# หัวข้อซ้ำ

ตัวอย่าง <strong>ตัวอย่าง</strong>

## หัวข้อซ้ำ

- รายการหลัก
  - รายการย่อย

```text
line one
line two
```
'@
$html = ConvertTo-MarkdownLensHtml -Markdown $markdown -DocumentTitle "Test"
Assert-True ($html.Contains('<h1 id="หัวข้อซ้ำ">')) "First Thai heading gets a slug ID"
Assert-True ($html.Contains('<h2 id="หัวข้อซ้ำ-2">')) "Duplicate Thai heading gets a distinct ID"
Assert-True ($html.Contains('href="#หัวข้อซ้ำ"')) "Contents link targets the first heading"
Assert-True ($html.Contains('href="#หัวข้อซ้ำ-2"')) "Contents link targets the second heading"
Assert-True ($html.Contains("line one`nline two")) "Fenced code preserves its line break"
Assert-True ($html.Contains("<ul>")) "Renders unordered lists"
Assert-True ([regex]::Matches($html, '<ul>').Count -ge 2) "Renders nested unordered lists"
Assert-True ($html.Contains('&lt;strong&gt;ตัวอย่าง&lt;/strong&gt;')) "Raw HTML is visible escaped text"
Assert-True (-not $html.Contains('<strong>ตัวอย่าง</strong>')) "Raw HTML is never emitted as markup"
Write-Output "PASS Markdown Lens: duplicate Thai IDs, contents links, code line breaks, and HTML escaping."
