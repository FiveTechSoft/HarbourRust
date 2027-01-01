$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrfpt-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
Push-Location $work
try {
    $dbf = New-Object byte[] 76
    $dbf[0]=245; $dbf[4]=2; $dbf[8]=65; $dbf[10]=5
    [Text.Encoding]::ASCII.GetBytes('NOTE').CopyTo($dbf,32)
    $dbf[43]=77; $dbf[48]=4; $dbf[64]=13
    $dbf[65]=32; $dbf[66]=8; $dbf[70]=32; $dbf[75]=26
    $fpt = New-Object byte[] 527
    $fpt[3]=9; $fpt[7]=64; $fpt[515]=1; $fpt[519]=7
    [Text.Encoding]::ASCII.GetBytes('INICIAL').CopyTo($fpt,520)
    [IO.File]::WriteAllBytes("$work/fpt_win.dbf",$dbf)
    [IO.File]::WriteAllBytes("$work/fpt_win.fpt",$fpt)
    foreach ($name in @('fpt_win','fpt_write_win')) {
        & "$root/target/release/hbc.exe" "$PSScriptRoot/$name.prg" "$work/$name.exe" --target=windows
        if ($LASTEXITCODE -ne 0) { throw "Compilacion fallida: $name" }
    }
    $lines = & "$work/fpt_win.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Lectura FPT fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne 'INICIAL 7 0 INICIAL') { throw "Resultado inesperado: $actual" }
    $lines = & "$work/fpt_write_win.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Escritura FPT fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne 'INICIAL NUEVO 700 NUEVO 700 0') { throw "Resultado inesperado: $actual" }
    $written = [IO.File]::ReadAllBytes("$work/fpt_win.fpt")
    if ($written.Length -ne 1408 -or $written[3] -ne 22 -or $written[579] -ne 1 -or $written[583] -ne 5) { throw 'Formato FPT incorrecto' }
    [IO.File]::WriteAllBytes("$work/fpt_win.dbf",$dbf)
    $fpt[519]=255
    [IO.File]::WriteAllBytes("$work/fpt_win.fpt",$fpt)
    Write-Host 'Rechazo intencional de FPT truncado:'
    $null = & "$work/fpt_win.exe"
    if ($LASTEXITCODE -eq 0) { throw 'Se acepto FPT truncado' }
    Remove-Item "$work/fpt_win.fpt"
    Write-Host 'Rechazo intencional de FPT ausente:'
    $null = & "$work/fpt_win.exe"
    if ($LASTEXITCODE -eq 0) { throw 'Se acepto FPT ausente' }
    Write-Host 'OK fpt_win'
} finally { Pop-Location; Write-Host "Archivos: $work" }
