# HarbourRust V0055B — APPEND FROM DELIMITED / importación CSV
Base: V0055A acumulada. Validación Windows aportada por Benjamín:
25 PASS, 0 FAIL, 2 SKIP. Instalar sólo sobre ese respaldo y los
incrementos anteriores.

## Arquitectura
Se revisó el TDBFTable original de HarbourBuilder y la clase actual.
No se crea una nueva clase ni un lector DBF. Se amplía la transferencia
en runtime/hrdbf_transfer.h, reutilizando la política de destino,
publicación de imagen y protección ante errores de APPEND FROM DBF
(V0053), el buffer y contrato de rutas CSV de V0055A, los encoders
C/N/F/D/L y el validador DBF existente. Se agrega únicamente el
decodificador de campos CSV y snapshot de entrada de texto.
En Windows el snapshot existente admite ahora tamaño cero si el
mínimo es cero, sin cambiar el mínimo de los lectores DBF e índices.
Linux usa syscalls ya presentes en la unidad, verifica regularidad
con fstat x86-64 y toma flock exclusivo sin espera.
No se introduce una dependencia externa ni otra ABI File I/O.

## Sintaxis
~~~harbour
FUNCTION Main()
   USE Clientes
   APPEND FROM "NuevosClientes.csv" DELIMITED
   CLOSE DATABASES
RETURN NIL
~~~
También APPEND FROM nombre DELIMITED o APPEND FROM (cRuta) DELIMITED.
Como en V0055A, el comando agrega extensión .txt si se omite, y la
función HrDbImportCsv(cRuta) usa .csv si se omite; ambas aceptan .csv/.txt.
El APPEND FROM DBF sin DELIMITED mantiene el contrato anterior.
El comando emite error fatal si se rechaza; la función devuelve .F.
ante error de datos/ruta/validación previo a publicar. .T. si importa
todo o si la entrada está vacía. La fecha de actualización y el
contador del DBF cambian sólo para importación no vacía.
El registro actual queda en el último agregado, BOF/EOF/Found falsos,
área seleccionada intacta. Una entrada vacía o un rechazo preservan
cursor, estado y datos.

## Clase existente
Activar -DHR_DBF_CSV, igual que ExportCsv() de V0055A.
Configurar TDBFTable con lReadOnly := .F. y lShared := .F. para importar.
~~~harbour
LOCAL oTabla := TDBFTable():New()
oTabla:cFileName := "Clientes.dbf"
oTabla:cAlias := "CLIENTES"
oTabla:lReadOnly := .F.
IF oTabla:Open()
   IF !oTabla:ImportCsv("NuevosClientes.csv")
      ? oTabla:cLastError
   ENDIF
   oTabla:Close()
ENDIF
~~~
ImportCsv() usa EnterArea y restaura el área del llamador, establece
cLastError al rechazar, conserva la clase y no cambia Open/AppendFrom.
No requiere copiar PRG de aplicación ni incluir otro PRG manualmente.

## Contrato del formato
- CSV sin encabezado: exactamente una columna por descriptor DBF,
  en el orden de la tabla. No hay mapeo por nombre ni autodetección.
  Se aceptan comas, campos entre comillas dobles y sin comillas,
  comillas dobles duplicadas, CRLF o LF entre registros, saltos de
  línea dentro de comillas y última línea sin salto. CR aislado
  fuera de campo entrecomillado no se admite. Tras comilla de cierre
  debe venir directamente coma, fin de registro o fin de archivo.
- Se permite 0x1A único al final como terminador DOS opcional (la
  exportación V0055A no lo escribe). Archivo vacío es éxito sin cambios.
  No se ignoran filas en blanco ni encabezados. Una línea vacía sólo
  representa un registro de un campo si la estructura es compatible.
- C: bytes sin conversión, incluidos los caracteres >=128; espacios
  originales, relleno final a ancho DBF. Rechaza truncamiento,
  NUL, SUB interior, DEL y controles ASCII excepto TAB/CR/LF.
