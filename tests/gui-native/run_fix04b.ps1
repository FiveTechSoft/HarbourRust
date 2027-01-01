$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo test block_frame_reserves_owned_dyn_comparison_scratch
    if ($LASTEXITCODE -ne 0) { throw 'Codeblock frame regression' }
    & ./tests/gui-native/run_fix04.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix04 regression' }
    & ./target/release/hbc.exe tests/gui-native/object_action_frame_fix04b.prg target/gui-native/object_action_frame_fix04b.exe --target=windows --with=gui/classes.prg -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Automatic object comparison probe compilation' }
    Write-Host 'Compile checks passed. The automated probe must show PASS Fix04b.'
    Write-Host 'Run .\target\gui-native\object_action_frame_fix04b.exe and then .\vmysl_hr.exe'
} finally { Pop-Location }
