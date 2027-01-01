# Fix08a — primer paso de optimización ADO/Browse

Base: Fix07b. El SELECT ordenado de 10 registros con 117 columnas
de facturas respondió en HeidiSQL con 0.000 s a su precisión de
pantalla. No se midió todavía el resto de la ejecución dentro de
HarbourRust, ni se descarta que COUNT o el proveedor ODBC puedan tardar.

## Implementación

- TBrowse:BeginUpdate/EndUpdate encapsulan WM_SETREDRAW. La API nativa
  valida la clase del control y el handle. Las parejas pueden anidarse.
  Si el control está oculto, no se cambia su visibilidad. Se debe
  conservar la visibilidad durante la pareja; no se debe ocultar,
  mover a otro formulario ni destruir el Browse en mitad de una carga.
- TADOViewer:LoadPage reutiliza cada Field del Recordset durante una
  página. El array local contiene solamente handles numéricos de
  64 bits, no objetos Harbour. Se liberan todas las referencias antes
  de cerrar el Recordset, tanto en éxito como si falta un encabezado.
  Los valores siguen obteniéndose mediante la propiedad Value del
  Field; el cursor se avanza con MoveNext.
- La carga se realiza con el repintado suspendido y se reanuda al
  terminar o en el camino de error explícito. No varía la conversión
  de campos, el número máximo de columnas, la geometría ni el SQL.
- 10 filas por 117 columnas: se evitan 1170 obtenciones de Field
  (Fields.Item) y 1170 ComRelease de Field del bucle interior; se
  conserva la obtención y liberación de los 117 Field de encabezado.
  El número de llamadas a SetCell se conserva, pero se evita el
  repintado intermedio.
- El código PRG de VMYSL queda byte a byte intacto. Se conserva COUNT
  exacto, navegación, DSN/ODBC/ADO, temas y la ABI de entradas previas.

## Prueba en Windows

Extraer sobre Fix07b. Ejecutar desde el directorio HarbourRust-main:

```powershell
powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix08a.ps1
.\target\gui-native\ado_fields_fix08a.exe
.\vmysl_hr.exe
```

La prueba ADO usa un Recordset desconectado con dos filas en memoria.
No modifica ninguna base. Debe mostrar PASS antes de probar el visor.
Si falla la compilación, no usar ejecutables antiguos.

En Linux pasan check_fix07_sources.py, run_mock.sh (incluye prueba
nativa de redraw anidado, rechazo de control ajeno y control oculto),
run_mock.sh --login y tests/com-native/run_mock_variant.sh.
No hay cargo/rustc/hbc/Windows en el entorno de preparación.

## Límites

No se introduce todavía GetRows/SAFEARRAY ni SetArray de matrices
completas; la conversión de SAFEARRAY no existe en el runtime COM
actual. Tampoco se ejecuta SQL en otro hilo: las conexiones ADO se
mantienen en su apartamento COM original. Una consulta individual o
una extracción todavía costosa puede bloquear la ventana. No hay
presunción de mejora temporal cuantificada antes de medir en Windows.
Si continúa la lentitud, medir COUNT, SHOW INDEX, SELECT y lectura/
conversión de filas por separado, y diseñar el siguiente incremento de
GetRows y carga por bloques. No cambiar el conteo por una estimación.
