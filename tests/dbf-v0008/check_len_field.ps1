$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrlen-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
Push-Location $work
try {
    & "$root/target/release/hbc.exe" "$PSScriptRoot/len_field.prg" "$work/len_field.exe" --target=windows
    if ($LASTEXITCODE -ne 0) { throw 'Compilacion len_field fallida' }
    $lines = & "$work/len_field.exe"
    if ($LASTEXITCODE -ne 0) { throw 'Ejecucion len_field fallida' }
    $actual = (@($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ' ')
    if ($actual -cne '2 4 0 .T. .T.') { throw "Resultado inesperado: $actual" }
    Write-Host 'OK len_field'
} finally { Pop-Location; Write-Host "Archivos: $work" }
