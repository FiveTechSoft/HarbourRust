# HarbourRust — integración incremental DBF
Base: respaldo HarbourRust_V0042.zip, SHA256 e783e014b76d9731bebb539e5d74f7d715c5e775966fc9b399dbd16e1989c9c1.
El nombre del respaldo no coincide con la revisión acumulada: trae B16B1/B2/B3 V0045 y los cambios posteriores de fileio/Android; NO aplicar de nuevo los ZIP B16B1 a B16B3. Informe Windows aportado: B15F-Windows-V0045-20261230-081903, 11/11, evidencia histórica, no nueva validación.

## Instalar por orden
1. HarbourRust_V0045_B16E_fix01_incremental.zip — SSE2 y medición.
2. HarbourRust_V0046_B16C_incremental.zip — driver default y metadatos de relaciones.
3. HarbourRust_V0047_B16B4_incremental.zip — OrdCreate y CreateTag.
4. HarbourRust_V0048_B16D_incremental.zip — estructura/exportación física.
5. HarbourRust_V0049_B16B6_incremental.zip — OrdSkipUnique.
6. HarbourRust_V0050_B16F_gate_incremental.zip — pruebas y evidencia.

Todos los ZIP llevan rutas originales, sin binarios de ejecución. Los ZIP que cambian C incluyen el blob Linux normalizado, recipe y relocations. No incluyen blob Windows anticuado ni los intermedios raw/o: regenerar en Windows antes de Cargo. Regeneración Windows y ejecución real quedan pendientes.

## PowerShell
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
$zips = @(
  'HarbourRust_V0045_B16E_fix01_incremental.zip',
  'HarbourRust_V0046_B16C_incremental.zip',
  'HarbourRust_V0047_B16B4_incremental.zip',
  'HarbourRust_V0048_B16D_incremental.zip',
  'HarbourRust_V0049_B16B6_incremental.zip',
  'HarbourRust_V0050_B16F_gate_incremental.zip'
)
foreach ($zip in $zips) {
    Expand-Archive -LiteralPath (Join-Path "$env:USERPROFILE\Downloads" $zip) -DestinationPath (Get-Location).Path -Force -ErrorAction Stop
}
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
$report = ".\tests\reports\B16F-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Error gate B16F' }
```

Si la versión Rust rechaza el chequeo de LF por long_running_const_eval, reproducir con `$env:RUSTFLAGS='-A long_running_const_eval'` temporal y ejecutar cargo build --release. No ocultar otros errores.
Opcional: suministrar --hbmk2 y --harbour según el gate para probar oracle y puente real; sin ellos los modos se marcan SKIP.

## Decisión de alcance y pendientes
- B16B4 parcial: forma OrdCreate de tres strings, índices nuevos NTX y tags CDX; no codeblock general ni 5º argumento ni OrdCondSet.
- B16B5 pendiente: eliminación de tag/OrdDestroy/DELETE TAG, último tag estructural, redefinición y recuperación a prueba de fallos. No eliminar/modificar bolsas reales hasta tener gates con imágenes antes/después.
- B16B6 parcial: OrdSkipUnique con signo dinámico y scopes/filtro existentes. Setter OrdDescend, custom y otras opciones permanecen pendientes.
- B16C parcial: default RDD, VIA, alias omitido, DbRelation/DbRSelect. DbCreate apertura dinámica, relaciones SCOPED y codeblocks con capturas generales, filtros avanzados pendientes.
- B16D parcial: extensiones HarbourRust de DBF 0x03 exclusive, no COPY TO Harbour, no APPEND FROM, memo o CSV. Snapshot físico conserva borrados, ignora orden/filtro, no sobrescribe destinos. Métodos de TDBFTable opt-in con -DHR_DBF_TRANSFER.
- B16E parcial: corrección del ensamblador, mediciones básicas. NetErr, concurrencia de escritores entre motores, grandes tablas, fallo de IO y CPU/RAM sin resolver.
- B16F gate funcional limitado, no certificación de Harbour ni Windows/Android/macOS reales. Aceptación del propietario pendiente.

## Preservación de funcionalidades
No se editan login, temas, web, Android ni programas de ejemplo originales. Se conservan importaciones Win32 añadidas en el respaldo. Las pruebas Linux no sustituyen UI/PE real. La compilación PE de classes_login, themes_v7 y webview_v6, ASM de Directory/Directory metadata, ejecución Linux fileio basic y generación Java Android pasaron sobre V0048 (antes de SkipUnique). La antigua demo login_controls.prg falla en la base con el fix SSE2 y también V0048, en Empty sobre Dyn; no se arregló en este bloque. No se presume autenticación, servidor web o APK probados.

## Evidencia final acumulada V0049 (Linux x86-64)
- Cargo release: 55.22 segundos, 9 avisos existentes. Verificación SHA del ASM y sus dependencias PASS.
- Gate B16F: 20 PASS, 0 FAIL, 2 SKIP (oracle real y puente real Harbour), con B15F incluida como un grupo de 13/13 subpruebas. Pruebas B16B1/B2/B3/B4/B6, B16C, B16D, B16E, B12C y mocks/ABI; 66/66 símbolos RDD.
- Inventario B16A repetido con compilador V0049: Linux 121/168 formas aceptadas (antes 102); Windows 112/168 (antes 103) sin regeneración de blob Win64; las dos formas USE históricamente aceptadas ahora se bloquean explícitamente hasta regenerar en Windows. No son ejecuciones ni porcentaje de cobertura. No hay declives históricos Linux. Evidencia JSON del inventario incluida.
- Los ZIP de producción se comprobaron por CRC y sobreposición ordenada byte por byte sobre los archivos de integración; el respaldo original permanece intacto. No se incluyen objetos temporales, ejecutables ni backups .orig. No se distribuye ASM Win64 viejo.
- En Windows se debe ejecutar el gate con regeneración previa. No se certifican puentes reales, login, servidor ni APK ejecutados.
