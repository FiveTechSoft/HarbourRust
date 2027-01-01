# Fix07 — revisión de arquitectura VMYSL sobre Fix06g

Base de entrega: los cinco archivos del ZIP incremental Fix06g coinciden
byte por byte con los que estaban aplicados al comenzar este cambio.
No se modifican las fuentes originales de HarbourBuilder de vendor/ ni
las clases existentes ajenas al trabajo. El objetivo no es cambiar el
diseño ni sustituir el backend ADO/ODBC/DSN.

## Referencia real de HarbourBuilder

Se revisaron `source/core/classes.prg` (TForm, TMainMenu, TMenuPopup,
TDatabase, TMySQL, TBrowse), `source/hbbuilder_common.prg`
(HB_BuildHbpIndex, HB_ParseHbpIndex) y los ejemplos
`samples/projects/mainmenu` y `samples/projects/mysql` de los adjuntos.

- Los formularios usan DATA de componentes y heredan TForm, como los
  formularios de HarbourBuilder. La aplicación mantiene los nombres
  vmysl.prg, login.prg, menu.prg, conexion.prg, visor.prg.
- `vmysl.hbp` sigue la estructura índice, formularios y [modules] del
  proyecto HarbourBuilder. Aquí la primera línea es vmysl (no Project1)
  y se listan los módulos de biblioteca con su ruta relativa. El
  `build.ps1` traduce la lista a las opciones reales de hbc: -I y
  --with=, un preprocesador por módulo. No incluye ningún PRG desde otro.
  Se retienen los #include de archivos .ch. No es una promesa de que el
  IDE original pueda abrirlo sin adaptación: actualmente ese IDE abre
  Project1.prg con nombre fijo y el IDE no se ha modificado.
- TMainMenu y TMenuPopup de gui/classes.prg se adaptan al backend nativo:
  el formulario es dueño de la barra y sus popups; el componente
  no visual usa la misma API nativa que TForm:CreateMenu (Fix07a). Las expresiones ACTION
  todavía se registran directamente en el runtime (no se pasan bloques
  capturados por un método ni se guardan en un objeto global).
- TDatabase y TADOConnection en gui/adoconnection.prg implementan una
  adaptación pequeña del patrón de TDatabase. El TMySQL de HarbourBuilder
  utiliza HBMYSQL_*; no se sustituyó la conexión ADO/ODBC que ya funciona
  por ese driver. Se concentran OpenConnection, Adopt, Detach, Close
  e IsConnected; el handle se transfiere conservando la representación
  entera de la ABI existente. Close pone el handle a cero antes de
  llamar a Close/Release, y es idempotente.
- TADOViewer y TADOProfiles en gui/adoclasses.prg concentran la navegación
  MySQL/MariaDB, el catálogo de 32 perfiles, DSN/ODBC, conversión de
  campos, validación, operaciones SQL de solo lectura, cierre de
  recordsets y estado por instancia. Son adaptadores específicos de
  ADO MySQL/MariaDB sobre TForm, no una implementación completa de todas
  las API de TDatabase/TMySQL de HarbourBuilder.
- TVmyslVisor queda en 39 líneas; TVmyslConexion en 97; ambas declaran el
  aspecto y la integración de la aplicación, no repiten la infraestructura.
  TVmyslMenu conserva solo los métodos/estadísticas específicos de VMYSL.
  Los 71 controles de los tres formularios conservan sus coordenadas,
  incluidas las alturas y anchos del Browse. No cambia el Dashboard visual.
- El cuerpo de login.prg es byte por byte el de Fix06g. Solo se agregó
  su #include .ch para que pueda compilarse como módulo separado. El tema
  sigue siendo Modern; visor KManager y menú/conexiones Modern se expresan
  por constantes con nombre, que conservan los valores 1 y 2.
- Se quitan las llamadas globales ComReleaseAll de los módulos activos.
  TADOViewer:BeginConnectedViewer adopta la conexión y
  RunConnectedViewer la cierra en el camino normal, X, WM_QUIT y fallo
  de listado; fallo de creación de formulario también la cierra.
  El cierre de recordsets se concentra en CloseRecordset, tras liberar
  Field/Fields, y se añaden guardas ante colecciones/fields ausentes.
  El runtime ya dispone de hbc_com_shutdown como último respaldo
  al salir del proceso. No se intenta liberar conexiones ajenas al visor.
  No se introducen destructores generales ni liberación global de COM
  desde TForm: el compilador no provee ese modelo para cualquier objeto.
