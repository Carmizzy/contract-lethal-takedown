$projectRoot = Split-Path -Parent $PSScriptRoot
function Run-GodotCheck([string]$name, [string]$extra) {
    $logPath = Join-Path $PSScriptRoot ($name + '.log')
    $arguments = '--path "' + $projectRoot + '" --log-file "' + $logPath + '" ' + $extra
    $process = Start-Process -FilePath 'C:\Users\pwkmi\Desktop\Godot.exe' -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    $logText = Get-Content -LiteralPath $logPath -Raw
    Write-Output $logText
    if ($process.ExitCode -ne 0 -or $logText -match 'SCRIPT ERROR|ERROR:') { throw ('Godot check failed: ' + $name) }
}
Run-GodotCheck 'irwin-import' '--headless --editor --quit'
Run-GodotCheck 'character-render' '-- --capture=character'
Run-GodotCheck 'character-notice-render' '-- --capture=character_notice'
Run-GodotCheck 'irwin-pose-render' '--script res://tests/fighter_capture.gd'
Run-GodotCheck 'character-resize-render' '--resolution 1000x800 -- --capture=character'
Run-GodotCheck 'character-resize-test' '--resolution 1000x800 --script res://tests/character_resize_test.gd'
