$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/classes_login.prg target/gui-native/classes_login.exe --target=windows --with=gui/classes.prg -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Compilacion piloto de clases' }
    & ./target/gui-native/classes_login.exe
    if ($LASTEXITCODE -ne 0) { throw 'Ejecucion piloto de clases' }
} finally { Pop-Location }
