param(
    [string]$MingwBin = 'C:\mingw64\bin',
    [string]$Harbour = '',
    [string]$VfpDir = ''
)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..\..')
try {
    $env:HR_MINGW_CC = (Resolve-Path (Join-Path $MingwBin 'gcc.exe')).Path
    $env:Path = "$MingwBin;$env:Path"
    python .\tests\generate_windows_asm.py
    if ($LASTEXITCODE -ne 0) { throw 'Error ASM Windows' }
    cargo build --release
    if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
    $hbc = (Resolve-Path .\target\release\hbc.exe).Path
    python -u .\tests\dbf-v0008\check_v0064_regression.py --compiler $hbc --mingw-bin $MingwBin
    if ($LASTEXITCODE -ne 0) { throw 'Error V0064' }
    $extra = @()
    if ($Harbour) { $extra += @('--harbour', $Harbour) }
    if ($VfpDir) { $extra += @('--vfp-dir', $VfpDir) }
    python -u .\tests\dbf-v0008\check_v0065_interop.py --compiler $hbc --mingw-bin $MingwBin @extra
    if ($LASTEXITCODE -ne 0) { throw 'Error V0065' }
} finally {
    Pop-Location
}
