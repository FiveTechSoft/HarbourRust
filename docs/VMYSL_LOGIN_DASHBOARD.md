# VMYSL — acceso de demostracion y menu principal

Incremento sobre V0003 + FIX01, con la correccion de propiedad de cadenas
`cDiag := HB_CStr(cMsg)` incluida. No reemplaza el compilador, no modifica las
bases de datos ni el runtime y no requiere volver a compilar hbc.exe.

## Instalacion

Cerrar VMYSL y extraer el ZIP en la raiz de HarbourRust-main, conservando las
rutas. Reemplazar vmysl.prg. Desde PowerShell:

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
.\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
```

## Cambios

- Login nativo con usuario admin y clave 123 precargados. La clave se muestra
  enmascarada al iniciar. Mostrar/Ocultar alterna la visibilidad y conserva
  el texto editado. La clave no aparece en las etiquetas.
- Acceso correcto abre el dashboard Modern. Cancelar o cerrar termina el
  programa. La clave de demostracion no protege datos ni sustituye autenticar
  una cuenta real.
- Menu Opciones > Visor ADO / Salir; Ayuda > Acerca de HarbourRust. Tambien
  hay botones en la ventana principal.
- Visor modal con su interfaz original, conexion ODBC y paginacion de solo
  lectura. Cerrar el visor libera la conexion y vuelve al dashboard, que
  muestra el ultimo total consultado y el contador acumulado de consultas
  SQL de datos. No se insertan cifras de ejemplo.

## Prueba en Windows pendiente

1. Verificar los asteriscos iniciales y el boton Mostrar/Ocultar (tambien
   despues de editar la clave).
2. Probar clave incorrecta, Cancelar y acceso con admin/123.
3. Abrir el visor desde el menu y desde el boton; conectar, seleccionar una
   tabla, paginar y cerrar. Verificar el resumen al volver.
4. Abrir Ayuda > Acerca de HarbourRust y salir.

Revision estatica de funciones y eventos: OK. La prueba simulada de controles
de login del runtime pasa (ES_PASSWORD, cText, MsgStop, MsgInfo). El mock
general se detiene en una asercion de fuente de sus pruebas existentes;
este incremento no modifica el runtime ni el mock. No se ha compilado ni
ejecutado el PRG en Windows desde este entorno. Sigue vigente el limite del
runtime de 512 identificadores GUI por proceso; si se agota tras muchas
reaperturas del visor, reiniciar VMYSL.
