$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$hbc = Join-Path $root 'target/release/hbc.exe'
if (!(Test-Path $hbc)) { throw 'Falta cargo build --release' }
$work = Join-Path ([IO.Path]::GetTempPath()) ('hrdbf-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path "$work/tests/gui-native" -Force | Out-Null
Copy-Item "$root/tests/gui-native/products_v3.dbf","$root/tests/gui-native/products_edit_v4.dbf" "$work/tests/gui-native"
$failed = @()
Push-Location $work
try {
    foreach ($name in 'structure','invalid_rows','dbcreate','dbcreate_path','selectarea','metadata','areas_dyn','deleted_win','classes_table') {
        Write-Host "=== $name ==="
        try {
            $exe = Join-Path $work "$name.exe"
            $opts = @('--target=windows')
            if ($name -eq 'classes_table') {
                $opts += @('-DHR_DBF_ONLY',"-I$root/gui","--with=$root/gui/adoconnection.prg","--with=$root/gui/dbftable.prg")
            }
            & $hbc "$PSScriptRoot/$name.prg" $exe @opts
            if ($LASTEXITCODE -ne 0) { throw "Fallo al compilar $name" }
            if ($name -eq 'invalid_rows') {
                [IO.File]::WriteAllText("$work/guard.dbf",'KEEP')
                $p = Start-Process -FilePath $exe -WorkingDirectory $work -Wait -NoNewWindow -PassThru -RedirectStandardError "$work/error.txt"
                if ($p.ExitCode -eq 0 -or [IO.File]::ReadAllText("$work/guard.dbf") -cne 'KEEP' -or [IO.File]::ReadAllText("$work/error.txt") -notmatch 'dbCreate failed') { throw 'No se rechazo correctamente la estructura duplicada' }
            } else {
                $lines = & $exe
                if ($LASTEXITCODE -ne 0) { throw "Error al ejecutar $name" }
                $values = @($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                Write-Host ($values -join ' ')
                $ref = switch ($name) {
                    'dbcreate' { '4 0 4 1 ABC 12.00 12/26/26 .T.' }
                    'dbcreate_path' { '2 2 0 1 1' }
                    'selectarea' { '2 1 2 1 3' }
                    'classes_table' { '.T. .T. 3 2 PRODUCTO C 20 0 3 2 002 1 .T. .F. 1' }
                    'metadata' { (Get-Content "$PSScriptRoot/metadata.txt") -join ' ' }
                    default { (Get-Content "$PSScriptRoot/$name.expected.txt") -join ' ' }
                }
                if (($values -join ' ') -cne $ref) { throw "Se esperaba $ref" }
            }
            Write-Host "OK $name"
        } catch {
            $failed += $name
            Write-Warning $_.Exception.Message
        }
    }
} finally {
    Pop-Location
    Write-Host "Archivos de prueba en $work"
}
if ($failed.Count) { throw ("Revisar " + ($failed -join ', ')) }
Write-Host '9 pruebas DBF correctas'
