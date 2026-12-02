param(
    [string]$InputPath,
    [string]$OutputPath,
    [switch]$NoOpen,
    [switch]$LibraryOnly
)

$ErrorActionPreference = "Stop"

function ConvertTo-HtmlText {
    param([string]$Text)
    return [System.Net.WebUtility]::HtmlEncode($Text)
}

function ConvertTo-InlineMarkdown {
    param([string]$Text)

    $html = ConvertTo-HtmlText $Text
    $html = [regex]::Replace($html, '`([^`]+)`', '<code>$1</code>')
    $html = [regex]::Replace($html, '\*\*([^*]+)\*\*', '<strong>$1</strong>')
    $html = [regex]::Replace($html, '\*([^*]+)\*', '<em>$1</em>')
    return $html
}

function Get-HeadingId {
    param(
        [string]$Text,
        [hashtable]$UsedIds
    )

    $slug = [regex]::Replace($Text.Trim().ToLowerInvariant(), '[^\p{L}\p{M}\p{Nd}]+', '-').Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) { $slug = "heading" }
    $candidate = $slug
    $suffix = 2
    while ($UsedIds.ContainsKey($candidate)) {
        $candidate = "$slug-$suffix"
        $suffix++
    }
    $UsedIds[$candidate] = $true
    return $candidate
}

function Render-MarkdownList {
    param([System.Collections.ArrayList]$Items)

    $html = New-Object System.Text.StringBuilder
    [void]$html.AppendLine("<ul>")
    foreach ($item in $Items) {
        [void]$html.Append("<li>")
        [void]$html.Append((ConvertTo-InlineMarkdown $item.Text))
        if ($item.Children.Count -gt 0) {
            [void]$html.AppendLine()
            [void]$html.Append((Render-MarkdownList -Items $item.Children))
        }
        [void]$html.AppendLine("</li>")
    }
    [void]$html.AppendLine("</ul>")
    return $html.ToString()
}

