$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    cargo test all_gui_entrypoints_assemble
    if ($LASTEXITCODE -ne 0) { throw 'Internal PE assembler / prune' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    foreach ($p in @('event_forward','event_capture_fix03','event_capture_static_fix03')) {
        & ./target/release/hbc.exe "tests/gui-native/$p.prg" "target/gui-native/$p.exe" --target=windows -Igui
        if ($LASTEXITCODE -ne 0) { throw "Compilation: $p" }
    }
    foreach ($p in @('classes_login','classes_reveal_fix03')) {
        & ./target/release/hbc.exe "tests/gui-native/$p.prg" "target/gui-native/$p.exe" --target=windows --with=gui/classes.prg -Igui
        if ($LASTEXITCODE -ne 0) { throw "Compilation: $p" }
    }
    foreach ($p in @('event_capture_reject_fix03','event_capture_escape_reject_fix03')) {
        $ErrorActionPreference = 'Continue'
        $diagnostic = & ./target/release/hbc.exe "tests/gui-native/$p.prg" "target/gui-native/$p.exe" --target=windows -Igui 2>&1
        $rc = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($rc -eq 0 -or ($diagnostic -join ' ') -notmatch 'capture') {
            $diagnostic | Out-Host
            throw "Expected a capture diagnostic: $p"
        }
        Write-Host "Expected rejection: $p (OK)"
    }
    & ./proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo -Output vmysl_hr.exe
    if ($LASTEXITCODE -ne 0) { throw 'VMYSL compilation' }
    Write-Host 'Compile checks passed. Run event_capture_fix03.exe (automatic timer), event_capture_static_fix03.exe (manual), classes_reveal_fix03.exe, then vmysl_hr.exe.'
} finally { Pop-Location }
