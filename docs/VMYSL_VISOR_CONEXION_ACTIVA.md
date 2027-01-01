# VMYSL — visor ADO sin controles de conexión duplicados

Incremento acumulado sobre V0003 con FIX01, login/dashboard, administrador
de conexiones y motor GUI de centrado/maximizado/etiquetas naturales.

El administrador es el único sitio donde se introducen los parámetros y
la clave del servidor. El visor reutiliza la conexión ADO ya abierta y
muestra el nombre del perfil, junto con la base de datos seleccionada.
Inicialmente muestra «Base de datos: sin seleccionar», porque ADO se
conecta al servidor y el usuario elige la base después. La leyenda se
actualiza cuando SHOW TABLES termina correctamente.

Se eliminan del visor el controlador ODBC, servidor, puerto, usuario,
clave y botones Conectar/Desconectar. «Cambiar conexión» cierra el visor,
libera sus objetos COM y regresa al administrador. La X conserva el
mismo comportamiento. La clave del administrador se vacía al establecer
correctamente la conexión (no se copia al visor). Se aprovecha el espacio
liberado para aumentar la altura del Browse de registros de 290 a 338
unidades de diseño, conservando maximizado y auto-layout.

Se conserva la lógica SQL, paginación de solo lectura, almacenamiento
de perfiles, login, dashboard y motor gráfico anteriores.

## Instalación
Cerrar VMYSL, extraer el ZIP en la raíz HarbourRust-main y reemplazar
el PRG. No necesita recompilar hbc si ya se instaló el incremento
de centrado/maximizado.

```powershell
cd C:\Rust\HarbourRust\HarbourRust-main
.\target\release\hbc.exe .\proyectos\VMYSL_HarbourRust\vmysl.prg vmysl_hr.exe
if ($LASTEXITCODE -eq 0) { .\vmysl_hr.exe }
```

## Pruebas
Revisión estática del flujo, callbacks y conservación de la lógica SQL: OK.
Mocks nativos de GUI (ventanas, login y prueba general): OK.
No hay hbc/Windows en este entorno; falta compilar y probar el PRG en el
equipo del usuario. Probar conexión, elegir bases distintas, paginar,
Cambiar conexión, conectar de nuevo y cerrar mediante X.
