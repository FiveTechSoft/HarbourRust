# B15A: Edición de celdas en vistas DBF virtuales

Base V0036 B14D6 fix01, B14D7 y B14D8 acumulados y aprobados en Windows.

## Perfil
Agregar `-DHR_DBF_DATASOURCE_VIRTUAL_EDIT` al perfil B14D8 con
`HR_DBF_DATASOURCE_VIRTUAL` y `HR_DBF_DATASOURCE_CELL_EDIT`.
`HR_DBF_DATASOURCE_DBLCLICK` agrega la acción nativa de doble clic al
mismo comando declarativo `VIRTUAL DATASOURCE`.
`HR_DBF_DATASOURCE_EXTENDED_CELLS` conserva la validación B14D7 para N/F/D/M.

Sin la nueva bandera, B14D8 sigue siendo de solo lectura en sus celdas.
No se cambian los métodos públicos ni la ABI.

```harbour
@ 10,10 BROWSE oBrowse OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
@ 10,320 DBGRID oGrid OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
// Definir columnas en orden de campos y vincular las vistas después.
oSource:BindBrowse(oBrowse)
oSource:BindGrid(oGrid)
oSource:MoveFirst()
oBrowse:EditDbCell(oSource, oBrowse:Selected(), 1, "NUEVO")
// Doble clic o PromptDbCell conserva el editor modal de la biblioteca.
```

## Implementación
- La selección en una lista virtual es un ordinal visible cero basado.
  Se exige coherencia de handle, marcador de vista, filas observadas y
  conteo físico/visible en el RDD. Se valida columna y registro posicionado.
- La propuesta de edición comprueba `KeyNo()==nRow+1`, nunca usa
  `nRow+1` como RecNo físico. La huella de B14D3 conserva alias, área,
  RecNo, campo, metadatos y valor exacto. En modo virtual suma ordinal,
  cardinalidad visible e identidad del orden. Se revalida justo antes de
  escribir, incluyendo cambios de valor, fila, orden y scope.
- Se conserva la protección de formularios pendientes y la exclusión
  de tablas compartidas, abiertas solo lectura, registros borrados,
  BOF/EOF y edición sobre un registro no seleccionado.
- Se reutilizan `BeginCellEdit/CommitCellEdit/CancelCellEdit`,
  `PromptViewCell`, `AcceptVirtualSelection`, `AfterMove` y las
  operaciones de escritura existentes. Un doble clic identifica,
  selecciona y sincroniza la fila antes de abrir el mismo modal.
- Tras escribir, se refresca el conteo virtual e invalida la pintura; si
  se modificó la clave de índice, la selección sigue al RecNo físico en
  su nuevo ordinal. No se crea un mapa de todas las filas ni una caché
  adicional. `HrGuiVirtualCount` y el proveedor del B14D8 se conservan.
- No se promete costo constante con filtros, scopes y SET DELETED: el
  costo de resolver ordinales y de refrescar se mide por el RDD y Windows.
  No hay transacción ni edición multiusuario nueva; los fallos de E/S
  pueden seguir siendo fatales según el motor preexistente. Cambios
  externos que conservan todos los componentes de identidad/huella no
  se detectan, y hay que hacer RefreshViews después de cambiar orden o scope
  fuera de la fuente. Como en B14D7, el editor de memo limita a 2048 bytes;
  índices BLOB y otros tipos no reconocidos se rechazan.

## Pruebas
- PASS Linux, DBF/NTX reales con funciones de producción extraídas y
  GUI simulada: índices, cambio de clave y ordinal, datos C/N/L, rechazo
  de fila/columna/anchura, datos pendientes, cancelación, cambio externo
  de valor, scope/orden, BOF/EOF, área llamadora y bytes del fichero.
- PASS compilación cruzada PE64 del gate de edición directa y del gate
  con doble clic real en ambas vistas. No se ejecutó Windows en el
  entorno de desarrollo; Benjamín debe correr esas pruebas antes del cierre.
- Los tests D7 cubren los tipos restantes en la ruta materializada,
  reutilizada por B15A; se debe confirmar también su presentación y
  edición virtual en Windows.

### Ejecutar Windows
PowerShell desde la raíz, después de instalar los incrementos:

```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python -u .\tests\dbf-v0008\check_b15a_virtual_edit.py --compiler $hbc --mingw-bin C:\mingw64\bin
if ($LASTEXITCODE -ne 0) { throw 'B15A' }
python -u .\tests\dbf-v0008\check_b15a_virtual_edit.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
if ($LASTEXITCODE -ne 0) { throw 'B15A con D5' }
python -u .\tests\dbf-v0008\check_b14d8_virtual_views.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
if ($LASTEXITCODE -ne 0) { throw 'B14D8 sin edición virtual' }
```

### Linux
```bash
python tests/dbf-v0008/check_b15a_virtual_linux.py --compiler target/release/hbc
python tests/dbf-v0008/check_b15a_virtual_edit.py --compiler target/release/hbc --compile-only
```
