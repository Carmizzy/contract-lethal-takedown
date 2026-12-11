$projectRoot = Split-Path -Parent $PSScriptRoot
foreach ($sizeName in @('full','resized')) {
    $logPath = Join-Path $PSScriptRoot ('controls-' + $sizeName + '.log')
    $extra = '--resolution 1000x800 ' * [int]($sizeName -eq 'resized')
    $arguments = '--path "' + $projectRoot + '" --log-file "' + $logPath + '" --quit-after 400 ' + $extra + '--script res://tests/controls_capture.gd'
    $captureProcess = Start-Process -FilePath 'C:\Users\pwkmi\Desktop\Godot.exe' -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    $logText = Get-Content -LiteralPath $logPath -Raw
    Write-Output $logText
    if ($captureProcess.ExitCode -ne 0 -or $logText -match 'SCRIPT ERROR|ERROR:' -or $logText -notmatch 'PASS:') { throw ('Controls capture failed: ' + $sizeName) }
}