- Los controles se declaran sobre ::DATA directamente y pertenecen
  al formulario. El runtime destruye las ventanas hijas al cerrar la
  ventana y desregistra eventos; la referencia del objeto se libera
  cuando finaliza la instancia. Se eliminan los métodos ReleaseDashboard,
  ReleaseProfile y ReleaseViewer que solo asignaban NIL a cada control.
- ACTION Self / ::metodo se baja en el compilador a un LOCAL generado
  con nombre sin colisión, únicamente para literales directos de eventos
  de métodos. Emplea el mismo descriptor, frame y detach de Fix03/04:
  no cambia el ABI, no admite bloques escapados ni extiende la vida de un
  evento más allá del frame propietario. El frame del método de layout
  sigue activo mientras corre el modal de la clase base.
- OnChange de Browse admite LVN_ITEMCHANGED para selección ganada en una
  fila, solo mientras su formulario está activo. Ya no usa el timer
  de sondeo continuo de 400 ms; Fix07b agrega un timer de espera
  desactivado entre cambios. Se conserva la protección nBusy y los botones manuales;
  pérdida de selección, foco y selección antes del modal no disparan SQL.

## Compilar en Windows

Desde HarbourRust-main con Fix06g ya instalado, extraer este ZIP
con sus rutas originales (preferentemente aplicar primero sobre una
copia de la versión funcional). No hay ejecutables en el ZIP.

```powershell
powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix07.ps1
```

El script compila primero VMYSL mediante su índice de proyecto. Solo
reemplaza vmysl_hr.exe tras una compilación correcta. Si aparece
"VMYSL compilation: OK", y luego pasan las pruebas de compilación:

```powershell
.\target\gui-native\form_components_fix07.exe
.\target\gui-native\ado_owner_fix07.exe
.\vmysl_hr.exe
```

Las dos pruebas nuevas deben mostrar PASS. La segunda crea únicamente
ADODB.Connection (sin abrir conexión a una base) y Scripting.Dictionary;
comprueba transferencia, doble cierre e independencia de la referencia
COM ajena. La primera prueba dos instancias, DATA heredado, menú y
ACTION Self, con un timer de prueba (no el timer del visor).
Para toda la cadena de regresiones anteriores: run_fix07.ps1 -All.

Para compilar solo VMYSL:

```powershell
powershell -ExecutionPolicy Bypass -File proyectos/VMYSL_HarbourRust/build.ps1
```

Los runners históricos que compilaban vmysl.prg directamente usan ahora
el índice. Se evita mostrar los rechazos de captura esperados como
errores de PowerShell en run_fix03.ps1.

## Evidencia de esta entrega y límites

Ejecutados en Linux: check_fix07_sources.py (71 coordenadas y las mismas
cadenas SQL/DSN; las tres copias de la ruta del registro se reducen a una;
login byte-idéntico salvo su cabecera .ch), check_fix06_sources.py en la
ruta de revisión, run_mock.sh (incluye modal stack, WM_QUIT, Fix03,
descubrimiento ODBC, Browse OnChange y ABI GUI V6), run_mock.sh --login,
run_mock_variant.sh (COM VARIANT). Todos OK.

No hay cargo, rustc, hbc.exe, PowerShell ni Windows disponibles en este
entorno. Los cambios Rust, compilación PE y las pruebas PRG de integración
deben verificarse en Windows. Los mocks ejecutan el ensamblador nativo
con APIs Win32 simuladas; no certifican la compilación de Harbour ni el
funcionamiento ADO/ODBC sobre un servidor. La prueba Rust de expansión
de VMYSL se ajustó a módulos independientes y se agregó una prueba
unitaria de lowering Self; ambas requieren cargo.

Conservar Int(...) y HB_CStr(...) en fronteras DATA/Dyn: son necesarios
para el incremento de tipado de HarbourRust y no se eliminaron a ciegas.
No se modifica la ABI, el formato de almacenamiento de conexiones,
timeout, credenciales, consulta COUNT, selección de clave primaria,
ORDER BY, paginación final, número de filas por página, tema o resolución.
El límite histórico de slots de controles nativos y las restricciones
de tipos/capturas no se levantan en esta revisión. Las referencias
después del cierre del formulario no deben reutilizarse. Las pruebas
en Windows deben cubrir un acceso válido/inválido, mostrar/ocultar clave,
Cancelar y X, menú, abrir y cerrar varias veces el gestor/visor,
perfiles DSN y manuales, seleccionar bases/tablas con mouse/teclado,
navegación, tamaño 1-500, Actualizar, Final y Volver a conexiones.

