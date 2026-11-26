param(
    [Parameter(Mandatory = $true)][string]$Location,
    [Parameter(Mandatory = $true)][string]$OutputPath,
    [string]$Date
)
$ErrorActionPreference = 'Stop'
$base = 'https://uvdata.arpansa.gov.au/'
$sites = Invoke-RestMethod ($base + 'api/categoriesSites') -TimeoutSec 30
$matches = @($sites | Where-Object { $_.SiteEnabled -and ($_.SiteName.Trim() -eq $Location -or $_.SiteIdentifier -eq $Location) })
if ($matches.Count -ne 1) { throw "No unique station: $Location. Available: $(($sites | Where-Object SiteEnabled | ForEach-Object { $_.SiteName.Trim() }) -join ', ')" }
$site = $matches[0]
if (-not $Date) {
    $reading = & "$PSScriptRoot/get-measured-uv.ps1" -Location $site.SiteIdentifier | ConvertFrom-Json
    $Date = [datetime]::ParseExact($reading.localDate, 'd/M/yyyy', [Globalization.CultureInfo]::InvariantCulture).ToString('yyyy-MM-dd')
}
$dayDate = [datetime]::ParseExact($Date, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$lon = ([double]$site.SiteLongitude).ToString([Globalization.CultureInfo]::InvariantCulture)
$lat = ([double]$site.SiteLatitude).ToString([Globalization.CultureInfo]::InvariantCulture)
$url = "${base}api/uvlevel/?longitude=$lon&latitude=$lat&date=$Date"
$data = Invoke-RestMethod $url -TimeoutSec 30
$rows = @($data.GraphData)
if (-not $rows.Count -or -not $rows[0].PSObject.Properties['Measured'] -or -not $rows[0].PSObject.Properties['Forecast']) { throw 'Missing expected GraphData schema.' }
$points = @($rows | ForEach-Object {
    $time = [datetime]::ParseExact($_.Date, 'yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture)
    if ($time.Date -ne $dayDate.Date) { throw 'Graph date does not match requested date.' }
    [pscustomobject]@{ Time = $time; Measured = $_.Measured; Forecast = $_.Forecast }
} | Sort-Object Time)
$measured = @($points | Where-Object { $null -ne $_.Measured })
$forecast = @($points | Where-Object { $null -ne $_.Forecast })
if (-not $measured.Count -and -not $forecast.Count) { throw 'No usable chart values.' }
$values = @($points | ForEach-Object { if ($null -ne $_.Measured) { [double]$_.Measured }; if ($null -ne $_.Forecast) { [double]$_.Forecast } })
if (@($values | Where-Object { $_ -lt 0 -or [double]::IsNaN($_) -or [double]::IsInfinity($_) }).Count) { throw 'Invalid chart values.' }
$absolute = [IO.Path]::GetFullPath($OutputPath)
if ([IO.Path]::GetExtension($absolute) -ne '.png') { throw 'OutputPath must end in .png.' }
New-Item -ItemType Directory -Force ([IO.Path]::GetDirectoryName($absolute)) | Out-Null
$snapshot = [IO.Path]::ChangeExtension($absolute, '.json')
[ordered]@{ station = $site.SiteName.Trim(); date = $Date; fetchedUtc = [DateTimeOffset]::UtcNow.ToString('o'); source = $url; data = $data } | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $snapshot -Encoding utf8

Add-Type -AssemblyName System.Drawing
$bitmap = [Drawing.Bitmap]::new(1200, 660)
$g = [Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([Drawing.Color]::White)
$font = [Drawing.Font]::new('Segoe UI', 12)
$titleFont = [Drawing.Font]::new('Segoe UI', 22, [Drawing.FontStyle]::Bold)
$smallFont = [Drawing.Font]::new('Segoe UI', 10)
$ink = [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#203044'))
$grid = [Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#e3e8ef'), 1)
$blue = [Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#008ecc'), 2.8)
$purple = [Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#6747af'), 2.8)
$purple.DashStyle = [Drawing.Drawing2D.DashStyle]::Dash
$threshold = [Drawing.Pen]::new([Drawing.ColorTranslator]::FromHtml('#a77920'), 1)
$threshold.DashStyle = [Drawing.Drawing2D.DashStyle]::Dash
try {
    $g.DrawString("$($site.SiteName.Trim()) UV index - $($dayDate.ToString('d MMMM yyyy'))", $titleFont, $ink, 65, 22)
    $latest = if ($measured.Count) { 'Latest measurement: ' + $measured[-1].Time.ToString('HH:mm') + ' local time' } else { 'Measured series unavailable' }
    $g.DrawString($latest, $font, $ink, 68, 66)
    $g.DrawLine($blue, 68, 111, 115, 111); $g.DrawString('Measured', $font, $ink, 125, 98)
    $g.DrawLine($purple, 310, 111, 357, 111); $g.DrawString('Projected (clear sky)', $font, $ink, 367, 98)
    $left = 80; $top = 155; $width = 1040; $height = 365
    $startHour = [math]::Floor($points[0].Time.TimeOfDay.TotalHours)
    $endHour = [math]::Ceiling($points[-1].Time.TimeOfDay.TotalHours)
    $maxValue = ($values | Measure-Object -Maximum).Maximum
    $yMax = [math]::Max(4, [math]::Ceiling($maxValue + 0.5))
    function X($time) { [single]($left + ($time.TimeOfDay.TotalHours - $startHour) / ($endHour - $startHour) * $width) }
    function Y($value) { [single]($top + $height - $value / $yMax * $height) }
    for ($v = 0; $v -le $yMax; $v++) {
        $yy = Y $v; $g.DrawLine($grid, $left, $yy, ($left + $width), $yy)
        $g.DrawString([string]$v, $font, $ink, 45, ($yy - 10))
    }
    for ($hour = $startHour; $hour -le $endHour; $hour += 2) {
        $xx = X ($dayDate.AddHours($hour))
        $g.DrawLine($grid, $xx, $top, $xx, ($top + $height))
        $g.DrawString(('{0:00}:00' -f $hour), $font, $ink, ($xx - 22), ($top + $height + 12))
    }
    $g.DrawLine($threshold, $left, (Y 3), ($left + $width), (Y 3))
    $g.DrawString('UV 3', $smallFont, $ink, ($left + $width + 8), ((Y 3) - 9))
    foreach ($field in @('Forecast', 'Measured')) {
        $pen = if ($field -eq 'Measured') { $blue } else { $purple }
        $segment = [Collections.Generic.List[Drawing.PointF]]::new()
        $previous = $null
        foreach ($point in $points) {
            if ($null -eq $point.$field -or ($null -ne $previous -and ($point.Time - $previous.Time).TotalMinutes -gt 1.5)) {
                if ($segment.Count -ge 2) { $g.DrawLines($pen, $segment.ToArray()) }
                $segment.Clear(); $previous = $null
            }
            if ($null -eq $point.$field) { continue }
            $segment.Add([Drawing.PointF]::new((X $point.Time), (Y $point.$field)))
            $previous = $point
        }
        if ($segment.Count -ge 2) { $g.DrawLines($pen, $segment.ToArray()) }
    }
    $g.DrawString('UV index', $font, $ink, 12, 125)
    $g.DrawString('Local time', $font, $ink, 535, 560)
    $g.DrawString('UV observations courtesy of ARPANSA | uvdata.arpansa.gov.au', $smallFont, $ink, 80, 600)
    $g.DrawString('Projection assumes clear skies; actual UV varies with cloud cover. Missing measurements remain gaps.', $smallFont, $ink, 80, 624)
    $bitmap.Save($absolute, [Drawing.Imaging.ImageFormat]::Png)
} finally {
    $g.Dispose(); $bitmap.Dispose(); $font.Dispose(); $titleFont.Dispose(); $smallFont.Dispose()
    $ink.Dispose(); $grid.Dispose(); $blue.Dispose(); $purple.Dispose(); $threshold.Dispose()
}
[ordered]@{ png = $absolute; snapshot = $snapshot; station = $site.SiteName.Trim(); date = $Date; measuredPoints = $measured.Count; projectedPoints = $forecast.Count; source = $url } | ConvertTo-Json
