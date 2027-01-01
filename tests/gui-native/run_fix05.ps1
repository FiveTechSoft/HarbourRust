$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    & ./tests/gui-native/run_fix04b.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix04b regression' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/session_fix05.prg target/gui-native/session_fix05.exe --target=windows -Igui --with=gui/classes.prg --with=gui/session_controls.prg
    if ($LASTEXITCODE -ne 0) { throw 'Session probe compilation' }
    & ./proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo -Output vmysl_hr.exe
    if ($LASTEXITCODE -ne 0) { throw 'VMYSL compilation' }
    # Remove only unedited copies from the previously delivered pilot.
    # A changed file is left alone and reported.
    $obsolete = @{
        'proyectos/VMYSL_HarbourRust/menu_obj.prg' = 'D9BE29B60AD4674D55D15A1E0184BFB9FA9F665FC0EA1DE13E1B640618F9C24A'
        'proyectos/VMYSL_HarbourRust/conexion_obj.prg' = '6299A7AF80591F3A380EDD6095ECBE156AD12655F3CABBC6329EF89E8327CA5F'
        'proyectos/VMYSL_HarbourRust/session_obj.prg' = 'D87DCCB3F886F831BE623C77548F841E0BDEB040EF08C88731ECA3A1E353305E'
        'proyectos/VMYSL_HarbourRust/vmysl_objects.prg' = '90DAF95A6F859937A310047088DE6C45F8956F9014ABC7521B647560CA9B3BC6'
        'tests/gui-native/session_objects_fix05.prg' = '169AF8D806CD90C6FFF32D43DF8AC0F53B13D89B0F2AECC1532665FCCAD6BC73'
    }
    foreach ($p in $obsolete.Keys) {
        if (Test-Path -LiteralPath $p -PathType Leaf) {
            if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -eq $obsolete[$p]) {
                Remove-Item -LiteralPath $p
            } else {
                Write-Warning "Pilot file modified; not removed: $p"
            }
        }
    }
    Write-Host 'Compile checks passed. Run session_fix05.exe first (PASS dialog), then vmysl_hr.exe.'
} finally { Pop-Location }
