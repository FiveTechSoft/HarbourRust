$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    # Includes all previous captures, password and app compile-only probes.
    & ./tests/gui-native/run_fix03.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix03 regression' }
    & ./target/release/hbc.exe tests/gui-native/object_action_fix04.prg target/gui-native/object_action_fix04.exe --target=windows --with=gui/classes.prg -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Object ACTION: compilation' }
    Write-Host 'Compile checks passed. Run target/gui-native/object_action_fix04.exe and vmysl_hr.exe manually (valid/invalid, reveal, cancel, X, viewer).'
} finally { Pop-Location }
