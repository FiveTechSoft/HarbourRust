param([switch]$All)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }

    # First compile the actual application, so an unrelated probe cannot
    # obscure the next VMYSL diagnostic.
    & ./proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo -Output vmysl_hr.exe
    if ($LASTEXITCODE -ne 0) { throw 'VMYSL compilation' }
    Write-Host 'VMYSL compilation: OK'

    cargo test arg_evidence_merge_fix06f
    if ($LASTEXITCODE -ne 0) { throw 'Fix06f: object inference unit test' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/constructor_exact_fix06g.prg target/gui-native/constructor_exact_fix06g.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'Fix06g: exact factory constructor' }

    # Negative regression must fail only for the actual polymorphic call.
    # Capture expected stderr rather than printing a misleading red error.
    $ErrorActionPreference = 'Continue'
    $diagnostic = & ./target/release/hbc.exe tests/gui-native/constructor_polymorphic_reject_fix06g.prg target/gui-native/constructor_polymorphic_reject_fix06g.exe --target=windows -Igui --with=gui/classes.prg 2>&1
    $rc = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($rc -eq 0 -or ($diagnostic -join ' ') -notmatch 'overrides of message .*new.*declare incompatible representations') {
        $diagnostic | Out-Host
        throw 'Fix06g: expected incompatible polymorphic constructor diagnostic'
    }
    Write-Host 'Fix06g polymorphic rejection: OK (expected)'

    if ($All) {
        & ./tests/gui-native/run_fix06f.ps1 -All
        if ($LASTEXITCODE -ne 0) { throw 'Fix06f regression' }
    } else {
        & ./target/release/hbc.exe tests/gui-native/form_parent_fix06f.prg target/gui-native/form_parent_fix06f.exe --target=windows -Igui --with=gui/classes.prg
        if ($LASTEXITCODE -ne 0) { throw 'Fix06f: base and derived GUI parents' }
        & ./target/release/hbc.exe tests/gui-native/method_ownership_fix06e.prg target/gui-native/method_ownership_fix06e.exe --target=windows -Igui --with=gui/classes.prg --instrument --no-arena
        if ($LASTEXITCODE -ne 0) { throw 'Fix06e method string ownership regression' }
    }
    Write-Host 'All compile checks passed. Run constructor_exact_fix06g.exe, form_parent_fix06f.exe, method_ownership_fix06e.exe and vmysl_hr.exe.'
} catch {
    Write-Warning 'Compilation or a regression failed. Check whether VMYSL compilation: OK appeared before testing vmysl_hr.exe.'
    throw
} finally { Pop-Location }