- N/F: decimal exacto (signo opcional, punto decimal, sin exponente,
  sin separador de miles), puede contener espacios exteriores.
  Reutiliza hrdbf_number y hrdbf_write_number_scaled; celda vacía
  equivale a cero, ancho y escala del campo deben admitir el dato.
  Rechaza exceso de escala, desbordamiento de int64 y asteriscos
  de overflow; no redondea ni trunca silenciosamente. Formato
  normalizado con los decimales de la estructura destino.
- D: YYYYMMDD válido o vacío (8 espacios en DBF). No admite 00000000
  como fecha literal. L: T/F (mayúsculas o minúsculas), vacío y '?'
  se normalizan a F. No hay datos de marca de borrado en CSV:
  todos los registros nuevos quedan activos, aun con SET DELETED ON.
- El archivo debe usar la codificación de la tabla destino; no se
  convierte UTF-8/OEM/ANSI, y BOM UTF-8 se rechaza antes de publicar.
  El ida/vuelta V0055A/B conserva valores, no representación física
  de un número con ceros iniciales/espacios ni marcas de borrado.

## Seguridad, ABI y alcance
El destino comparte exactamente las condiciones de V0053: DBF 0x03
escribible y exclusivo, C/N/F/D/L, no memos, índices abiertos o
hermanos en disco, filtros ni relaciones entrantes/salientes.
Se valida toda la entrada, incluidos los campos de la última fila,
antes de escribir, y la imagen completa se verifica con hrdbf_open.
Los registros previos (incluidas marcas de borrado), los descriptores
y la codepage se conservan. Se adquiere snapshot de entrada en
lectura; no se modifica el CSV. El límite de entrada y de imagen
destino es 1 GiB cada una. La preparación requiere RAM adicional
(snapshot CSV, buffer geométrico y una imagen exacta más la existente).
No hay streaming, conversión de codepage ni garantía de rendimiento
en tablas enormes. Los bloqueos Linux son cooperativos; no se
garantiza snapshot frente a un escritor que ignore flock.
La publicación usa la ruta existente cuerpo/cabecera/truncado,
no WAL ni garantía frente a corte eléctrico. Un fallo de escritura
posterior al inicio de publicación aborta pidiendo restaurar respaldo,
no se reporta falso recuperable.

No se implementan FIELDS/FOR/WHILE/NEXT/RECORD/REST, separador
personalizado, SDF, importación con índices/memos, RDD Harbour externo
ni Android/macOS. No se modifica GUI, login, servidor web, File I/O
general ni aplicaciones aprobadas. Se amplía el ABI con
hrdbf_app_import_csv(path,len,strict), sin cambiar firmas anteriores.
El compilador requiere marcador HRDBF_V0055B_CSV_IMPORT del ASM Win64
regenerado; ZIP incluye ASM Linux y receta, no binarios ni ASM Windows
antiguo. Subconjunto nativo, no certificación con Harbour real.

## Validación Windows
~~~powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0055B_CSV_Import_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
python .\tests\dbf-v0008\check_v0055b_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0055b_csv.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0055B' }
$report = ".\tests\reports\V0055B-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
~~~

## Validación local Linux
Generación ASM Linux PASS; cargo release PASS con 9 warnings previos.
Prueba específica PASS: entradas válidas e inválidas con prefijo válido,
comillas, multilínea, fechas, escala, controles, BOM, cero bytes,
terminador DOS, 600 filas, roundtrip, guardas de escritura, clase y
reapertura física; DBF previos, CSV y archivos protegidos verificados.
ELF directo PASS; Win64 GCC ms_abi mock PASS, no PE64 físico.
Gate acumulado Linux: 35 PASS, 0 FAIL, 2 SKIP (SDK Harbour ausente).
Evidencia en docs/evidence/DBF-V0055B/. Pendiente aprobación Windows.
