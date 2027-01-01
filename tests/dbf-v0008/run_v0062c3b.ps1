$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..\..')
try {
    $bin = 'C:\mingw64\bin'
    $env:HR_MINGW_CC = Join-Path $bin 'gcc.exe'
    $env:Path = "$bin;$env:Path"
    python .\tests\generate_windows_asm.py
    if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
    $hbc = (Resolve-Path .\target\release\hbc.exe).Path
    foreach ($test in 'check_v0062c3b_win','check_v0062c2_win','check_v0062c1_win','check_v0062b2b_win','check_v0062a_codepage') {
        python -u ".\tests\dbf-v0008\$test.py" --compiler $hbc --mingw-bin $bin
        if ($LASTEXITCODE -ne 0) { throw "Error en $test" }
    }
    Write-Host 'V0062C3B + C2 + C1 + B2B + A PASS'
} finally {
    Pop-Location
}
