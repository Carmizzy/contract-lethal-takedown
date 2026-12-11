# Offline rebuild from the vendored Natural Earth land geometry.
$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'assets\ui\ne_110m_land.geojson'
$outputPath = Join-Path $projectRoot 'assets\ui\world-map.svg'
$landData = Get-Content -LiteralPath $sourcePath -Raw | ConvertFrom-Json
$svg = [System.Text.StringBuilder]::new()
[void]$svg.AppendLine('<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="600" viewBox="0 0 1200 600">')
[void]$svg.AppendLine('<defs><clipPath id="extent"><rect width="1200" height="600"/></clipPath></defs><g clip-path="url(#extent)" fill="white" fill-rule="evenodd">')
$culture = [System.Globalization.CultureInfo]::InvariantCulture
$polygonCount = 0
foreach ($feature in $landData.features) {
    $geometry = $feature.geometry
    $polygons = @()
    if ($geometry.type -eq 'Polygon') { $polygons += ,$geometry.coordinates }
    elseif ($geometry.type -eq 'MultiPolygon') { $polygons = $geometry.coordinates }
    else { throw ('Unsupported geometry: ' + $geometry.type) }
    foreach ($polygon in $polygons) {
        $northmost = ($polygon[0] | ForEach-Object { $_[1] } | Measure-Object -Maximum).Maximum
        if ($northmost -lt -60) { continue }
        [void]$svg.Append('<path d="')
        foreach ($ring in $polygon) {
            $first = $true
            foreach ($coordinate in $ring) {
                $mapX = ([double]$coordinate[0] + 180) / 360 * 1200
                $mapY = (85 - [double]$coordinate[1]) / 145 * 600
                $command = if ($first) { 'M' } else { 'L' }
                [void]$svg.Append($command + $mapX.ToString('0.00',$culture) + ',' + $mapY.ToString('0.00',$culture) + ' ')
                $first = $false
            }
            [void]$svg.Append('Z ')
        }
        [void]$svg.AppendLine('"/>')
        $polygonCount++
    }
}
[void]$svg.AppendLine('</g></svg>')
[System.IO.File]::WriteAllText($outputPath,$svg.ToString(),[System.Text.UTF8Encoding]::new($false))
Write-Output ('Built world map: ' + $polygonCount + ' coastline polygons; ' + $outputPath)
