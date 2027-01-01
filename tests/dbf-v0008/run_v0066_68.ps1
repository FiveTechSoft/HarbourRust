param([string]$MingwBin = 'C:\mingw64\bin')
$ErrorActionPreference = 'Stop'
$oldPath = $env:Path
$oldCC = $env:HR_MINGW_CC
$oldOptimize = $env:PYTHONOPTIMIZE
Push-Location (Join-Path $PSScriptRoot '..\..')
try {
    $env:PYTHONOPTIMIZE = $null
    $env:HR_MINGW_CC = (Resolve-Path (Join-Path $MingwBin 'gcc.exe')).Path
    $env:Path = "$MingwBin;$env:Path"
    python .\tests\generate_windows_asm.py
    if ($LASTEXITCODE -ne 0) { throw 'Error ASM Windows' }
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
    $hbc = (Resolve-Path .\target\release\hbc.exe).Path
    foreach ($suite in 'check_v0066_68','check_v0064_regression','check_v0065_interop') {
        python -u ".\tests\dbf-v0008\$suite.py" --compiler $hbc --mingw-bin $MingwBin
        if ($LASTEXITCODE -ne 0) { throw "Error en $suite" }
    }
    Write-Host 'V0066-V0068 local PASS'
} finally {
    Pop-Location
    $env:Path = $oldPath
    $env:HR_MINGW_CC = $oldCC
    $env:PYTHONOPTIMIZE = $oldOptimize
}
