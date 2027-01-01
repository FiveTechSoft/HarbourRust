$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/event_forward.prg target/gui-native/event_forward.exe --target=windows -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Event forwarding compilation' }
    & ./target/release/hbc.exe tests/gui-native/classes_login.prg target/gui-native/classes_login.exe --target=windows --with=gui/classes.prg -Igui
    if ($LASTEXITCODE -ne 0) { throw 'Classes pilot compilation' }
    Write-Host 'Both compile-only probes passed. Run classes_login.exe manually to test GUI.'
} finally { Pop-Location }
