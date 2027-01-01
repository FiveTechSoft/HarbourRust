# HarbourRust GUI V0003 — incremento sobre V0002

Objetivo: Win64 PE interno, sin cambiar COM/CreateObject, RDD ni los backends existentes.
Aplicar este ZIP en la raíz del proyecto después de V0001 y V0002.

## Controles y métodos nativos añadidos

- TFolder / TTabControl2: UI_SetCtrlOwner(hControl,hTab,nPage),
  UI_GetCtrlOwner(hControl), UI_GetCtrlPage(hControl),
  UI_SetPendingPageOwner(hTab,nPage). Páginas de índice cero en la API nativa.
  La creación de un control consume un propietario pendiente para su mismo formulario.
  UI_TabControlSetSel y la notificación Win32 TCN_SELCHANGE actualizan la visibilidad.
  lVisible explícito se conserva al cambiar de página. UI_SetCtrlOwner(h,0,0) separa
  el control. Las coordenadas siguen siendo relativas al formulario, no a la página.
  No se admite anidamiento de pestañas; UI_TabClear oculta los controles de páginas
  que ya no existen y conserva su índice para una posible reconstrucción.
- TStringGrid: UI_StringGridNew(hForm,x,y,w,h,nCols,nRows),
  UI_GridSetCell(h,col,row,cText), UI_GridGetCell(h,col,row).
  Matriz ListView Win32, líneas de cuadrícula, 1–128 columnas y 0–10000 filas.
  nColCount/nRowCount recuperables mediante UI_GetProp. La escritura puede ampliar
  filas hasta el límite (como Browse). Edición interactiva, encabezados fijos,
  asignación de dimensiones y selección avanzada quedan pendientes. La clase
  candidata usa índices desde uno; la API nativa usa cero.
- TMaskEdit: UI_MaskEditNew(hForm,cMask,x,y,w,h),
  UI_SetProp/UI_GetProp con cEditMask, HrGuiMaskValid(h).
  Control EDIT Win32 con longitud limitada; 9=dígito ASCII, A=letra ASCII,
  X=alfanumérico ASCII, otros caracteres literales. Máximo 63 unidades UTF-16.
  Máscara vacía acepta cualquier texto. Validación explícita, no formateo
  automático mientras se escribe ni bloqueo de caracteres individuales.
  Presets nMaskKind, máscaras Harbour avanzadas, reemplazo automático y
  validación Unicode de clases quedan pendientes.
- DBGrid: ejemplo separado de lectura DBF con dbUseArea, FieldGet y dbSkip.
  Los registros se copian a la cuadrícula, no es un RDD enlazado dinámicamente.
  El DBF de prueba contiene 3 registros y tres campos de tipo carácter.
  No se modificó el motor DBF ni se añadió acceso MySQL/SQL/OBJECT.

Los adaptadores TStringGrid, TMaskEdit y TFolder de gui/classes.prg son
experimentales; no son un reemplazo completo de las clases originales.
No se cambian los backends de Linux/macOS/OS2/Android/iOS: siguen pendientes.
El límite de 512 handles del runtime se mantiene.

## Prueba en Windows desde la raíz

    cargo test --bin hbc gui_native
    cargo build --release
    .\target\release\hbc.exe .\tests\gui-native\controls_v3.prg controles_v3.exe
    .\controles_v3.exe
    .\target\release\hbc.exe .\tests\gui-native\dbgrid_dbf_v3.prg dbgrid_dbf_v3.exe
    .\dbgrid_dbf_v3.exe

Esperado: página captura 0, existencias 1, mascara verdadera y falsa,
columnas 3, filas 4, celda Leche y GUI error 0. Al cambiar pestañas se
muestran sólo sus controles. El segundo ejecutable debe mostrar 3 registros
DBF y 3 filas. Ejecutar desde la raíz para localizar el fixture.

## Validación realizada

    PYTHONDONTWRITEBYTECODE=1 python gui/generate_win.py
    bash tests/gui-native/run_mock.sh

El mock GCC/ELF ejecuta el ensamblador real del runtime con llamadas Win64
simuladas. Incluye regresión de V1/V2 y pruebas nuevas de propiedad de página,
notificación Win32, visibilidad explícita, matriz y máscara válida/inválida.
No es una prueba visual Windows. El entorno actual carece de cargo/rustc;
no se pudo ensamblar PE con hbc real, ejecutar los PRG ni validar las clases.
