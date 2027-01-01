# VMYSL — administrador de conexiones ADO

Incremento acumulado sobre V0003 + FIX01 + Login/Dashboard. Sustituye únicamente
`proyectos/VMYSL_HarbourRust/vmysl.prg`. No modifica hbc.exe, el runtime, MariaDB,
ni el motor de navegación SQL.

## Uso

1. Ingresar al login de demostración (admin / 123).
2. Desde Opciones > Visor ADO, o el botón del dashboard, abrir el administrador.
3. Elegir una conexión en el combo. Si todavía no hay catálogo, aparece el perfil
   MySQL local (MySQL ODBC 26.10 Unicode Driver, localhost, 3306, root).
4. Nuevo limpia la selección y prepara los campos; Agregar registra un nuevo
   perfil, Modificar guarda los cambios en el seleccionado, Borrar solicita
   confirmación y elimina solo el perfil. Actualizar lista vuelve a leer el catálogo.
   Se valida el nombre, controlador, servidor, usuario, puerto 1–65535 y nombre
   duplicado (sin distinguir mayúsculas ASCII).
5. Ingresar la clave de la cuenta de base de datos y pulsar Conectar. Si la
   conexión ADO y SHOW DATABASES funcionan, abre el visor con esa conexión,
   sin reconectar. Si falla, muestra un aviso y deja el administrador abierto.
6. Cerrar el visor libera COM y vuelve al administrador. Volver regresa al
   dashboard. El visor mantiene las operaciones y paginación de solo lectura.

## Persistencia

Hasta 32 perfiles en un REG_SZ bajo el usuario actual de Windows:

`HKEY_CURRENT_USER\Software\HarbourRust\VMYSL\ConnectionsV1`

Se utiliza COM WScript.Shell para leer/escribir, pues las funciones de archivo
nativas de este respaldo están limitadas a Linux. Se verifica cada escritura
leyendo nuevamente el valor. Inicialmente el perfil local es implícito; se
persiste al agregar, modificar o borrar un perfil. Incluso un catálogo vacío
se conserva para que el perfil inicial no reaparezca después de borrarlo.
El formato lleva la cabecera VMYSL1: y registros de 389 bytes UTF-8.
Los campos tienen longitudes máximas en bytes: nombre 64, controlador 128,
servidor 128, puerto 5, usuario 64. No contiene claves de base de datos.
Las claves se introducen en campos enmascarados y se limpian al regresar del
visor; no se guardan en el registro. No hay sincronización entre PCs ni bloqueo
transaccional entre varias instancias de VMYSL; utilizar una sola instancia
para editar perfiles. Si una política de Windows bloquea WScript.Shell,
no se pueden conservar perfiles. La lectura inicial ausente presenta el
perfil local; un formato inválido no se sobrescribe.

El respaldo normal de archivos del proyecto no incluye este registro. Si se
desea exportar el catálogo local (sin claves), desde PowerShell:

```powershell
reg export "HKCU\Software\HarbourRust\VMYSL" ".\vmysl_conexiones.reg" /y
```

## Compilar

Cerrar VMYSL y extraer el ZIP sobre la raíz de HarbourRust-main conservando
las rutas. En PowerShell:

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
.\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
```

## Verificación

- Revisión estática de funciones, callbacks, nombres de API y bloques: OK.
- Modelo independiente de posiciones de registros: altas, reemplazos y bajas
  al inicio, medio y final, catálogo vacío, límite de 32 y exclusión de clave: OK.
- Mock nativo Win64 ejecutado sobre Linux: combo (alta, selección, lectura,
  borrado, limpieza) y diálogo de confirmación: OK. Mock de login: OK.
- Sin compilador hbc ni runtime Windows en el entorno: compilación de PRG,
  COM WScript.Shell, persistencia real, conexión ODBC y ventanas pendientes
  de comprobar en el equipo del usuario. El mock general previo falla en una
  aserción de fuente; este incremento no cambia el runtime.
- Se mantienen límites existentes del runtime, incluidos 512 identificadores
  GUI por proceso. Reiniciar VMYSL si se agota tras muchas reaperturas.

Prueba manual recomendada: agregar dos perfiles de prueba, modificar uno,
cerrar y abrir VMYSL, verificar el combo, borrar uno y cancelar una segunda
baja. Probar una clave incorrecta y una válida. Abrir facturas, paginar y
volver al administrador. Comprobar que los totales del dashboard siguen
actualizándose.
