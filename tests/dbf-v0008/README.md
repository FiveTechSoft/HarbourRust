# V0008 bloque 01A — FieldPos
Expone el buscador de campos ya existente en el runtime nativo, sin cambiar ABI ni blobs. Devuelve 0 sin área o sin coincidencia; comparación insensible a mayúsculas. Acepta cadenas tipadas; el adaptador externo --harbour-rdd no está incluido.

Desde la raíz, PowerShell:

```powershell
cargo build --release
.\target\release\hbc.exe .\tests\dbf-v0008\fieldpos.prg fieldpos_v8.exe
if ($LASTEXITCODE -eq 0) { .\fieldpos_v8.exe }
```
Ejecutar en un directorio de pruebas sin un archivo previo v0008_fieldpos.dbf (la prueba crea ese archivo). Resultados esperados: 0, 1, 2, 0, 0, en líneas separadas. No se ha compilado ni ejecutado aquí: Cargo no está instalado. Este incremento no completa el bloque 01.
