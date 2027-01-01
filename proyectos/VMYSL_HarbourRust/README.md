# VMYSL / HarbourRust — Fix07 (revisión)

Aplicación Windows x64, login de demostración, centro de herramientas y
visor ADO/ODBC MySQL/MariaDB de solo lectura. El gestor permite perfiles
locales, DSN de Windows y configuración manual. Las claves no se guardan.
Se mantiene la configuración y ruta de registro de Fix06g.

## Compilación desde la raíz de HarbourRust

```powershell
powershell -ExecutionPolicy Bypass -File proyectos/VMYSL_HarbourRust/build.ps1
.\vmysl_hr.exe
```

El índice `vmysl.hbp` lista los formularios y módulos, siguiendo la estructura
del índice HarbourBuilder. El script invoca hbc con --with= por módulo;
los PRG ya no se incluyen unos a otros. Se requiere Fix07 sobre Fix06g,
ADO y el controlador ODBC apropiado de 64 bits. Para usar servidor real,
emplear una cuenta de solo lectura y la configuración TLS del servidor/DSN.

## Módulos

- vmysl.prg: entrada y acceso.
- login.prg: login probado en Fix06g, sin cambios de comportamiento.
- menu.prg: formulario principal.
- conexion.prg: formulario de perfiles e integración.
- visor.prg: formulario del visor.

Las clases GUI reutilizables están en `gui/classes.prg`; el adaptador ADO
en `gui/adoconnection.prg` y los componentes de perfiles/visor en
`gui/adoclasses.prg`. La aplicación hereda de ellos.

Validación y limitaciones: `gui/FIX07.md`.
