# FIX — retorno de ventanas y cierre de la sesión VMYSL

Incremental sobre V0003 ACTIVATE + ODBC. No modifica consultas, perfiles
ni detección ODBC. Se conserva la API y la sintaxis ACTIVATE.

## Corrección del motor nativo

- El diálogo modal queda asociado al HWND propietario inmediato mediante
  SetWindowLongPtrW/GWLP_HWNDPARENT, incluso si se creó antes de activar.
- Al cerrar con X, UI_FormClose, UI_FormDestroy o HrGuiEndModal, si la
  ventana es un modal activo se habilita su propietario (solo cuando
  estaba habilitado antes) previo a DestroyWindow. Si falla la destrucción,
  se vuelve a deshabilitar el propietario.
- Los ancestros suspendidos no aceptan WM_CLOSE ni un cierre explícito
  mientras exista un modal activo. El bucle anterior recupera su estado y
  la relación modal previa.
- Al retornar al propietario antes visible, se restaura si quedó
  minimizado/oculto, y se intenta activar/traer al frente. Si ya está
  visible no se cambia su estado normal/maximizado. Windows puede
  restringir la activación en primer plano si otra aplicación tiene foco.
  Un propietario originalmente oculto o deshabilitado conserva su estado.
- WM_QUIT o error de GetMessage provoca el desenrollado de todas las
  activaciones anidadas, en vez de consumir el mensaje en el modal y
  dejar un bucle superior esperando.

## VMYSL

Visor -> Volver a conexiones / X -> Administrador -> Volver / X -> Dashboard.
Salir / X del dashboard termina la aplicación. El login cancelado también
termina. Limpieza final de ADO/COM y de handles estáticos de las pantallas.

## Instalación

Si quedó una instancia vieja sin ventana, abrir otra consola PowerShell,
verificar el proceso y detener únicamente VMYSL antes de sustituir el EXE:

```powershell
Get-Process vmysl_hr -ErrorAction SilentlyContinue
Get-Process vmysl_hr -ErrorAction SilentlyContinue | Stop-Process
```

Respaldar y extraer sobre la raíz actual conservando las rutas.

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
.\target\release\hbc.exe .\tests\gui-native\modal_stack.prg modal_stack.exe
if ($LASTEXITCODE -eq 0) { .\modal_stack.exe }
```

Abrir administrador, abrir visor, cerrar visor por X, cerrar administrador
por X, volver a abrir ambos y comprobar sus botones Volver. Salir del menú:
debe imprimirse FIN y retornar el prompt. Repetir con VMYSL.

En preparación pasaron los mocks nativos de tres ventanas (propiedad,
habilitación previa a destruir, restauración de ventanas ocultas/minimizadas,
X y cierre completo), WM_QUIT anidado, GUI completo, login, layout y ODBC.
No se dispone de cargo/rustc ni Windows en el entorno de preparación.
Pendiente prueba en PE64 real; el mock no garantiza la política de foco
del escritorio de Windows. No se ha confirmado que el proceso mostrado
en la captura sea una ventana oculta o un bloqueo independiente.
