# HarbourRust GUI V0004 — incremento Win64

Aplicar encima de V0003 y sus correcciones de codeblocks, alineacion de
eventos y formulario + DBF. No reemplaza el compilador completo, no incluye
binarios ni cambia el motor RDD. Conserva los controles anteriores.

## Controles y funciones nuevas

- UI_PanelNew(form_o_panel,x,y,w,h): ventana hija nativa contenedora, admite
  paneles anidados y recibe eventos de sus controles.
- UI_DBTextNew / UI_DBEditNew / UI_DBComboBoxNew / UI_DBCheckBoxNew:
  controles Win32 reales. El combo es editable y DBText es de solo lectura.
- HrGuiDbBind(h,campo,modo): campo ordinal desde 1, modos 1=text, 2=edit,
  3=combo, 4=check. HrGuiDbUnbind, HrGuiDbField, HrGuiDbMode,
  HrGuiDbNext(form,anterior) y HrGuiActiveForm completan el registro.
- gui/dbcontrols.prg: adaptador procedural para la tabla DBF del area
  activa, campos C y L. HrDbRefresh(form) carga; HrDbPost(form) guarda
  explicitamente; HrDbMove(form,operacion) navega. HrDbNavigatorNew(parent,x,y)
  crea siete botones: primero, anterior, siguiente, ultimo, nuevo, borrar,
  guardar. Es una composicion de controles, no una clase completa TDBNavigator.
- HrGuiFindText(h,needle,offset) y HrGuiReplaceText(h,needle,repl,offset):
  seleccionan/reemplazan la primera coincidencia literal sensible a
  mayusculas en EDIT/MEMO/RICHEDIT/DBEDIT. Offset y resultado en unidades UTF16,
  base cero; -1 indica sin coincidencia. Busqueda limitada a 4095 unidades.
  La demo ofrece controles de busqueda; no un dialogo modeless completo.
- HrGuiChooseFont(face,points): dialogo ChooseFontW. Devuelve familia o
  cadena vacia si cancela. HrGuiFontPoint10, HrGuiFontColor y HrGuiFontStyle
  devuelven los datos de la ultima seleccion. Estilo bits 1 negrita,
  2 cursiva, 4 subrayado. HrGuiApplyFont(h) crea y aplica HFONT; libera
  fuentes reemplazadas y al cerrar. El color se consulta, no se aplica.
- UI_PopupMenuNew(form), UI_MenuItemAddEx, UI_PopupMenuShow(menu):
  menu emergente nativo con callback PRG y liberacion al cerrar.
- HrGuiPrintText(titulo,texto): dialogo PrintDlgW y trabajo GDI
  StartDoc/StartPage/TextOut/EndPage/EndDoc. Imprime una linea sin paginar,
  devuelve .T. si acaba y .F. al cancelar; NIL ante error.
  No se imprime nada automaticamente durante la prueba.
- TPanel: adaptador experimental en gui/classes.prg.

## Compilacion y prueba Windows PowerShell

Desde la raiz HarbourRust-main:
```powershell
cargo build --release
.\target\release\hbc.exe .\tests\gui-native\controls_v4.prg controles_v4.exe
.\controles_v4.exe
.\target\release\hbc.exe .\tests\gui-native\dbcontrols_v4.prg dbcontrols_v4.exe --with=gui/dbcontrols.prg
.\dbcontrols_v4.exe
```

El primer ejemplo debe mostrar Buscar Cafe: 0, Reemplazar Cafe: 0,
Texto: Te y Leche, GUI error: 0. Probar botones de fuente y popup.
La impresion solo al pulsar el boton y confirmar el dialogo de impresora.

El ejemplo DBF usa un archivo de prueba independiente, products_edit_v4.dbf,
con tres registros originales y cuatro campos. Esperado: 4 controles
actualizados, Cafe, .T. y error GUI 0. Navegar, editar el producto y guardar,
cerrar y volver a abrir para verificar persistencia. Utilizar solamente el
DBF de prueba: Nuevo agrega un registro inmediatamente; Borrar marca
borrado logico; navegar descarta ediciones no guardadas. La clave es solo
lectura en la demo, por lo cual un registro nuevo tendra clave vacia.
No hay transacciones, rollback, concurrencia, comprobacion de integridad
ni gestion automatica de alias: requiere un area DBF activa de uso exclusivo.
No conectar los ejemplos a bases de produccion.

## Validacion y alcance

Se regenero src/hrgui_win.s y se ejecuto tests/gui-native/run_mock.sh
en Linux con GCC y llamadas ABI Win64 simuladas, incluyendo eventos de
panel hijo, registro/formulario activo, busqueda/reemplazo, seleccion y
aplicacion de fuentes, liberacion de HFONT, impresion (exito, cancelar,
abortar) y popup. Pasan las pruebas previas V1-V3. Se comprobaron 133
entradas API con sus etiquetas de ensamblador presentes. No hay Cargo
disponible en este entorno: falta compilar los PRG con hbc y probar en
Windows real. No se ha probado impresion real ni persistencia DBF V4.

No se afirma compatibilidad integral de HarbourBuilder ni sus clases:
quedan pendientes las clases y propiedades completas, DBGrid con enlace
automatico, tipos N/D/memo, multiples areas, SQL, reportes y paginacion,
WebView, mapas, 3D y los motores GUI de Linux/macOS/OS2. La portabilidad
del compilador no implica que los controles Win32 existan en esos sistemas.
