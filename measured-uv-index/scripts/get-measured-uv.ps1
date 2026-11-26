param(
    [Parameter(Mandatory = $true)]
    [string]$Location
)

$ErrorActionPreference = 'Stop'
$source = 'https://uvdata.arpansa.gov.au/xml/uvvalues.xml'
$response = Invoke-WebRequest -Uri $source -UseBasicParsing -TimeoutSec 30
[xml]$feed = $response.Content.TrimStart([char]0xFEFF)
$station = @($feed.stations.location | Where-Object { $_.id -eq $Location -or $_.name -eq $Location })
if ($station.Count -ne 1) {
    throw "No unique station for '$Location'. Available stations: $(($feed.stations.location | ForEach-Object { $_.id }) -join ', ')"
}
$station = $station[0]
$value = 0.0
$numeric = [double]::TryParse([string]$station.index, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$value)
$validValue = $numeric -and -not [double]::IsNaN($value) -and -not [double]::IsInfinity($value) -and $value -ge 0
$observed = [DateTimeOffset]::ParseExact([string]$station.utcdatetime, 'yyyy/MM/dd HH:mm', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal)
$fetched = [DateTimeOffset]::UtcNow
$age = ($fetched - $observed).TotalMinutes
$category = $null
if ($validValue) {
    $category = if ($value -lt 3) { 'Low' } elseif ($value -lt 6) { 'Moderate' } elseif ($value -lt 8) { 'High' } elseif ($value -lt 11) { 'Very high' } else { 'Extreme' }
}
[ordered]@{
    station = [string]$station.id
    index = if ($validValue) { $value } else { $null }
    category = $category
    localTime = [string]$station.time
    localDate = [string]$station.date
    observedUtc = $observed.ToUniversalTime().ToString('o')
    fetchedUtc = $fetched.ToString('o')
    ageMinutes = [math]::Round($age, 1)
    status = [string]$station.status
    suitableForCurrentClaim = ($validValue -and $station.status -eq 'ok' -and $age -ge -2 -and $age -le 10)
    source = $source
} | ConvertTo-Json
