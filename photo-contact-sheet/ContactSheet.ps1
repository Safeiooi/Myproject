param(
    [string]$FolderPath,
    [string]$OutputPath,
    [switch]$NoOpen
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Set-ExifOrientation {
    param([System.Drawing.Image]$Image)

    try {
        $property = $Image.GetPropertyItem(0x0112)
    } catch [System.ArgumentException] {
        return
    }

    $orientation = [int]$property.Value[0]
    $rotateFlip = switch ($orientation) {
        2 { [System.Drawing.RotateFlipType]::RotateNoneFlipX; break }
        3 { [System.Drawing.RotateFlipType]::Rotate180FlipNone; break }
        4 { [System.Drawing.RotateFlipType]::Rotate180FlipX; break }
        5 { [System.Drawing.RotateFlipType]::Rotate90FlipX; break }
        6 { [System.Drawing.RotateFlipType]::Rotate90FlipNone; break }
        7 { [System.Drawing.RotateFlipType]::Rotate270FlipX; break }
        8 { [System.Drawing.RotateFlipType]::Rotate270FlipNone; break }
        default { [System.Drawing.RotateFlipType]::RotateNoneFlipNone }
    }
    if ($rotateFlip -ne [System.Drawing.RotateFlipType]::RotateNoneFlipNone) {
        $Image.RotateFlip($rotateFlip)
    }
}

function New-ContactSheet {
    param(
        [System.IO.FileInfo[]]$Files,
        [string[]]$UnreadableFiles,
        [string]$Destination
    )

    $columns = 4
    $cellWidth = 270
    $cellHeight = 250
    $margin = 24
    $gap = 14
    $headerHeight = 96
    $rows = [Math]::Max(1, [int][Math]::Ceiling($Files.Count / [double]$columns))
    $width = (2 * $margin) + ($columns * $cellWidth) + (($columns - 1) * $gap)
    $height = $headerHeight + $margin + ($rows * $cellHeight) + (($rows - 1) * $gap) + $margin
    $unreadableHeight = 0
    if ($UnreadableFiles.Count -gt 0) {
        $unreadableHeight = [Math]::Max(82, 45 + ($UnreadableFiles.Count * 22))
        $height += $gap + $unreadableHeight
    }

    $canvas = [System.Drawing.Bitmap]::new($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $headerBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(35, 53, 73))
    $whiteBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $textBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(39, 55, 74))
    $imageBackground = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(247, 249, 251))
    $warningBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(251, 243, 229))
    $warningTextBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(122, 88, 42))
    $cardPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(218, 226, 234), 1)
    $fontTitle = [System.Drawing.Font]::new("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
    $fontSubtitle = [System.Drawing.Font]::new("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
    $fontName = [System.Drawing.Font]::new("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $fontWarning = [System.Drawing.Font]::new("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)
    $nameFormat = [System.Drawing.StringFormat]::new()
    $nameFormat.Alignment = [System.Drawing.StringAlignment]::Center
    $nameFormat.LineAlignment = [System.Drawing.StringAlignment]::Center
    $nameFormat.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter

    try {
        $graphics.Clear([System.Drawing.Color]::FromArgb(241, 245, 248))
        $graphics.FillRectangle($headerBrush, 0, 0, $width, $headerHeight)
        $graphics.DrawString("แผ่นรวมภาพ", $fontTitle, $whiteBrush, 28, 17)
        $graphics.DrawString("PHOTO CONTACT SHEET  ·  $($Files.Count) IMAGES  ·  4 COLUMNS", $fontSubtitle, $whiteBrush, 31, 59)

        $iconX = $width - 100
        $iconY = 20
        $graphics.FillRectangle($whiteBrush, $iconX, $iconY, 72, 54)
        $graphics.FillRectangle($headerBrush, $iconX + 6, $iconY + 6, 8, 8)
        $graphics.FillRectangle($headerBrush, $iconX + 6, $iconY + 22, 8, 8)
        $graphics.FillRectangle($headerBrush, $iconX + 6, $iconY + 39, 8, 8)
        $graphics.FillRectangle($headerBrush, $iconX + 58, $iconY + 6, 8, 8)
        $graphics.FillRectangle($headerBrush, $iconX + 58, $iconY + 22, 8, 8)
        $graphics.FillRectangle($headerBrush, $iconX + 58, $iconY + 39, 8, 8)
        $graphics.DrawRectangle($cardPen, $iconX, $iconY, 72, 54)

        for ($index = 0; $index -lt $Files.Count; $index++) {
            $column = $index % $columns
            $row = [Math]::Floor($index / $columns)
            $x = $margin + ($column * ($cellWidth + $gap))
            $y = $headerHeight + $margin + ($row * ($cellHeight + $gap))
            $graphics.FillRectangle($whiteBrush, $x, $y, $cellWidth, $cellHeight)
            $graphics.DrawRectangle($cardPen, $x, $y, $cellWidth, $cellHeight)

            $frameX = $x + 13
            $frameY = $y + 13
            $frameWidth = $cellWidth - 26
            $frameHeight = 177
            $graphics.FillRectangle($imageBackground, $frameX, $frameY, $frameWidth, $frameHeight)
            $graphics.DrawRectangle($cardPen, $frameX, $frameY, $frameWidth, $frameHeight)

            $image = $null
            $image = [System.Drawing.Image]::FromFile($Files[$index].FullName)
            try {
                Set-ExifOrientation -Image $image
                $scale = [Math]::Min(($frameWidth - 12) / [double]$image.Width, ($frameHeight - 12) / [double]$image.Height)
                $drawWidth = [Math]::Max(1, [int][Math]::Round($image.Width * $scale))
                $drawHeight = [Math]::Max(1, [int][Math]::Round($image.Height * $scale))
                $drawX = [int]($frameX + (($frameWidth - $drawWidth) / 2))
                $drawY = [int]($frameY + (($frameHeight - $drawHeight) / 2))
                $graphics.DrawImage($image, $drawX, $drawY, $drawWidth, $drawHeight)
            } finally {
                $image.Dispose()
            }

            $nameRect = [System.Drawing.RectangleF]::new(($x + 10), ($y + 196), ($cellWidth - 20), 43)
            $graphics.DrawString($Files[$index].Name, $fontName, $textBrush, $nameRect, $nameFormat)
        }

        if ($UnreadableFiles.Count -gt 0) {
            $warningY = $headerHeight + $margin + ($rows * $cellHeight) + (($rows - 1) * $gap) + $gap
            $graphics.FillRectangle($warningBrush, $margin, $warningY, ($width - (2 * $margin)), $unreadableHeight)
            $graphics.DrawString("อ่านภาพไม่ได้ · UNREADABLE FILES ($($UnreadableFiles.Count))", $fontName, $warningTextBrush, ($margin + 14), ($warningY + 10))
            $fileNames = $UnreadableFiles -join "  ·  "
            $warningRect = [System.Drawing.RectangleF]::new(($margin + 14), ($warningY + 34), ($width - (2 * $margin) - 28), ($unreadableHeight - 39))
            $graphics.DrawString($fileNames, $fontWarning, $warningTextBrush, $warningRect)
        }

        $canvas.Save($Destination, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $nameFormat.Dispose()
        $fontTitle.Dispose()
        $fontSubtitle.Dispose()
        $fontName.Dispose()
        $fontWarning.Dispose()
        $headerBrush.Dispose()
        $whiteBrush.Dispose()
        $textBrush.Dispose()
        $imageBackground.Dispose()
        $warningBrush.Dispose()
        $warningTextBrush.Dispose()
        $cardPen.Dispose()
        $graphics.Dispose()
        $canvas.Dispose()
    }
}

try {
    if ([string]::IsNullOrWhiteSpace($FolderPath)) {
        $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $folderDialog.Description = "เลือกโฟลเดอร์ภาพ · Choose a folder of photos"
        $folderDialog.ShowNewFolderButton = $false
        if ($folderDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            return
        }
        $FolderPath = $folderDialog.SelectedPath
        $folderDialog.Dispose()
    }

    $folder = Get-Item -LiteralPath $FolderPath -Force -ErrorAction Stop
    if (-not $folder.PSIsContainer) {
        throw "The selected path is not a folder."
    }
    $files = @(Get-ChildItem -LiteralPath $folder.FullName -File -Force -ErrorAction Stop |
        Where-Object { $_.Extension -match '^\.(jpe?g|png)$' } |
        Sort-Object -Property Name)
    if ($files.Count -eq 0) {
        throw "ไม่พบไฟล์ JPEG หรือ PNG ในโฟลเดอร์ที่เลือก · No JPEG or PNG images were found."
    }

    if ([string]::IsNullOrWhiteSpace($OutputPath)) {
        $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
        $saveDialog.Title = "บันทึกแผ่นรวมภาพ"
        $saveDialog.Filter = "ภาพ PNG (*.png)|*.png"
        $saveDialog.DefaultExt = "png"
        $saveDialog.AddExtension = $true
        $saveDialog.FileName = "ContactSheet-{0}.png" -f (Get-Date -Format "yyyyMMdd-HHmmss")
        $saveDialog.InitialDirectory = [Environment]::GetFolderPath("MyDocuments")
        if ($saveDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            $saveDialog.Dispose()
            return
        }
        $OutputPath = $saveDialog.FileName
        $saveDialog.Dispose()
    }

    $OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
    if (-not $OutputPath.EndsWith(".png", [System.StringComparison]::OrdinalIgnoreCase)) {
        $OutputPath += ".png"
    }
    $sourcePaths = @($files | ForEach-Object { [System.IO.Path]::GetFullPath($_.FullName) })
    if ($sourcePaths -contains $OutputPath) {
        throw "เลือกชื่อไฟล์ผลลัพธ์ใหม่เพื่อเก็บภาพต้นฉบับไว้ · Choose a new output filename to protect the source images."
    }

    $readableFiles = New-Object "System.Collections.Generic.List[System.IO.FileInfo]"
    $unreadable = New-Object "System.Collections.Generic.List[string]"
    foreach ($file in $files) {
        $image = $null
        try {
            $image = [System.Drawing.Image]::FromFile($file.FullName)
            Set-ExifOrientation -Image $image
            [void]$readableFiles.Add($file)
        } catch {
            [void]$unreadable.Add($file.Name)
        } finally {
            if ($image) {
                $image.Dispose()
            }
        }
    }

    New-ContactSheet -Files $readableFiles.ToArray() -UnreadableFiles $unreadable.ToArray() -Destination $OutputPath
    if (-not $NoOpen) {
        $message = "สร้างแผ่นรวมภาพแล้ว · $($files.Count) ภาพ"
        if ($unreadable.Count -gt 0) {
            $message += "`nอ่านภาพไม่ได้ $($unreadable.Count) ไฟล์ (แสดงชื่อไว้ในแผ่นภาพ)"
        }
        [System.Windows.Forms.MessageBox]::Show(
            $message,
            "Photo Contact Sheet",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null
        Start-Process -FilePath $OutputPath
    }
} catch {
    if (-not $NoOpen) {
        [System.Windows.Forms.MessageBox]::Show(
            $_.Exception.Message,
            "ไม่สามารถสร้างแผ่นรวมภาพได้ · Photo Contact Sheet failed",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
    [Console]::Error.WriteLine("Photo Contact Sheet failed: {0}", $_.Exception.Message)
    exit 1
}
