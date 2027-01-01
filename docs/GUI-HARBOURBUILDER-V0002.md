# HarbourRust GUI V0002 — incremento Windows x64 experimental

Requiere V0001 aplicado. Benjamín confirmó V0001 en Windows: controles.exe
(43.008 bytes), Texto: Cafe / Celda: Cafe, Error GUI: 0 y MsgInfo desde OnClick.
V0002 todavía requiere prueba Windows.

Se amplía de 38 a 100 entradas públicas. No se introduce VM Harbour, Qt ni
enlace C/C++ externo; Win64 carga las DLL de sistema user32, comctl32,
msftedit, gdi32 y comdlg32 según uso. No cambia COM, RDD ni los puntos
de inserción del compilador V0001. Sólo se soporta PE x64 interno.

## Instalación PowerShell

Descomprimir sobre la carpeta HarbourRust-main con V0001.

    cargo build --release
    cargo test --bin hbc gui_native
    .\target\release\hbc.exe .\tests\gui-native\controls_v2.prg controles_v2.exe
    .\controles_v2.exe

El ejemplo muestra menú, toolbar, árbol, tabs, calendarios/fecha,
RichEdit, botones, figura/bisel, TrackBar, progreso, grid y barra de estado.
Los botones y menús abren un diálogo modal o selector de archivos.
Cerrar el modal con X vuelve al formulario principal. Timer escribe
cada 10 segundos. El ejemplo no conecta a una base real.
Para regresión ejecutar también controls.prg y com_gui.prg, o:

    powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\gui-native\run.ps1 -Interactive

## Entradas y operaciones nuevas

Los nombres UI_* conservan la entrada de HarbourBuilder cuando es posible;
HrGui* son helpers nuevos. Los IDs son opacos, no HWND ni punteros.

| Grupo | Operaciones |
|---|---|
| Formularios | UI_FormShowModal(h), UI_FormResult(h), HrGuiEndModal(h,nResultado), UI_FormSetPos(h,x,y), HrGuiMove(h,x,y,w,h), HrGuiFocus(h) |
| Botones | UI_BitBtnNew, UI_SpeedBtnNew (texto y geometría de UI_ButtonNew), OnClick |
| RichEdit | UI_RichEditNew(hForm,x,y,w,h); cText y propiedades comunes |
| TreeView | HrGuiTreeAdd(h,idPadre,cTexto) con 0 raíz; HrGuiTreeSelect/Expand/GetSelected/Clear |
| Tabs | HrGuiTabAdd(h,cTexto), UI_TabControlSetSel(h,n), HrGuiTabGetSel/Clear, aTabs serializado |
| Fecha | HrGuiDateSet(h,año,mes,día), HrGuiDateGet(h) entero YYYYMMDD para ambos controles de fecha |
| Combo/List | UI_ComboGetItem(h,i), UI_ComboGetCount(h), HrGuiComboDelete/Clear, HrGuiListGetItem/GetCount/Delete/Clear, aItems serializado |
| Browse/ListView/DBGrid visual | UI_DBGridNew(hForm,x,y,w,h), UI_BrowseAddCol/SetCell/GetCell, HrGuiBrowseRowCount/Clear/DeleteRow/GetSelected, UI_BrowseSetColProp(h,col,"nWidth",n) |
| Timer | UI_TimerNew(hForm,ms), OnTimer, lEnabled y nInterval |
| Menú | UI_MenuBarCreate(hForm), UI_MenuPopupAdd(hForm,cTexto), UI_MenuItemAddEx(hForm,idPopup,cTexto,bAccion), UI_MenuSepAdd |
| Toolbar | UI_ToolBarNew(hForm), UI_ToolBtnAdd(h,cTexto,cTooltip), UI_ToolBtnOnClick(h,i,bAccion), UI_ToolBtnAddSep |
| Estado | UI_StatusBarCreate(hForm), UI_StatusBarSetText(hForm,panel,cTexto), HrGuiStatusParts(hForm,anchoPrimero) |
| Indicadores | HrGuiProgressGet(h), HrGuiTrackBarNew(hForm,x,y,w,h), HrGuiTrackSet/Get, HrGuiUpDownNew/Range/Set/Get |
| Imagen | UI_ImageNew(hForm,x,y,w,h), HrGuiImageLoad(h,rutaBMP), HrGuiImageClear(h) |
| Forma/bisel | UI_ShapeNew, UI_BevelNew |
| Diálogos | HrGuiOpenFile(cTítulo), HrGuiSaveFile(cTítulo), HrGuiChooseColor(nCOLORREF) |
| Propiedades | lVisible, nLeft, nTop, nWidth, nHeight, aItems y aTabs (delimitados por barra vertical) |
| Eventos | OnClick botón/check/radio, OnChange Edit/Combo/List y selección de TreeView/Tab/Date/Calendar, OnTimer |