function ConvertTo-MarkdownLensHtml {
    param(
        [string]$Markdown,
        [string]$DocumentTitle = "Markdown Lens"
    )

    $blocks = New-Object System.Collections.ArrayList
    $headings = New-Object System.Collections.ArrayList
    $usedIds = @{}
    $paragraph = New-Object 'System.Collections.Generic.List[string]'
    $listItems = New-Object System.Collections.ArrayList
    $listStack = New-Object System.Collections.ArrayList
    $codeLines = New-Object 'System.Collections.Generic.List[string]'
    $inCode = $false

    $flushParagraph = {
        if ($paragraph.Count -gt 0) {
            [void]$blocks.Add([pscustomobject]@{ Type = "paragraph"; Text = ($paragraph -join " ") })
            $paragraph.Clear()
        }
    }
    $flushList = {
        if ($listItems.Count -gt 0) {
            $itemsCopy = New-Object System.Collections.ArrayList
            foreach ($item in $listItems) { [void]$itemsCopy.Add($item) }
            [void]$blocks.Add([pscustomobject]@{ Type = "list"; Items = $itemsCopy })
            $listItems.Clear()
            $listStack.Clear()
        }
    }

    foreach ($line in ($Markdown -split "\r?\n")) {
        if ($inCode) {
            if ($line -match '^\s*```') {
                [void]$blocks.Add([pscustomobject]@{ Type = "code"; Text = ($codeLines -join "`n") })
                $codeLines.Clear()
                $inCode = $false
            } else {
                [void]$codeLines.Add($line)
            }
            continue
        }
        if ($line -match '^\s*```') {
            & $flushParagraph
            & $flushList
            $inCode = $true
            continue
        }
        if ($line -match '^(#{1,3})[ \t]+(.+?)\s*#*\s*$') {
            & $flushParagraph
            & $flushList
            $level = $Matches[1].Length
            $headingText = $Matches[2].Trim()
            $headingId = Get-HeadingId -Text $headingText -UsedIds $usedIds
            $heading = [pscustomobject]@{ Type = "heading"; Level = $level; Text = $headingText; Id = $headingId }
            [void]$blocks.Add($heading)
            [void]$headings.Add($heading)
            continue
        }
        if ($line -match '^(\s*)[-*+]\s+(.+)$') {
            & $flushParagraph
            $indent = [int]$Matches[1].Length
            $level = [int][Math]::Floor($indent / 2)
            if ($level -gt $listStack.Count) { $level = $listStack.Count }
            while ($listStack.Count -gt $level) { $listStack.RemoveAt($listStack.Count - 1) }
            $item = [pscustomobject]@{
                Text = $Matches[2]
                Children = (New-Object System.Collections.ArrayList)
            }
            if ($level -eq 0) {
                [void]$listItems.Add($item)
            } else {
                [void]$listStack[$level - 1].Children.Add($item)
            }
            [void]$listStack.Add($item)
            continue
        }
        & $flushList
        if ([string]::IsNullOrWhiteSpace($line)) {
            & $flushParagraph
        } else {
            [void]$paragraph.Add($line.Trim())
        }
    }

    if ($inCode) {
        [void]$blocks.Add([pscustomobject]@{ Type = "code"; Text = ($codeLines -join "`n") })
    }
    & $flushParagraph
    & $flushList

    $content = New-Object System.Text.StringBuilder
    foreach ($block in $blocks) {
        switch ($block.Type) {
            "heading" {
                [void]$content.AppendFormat('<h{0} id="{1}">{2}</h{0}>', $block.Level, (ConvertTo-HtmlText $block.Id), (ConvertTo-InlineMarkdown $block.Text))
                [void]$content.AppendLine()
            }
            "paragraph" {
                [void]$content.AppendFormat("<p>{0}</p>", (ConvertTo-InlineMarkdown $block.Text))
                [void]$content.AppendLine()
            }
            "list" {
                [void]$content.Append((Render-MarkdownList -Items $block.Items))
            }
            "code" {
                [void]$content.AppendFormat("<pre><code>{0}</code></pre>", (ConvertTo-HtmlText $block.Text))
                [void]$content.AppendLine()
            }
        }
    }

    $tocItems = New-Object System.Text.StringBuilder
    foreach ($heading in $headings) {
        $tocText = ConvertTo-HtmlText $heading.Text
        $tocId = ConvertTo-HtmlText $heading.Id
        [void]$tocItems.AppendFormat('<li class="toc-level-{0}"><a href="#{1}">{2}</a></li>', $heading.Level, $tocId, $tocText)
        [void]$tocItems.AppendLine()
    }
    $toc = ""
    if ($headings.Count -gt 0) {
        $toc = @"
    <nav class="contents" aria-label="สารบัญ · Table of contents">
      <h2>สารบัญ · Contents</h2>
      <ol>
$($tocItems.ToString())
      </ol>
    </nav>
"@
    }

    $safeTitle = ConvertTo-HtmlText $DocumentTitle
    return @"
<!doctype html>
<html lang="th">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>📖 $safeTitle · Markdown Lens</title>
  <style>
    :root { color-scheme: light; --ink:#28394a; --muted:#758396; --line:#dce4ec; --accent:#4e748e; --paper:#fffefa; }
    * { box-sizing:border-box; }
    body { margin:0; padding:32px 16px; color:var(--ink); background:#edf2f6; font:16px/1.75 "Segoe UI","Leelawadee UI",Tahoma,sans-serif; }
    main { width:min(820px,100%); margin:0 auto; padding:36px 42px; border:1px solid var(--line); border-radius:18px; background:var(--paper); box-shadow:0 16px 42px rgba(34,58,80,.08); }
    .book { margin:0 0 8px; color:var(--accent); font-size:14px; font-weight:700; letter-spacing:.08em; }
    h1 { margin:0 0 24px; font-size:32px; line-height:1.3; }
    h2 { margin:28px 0 10px; font-size:20px; }
    h3 { margin:24px 0 8px; font-size:17px; }
    p { margin:0 0 16px; }
    .contents { margin:0 0 28px; padding:18px 22px; border:1px solid var(--line); border-radius:12px; background:#f7f9fb; }
    .contents h2 { margin:0 0 8px; font-size:16px; }
    .contents ol { margin:0; padding-left:22px; }
    .contents .toc-level-2 { margin-left:14px; }
    .contents .toc-level-3 { margin-left:28px; }
    a { color:#315f80; text-decoration-thickness:1px; text-underline-offset:3px; }
    ul { margin:0 0 18px; padding-left:26px; }
    li { padding-left:3px; }
    code { padding:2px 5px; border-radius:5px; background:#eef1f4; font-family:Consolas,"Cascadia Mono",monospace; font-size:.92em; }
    pre { margin:18px 0; padding:18px; overflow:auto; border:1px solid var(--line); border-radius:11px; background:#f3f5f7; line-height:1.55; white-space:pre; }
    pre code { padding:0; background:transparent; font-size:14px; }
    @media(max-width:600px) { body{padding:12px 8px} main{padding:24px 18px} h1{font-size:26px} }
  </style>
</head>
<body>
  <main>
    <p class="book">&#128214; MARKDOWN LENS · บันทึกออฟไลน์</p>
    <h1>$safeTitle</h1>
$toc
$($content.ToString())
  </main>
</body>
</html>
"@
}

if ($LibraryOnly) {
    return
}

Add-Type -AssemblyName System.Windows.Forms

try {
    if ([string]::IsNullOrWhiteSpace($InputPath)) {
        $openDialog = New-Object System.Windows.Forms.OpenFileDialog
        $openDialog.Title = "เลือกบันทึก Markdown · Choose a Markdown file"
        $openDialog.Filter = "Markdown (*.md;*.markdown)|*.md;*.markdown|ไฟล์ทั้งหมด (*.*)|*.*"
        if ($openDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $openDialog.Dispose()
            return
        }
        $InputPath = $openDialog.FileName
        $openDialog.Dispose()
    }
    $InputPath = [System.IO.Path]::GetFullPath($InputPath)
    if (-not (Test-Path -LiteralPath $InputPath -PathType Leaf)) { throw "ไม่พบไฟล์ Markdown · Markdown file not found." }

    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
        $saveDialog.Title = "บันทึกหน้า HTML · Save HTML page"
        $saveDialog.Filter = "HTML (*.html)|*.html"
        $saveDialog.DefaultExt = "html"
        $saveDialog.AddExtension = $true
        $saveDialog.FileName = "{0}-reading.html" -f [System.IO.Path]::GetFileNameWithoutExtension($InputPath)
        if ($saveDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $saveDialog.Dispose()
            return
        }
        $OutputPath = $saveDialog.FileName
        $saveDialog.Dispose()
    }
    $markdown = [System.IO.File]::ReadAllText($InputPath, [System.Text.Encoding]::UTF8)
    $html = ConvertTo-MarkdownLensHtml -Markdown $markdown -DocumentTitle ([System.IO.Path]::GetFileNameWithoutExtension($InputPath))
    $encoding = New-Object System.Text.UTF8Encoding -ArgumentList $true
    [System.IO.File]::WriteAllText([System.IO.Path]::GetFullPath($OutputPath), $html, $encoding)
    if (-not $NoOpen) { Start-Process -FilePath ([System.IO.Path]::GetFullPath($OutputPath)) }
} catch {
    if (-not $NoOpen) {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Markdown Lens") | Out-Null
    }
    [Console]::Error.WriteLine("Markdown Lens failed: {0}", $_.Exception.Message)
    exit 1
}
