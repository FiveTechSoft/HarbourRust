# ACTIVATE — HarbourRust GUI nativa

Comandos integrados en HBC (sin necesidad de incluir un archivo .ch).
Se aplican a los manejadores numéricos obtenidos de UI_FormNew.
No se cambió el motor gráfico, las conexiones, ADO, SQL ni los perfiles.

```xbase
ACTIVATE WINDOW f CENTERED
ACTIVATE WINDOW f MAXIMIZED AUTOLAYOUT
ACTIVATE DIALOG f CENTERED
ACTIVATE DIALOG f CENTERED RESULT nResult
ACTIVATE FORM f CENTERED MAXIMIZED AUTOLAYOUT
ACTIVATE FORM f MODAL CENTERED RESULT nResult
```

- WINDOW y FORM usan UI_FormRun (ventana principal).
- DIALOG usa UI_FormShowModal; MODAL hace lo mismo en WINDOW o FORM.
- CENTERED llama a UI_FormCenter.
- MAXIMIZED llama a UI_FormMaximize.
- AUTOLAYOUT, opcional, llama a UI_FormAutoLayout antes de maximizar.
- RESULT guarda el resultado modal como entero, equivalente a
  nResult := Int(UI_FormShowModal(f)). Requiere DIALOG o MODAL.
- Las opciones pueden aparecer en cualquier orden; se ejecuta siempre
  centrado, auto-layout, maximizado y apertura, según corresponda.
- No se admiten opciones repetidas, expresiones en lugar del manejador
  variable, NOWAIT ni otros modificadores de FiveWin en este incremento.
- Las reglas particulares #xcommand del usuario se expanden antes de
  llegar al parser. El adaptador experimental de objetos y su .ch no se
  modifican; este comando integrado se dirige al GUI nativo de HarbourRust.

VMYSL usa la sintaxis en el login, dashboard, administrador de conexiones
y visor ADO, con exactamente la misma secuencia de operaciones anterior.

## Compilar

Cerrar el visor, hacer respaldo y extraer el ZIP sobre la raíz del
HarbourRust-main actual conservando las rutas.

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
cargo build --release
if ($LASTEXITCODE -eq 0) {
    .\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
    if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
}
```

## Pruebas

```powershell
cargo test --bin hbc gui_native_activate_tests
.\target\release\hbc.exe .\tests\gui-native\activate.prg activate_demo.exe --target=windows
if ($LASTEXITCODE -eq 0) { .\activate_demo.exe }
```

El programa de prueba abre un diálogo centrado y, al pulsar Aceptar,
una ventana maximizada. La suite run.ps1 también compila la prueba.
En el entorno de preparación pasaron los mocks nativos completos y
de layout. No había cargo/rustc ni Windows: falta ejecutar las pruebas
Rust y verificar los ejecutables PE en el equipo del usuario.
