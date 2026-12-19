param(
  [Parameter(Mandatory = $true)][string]$Root,
  [Parameter(Mandatory = $true)][string]$OutDir,
  [int]$Cols = 5,
  [int]$Rows = 4,
  [int]$CellW = 250,
  [int]$CellH = 250
)

Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$exts = @('.jpg', '.jpeg', '.png', '.bmp', '.gif')
$rootFull = (Resolve-Path $Root).Path
$files = Get-ChildItem -Path $rootFull -Recurse -File |
  Where-Object { $exts -contains $_.Extension.ToLower() } |
  Sort-Object FullName

$groups = $files | Group-Object DirectoryName
$perSheet = $Cols * $Rows
$font = New-Object System.Drawing.Font("Arial", 11)
$brush = [System.Drawing.Brushes]::White

foreach ($group in $groups) {
  $rel = $group.Name.Substring($rootFull.Length).TrimStart('\', '/')
  if (-not $rel) { $rel = 'root' }
  $safe = $rel -replace '[\\/:*?"<>| ]', '_'
  $list = @($group.Group | Sort-Object Name)

  for ($start = 0; $start -lt $list.Count; $start += $perSheet) {
    $page = [int]($start / $perSheet) + 1
    $end = [Math]::Min($start + $perSheet - 1, $list.Count - 1)
    $slice = @($list[$start..$end])
    $rowsUsed = [Math]::Ceiling($slice.Count / $Cols)
    if ($rowsUsed -lt 1) { $rowsUsed = 1 }

    $bmp = New-Object System.Drawing.Bitmap ($Cols * $CellW), ([int]$rowsUsed * $CellH)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::FromArgb(30, 30, 30))
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

    for ($i = 0; $i -lt $slice.Count; $i++) {
      $file = $slice[$i]
      $col = $i % $Cols
      $row = [Math]::Floor($i / $Cols)
      $x = $col * $CellW
      $y = $row * $CellH
      try {
        $img = [System.Drawing.Image]::FromFile($file.FullName)
        $maxW = $CellW - 10
        $maxH = $CellH - 26
        $scale = [Math]::Min($maxW / $img.Width, $maxH / $img.Height)
        $w = [int]($img.Width * $scale)
        $h = [int]($img.Height * $scale)
        $px = $x + [int](($CellW - $w) / 2)
        $py = $y + [int](($maxH - $h) / 2)
        $g.DrawImage($img, $px, $py, $w, $h)
        $img.Dispose()
      } catch {
        $g.DrawString('cannot read', $font, $brush, $x + 4, $y + 20)
      }
      $idx = $start + $i + 1
      $label = '{0:D3} {1}' -f $idx, $file.Name
      if ($label.Length -gt 28) { $label = $label.Substring(0, 28) }
      $g.DrawString($label, $font, $brush, $x + 4, $y + $CellH - 22)
    }

    $g.Dispose()
    $out = Join-Path $OutDir ('{0}_{1}.jpg' -f $safe, $page)
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $bmp.Dispose()
    Write-Output $out
  }
}
Write-Output ('Folders: {0}, images: {1}' -f $groups.Count, $files.Count)
