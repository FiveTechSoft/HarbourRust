$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrfptcreate-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
Push-Location $work
try {
    & "$root/target/release/hbc.exe" "$PSScriptRoot/fpt_create_win.prg" "$work/fpt_create_win.exe" --target=windows
    if ($LASTEXITCODE -ne 0) { throw 'Compilacion memo_create fallida' }
    $lines = & "$work/fpt_create_win.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Ejecucion memo_create fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne '0 700 NUEVO 0') { throw "Resultado inesperado: $actual" }
    $dbf = [IO.File]::ReadAllBytes("$work/fpt_new.dbf")
    $fpt = [IO.File]::ReadAllBytes("$work/fpt_new.fpt")
    if ($dbf[0] -ne 245 -or $dbf[48] -ne 4 -or $fpt.Length -ne 1344 -or $fpt[3] -ne 21 -or $fpt[7] -ne 64 -or $fpt[515] -ne 1 -or $fpt[518] -ne 2 -or $fpt[519] -ne 188) { throw 'Formato FPT incorrecto' }
    if (Test-Path "$work/fpt_new.dbt") { throw 'DBT inesperado' }
    $before = (Get-FileHash "$work/fpt_new.dbf").Hash
    $beforeMemo = (Get-FileHash "$work/fpt_new.fpt").Hash
    $null = & "$work/fpt_create_win.exe"
    if ($LASTEXITCODE -eq 0) { throw 'Se permitio sobrescribir un memo existente' }
    if ((Get-FileHash "$work/fpt_new.dbf").Hash -ne $before -or (Get-FileHash "$work/fpt_new.fpt").Hash -ne $beforeMemo) { throw 'Se alteraron archivos existentes' }
    Write-Host 'OK fpt_create_win'
} finally { Pop-Location; Write-Host "Archivos: $work" }
