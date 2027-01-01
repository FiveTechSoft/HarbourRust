$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Compiler build failed' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/classes_login.prg target/gui-native/classes_login.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Existing login regression compile failed' }
    & ./target/release/hbc.exe tests/hybrid-h01/login.prg target/gui-native/hybrid_h01.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'H01 compile failed' }
    Write-Host 'Run hybrid_h01.exe manually: cancel, close, or submit three invalid attempts.'
} finally { Pop-Location }
