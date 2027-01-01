# HarbourRust V0055A — COPY TO DELIMITED / CSV
Base: V0054C acumulado sobre V0046 + V0054A + V0054B; Benjamín validó
V0054C en Windows con 23 PASS, 0 FAIL, 2 SKIP. Instalar sólo sobre esa base.

## Auditoría y arquitectura
La auditoría B16A dejó transferencia DELIMITED pendiente. HarbourBuilder
original source/core/classes.prg no declara exportador CSV directo en
TDBFTable. HarbourRust ya tiene TDBFTable, CopyStructure, ExportSnapshot,
AppendFrom, la capa runtime/hrdbf_transfer.h, creación exclusiva de
archivos y un recorrido de vistas RDD (natural, indexado, con filtro,
scope y SET DELETED). Se amplían esos componentes existentes, sin otro
motor DBF ni otra clase ni cambios a aplicaciones.

La referencia de sintaxis y formato es la documentación pública:
https://harbour.github.io/doc/harbour.html (__dbDelim)
https://www.hamor.ro/distr_ext/Doc/xHb/xHarbour%20Language%20Reference/Commands/Copy_to.en.html
No se ha ejecutado un Harbour real; éste es un subconjunto seguro con
formato CSV interoperable, no una equivalencia integral de __dbDelim.

## PRG
~~~harbour
FUNCTION Main()
   USE Clientes
   SET DELETED ON
   COPY TO "Clientes.csv" DELIMITED
   CLOSE DATABASES
RETURN NIL
~~~

COPY TO "ruta.csv" DELIMITED, COPY TO nombre DELIMITED, COPY TO (cRuta)
DELIMITED. La extensión predeterminada del comando es .txt (convención
Harbour). La función alternativa HrDbExportCsv(cRuta) utiliza .csv por
defecto y devuelve lógico. Los dos permiten explícitamente .csv/.txt,
sin sobrescribir un archivo existente. Si el comando falla, se emite
diagnóstico fatal (convención de comandos nativos de este perfil).
La función devuelve .F. ante rechazo o fallo de creación/escritura limpio;
un error fatal de runtime/callback/memoria conserva su contrato previo.
No se modifica el archivo DBF ni el índice ni el cursor seleccionado.

~~~harbour
LOCAL oTable := TDBFTable():New()
// Configurar y abrir con la API de la clase existente.
IF oTable:Open()
   IF !oTable:ExportCsv("Clientes.csv")
      ? oTable:cLastError
   ENDIF
   oTable:Close()
ENDIF
~~~

Activar -DHR_DBF_CSV al compilar la clase. ExportCsv usa EnterArea
existente y restaura el área original del llamador. El método retorna
.F. ante un objeto cerrado; cLastError sigue la convención de la clase.

## Contrato de formato
- Todos los campos en orden físico de sus descriptores; coma separadora
  y CRLF entre registros, incluso en destino .txt. No hay cabecera,
  BOM ni byte de fin DOS 0x1A. Tabla o vista vacía crea archivo vacío.
- C: comillas dobles alrededor del texto, escapes de comillas duplicadas,
  conserva espacios iniciales y recorta relleno final de DBF. Conserva
  comas, tabulador, LF/CR y los bytes de caracteres >=128. Rechaza
  controles ASCII restantes (incluido NUL, SUB y DEL) antes de publicar.
- N/F: representación decimal exacta desde el entero escalado del
  decodificador y renderizador existente, sin separador de miles;
  mantiene el número de decimales del campo (blank numérico es cero).
- D: YYYYMMDD, fecha vacía como campo vacío no entrecomillado.
- L: T/F, lógico vacío o '?' como F conforme al decodificador existente.
- Se preservan bytes de la codepage DBF; no se promete UTF-8. Elegir la
  codificación correcta al importar en otro programa. Este formato
  conserva datos: si se abre en una hoja de cálculo, importar las
  columnas de texto como texto para no interpretar fórmulas ni perder
  ceros iniciales. No se agrega prefijo que altere los datos.

