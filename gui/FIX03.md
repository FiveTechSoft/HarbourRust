# HarbourRust V0005 / Fix 03 — candidato incremental
Base: HarbourRust_V0005.zip con Fix 02 aplicado. HarbourBuilder-main(3).zip
se consultó para revisar TControl, TForm, TEdit y TButton; no se copió ni
sustituyó su implementación C++/PRG. No modifica conexión, ADO/ODBC/DSN,
visor, paginación, menú ni Dashboard.

## Alcance implementado en código
- El compilador identifica exclusivamente bloques literales de cero
  parámetros pasados a UI_OnEvent, UI_ToolBtnOnClick y UI_MenuItemAddEx.
  STATIC entero (de módulo o función) apunta a su almacenamiento canónico,
  no al marco de la función. Permite lectura, asignación e incremento.
- LOCAL entero de nivel superior (incluido junto a STATIC) utiliza una
  referencia al slot original mientras el marco de la función vive. El
  descriptor {código, marco} se reserva alineado en ese marco. La
  representación del bloque sin capturas y el tag 7 externo no cambian.
  El bit bajo distingue el descriptor en el registro nativo. Antes de
  devolver, la salida común desvincula todos los registros OnClick/OnTimer
  y OnChange que pertenecen al marco, antes de liberar los locales.
  Reemplazar registro no asigna heap; el cierre mantiene invalidación
  de handles y limpieza de registros. El bloque no puede escapar por
  almacenamiento arbitrario, retorno o intermediación.
- Conservador: sólo enteros fijos, no objetos, Dyn, cadenas propietarias,
  parámetros @, alias, valores indexados ni capturas anidadas. LOCAL no
  se admite en programas con TRY/BEGIN SEQUENCE/Break. La GUI ya exige
  Windows x64 y runtime monohilo sin macro. No se cambia el comportamiento
  de Eval, AScan, ASort, cierres Linux ni las verificaciones de referencias.
- PASSWORD REVEAL en hrgui.ch y hbbuilder.ch: un EDIT de contraseña
  y un botón auxiliar de 106 px a 8 px del borde derecho. La relación
  botón/EDIT vive en la tabla de controles del runtime; no guarda una
  copia del texto, ni un closure con un frame. El botón cambia su texto
  Mostrar/Ocultar, devuelve el foco al EDIT y respeta el enmascaramiento
  explícito. No se permite compartirlo con otro ACTION.
- VMYSL usa la sintaxis nativa declarativa nueva en login.prg; conserva
  diseño, usuario/clave de demostración, validación, cancelación y reset.
  Se elimina sólo el identificador global del botón auxiliar, sin
  tocar conexion.prg ni menu.prg. El piloto orientado a objetos usa
  TPasswordEdit existente y hbbuilder.ch; no mezcla ambos encabezados.

## Qué no está terminado
1. Cierre de entorno que sobrevive al retorno de su función: los
   callbacks LOCAL de este incremento se desconectan al retornar,
   no conservan una copia del marco ni se elevan a heap compartido.
2. Capturas de objetos/cadenas, incluida ACTION oDlg:End(0); paso
   de callbacks capturados vía métodos o funciones. Se conserva el paso
   de bloques cerrados del Fix 02. No se da por implementado un recolector
   o refcount de entornos arbitrarios ni ciclo de vida completo de objetos.
3. GET VAR bidireccional de variables PRG: VAR todavía inicializa el
   EDIT, READ GET recupera el texto. TEdit:Value sigue siendo acceso al
   valor actual del control; no es binding de un LOCAL. No se vende una
   sincronización manual como bidireccional.
4. Migración completa del login VMYSL a objetos: sigue con hrgui.ch
   hasta validar el piloto de clases y la propiedad de cadenas/objetos.
5. Registro nativo de controles tiene límite previo de 512 handles
   acumulados. No se reutilizan identificadores ni se amplía ese límite.
6. La prueba declarative_vmysl_preserves_native_gui_statements usa una
   instantánea antigua (ya incluye nLoginPlain, ausente en V0005).
   Se mantiene sin desactivar; requiere regeneración validada del
   preprocesado real en Windows. No se afirma que cargo test completo pase.

## Pruebas ejecutadas en Linux
  bash tests/gui-native/run_mock.sh
  bash tests/gui-native/run_mock.sh --login
Ambas exitosas con GCC: ABI nativa simulada, ODBC, modal stack, WM_QUIT,
WebView2/COM simulado, BEGIN/END de ventanas normales, máscara, etiqueta,
callbacks repetidos, dos owners, detach antes y después de cierre.
No hay cargo, rustc ni Wine en el entorno de autoría. Por ello el
compilador Rust, el ensamblador PE interno y el código PRG nuevo aún
requieren validación; no son resultados de compilación confirmados.

## Aplicar y validar en Windows
Respaldar los archivos actuales y extraer el ZIP sobre V0005, respetando
rutas. Ejecutar en PowerShell desde HarbourRust-main:

    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix03.ps1

Compila hbc, verifica ensamblador/prune, reproduce la llamada STATIC
original de VMYSL, compila un timer con escritura LOCAL y STATIC, verifica
rechazos de captura insegura y compila pilotos de clases y VMYSL.
Después ejecutar:

    .\target\gui-native\event_capture_fix03.exe
    .\target\gui-native\event_capture_static_fix03.exe
    .\target\gui-native\classes_reveal_fix03.exe
    .\vmysl_hr.exe

La primera prueba debe cerrar automáticamente y mostrar PASS Fix03
(result=7, local=3, total>=3). Las otras son manuales; verificar
Mostrar/Ocultar, texto intacto, fallo de credenciales, reset, cancelar,
cerrar con X y reabrir. No sustituir una versión instalada estable
hasta pasar la validación real y comprobar la navegación del visor.
