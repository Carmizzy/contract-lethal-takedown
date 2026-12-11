param([string[]]$Tests = @('menu_flow_test','input_test','controller_bindings_test','character_select_test','character_ui_test','character_integration_test','bot_stage_flow_test','stage_integration_test','motel_fight_test','bot_defense_test','round_match_test','meter_rules_test','combo_breaker_test','parry_button_test','pixel_animation_test','hurt_animation_test','irwin_commands_test','irwin_fighter_test','irwin_interactions_test','irwin_fluidity_test','irwin_projectile_cancel_test','irwin_physics_test','integration_test','quit_test'))
$projectRoot = Split-Path -Parent $PSScriptRoot
foreach ($testName in $Tests) {
    $logPath = Join-Path $PSScriptRoot ($testName + '.log')
    $arguments = '--headless --path "' + $projectRoot + '" --log-file "' + $logPath + '" --quit-after 2000 --script res://tests/' + $testName + '.gd'
    $testProcess = Start-Process -FilePath 'C:\Users\pwkmi\Desktop\Godot.exe' -ArgumentList $arguments -WindowStyle Hidden -PassThru -Wait
    $logText = Get-Content -LiteralPath $logPath -Raw
    Write-Output $logText
    if ($testProcess.ExitCode -ne 0 -or $logText -match 'SCRIPT ERROR|ERROR:|FAIL:' -or $logText -notmatch 'PASS:') { throw ('Test failed: ' + $testName) }
}



