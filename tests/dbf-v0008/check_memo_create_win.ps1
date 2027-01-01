$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrmemocreate-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
Push-Location $work
try {
    & "$root/target/release/hbc.exe" "$PSScriptRoot/memo_create_win.prg" "$work/memo_create_win.exe" --target=windows
    if ($LASTEXITCODE -ne 0) { throw 'Compilacion memo_create fallida' }
    $lines = & "$work/memo_create_win.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Ejecucion memo_create fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne '0 LITERAL 2 M 10 ABC 700 0') { throw "Resultado inesperado: $actual" }
    foreach ($stem in @('memo_literal','memo_dynamic')) {
        $dbf = [IO.File]::ReadAllBytes("$work/$stem.dbf")
        $dbt = [IO.File]::ReadAllBytes("$work/$stem.dbt")
        if ($dbf[0] -ne 131 -or $dbt.Length -lt 512) { throw 'Cabecera memo incorrecta' }
    }
    $before = (Get-FileHash "$work/memo_literal.dbf").Hash
    $beforeMemo = (Get-FileHash "$work/memo_literal.dbt").Hash
    $null = & "$work/memo_create_win.exe"
    if ($LASTEXITCODE -eq 0) { throw 'Se permitio sobrescribir un memo existente' }
    if ((Get-FileHash "$work/memo_literal.dbf").Hash -ne $before -or (Get-FileHash "$work/memo_literal.dbt").Hash -ne $beforeMemo) { throw 'Se alteraron archivos existentes' }
    Write-Host 'OK memo_create_win'
} finally { Pop-Location; Write-Host "Archivos: $work" }
