# B15B — Altas, modificaciones y bajas desde Browse/DBGrid virtual

Base: V0036 B14D8 + B14D6 fix01. Extensión opt-in:
`-DHR_DBF_DATASOURCE_VIRTUAL_CRUD` junto al perfil de vistas virtuales
B14D8 (GUI, VIEWS, SYNC, EDIT, CONTROLS, POST, PAGING). No se cambia
la ABI o el comportamiento de los perfiles previos.

## API

Los controles existentes TBrowse y TDBGrid delegan al mismo TDataSource:

```harbour
// oBrowse y oGrid vinculados al mismo oSource virtual; el formulario ya
// contiene controles DBF declarados y está vinculado a oSource.
@ 250,10 BUTTON "Alta" OF oForm SIZE 90,28 ACTION oBrowse:AppendDbRecord(oSource)
@ 250,110 BUTTON "Guardar" OF oForm SIZE 100,28 ACTION oGrid:SaveDbRecord(oSource)
@ 250,220 BUTTON "Baja" OF oForm SIZE 90,28 ACTION oBrowse:DeleteDbRecord(oSource)
@ 250,320 BUTTON "Recuperar" OF oForm SIZE 100,28 ACTION oGrid:RecallDbRecord(oSource)
```

- `AppendDbRecord`: crea un registro blanco, operación inmediata DBF.
  Usa `TDataSource:Append`, guardia de formulario sucio y recarga de vistas.
  Puede ejecutarse sin fila seleccionada, incluso en DBF vacío.
- `SaveDbRecord`: guarda los controles DBF del formulario **ya vinculado**
  al mismo origen. Llama al método `SaveControls`, que valida todos los
  controles antes del primer FieldPut, comprueba el sello del registro y
  refresca las dos listas. Devuelve número de campos guardados, -1 ante
  rechazo, -2 si se guardó pero falló la actualización visual. Este camino
  conserva el alcance de PostFormControls (texto/combobox C y checkbox L);
  edición de otras celdas corresponde a B15A/B14D7.
- `DeleteDbRecord` y `RecallDbRecord`: baja lógica/recuperación, usan
  los métodos ya existentes con avance/retorno de registro de B14C1.
  No se elimina físicamente ni se ejecuta PACK.
- Alta, baja y recuperación devuelven lógico según el contrato existente.
  Las operaciones DBF son inmediatas; un .F. tras una mutación puede
  indicar fallo del refresco, no rollback.
- No acepta un registro físico escrito por la aplicación: valida
  `nVirtualRows`, cuenta física, vistas vinculadas, modo virtual,
  selección visible y posición RDD (`KeyNo()`) para proteger contra
  selección obsoleta. Si se selecciona mediante API, ejecutar primero
  `AcceptBrowseSelection`/`AcceptGridSelection` como corresponde.
  Rechaza objetos desvinculados, origen no virtual, tablas compartidas,
  read-only, edición de celda pendiente, registros sin posición válida,
  baja de una fila ya marcada y recuperación de una no marcada.
- Con `SET DELETED ON` una fila marcada está oculta. Para recuperar
  una fila usar `SET DELETED OFF`, `RefreshViews()` y seleccionarla.
  Se requiere refrescar tras cambios externos de orden/scope/filtro;
  no solicita bloqueo ni promete detectar todo cambio de contenido
  externo que conserva número y ordinal de filas.
- Si una alta en blanco no satisface el scope o filtro activo, no
  aparecerá seleccionada hasta ajustar la visibilidad. El guardado
  desde la vista requiere una fila visible y sincronizada. Es posible
  usar la ruta de formulario/registro del origen, con sus guardias.
- No se crea un segundo administrador de tablas, controles o recursos;
  no se añaden temporizadores, código Win32 ni un acceso directo al DBF.

## Pruebas

```powershell
python -u .\tests\dbf-v0008\check_b15b_virtual_crud.py --compiler $hbc --mingw-bin C:\mingw64\bin
python -u .\tests\dbf-v0008\check_b15b_virtual_crud.py --compiler $hbc --mingw-bin C:\mingw64\bin --all-features
```

Verifica alta, modificación C/L de varios campos por formulario existente,
cambio del orden NTX tras guardar, baja/recall con SET DELETED ON/OFF,
protección de selección incompatible, modo sólo lectura, formulario sucio,
visibilidad desactualizada, EOF, independencia de área y bytes finales.
Compilación PE64 standalone y con banderas combinadas: PASS en Linux.
La ejecución nativa Windows sigue pendiente de validación del usuario.

También se ejecutó en Linux el gate de métodos de producción
`python -u tests/dbf-v0008/check_b15b_virtual_crud_linux.py --compiler target/release/hbc`:
PASS con DBF/NTX real; selección, formulario y repintado simulados.
Confirma el ordinal tras insertar/cambiar la clave, preservación de área,
rechazos por selección/edición pendiente, baja/recall y bytes persistidos.
No sustituye el gate Win32 del formulario nativo.
