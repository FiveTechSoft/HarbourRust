# V0036 acumulado — B14D6 diagnóstico 01

El respaldo subido como V0033 incluye B14D6, B14D7, B14D8 y Android Login.
No aplicar nuevamente V0034–V0036 sobre este respaldo: la copia actual
incluye además el cambio de TLogin que rechaza modos no soportados.

## Estado informado por Benjamín
- Compilación release Windows: correcta, 9 warnings.
- B14D7: PASS real.
- B14D8: PASS real en modo normal (0.038 s) y combinado (0.036 s).
- B14D6: el proceso termina antes de mostrar el editor; el gate original
  no registra su código de salida ni sus mensajes. No hay causa confirmada.

## Alcance
No modifica semántica de producción, runtime, ABI, ni Android.
El flag de diagnóstico agrega marcas en los métodos existentes
OnViewDblClick y PromptViewCell de TDataSource. El driver conserva
la validación original del DBF temporal y agrega código de salida
(decimal/hex), stdout y stderr al fallar.
El segundo modo prueba únicamente el mismo editor a través de un
botón de la fixture. No es una aprobación de B14D6.
No usar estas trazas en aplicaciones reales.

## Comandos Windows (PowerShell)
```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0036_B14D6_diagnostico01.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Compilacion' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b14d6_datasource_dblclick.py --compiler $hbc --mingw-bin C:\mingw64\bin --trace
python -u .\tests\dbf-v0008\check_b14d6_datasource_dblclick.py --compiler $hbc --mingw-bin C:\mingw64\bin --trace --probe-direct
```
Ejecutar ambas pruebas incluso si la primera falla. Compartir las dos salidas.
Si ambas fallan en la misma marca, investigar el editor compartido.
Si el editor directo pasa pero doble clic falla, investigar la entrega del
evento, selección y coordenadas en el runtime/compilador.
El resultado correcto final sigue requiriendo el gate original sin trazas.

## Verificación local
Mock GUI completo en Linux: PASS. Compilación PE64 de la prueba
original, con trazas y con prueba directa: PASS. Windows real pendiente.
