# Adaptador experimental de TDBFTable y TBrowse

La clase hereda de TDatabase en gui/adoconnection.prg. La definición HR_DBF_ONLY permite utilizar esa clase base sin cargar TADOConnection. Para combinar ambas conexiones en Windows, omitir HR_DBF_ONLY. La definición HR_DBF_BROWSE añade LoadDbf(oTable) al TBrowse original y requiere los módulos indicados abajo.

Desde la raíz después de compilar hbc, ejecutar en PowerShell

```powershell
.\target\release\hbc.exe tests/dbf-v0008/classes_table.prg classes_table.exe --target=windows -DHR_DBF_ONLY -Igui --with=gui/adoconnection.prg --with=gui/dbftable.prg
if ($LASTEXITCODE -eq 0) { .\classes_table.exe }
.\target\release\hbc.exe tests/dbf-v0008/classes_browse.prg classes_browse.exe --target=windows -DHR_DBF_ONLY -DHR_DBF_BROWSE -Igui --with=gui/adoconnection.prg --with=gui/dbftable.prg --with=gui/classes.prg --with=gui/dbbrowse.prg
if ($LASTEXITCODE -eq 0) { .\classes_browse.exe }
```

Se esperan los valores .T., .T., 3, 2, PRODUCTO, C, 20, 0, 3, 2, 002, 1, .T., .F., 1 en la prueba de consola. La prueba gráfica debe mostrar tres filas y conservar el registro 2. Ambas pruebas usan tablas de solo lectura. Compilación y ejecución en Windows pendientes.

- Open() usa cFileName con extensión, DBFCDX o DBFNTX, acceso exclusivo, alias configurable mediante cAlias (HRDBF por defecto) y solo lectura de forma predeterminada. Para escribir, establecer lReadOnly en .F. antes de abrir. Cerrar explícitamente con Close().
- Attach(cAlias) toma prestada una tabla ya abierta y permite consultar varias tablas con alias diferentes. Close() desvincula las prestadas y cierra las propias. No cerrar ni reciclar externamente un alias mientras permanezca vinculado. Si se reutilizan simultáneamente número y alias, la clase no distingue la otra tabla.
- Las operaciones conservan el área previa salvo Open() y el método auxiliar EnterArea(). Usar Skip(1) con paso explícito. Seek requiere un índice ya activo. Los fallos fatales de apertura, índice o escritura del motor terminan el proceso. LastError() cubre las validaciones locales.
- LoadDbf reutiliza HrDbBrowseLoad. Copia hasta 10 000 filas de campos C/L/N/D/F/I en orden, con las columnas ya creadas. Devuelve -1 si falla. Los importes conservan la escala del campo y las fechas usan MM/DD/AA. No sincroniza ediciones ni eventos. En products_v3.dbf PRECIO es carácter.
- Quedan pendientes los demás métodos y propiedades de HarbourBuilder, la integración completa de índices y estructuras, el bloqueo multiusuario y la liberación al destruir el objeto.
