$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '../..')
try {
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    New-Item -ItemType Directory -Force target/gui-native | Out-Null
    & ./target/release/hbc.exe tests/gui-native/form_inherit_fix06.prg target/gui-native/form_inherit_fix06.exe --target=windows -Igui --with=gui/classes.prg
    if ($LASTEXITCODE -ne 0) { throw 'HarbourBuilder form inheritance compilation' }
    & ./tests/gui-native/run_fix05.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Fix05a regression' }
    # Remove only the exact old session source after all compilation succeeds.
    $legacy = 'proyectos/VMYSL_HarbourRust/session.prg'
    if (Test-Path -LiteralPath $legacy -PathType Leaf) {
        if ((Get-FileHash -LiteralPath $legacy -Algorithm SHA256).Hash -eq 'D87DCCB3F886F831BE623C77548F841E0BDEB040EF08C88731ECA3A1E353305E') {
            Remove-Item -LiteralPath $legacy
        } else {
            Write-Warning 'Modified session.prg was not removed; it is no longer included by VMYSL.'
        }
    }
    Write-Host 'Compile checks passed. Run form_inherit_fix06.exe (PASS dialog), then vmysl_hr.exe.'
} finally { Pop-Location }