Browse y tabs: índices base 0; Combo/List: base 1; toolbar: base 0.
Selección Browse/Tab -1 significa ninguno. Cancelar archivo regresa cadena
vacía; cancelar color regresa NIL. Selector de guardado no guarda datos.

## Alcance real y límites

- Hasta 512 IDs de controles/acciones, otros 512 nodos y 512 menús popup,
  no reciclables. Browse 10000 filas/128 columnas.
- Modal anidado deshabilita/restaura el formulario previo. No recursos .rc.
- Codeblocks de eventos cero parámetros, entero de retorno, sin capturas;
  una notificación pendiente por dispatch (se pueden coalescer eventos).
  No todos los eventos, OnPaint/OnCloseQuery ni aridad variable.
- UI_FormNew acepta tres parámetros, no la variante con fuente.
- BitBtn/SpeedBtn son botones de texto, sin Kind, iconografía ni
  ModalResult automático; Image permite BMP, no PNG/JPEG/SVG ni escalado.
  Shape/Bevel son figuras/bordes estáticos básicos.
- RichEdit nativo sin API RTF/streaming aún. TreeView nodos de texto,
  sin imágenes/edición; TabControl etiquetas/selección, sin gestión
  automática de páginas hijas. UpDown sin enlace a control buddy.
- DBGrid estático en ListView report; NO DataSource, RDD, SQL, edición
  de registros ni enlace automático. Navegación de datos pendiente.
- Menús adjuntos al form, sin popup independiente, aceleradores ni
  shortcuts. Toolbar textual, tooltip se acepta pero no se usa aún;
  estado 1/2 paneles. No redocking ni layout automático en resize.
- Timer IDs no visuales, no usar funciones de geometría/texto sobre ellos.
- gui/classes.prg tiene adaptadores PRG candidatos y parciales no
  validados por hbc. No reemplazar classes.prg original de HarbourBuilder.
- NO completados: WebView, reportes/impresión, diseñador, 3D/mapas,
  clases de datos y todos los componentes/propiedades/eventos originales.
- Linux GTK3, Cocoa/macOS, Android e iOS pendientes. Destino no soportado
  se rechaza explícitamente. La arquitectura definitiva necesita lowering
  común, adaptadores por target y compatibilidad del runtime con la API
  Harbour para incorporar motores originales donde resulte viable.

## Pruebas realizadas

bash tests/gui-native/run_mock.sh: PASÓ. Ensambla y ejecuta código real
x86-64 con GCC usando funciones del sistema Win64 simuladas (MS ABI).
Cubre V1, combo, serialización, geometría, árbol, tabs, fecha, Browse,
progreso, timer, menú, toolbar, estado, eventos, modal anidado/resultado,
liberación de BMP y ABI de selector de archivos/color. No crea ventanas
Windows reales. GNU as validó sintaxis en una copia ELF temporal.

100 registros tienen sus etiquetas de entrada, sin duplicados. Generación
reproducible (python gui/generate_win.py). COM y los puntos de inserción
V0001 src/hbc.rs, src/real_main_prepare.rs, src/real_main_emit.rs intactos.

NO ejecutado aquí: cargo/rustc (no disponibles), hasm, PE, PRG, clases,
GUI Windows real V0002, COM+GUI real ni otras plataformas. La evidencia
Windows real V0001 no se extrapola a V0002.

El inventario completo gui/inventario_harbourbuilder.csv marca los
componentes y funciones de cada backend del original; no equivale a
implementación total. No se copiaron todos los motores originales: se
amplió el backend Win64 nativo por etapas.
