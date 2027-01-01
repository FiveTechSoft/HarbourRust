$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/method_ownership_fix06e.prg target/gui-native/method_ownership_fix06e.exe --target=windows -Igui --with=gui/classes.prg --instrument --no-arena
    if ($LASTEXITCODE -ne 0) { throw 'Fix06e method string ownership regression' }
    & ./tests/gui-native/run_fix06d.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix06d regression' }
    Write-Host 'All compile checks passed. Run .\target\gui-native\method_ownership_fix06e.exe (PASS Fix06e), then .\vmysl_hr.exe.'
} catch {
    Write-Warning 'Compilation failed. Do not test an older vmysl_hr.exe as if it were the new build.'
    throw
} finally { Pop-Location }
