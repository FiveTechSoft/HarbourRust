param([switch]$All)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    # The actual app is first, including every module in its project manifest.
    & ./proyectos/VMYSL_HarbourRust/build.ps1
    cargo test gui_native
    if ($LASTEXITCODE -ne 0) { throw 'Fix07 GUI Rust tests' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/form_components_fix07.prg target/gui-native/form_components_fix07.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Fix07 components and direct Self ACTION' }
    & ./target/release/hbc.exe tests/gui-native/ado_owner_fix07.prg target/gui-native/ado_owner_fix07.exe --target=windows -Igui --with=gui/adoconnection.prg
    if ($LASTEXITCODE -ne 0) { throw 'Fix07 ADO ownership' }
    if ($All) { & ./tests/gui-native/run_fix06g.ps1 -All }
    Write-Host 'Compilation checks passed. Run both Fix07 probes (PASS dialogs) and then vmysl_hr.exe.'
} catch {
    Write-Warning 'Review the above diagnostic; do not test a stale executable.'
    throw
} finally { Pop-Location }
