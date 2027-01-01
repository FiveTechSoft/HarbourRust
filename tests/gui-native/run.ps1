param([switch]$Interactive,[switch]$ExperimentalClasses)
$ErrorActionPreference = "Stop"
Push-Location (Join-Path $PSScriptRoot "../..")
try {
    cargo test --bin hbc gui_native
    if ($LASTEXITCODE -ne 0) { throw "Fallo prueba Rust GUI" }
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw "Fallo build" }
    $hbc = Join-Path (Get-Location) "target/release/hbc.exe"
    $out = Join-Path (Get-Location) "target/gui-native"
    New-Item -ItemType Directory -Force $out | Out-Null
    foreach ($name in @("controls","controls_v2","controls_v3","dbgrid_dbf_v3","controls_v4","reccount_v5","com_gui","webview_v6","login_controls","activate","odbc_discovery","modal_stack","declarative")) {
        & $hbc "tests/gui-native/$name.prg" "$out/$name.exe" --target=windows
        if ($LASTEXITCODE -ne 0) { throw "Fallo compilacion $name" }
    }
    & ./proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo -Output "$out/vmysl_hr.exe"
    if ($LASTEXITCODE -ne 0) { throw "Fallo compilacion VMYSL declarativo" }
    & $hbc "tests/gui-native/dbcontrols_v4.prg" "$out/dbcontrols_v4.exe" --target=windows --with=gui/dbcontrols.prg
    if ($LASTEXITCODE -ne 0) { throw "Fallo compilacion DBControls V4" }
    & $hbc "tests/gui-native/reports_v5.prg" "$out/reports_v5.exe" --target=windows --with=gui/dbbrowse.prg
    if ($LASTEXITCODE -ne 0) { throw "Fallo compilacion Reportes V5" }
    $recResult = & "$out/reccount_v5.exe"
    if ($LASTEXITCODE -ne 0) { throw "Fallo RecCount V5" }
    $recResult | Write-Host
    if (($recResult -join "`n") -notmatch "Cerrado:\s+0\s+Abierto:\s+3\s+Cerrado:\s+0") { throw "Conteos RecCount PE64 inesperados" }
    if ($ExperimentalClasses) {
        & $hbc "tests/gui-native/classes.prg" "$out/classes.exe" --target=windows --with=gui/classes.prg -Igui
        if ($LASTEXITCODE -ne 0) { throw "Fallo adaptador experimental de clases" }
    }
    if ($Interactive) {
        & "$out/controls.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo controles" }
        & "$out/controls_v2.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo controles V2" }
        & "$out/controls_v3.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo controles V3" }
        & "$out/dbgrid_dbf_v3.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo DBGrid DBF V3" }
        & "$out/controls_v4.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo controles V4" }
        & "$out/dbcontrols_v4.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo DBControls V4" }
        & "$out/reports_v5.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo Reportes V5" }
        & "$out/com_gui.exe"
        if ($LASTEXITCODE -ne 0) { throw "Fallo COM + GUI" }
        if ($ExperimentalClasses) { & "$out/classes.exe" }
    } else { Write-Host "Binarios generados; falta probar ventanas con -Interactive" }
} finally { Pop-Location }
