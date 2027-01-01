# HarbourRust GUI — centrado, maximizado y etiquetas naturales

Incremento acumulado sobre V0003 + FIX01 + Login/Dashboard + Administrador
de conexiones. Se modifica el motor Win32 y la demostración VMYSL. No hay
cambios a las consultas SQL, perfiles, claves, ADO ni MariaDB.

## Nuevas funciones nativas (devuelven lógico si se aceptó la operación)

- `UI_FormCenter(f)`: centra el formulario en el área de trabajo del monitor
  de la ventana activa/foreground; si no existe, usa el monitor del formulario.
  Conserva tamaño, no activa ni cambia el orden z. Si el formulario es mayor
  que el área útil, alinea el origen con el borde superior/izquierdo.
- `UI_FormMaximize(f)`: solicita maximizado al mostrar el formulario tanto
  con UI_FormShow como con UI_FormRun y UI_FormShowModal. Si ya es visible,
  maximiza de inmediato. Es una ventana maximizada normal de Windows,
  no un modo exclusivo sin barra de tareas.
- `UI_FormAutoLayout(f)`: opt-in. Invocar después de crear los controles y
  el menú, y antes de maximizar. Recuerda las dimensiones de cliente y los
  rectángulos de los controles directos. WM_SIZE calcula sus nuevos
  rectángulos a partir de la referencia inicial (sin acumulación de errores
  de redondeo). No escala fuentes, ni redistribuye columnas individuales de
  Browse; las rejillas conservan sus columnas originales y usan el nuevo
  espacio disponible. No escala controles creados después del registro,
  timers, menús ni barras automáticas. No es un motor de anclajes ni un
  layout recursivo para paneles; ventanas muy pequeñas pueden recortar texto.
  No se ha verificado aún en Windows el comportamiento de combos con lista
  desplegable dentro de formularios que opten por el auto-layout.

## Etiquetas

WM_CTLCOLORSTATIC / WM_CTLCOLORBTN para etiquetas y grupos/checkboxes
registrados: modo GDI TRANSPARENT para el texto y brocha del mismo
COLOR_WINDOW que usa la clase del formulario. Así se elimina el rectángulo
gris COLOR_BTNFACE de la etiqueta; la transparencia es visual sobre el
fondo uniforme del formulario, no composición alfa. Los campos Edit,
Browse y botones personalizados mantienen sus colores y estilos. No se
cambia la paleta de fondo de los demás temas.

## Flujo de VMYSL

| Ventana | Apertura |
| --- | --- |
| Login | Centrada |
| Dashboard | Maximizada y controles adaptados |
| Administrador de conexiones | Centrado |
| Visor ADO | Maximizado y controles adaptados |

El login admin/123, selección de conexiones, alta/modificación/baja,
conexión directa y navegación de solo lectura siguen iguales. Cerrar visor
regresa al administrador; Volver regresa al dashboard.

## Instalar y compilar en Windows

Cerrar VMYSL, hacer respaldo y extraer ZIP sobre la raíz HarbourRust-main
conservando rutas. Esta vez se requiere recompilar el compilador debido
a las nuevas funciones y al motor de dibujo.

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
cargo build --release
if ($LASTEXITCODE -eq 0) {
    .\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
    if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
}
```

## Pruebas realizadas

Los siguientes comandos ejecutan el ensamblador real del runtime GUI
mediante un mock de las llamadas Win64 en Linux:

```bash
bash tests/gui-native/run_mock.sh --window-layout
bash tests/gui-native/run_mock.sh --login-only
bash tests/gui-native/run_mock.sh
```

- Nuevo test: monitor con coordenadas negativas, área útil, centrado,
  SetBkMode(TRANSPARENT), brocha y color del sistema, exclusión de Edit
  y botones comunes, escalado 2x/1.5x, restauración, minimizar y
  maximizado al mostrar un modal: OK.
- Login (campo de clave y mensajes): OK.
- Mock GUI ABI V6 general: OK. Se corrigió la comprobación antigua
  de fuentes del mock para admitir los pesos 400/700 y WM_GETFONT;
  se corrigió asimismo la simulación de SetWindowPos y coordenadas.
- API/etiquetas de ensamblador revisadas; PRG conserva operaciones
  y solo añade llamadas de posicionamiento/layout.
- Falta construir hbc y probar el ejecutable PE en Windows real (no hay
  toolchain Rust ni Windows en este entorno). Verificar en particular
  1920x1080 al 125 %, múltiples monitores y restauración de la ventana.

Se mantienen los límites anteriores del runtime (512 identificadores GUI
por proceso, entre otros). No se ha alterado el formato de las conexiones.
