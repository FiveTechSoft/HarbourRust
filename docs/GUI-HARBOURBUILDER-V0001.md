# HarbourRust + HarbourBuilder — GUI V0001 (experimental)

Este incremento se preparó sobre HarbourRust_Limpio.zip (hbc 0.12.0) y
HarbourBuilder-main.zip (commit 2a4bcb5768755359deaca3e7469ecf8409049fc2).
No reemplaza el código de HarbourBuilder ni modifica los motores originales.

## Diseño

Se conservan los nombres UI_* del puente de HarbourBuilder donde es posible.
El frontend Rust registra los símbolos nativos sólo si se usan. Reutiliza
el marshaler de casillas Dyn del puente Extend, igual que COM, pero genera
un runtime de ensamblador propio al emitir el PE. No requiere VM Harbour,
DLL auxiliar, Qt, ni compilador externo para compilar el PRG al EXE.
El programa sigue siendo un PE de consola, y Win32 crea sus ventanas.
El backend carga user32.dll y comctl32.dll del sistema y resuelve sus
exportaciones; utiliza UTF-16 en Win32. El código de COM no fue modificado.

Seleccion de plataformas: esta fase permite exclusivamente el PE interno
Windows x64; Linux, Cocoa, Android, iOS y cualquier otro destino se rechazan
al usar esta API. La capa de clases original requiere adaptación adicional.
No hay enlace binario directo con hbbridge.cpp ni compatibilidad HB_FUNC
completa. La integración con el IDE no está implementada.

## API disponible (candidata a prueba Windows)

- UI_FormNew(titulo, ancho, alto); UI_FormRun, UI_FormShow, UI_FormHide,
  UI_FormClose y UI_FormDestroy. Un bucle principal, formularios no modales.
- UI_LabelNew, UI_EditNew, UI_MemoNew, UI_ButtonNew, UI_CheckBoxNew,
  UI_RadioButtonNew y UI_GroupBoxNew: (form, texto, x, y, ancho, alto).
- UI_ComboBoxNew, UI_ListBoxNew, UI_BrowseNew, UI_ProgressBarNew:
  (form, x, y, ancho, alto).
- UI_ListViewNew, UI_TreeViewNew, UI_DateTimePickerNew,
  UI_MonthCalendarNew y UI_TabControlNew: creación visual inicial;
  NO implementan todavía los métodos específicos de esos componentes.
- UI_GetProp/UI_SetProp: cText, lEnabled, lChecked (check/radio),
  nItemIndex (combo/listbox, 1-based; 0 sin selección). Nombres exactos.
- UI_ComboAddItem/UI_ComboSetIndex, HrGuiListAddItem/HrGuiListSetIndex.
- UI_OnEvent(hButton,"OnClick",{ || FuncionQueRetornaEntero() }).
  Sólo botón, bloque de cero parámetros, sin capturas; callbacks desde el
  bucle PRG después de DispatchMessage, no dentro de WndProc.
  Un bloque capturado se rechaza en runtime (HrGuiError). No OnChange,
  OnCloseQuery, eventos de edición ni captura de parámetros.
- UI_BrowseAddCol(h, titulo, campo, ancho, alineacion) devuelve índice
  0-based. Campo se acepta pero no se enlaza a una BD. UI_BrowseColCount,
  UI_BrowseSetCell(h,fila,col,texto), UI_BrowseGetCell(h,fila,col) y
  UI_BrowseRefresh(h). Filas/columnas 0-based, 10.000 filas / 128 columnas.
  Usa ListView en modo reporte; no hay editor, ordenación, footer ni DBGrid.
- HrGuiProgressSet(h, porcentaje entero 0..100).
- MsgInfo(cTexto) y MsgYesNo(cTexto), diálogos modales del sistema.
  No UI_FormShowModal, selección de archivos, fuentes o colores todavía.
