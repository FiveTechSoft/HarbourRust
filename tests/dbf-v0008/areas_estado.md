# Áreas, alias y navegación DBF

Se revisaron las funciones de selección, navegación y escritura del adaptador nativo de V0007 con los incrementos hasta B02A. Este corte describe lo observado en las fuentes. La aprobación de Windows queda pendiente.

## Cambios

- `dbSelectArea(Alias(1))`, `dbSelectArea(cAlias)`, `Select(Alias())` y `FieldPos(cCampo)` aceptan cadenas Dyn. La selección de área admite también enteros Dyn. Los tipos incompatibles producen un error de ejecución. Se evalúa una vez cada argumento y se libera la copia temporal.
- `SET DELETED ON/OFF` y `Set(11)` usan la entrada nativa de Windows después de una operación DBF, sin macros ni RDD externo. En Linux se corrigió la consulta de estado. El valor -1 se pasaba en 32 bits y activaba el filtro inadvertidamente.
- El estado es global. Sin índice activo, el filtro omite los borrados en los desplazamientos. `dbGoTo()` sigue posicionando por número físico. No combinar este filtro con un orden activo.

## Verificación

`areas_dyn.prg` abre en lectura los dos archivos de prueba incluidos en tests/gui-native. Ejecutarlo desde la raíz. `deleted_win.prg` crea o reemplaza v0008_deleted.dbf en el directorio de trabajo. Ejecutarlo en un directorio temporal. Comparar cada línea sin espacios exteriores con el fichero .expected.txt correspondiente.

En Linux con GCC se ejercitaron fragmentos de las ramas de ensamblador contra generated/hrdbf_linux.s con ambas tablas y se reprodujeron los trece resultados previstos. Se probó por separado el cuerpo de hrdbf_app_setdel de generated/hrdbf_windows.s con RCX y 32 bytes de espacio reservado. Estas comprobaciones aisladas no cubren la compilación del PRG ni la ejecución en Windows.

## Alcance del motor revisado

- Hasta ocho áreas, selección por número, alias o primera libre con 0. Se conservan las posiciones por área. El adaptador permite lectura compartida mediante una copia tomada al abrir y escritura exclusiva. Faltan bloqueos para escritura compartida y sincronización de cambios externos.
- Ya hay altas, edición, borrado lógico y recuperación. Las modificaciones se envían al sistema operativo al escribir. dbCommit no fuerza un vaciado a disco.
- La base de Linux admite un subconjunto de DBT. La versión Windows de la base rechaza memo. Quedan por completar DBT en Windows y FPT.
- Se encontró soporte parcial NTX y CDX. La creación está restringida por tipo y tamaño de clave, número de páginas y plataforma. La creación del primer TAG estructural CDX está limitada a Linux y a una sola hoja. Los índices compartidos necesitan trabajo adicional.
- COUNT, SUM, LOCATE y CONTINUE ya se expanden con restricciones de alcance. Faltan filtros generales, relaciones, scopes y mantenimiento completo con PACK y ZAP en el adaptador nativo revisado.
