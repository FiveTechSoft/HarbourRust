$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/method_string_fix06b.prg target/gui-native/method_string_fix06b.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Method string inference regression' }
    & ./tests/gui-native/run_fix06.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix06a regression' }
    Write-Host 'Run method_string_fix06b.exe (PASS), form_inherit_fix06.exe (PASS), and then vmysl_hr.exe.'
} finally { Pop-Location }
