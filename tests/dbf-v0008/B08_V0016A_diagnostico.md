# V0016A + Fix01: diagnóstico del cruce con Harbour 3.0

Benjamín confirmó build PE64, creación nativa y Harbour de ambos formatos
y PASS native -> native. El lector Harbour de los índices nativos excedió
el timeout original de 30 segundos; no se conoce aún la operación causante.

Este incremento solo agrega dos pruebas. No toca el compilador, el motor,
el ASM generado ni la prueba de aceptación original. Produce ambos juegos
de índices en temporales con datos sintéticos y muestra sus encabezados,
expresiones y entradas. El lector nativo se prueba contra ambos juegos.
El lector Harbour se ejecuta en seis procesos independientes por productor
(tres órdenes NTX y tres TAG CDX); registra cada etapa, utiliza ErrorBlock
para convertir errores de Harbour a texto y sigue después de un fallo o
timeout. Un FAIL sigue siendo FAIL (exit 1), no se enmascara.

Validación local: sintaxis Python, lector independiente CDX y comparación
de sus entradas con NTX, sobre salida real del motor Linux; PASS
check_v0016a.py. El PRG del oráculo requiere Harbour 3.0 Windows para
validarse, no disponible aquí.

PowerShell (sobre V0016A + Fix01 ya compilada):
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0016A_diagnostico.zip" -DestinationPath (Get-Location).Path -Force
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
$env:HB_COMPILER = 'mingw64'
python -u .\tests\dbf-v0008\check_v0016a_diagnose.py --compiler $hbc --hbmk2 C:\hb30\bin\hbmk2.exe 2>&1 | Tee-Object -FilePath .\B08_diagnostico.txt
$env:HB_COMPILER = 'bcc'
```
Enviar B08_diagnostico.txt completo.
