# HarbourRust V0008 · B01C2 y B02B · candidato para pruebas

Aplicar sobre V0007 con B01A, B01B, B01B_fix01, B01C1 y B02A en ese orden. Respaldar cambios locales antes de combinar los archivos. Se conservan las rutas de la raíz. El ZIP contiene fuentes y pruebas.

## Comprobación en Windows x64

Desde PowerShell en la raíz del proyecto

```powershell
cargo build --release
if ($LASTEXITCODE -eq 0) {
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\dbf-v0008\gate.ps1
}
```

El script trabaja con copias de los DBF y guarda los resultados en una carpeta temporal nueva que muestra al final. Ejecuta nueve casos, entre ellos las regresiones B01B, B01C1 y B02A. FieldPos se comprueba en varios casos. La prueba antigua fieldpos.prg sigue usando dbCreate literal. La prueba gráfica es manual y sus comandos están en classes.md.

**Precaución.** Si ejecutas los PRG fuera del script, dbCreate reemplaza el archivo indicado. Usa una carpeta vacía. Una escritura interrumpida podría dejar un archivo parcial.

## Estructuras

structure.prg construye aStruct mediante AAdd, usa un ancho variable, crea, escribe, reabre y reutiliza la estructura ampliada. El resultado esperado sin relleno es 3, 3, 3, NOMBRE, 60, 2, 1, ABC, CAFE, 12.00, 5, D, L. invalid_rows.prg debe fallar antes de truncar guard.dbf.

- dbCreate(cFile, aStruct) como sentencia de dos argumentos. Nombre literal o variable de cadena tipada. Estructura local inicializada con filas o con {} y AAdd. Los nombres y tipos de las filas son cadenas literales. Anchos y decimales son enteros evaluados al formar cada fila. No se cubren filas arbitrarias recibidas desde objetos, variables de texto en las celdas ni matrices Dyn generales.
- El compilador usa celdas con texto prestado de duración estática y la liberación habitual de los arrays anidados. El motor comprueba las filas en ejecución antes de crear el archivo. De 1 a 100 campos con nombres ASCII únicos de hasta diez caracteres. C de 1 a 255, N de 1 a 20 y hasta 15 decimales con espacio para la parte entera y el punto, D de 8 y L de 1. Sin memo. Rutas simples, máximo de 258 bytes para esta ruta Linux y límites del adaptador Windows. Se conservan las rutas de creación literal anteriores.
- Se amplían los alias de dbUseArea a variables de cadena tipada. La aplicación debe evitar alias vacíos, duplicados o de más de 63 bytes. Se cierran las áreas nativas al salir de Main. Consultar areas_estado.md y metadata.md para navegación y descriptores.
- La integración de TDBFTable y Browse es experimental. Ver classes.md. No se modificó VMYSL.

## Verificación realizada

En Linux x86-64, desde la raíz

```sh
sh tests/dbf-v0008/check_rows.sh
python3 tests/dbf-v0008/check_linux_write.py
sh tests/dbf-v0008/check_metadata.sh
```

El primer caso usa GCC, el constructor real, el escritor de Windows con Win32 simulado y el lector DBF de HarbourRust. Cubre 3, 4, 5 y 100 campos y entradas inválidas. El segundo extrae el tramo de escritura Linux y usa los auxiliares de archivos reales con fecha, memoria y manejo de error de prueba. El tercero usa el adaptador Linux integrado. Los tres pasaron. No se ejecutaron Cargo, HASM, PowerShell ni los PRG en esta entrega.

Con Cargo en Linux ejecutar también bash tests/dbf-types11/check.sh ./target/release/hbc y bash tests/dbf-del/check.sh ./target/release/hbc.

## Pendientes

Faltan validación completa en ambos sistemas y RDD externo, dbStruct y descriptores enteramente dinámicos, memos DBT de Windows y FPT, ampliar NTX/CDX, filtros generales, scopes, relaciones, bloqueos y escritura compartida, PACK/ZAP, paridad de clases y sincronización editable del Browse. Las cuatro pruebas aprobadas anteriormente corresponden a la versión previa.
