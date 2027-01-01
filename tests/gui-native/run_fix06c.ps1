$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/method_transfer_fix06c.prg target/gui-native/method_transfer_fix06c.exe --target=windows -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Method object and typed computed arguments regression' }
    & ./tests/gui-native/run_fix06b.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix06b regression' }
    Write-Host 'Run method_transfer_fix06c.exe (PASS), method_string_fix06b.exe (PASS), form_inherit_fix06.exe (PASS), then vmysl_hr.exe.'
} finally { Pop-Location }
