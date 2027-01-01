# Fix06a — primera etapa de compatibilidad HarbourBuilder

Base: V0005 + Fix03 + Fix04 + Fix04b + Fix05 + Fix05a.
No es una implementacion completa de las 83 clases upstream. Esta entrega
consolida las clases GUI usadas por VMYSL y prepara una prueba de herencia real.
No cambia src/ Rust, ABI, runtime Win32 ni el contenido de login.prg.

## Fuente original

`vendor/harbourbuilder/` conserva byte por byte los archivos del ZIP
HarbourBuilder-main(4): LICENSE, source/core/classes.prg, include/hbbuilder.ch
y los ejemplos dbgrid y database/DbfTable. Son referencia upstream, no se
incluyen directamente al compilar VMYSL. La licencia MIT de FiveTech Software
tambien acompana el adaptador GUI. El inventario CSV diferencia nombres
compartidos (adaptaciones parciales) de clases aun no portadas.

## Clases comunes

- TControl: nLeft, nTop, nWidth, nHeight con ACCESS/ASSIGN copiados del
  original. El backend Win32 ya implementa esas propiedades.
- TForm: Maximize(), AutoLayout(), nModalResult (alias upstream).
- TComboBox: Clear(), Item(), SetIndex(). TBrowse: operaciones de columnas,
  celdas y seleccion movidas de las extensiones del piloto a la clase base.
- TMenuPopup y TTimer quedan en classes.prg. session_controls.prg solamente
  mantiene los tres nombres derivados TSessionForm/Combo/Browse para los
  consumidores del Fix05. Sin copiar de nuevo sus metodos.
- hbbuilder.ch incorpora los comandos de uso general antes confinados al
  encabezado de sesion. DEFINE WINDOW/DIALOG ... CLASS ... crea una
  instancia de la clase derivada con el constructor heredado.
- No se alteran los eventos literales ACTION de Fix04b.

## Aplicacion VMYSL

`vmysl.prg`: LoginDemo() se llama y comprueba antes de crear el menu.
`login.prg` no se toca. `menu.prg`, `conexion.prg` y el nuevo `visor.prg`
implementan TVmyslMenu, TVmyslConexion, TVmyslVisor FROM TForm.
Cada uno es el formulario real (no un controlador que fabrica otro TForm).
Las variables locales oCtx/oDlg/oWnd son alias de Self, no objetos nuevos.
Los controles se guardan en DATA del formulario propietario, conservando
la forma de captura local ya utilizada en Fix04b. La conexion COM pertenece
al visor. Los perfiles y las credenciales pertenecen al administrador;
el menu conserva sus estadisticas. El administrador recibe una referencia
temporal al menu para notificar la apertura/cierre del visor y devuelve
los contadores; libera la referencia al abandonar la ventana modal. No se
introducen referencias circulares permanentes. No hay TVmyslSession en la
entrada de la aplicacion. Los SQL, ODBC, DSN, credenciales no persistidas,
catalogo, paginacion, estilos y geometria no se reescriben.

## Comprobado en el entorno de entrega

- 71 posiciones/tamanos y 21 fragmentos SQL/DSN/registro coinciden con Fix05a.
- 33 de 38 cuerpos de metodos de conexion/visor coinciden exactamente;
  5 se adaptan al ciclo modal y a la transferencia de propiedad.
- Login byte por byte igual a Fix04/05a. Sin STATIC ni UI_* en los PRG
  nuevos de aplicacion. Referencias a DATA/METHOD verificadas estaticamente.
- 83 clases originales en archivo de referencia; 32 clases en adaptador
  comun, 27 nombres coincidentes (no significa compatibilidad completa).
- Pruebas simuladas de ABI GUI, ODBC, modal, eventos, REVEAL y login:
  bash tests/gui-native/run_mock.sh y bash tests/gui-native/run_mock.sh --login.
- Python: tests/gui-native/check_fix06_sources.py.

## Windows (respalde antes los PRG y el .exe de Fix05a)

Desde la raiz:
    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix06.ps1
    .\target\gui-native\form_inherit_fix06.exe
    .\vmysl_hr.exe

El script compila primero un ejemplo de formulario derivado: construccion
directa de DATA mediante @ ... ::oControl OF Self, propiedades nWidth,
ComboBox, Browse, ACTION de timer y dos instancias independientes.
El resultado esperado es PASS Fix06. Luego realiza las regresiones de
Fix03/04/04b/05 y compila VMYSL. Si concluye con exito, elimina el antiguo
session.prg solamente si coincide con el SHA256 exacto del entregado en
Fix05a. Si el usuario lo edito, avisa y no lo borra. No esta incluido
en VMYSL y no debe compilarse junto con los nuevos PRG.

Pruebas manuales: login (valido/invalido/reveal/cancelar/X), menu (ambos
accesos, acerca de, salir), perfiles/DSN (alta/cambio/baja de un perfil
de prueba), conexion, abrir base/tabla, navegar inicio/anterior/
siguiente/final, cambiar limite, actualizar, volver a conexiones,
reconectar y volver al menu con estadisticas acumuladas.

## Limitaciones pendientes

No hay cargo, rustc, hbc ni Windows en este entorno. No se ha compilado
el PRG nuevo; la prueba de herencia Self/DATA debe validar el compilador
en Windows antes de considerar estable esta entrega. Si falla, no se
debe arreglar VMYSL con otra clase de sesion: corregir la capacidad
correspondiente en HarbourRust y repetir la prueba.

La mayoria de las 83 clases upstream siguen pendientes. Tampoco se
promete todavia que los ejemplos originales compilen sin cambios:
TForm:New aun recibe los tres argumentos, TBrowse:AddColumn conserva
la firma de cuatro argumentos del piloto (la upstream usa tres y devuelve
TBrwColumn), falta el modelo oParent completo y la deteccion/liberacion
de ciclos de referencias, registro de eventos con capturas mediante
propiedades OnClick/OnClose, GET VAR bidireccional y otras propiedades
no implementadas en el backend nativo. No se simulan con propiedades
falsas. Los controles y metodos actuales siguen encapsulados.
No se agrega Dashboard Engine ni se modifica el diseno visual.
