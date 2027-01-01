param([switch]$All)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    cargo test arg_evidence_merge_fix06f
    if ($LASTEXITCODE -ne 0) { throw 'Fix06f: object inference unit test' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/form_parent_fix06f.prg target/gui-native/form_parent_fix06f.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Fix06f: base and derived GUI parents' }
    if ($All) {
        & ./tests/gui-native/run_fix06e.ps1
        if ($LASTEXITCODE -ne 0) { throw 'Fix06e regression' }
    } else {
        # Fix06e's ownership probe still compiles with this compiler.
        & ./target/release/hbc.exe tests/gui-native/method_ownership_fix06e.prg target/gui-native/method_ownership_fix06e.exe --target=windows -Igui --with=gui/classes.prg --instrument --no-arena
        if ($LASTEXITCODE -ne 0) { throw 'Fix06e method string ownership regression' }
        & ./proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo -Output vmysl_hr.exe
        if ($LASTEXITCODE -ne 0) { throw 'VMYSL compilation' }
    }
    Write-Host 'Compile checks passed. Run form_parent_fix06f.exe, method_ownership_fix06e.exe, then vmysl_hr.exe.'
} catch {
    Write-Warning 'Compilation failed. Do not test an older vmysl_hr.exe as if it were the new build.'
    throw
} finally { Pop-Location }
