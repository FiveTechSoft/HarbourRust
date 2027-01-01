$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/control_args_fix06d.prg target/gui-native/control_args_fix06d.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Control method argument regression' }
    & ./tests/gui-native/run_fix06c.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix06c regression' }
    Write-Host 'Run control_args_fix06d.exe (PASS), method_transfer_fix06c.exe (PASS), method_string_fix06b.exe (PASS), form_inherit_fix06.exe (PASS), then vmysl_hr.exe.'
} finally { Pop-Location }