## Contrato de vista y límites
Recorre desde el inicio de la vista activa (no desde record actual),
considera el orden NTX/CDX activo, sus scopes, su condición/unique/
descendencia, SET FILTER y SET DELETED. Los predicados ya aceptados por
el RDD se evalúan una sola vez por candidato. Las expresiones PRG
adicionales no pasan por un segundo evaluador. No se sincronizan áreas
relacionadas durante la exportación: si hay relación entrante o saliente
se rechaza expresamente. No se aceptan tablas compartidas (limita
consistencia del snapshot), memos, descriptores binarios/avanzados,
flags de cabecera no admitidos, ni índices estructurales inválidos.
Perfil: dBASE III 0x03 con campos C/N/F/D/L y CDX estructural aceptado.
No se modifica el alcance de Import ni ExportSnapshot de V0053/B16D.
La exportación se prepara en memoria antes de crear el destino, con
límite 1 GiB de salida y crecimiento geométrico (dos buffers durante
la expansión; puede requerir más RAM, además de la imagen DBF).
No se promete streaming, publicación atómica frente a corte de energía,
ni rendimiento de tablas de gran tamaño. En un fallo de escritura el
creador existente intenta borrar sólo el archivo nuevo; un fallo de
limpieza se diagnostica. No es seguro usar una tabla con escritor
externo que no respete los bloqueos.

Quedan pendientes FIELDS/FOR/WHILE/RECORD/NEXT/REST/ALL como cláusulas
del comando, delimitador personalizado/WITH TAB, conversión codepage,
SDF, importación CSV, memo y tipos extendidos, creación DBF desde
estructura extendida, RDD Harbour externo y Android/macOS. No cambia
login, File I/O general, servidor web, GUI ni aplicaciones aprobadas.
Se añade una entrada ABI escalar hrdbf_app_export_csv(path,len,strict)
con el generador Win64 existente; no modifica firmas anteriores.
El marcador HRDBF_V0055A_CSV rechaza Windows con ASM desactualizado.
El ZIP contiene ASM Linux y receta regenerados, no ejecutables ni
ASM Windows antiguo.

## Validación Windows
~~~powershell
cd C:\Rust\HarbourRust\HarbourRust-main
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\HarbourRust_V0055A_CSV_incremental.zip" -DestinationPath (Get-Location).Path -Force
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
if ($LASTEXITCODE -ne 0) { throw 'Error ASM' }
python .\tests\dbf-v0008\check_v0055a_win_abi.py --asm
if ($LASTEXITCODE -ne 0) { throw 'Error ABI' }
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Error Cargo' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_v0055a_csv.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'Error V0055A' }
$report = ".\tests\reports\V0055A-$(Get-Date -Format yyyyMMdd-HHmmss)"
python -u .\tests\dbf-v0008\check_b16f_accumulated.py --compiler $hbc --mingw-bin C:\mingw64\bin --report $report --jobs 1
if ($LASTEXITCODE -ne 0) { throw 'Regresion DBF' }
~~~

## Validación local Linux
Generación ASM Linux PASS; cargo release PASS con los 9 warnings previos.
Prueba específica PASS: CSV exacto, parser csv independiente, NTX asc/desc,
CDX estructural, SET DELETED, scopes, filtros textuales/bloques, vista
vacía, ruta variable/bare, archivo existente y fuentes no modificadas.
ELF directo PASS con sintaxis USE/COPY TO/CLOSE DATABASES.
Win64 puente escalar GCC ms_abi mock PASS, no compilación ni ejecución PE64.
Gate acumulado: 33 PASS, 0 FAIL, 2 SKIP (SDK Harbour no suministrado).
Se reforzó la prueba específica con rechazo de relación entrante/saliente
y se repitió con PASS después de la ejecución de su caso en el gate.
No hay cambios de runtime posteriores al gate.
Pendiente ejecución Windows física y aprobación del usuario.
