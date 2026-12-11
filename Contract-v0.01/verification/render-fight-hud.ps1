$projectRoot = Split-Path -Parent $PSScriptRoot
foreach ($captureName in @('fight-hud-render','fight-hud-resize')) {
    $logPath = Join-Path $PSScriptRoot ($captureName + '.log')
    $extra = '--resolution 1000x800 ' * [int]($captureName -eq 'fight-hud-resize')
    $arguments = '--path "' + $projectRoot + '" --log-file "' + $logPath + '" --quit-after 400 ' + $extra + '--script res://tests/fight_hud_capture.gd'
    $captureProcess = Start-Process -FilePath 'C:\Users\pwkmi\Desktop\Godot.exe' -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    $logText = Get-Content -LiteralPath $logPath -Raw
    Write-Output $logText
    if ($captureProcess.ExitCode -ne 0 -or $logText -match 'SCRIPT ERROR|ERROR:' -or $logText -notmatch 'PASS:') { throw ('HUD capture failed: ' + $captureName) }
    foreach ($imageName in @('fight','fight-rounds','fight-match-result')) {
        $sizeName = if ($captureName -eq 'fight-hud-resize') { 'resized' } else { 'full' }
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot ($imageName + '.png')) -Destination (Join-Path $PSScriptRoot ($imageName + '-' + $sizeName + '.png'))
    }
}