## Fix07a — constructor TMainMenu

Sobre Fix07 aplicado. Corrige el diagnóstico reportado en Windows:
`class tcontrol has no member createmenu (in function tmainmenu__new)`.
El compilador puede inferir el padre como TControl, que comparte hCpp
pero no declara el método de TForm. En lugar de forzar la inferencia,
TMainMenu:New llama a UI_MenuBarCreate con el mismo handle de su
formulario. Esa API comprueba que sea una ventana viva de tipo formulario
y reutiliza la barra existente. TForm:CreateMenu se conserva. No hay
cambios en la sintaxis declarativa, login, menú VMYSL, visor, conexiones,
temas, compilador Rust o ABI.

Se verificó primero la coincidencia byte por byte de los 28 archivos
del ZIP Fix07. Se añadieron comprobaciones del constructor y de que
la API rechaza un edit y no crea una segunda barra en un formulario.
check_fix07_sources.py, run_mock.sh y run_mock.sh --login: OK.
No se ha ejecutado hbc ni Windows en este entorno.

Extraer Fix07a encima de Fix07. Si el cargo build --release anterior
terminó correctamente, basta con reutilizar ese hbc.exe:

```powershell
powershell -ExecutionPolicy Bypass -File proyectos/VMYSL_HarbourRust/build.ps1 -SkipCargo
```

Si aparece VMYSL compilation: OK, ejecutar la prueba completa
tests/gui-native/run_fix07.ps1 y sus dos pruebas PRG; después abrir
vmysl_hr.exe. Si la compilación falla, no probar el ejecutable anterior.

## Fix07b — selección de bases/tablas sin consultas por cada letra

Sobre Fix07a aplicado. El evento OnChange de Browse llamaba inmediatamente
a SafeOpenBase o SafeOpenTable. Cada tabla nueva hace COUNT, SHOW INDEX y
SELECT; después lee los campos mediante COM. Las tres consultas y las
conversiones de campos se ejecutan en el hilo GUI. No se ha medido cuál
de esas operaciones es la más lenta en el servidor del usuario.

El OnChange ahora arma un timer de 600 ms, que se reinicia con cada
notificación de selección. No es el antiguo sondeo periódico: el
timer se desactiva antes de cualquier carga y permanece apagado cuando no
hay selección pendiente. Al vencer, se comprueban las selecciones reales:
primero la base, después la tabla; si no cambió ninguna no hay SQL.
Abrir base/tabla cancela la espera y actúa inmediatamente. Si cambia la
base, no se abre una tabla que aún pertenece a la base anterior.
El timer pertenece al formulario modal y su ACTION al frame que lo
activa. Al cerrar se descarta el trabajo pendiente; no se crea otro
hilo ni se comparte un objeto COM entre hilos. Si el timer no se
puede crear, los botones manuales siguen disponibles.

Pruebas disponibles: comprobaciones estáticas de estructura y SQL,
mock nativo con dos cambios, rearme, una ejecución y rechazo de un
WM_TIMER tardío tras deshabilitarlo; mock login y resto de suite GUI OK.
La entrega no cambia Rust, ABI, SQL, login ni los PRG de VMYSL.
No hay hbc/Windows en este entorno; verificar compilación real y tiempo
de respuesta. La espera de 600 ms reduce consultas intermedias, no
garantiza que una sola consulta costosa no congele brevemente la GUI.
No se sustituye COUNT exacto por estimaciones. Un WM_TIMER ya en cola
al rearmar puede anticipar el disparo en casos límite.

Para probar: compilar con build.ps1 -SkipCargo, entrar al visor, teclear
rápidamente varias letras o mantener flecha abajo, comprobar que SQL
no aumenta en 3 por cada selección intermedia. Tras una pausa se
carga la última tabla. Probar Abrir tabla, cambio de base, X durante
la espera y navegación de páginas. Si una sola tabla sigue tardando,
medir por separado COUNT, SHOW INDEX, SELECT y lectura COM de filas
antes de plantear trabajo ADO asíncrono.