- HrGuiError() devuelve 0 si no hubo error de validación/creación
  registrado desde la última lectura; 1 si lo hubo, y limpia el estado.
  No equivale a GetLastError ni cubre todos los fallos de operaciones Win32.

La API interna gestiona hasta 512 identificadores (no se reciclan),
los valida y descarta los hijos cuando su formulario se destruye.
Cadenas hasta 4095 unidades UTF-16 por conversión y lectura, se rechazan
entradas demasiado largas. Sin hilos, macros ni EXTERNAL explícitos,
sin formularios modales anidados; las aplicaciones que no llaman la
API conservan su flujo anterior. Las pruebas de regresión del compilador
no se pudieron ejecutar en el entorno de preparación.

## Instalar y validar

Descomprimir el ZIP incremental en C:\Rust\HarbourRust\HarbourRust-main
conservar copia de los cuatro archivos modificados src/hbc.rs,
src/real_main_prepare.rs, src/real_main_emit.rs y src/type_expr_call_sigtail.rs.

Desde PowerShell en esa carpeta:

```powershell
cargo build --release
cargo test --bin hbc gui_native
.\target\release\hbc.exe .\tests\gui-native\controls.prg controles.exe --target=windows
.\controles.exe
```

O ejecutar el conjunto de compilación y pruebas interactivas:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\gui-native\run.ps1 -Interactive
```

Resultado esperado: ventana con edición, botones, combo/lista, Browse de
productos y progreso. El botón abre un MsgInfo. La prueba COM crea un
Scripting.Dictionary (si está registrado) y abre una ventana. Ejecutar
también las pruebas COM originales. Si falla, conservar la salida exacta.

### Adaptador de clases en investigación

gui/classes.prg y gui/hbbuilder.ch son adaptaciones parciales candidatas,
no la biblioteca original de 130 componentes. Conservan firmas básicas
de TForm, TLabel, TEdit, TButton, etc. El preprocesador experimental
acepta DEFINE FORM, SAY, GET, BUTTON y ACTIVATE FORM sin opciones extra.
La inferencia de clases, parámetros objeto, setters y llamadas dinámicas
necesita pasar la validación de hbc antes de dar estas clases por operativas.
Ejecutar run.ps1 con -ExperimentalClasses para verificar esta ruta.
No copiar estos dos archivos sobre los originales de HarbourBuilder.

## Pruebas reales en el entorno de preparación

- GNU as x86-64: sintaxis del runtime validada, cambiando únicamente la
  bandera de sección .rdata de COFF por .rodata ELF en una copia temporal.
- Linux GCC con funciones Win64 simuladas (`bash tests/gui-native/run_mock.sh`):
  PASÓ creación, acceso a propiedades, selección, Browse columnas y celdas,
  callback, cierre, rechazo de identificadores obsoletos y error.
  Ejecuta el código máquina del runtime real contra API simulada; no
  ejecuta un PE ni crea ventanas reales. No valida hasm ni Rust.
- COM: src/com_native.rs, src/hrcom_win.s y la documentación COM originales
  idénticos byte por byte al ZIP de entrada.
- NO ejecutado: cargo/rustc (ausentes), ensamblador interno hasm y PE,
  compilación de PRG y clases, GUI nativa, coexistencia COM+GUI,
  regresiones completas, Linux GTK3, macOS, Android e iOS.

## Pendientes

gui/inventario_harbourbuilder.csv enumera las clases y HB_FUNC encontrados
en los originales, con su archivo y estado. Los símbolos de otros
backends están inventariados, no portados. La arquitectura final necesita
compatibilidad de objetos/arrays y callbacks persistentes, preprocesador
real de hbbuilder.ch, selección de backend por target, y las funciones
especializadas de cada componente (DBGrid/DataSource, reportes,
impresión, menús, diálogos completos, diseñador, TreeView, etc.).
Luego integrar clases y diseñadores existentes en HarbourBuilder sin
duplicar su API. No confundir creación visual con compatibilidad total.

Generación del runtime: python gui/generate_win.py.
