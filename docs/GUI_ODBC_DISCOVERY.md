# HarbourRust: descubrimiento ODBC y conexiones VMYSL

Incremental posterior a ACTIVATE GUI. No se requiere instalar PowerShell
adicional, DLL de terceros ni conectarse a ningún servidor para enumerar.

## Funciones de HarbourRust (Windows x64)

```harbour
LOCAL aDrivers := ODBCDrivers()
LOCAL aDsn := ODBCDataSources()
```

Devuelven arreglos Dyn independientes de cadenas (nombres), vacíos cuando
no hay entradas, NIL ante error. La enumeración utiliza el Administrador
ODBC de Windows: SQLDriversW y SQLDataSourcesW (usuario y sistema),
con entorno ODBC 3 liberado al terminar. El módulo se carga desde System32.
No se consultan atributos con contraseñas ni se guardan credenciales.

También hay una API indexada para llenar controles sin depender de la
inferencia de arreglos:

```harbour
LOCAL n := Int(ODBCDriverCount())
LOCAL i := 0, cDriver := ""
FOR i := 1 TO n
   cDriver := HB_CStr(ODBCDriverName(i))
   ? cDriver
NEXT
```

ODBCDataSourceCount() y ODBCDataSourceName(i) funcionan de la misma manera.
Cada llamada a Count actualiza su propio catálogo y devuelve -1 ante error.
Los nombres tienen índice base 1. Un índice inválido devuelve NIL.
Cada llamada a la versión de arreglo también actualiza su catálogo.
Límite del incremento: 256 entradas de cada tipo, hasta 511 unidades UTF-16
por nombre; si se rebasa o falla la API, se informa error y no se entrega
una lista incompleta. Esta API comparte las restricciones de la GUI nativa:
Windows x64, sin threads ni macros.

## VMYSL

- Conexiones registradas: perfiles propios de VMYSL, anteriores y nuevos.
- ODBC instalados: lista nativa; elegir copia el nombre al campo editable.
- Controlador ODBC: escritura manual, incluyendo un controlador no listado.
- DSN de Windows: conexiones registradas en ODBC, locales o remotas.
  Elegir copia su nombre al campo DSN opcional.
- Para conectar directamente a un servidor remoto, dejar DSN vacío y escribir
  su nombre DNS o IP, puerto, usuario y clave. Se puede guardar como perfil
  o conectar sin guardarlo.
- Para usar un DSN, dejar su nombre en el campo DSN. La conexión usa la
  configuración del DSN, no el servidor/puerto de los otros campos. Usuario
  y clave son opcionales en modo DSN; se envían únicamente cuando se capturan.
  Debe ser un DSN válido y compatible con el proceso de 64 bits.
- Actualizar lista vuelve a consultar ODBC y los perfiles. Si falla la
  enumeración, continúa disponible la captura manual.
- Agregar / Modificar / Borrar actúan solamente sobre perfiles VMYSL, nunca
  sobre controladores, DSN de Windows ni bases de datos.
- Se mantiene ConnectionsV1 y los registros fijos de 389 bytes. Los nuevos
  perfiles DSN usan el prefijo interno @DSN: en el campo del controlador.
  Los perfiles anteriores no requieren migración. Una versión anterior de
  VMYSL no interpreta los nuevos perfiles DSN. No se guarda la contraseña.
- Enumerar no significa que todos los drivers sean utilizables por este visor.
  El visor sigue orientado a MySQL/MariaDB (SHOW DATABASES, SHOW TABLES y
  paginación existente). No se ha implementado todavía navegación de otros
  motores. Algunos DSN de usuario de 32 bits pueden aparecer en la lista
  de Windows y fallar al abrir desde un ejecutable de 64 bits.
- Conexiones remotas: la detección no escanea la red. El usuario debe conocer
  el host/puerto o tener el DSN configurado. Para producción remota configurar
  TLS conforme al servidor (por ejemplo en el DSN); el modo directo conserva
  SSLMODE=PREFERRED anterior, no impone TLS.

## Instalación

Cerrar VMYSL y extraer el ZIP sobre la raíz actual de HarbourRust-main,
conservando rutas. Recompilar el compilador y después VMYSL:

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
cargo build --release
if ($LASTEXITCODE -eq 0) {
    .\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
    if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
}
```

## Prueba

```powershell
.\target\release\hbc.exe .\tests\gui-native\odbc_discovery.prg odbc_demo.exe
if ($LASTEXITCODE -eq 0) { .\odbc_demo.exe }
Get-OdbcDriver -Platform "64-bit" | Select-Object Name
Get-OdbcDsn -Platform "64-bit" | Select-Object Name, DsnType
```

En el entorno de preparación pasó el mock nativo de descubrimiento:
enumeración, snapshots separados, arreglos, error al cargar DLL, errores ODBC,
límites, listas vacías y liberación del entorno. También pasaron los mocks
GUI completo, login y layout. No hay cargo, rustc ni Windows en el entorno:
pendiente compilar el compilador y verificar los PE64 con ODBC real, incluidos
la inferencia de los arreglos y el diseño/flujo de VMYSL en Windows.
