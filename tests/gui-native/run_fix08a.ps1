$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    & ./proyectos/VMYSL_HarbourRust/build.ps1
    cargo test gui_native
    if ($LASTEXITCODE -ne 0) { throw 'Fix08a GUI assembly' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/ado_fields_fix08a.prg target/gui-native/ado_fields_fix08a.exe --target=windows
    if ($LASTEXITCODE -ne 0) { throw 'Fix08a ADO field cache probe' }
    Write-Host 'Compile checks passed. Run ado_fields_fix08a.exe (PASS), then vmysl_hr.exe.'
} catch {
    Write-Warning 'Do not test an older executable after a failed compilation.'
    throw
} finally { Pop-Location }
