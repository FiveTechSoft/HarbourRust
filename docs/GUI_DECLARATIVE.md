# GUI declarativa nativa HarbourRust (V0003)

`#include "hrgui.ch"` habilita las declaraciones de controles sobre el motor
Win64 actual, sin dependencia de FiveWin ni del adaptador experimental
`hbbuilder.ch`. Las coordenadas son **fila, columna** en pixeles; SIZE expresa
**ancho, alto**. El encabezado esta integrado en hbc y tambien en gui/hrgui.ch.

Ejemplo:

```harbour
#include "hrgui.ch"

FUNCTION Main()
   LOCAL f, b, nResult := 0
   DEFINE DIALOG f TITLE "Mi ventana" SIZE 420,200
   @ 24,25 SAY "Bienvenido" OF f SIZE 350,30
   @ 90,135 BUTTON b PROMPT "Cerrar" OF f SIZE 150,36 ACTION MsgInfo("Hola")
   ACTIVATE DIALOG f CENTERED RESULT nResult
RETURN NIL
```

- DEFINE WINDOW/DIALOG/FORM; SET THEME OF ... TO ...
- SAY, GET VALUE/VAR [PASSWORD], BUTTON ... ACTION, GROUPBOX,
  COMBOBOX [ON CHANGE], BROWSE, ADD COLUMN, MENUBAR, POPUP,
  MENUITEM, MENUSEPARATOR, TIMER.
- GET VAR lee el valor inicial. Use READ GET control INTO variable para
  recuperar el texto editado; no hay enlace automatico de variables.
- Los controles son identificadores nativos, no objetos FiveWin. BUTTON
  con PROMPT devuelve el resultado nativo; HANDLE convierte a entero.
- ControlGet/ControlSet/ControlFocus, EndDialog, CloseWindow,
  operaciones Combo y Browse conservan la semantica nativa anterior.
- ACTIVATE conserva CENTERED, MAXIMIZED, AUTOLAYOUT y RESULT ya existentes.
- La sintaxis incluye otras declaraciones de controles; consulte el
  encabezado para las formas exactas.

VMYSL conserva el mismo layout, coordenadas, eventos, conexion, consultas y
flujo modal. No se sustituyen el motor Win64 ni el adaptador de objetos.

## Verificacion en Windows

En la raiz del proyecto:

```powershell
cargo test --bin hbc gui_native
cargo build --release
.\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
```

La prueba declarative_vmysl_preserves_native_gui_statements compara las
instrucciones nativas generadas por el preprocesador con el diseno anterior.
El caso tests/gui-native/declarative.prg prueba sintaxis de controles;
tests/gui-native/run.ps1 lo compila con la bateria nativa.
