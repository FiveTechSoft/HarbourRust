$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrmemo-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
Push-Location $work
try {
    $dbf = New-Object byte[] 77
    $dbf[0]=131; $dbf[4]=1; $dbf[8]=65; $dbf[10]=11
    [Text.Encoding]::ASCII.GetBytes('NOTE').CopyTo($dbf,32)
    $dbf[43]=77; $dbf[48]=10; $dbf[64]=13
    [Text.Encoding]::ASCII.GetBytes('          1').CopyTo($dbf,65)
    $dbf[76]=26
    [IO.File]::WriteAllBytes("$work/memo_win.dbf",$dbf)
    $dbt = New-Object byte[] 521
    $dbt[0]=2; $dbt[5]=2
    [Text.Encoding]::ASCII.GetBytes('INICIAL').CopyTo($dbt,512)
    $dbt[519]=26; $dbt[520]=26
    [IO.File]::WriteAllBytes("$work/memo_win.dbt",$dbt)
    & "$root/target/release/hbc.exe" "$PSScriptRoot/memo_win.prg" "$work/memo_win.exe" --target=windows
    if ($LASTEXITCODE -ne 0) { throw 'Compilacion memo fallida' }
    $lines = & "$work/memo_win.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Ejecucion memo fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne 'INICIAL NUEVO 700 NUEVO 700 0') { throw "Resultado inesperado: $actual" }
    Write-Host 'OK memo_win'
} finally { Pop-Location; Write-Host "Archivos: $work" }
