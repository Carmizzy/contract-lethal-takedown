$projectRoot = Split-Path -Parent $PSScriptRoot
function Run-StageRender([string]$name, [string]$extra) {
    $logPath = Join-Path $PSScriptRoot ($name + '.log')
    $arguments = '--path "' + $projectRoot + '" --log-file "' + $logPath + '" ' + $extra
    $process = Start-Process -FilePath 'C:\Users\pwkmi\Desktop\Godot.exe' -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    $logText = Get-Content -LiteralPath $logPath -Raw
    Write-Output $logText
    if ($process.ExitCode -ne 0 -or $logText -match 'SCRIPT ERROR|ERROR:') { throw ('Stage render failed: ' + $name) }
}
Run-StageRender 'stage-import' '--headless --editor --quit'
Run-StageRender 'character-updated' '-- --capture=character'
Run-StageRender 'bot-render' '-- --capture=bot'
Run-StageRender 'stage-render' '-- --capture=stage'
Run-StageRender 'stage-locked-render' '-- --capture=stage_notice'
Run-StageRender 'motel-fight-render' '-- --capture=fight'
Run-StageRender 'stage-resize-render' '--resolution 1000x800 -- --capture=stage'
Run-StageRender 'stage-resize-test' '--resolution 1000x800 --script res://tests/character_resize_test.gd'
