# HarbourRust V0046 — B16C: metadatos de relaciones

Subincremento sobre B16B3, sin cambios a aplicaciones, formatos de persistencia
ni ABI existente. Se amplía el motor de relaciones que ya existe desde B10.

## Contrato nativo

- `DbRelation(nRelation)` devuelve una cadena propia con el texto original del
  campo directo de la relación (máximo 11 bytes, según el motor B10).
- `DbRSelect(nRelation)` devuelve el número de área del hijo. El argumento
  obligatorio es un entero ordinal de relación (base 1), no un número de área.
- El orden es de incorporación: `SET RELATION TO` reemplaza la colección,
  `ADDITIVE` agrega al final, y redefinir un hijo existente conserva su
  ordinal, tal como el motor existente conserva un único vínculo por hijo.
  Cerrar un hijo retira su relación y compacta los ordinales. Cerrar el padre,
  reemplazar o limpiar relaciones borra sus metadatos.
- Sin relación, ordinal inválido o tabla cerrada se obtiene `""` o `0`.
  Las consultas no mueven registros ni áreas, no sincronizan los hijos y no
  cambian archivos. Una cadena devuelta permanece válida tras cerrar el hijo.
- `TDBFTable:Relation(nRelation)` y `TDBFTable:RSelect(nRelation)` son
  adaptadores de las operaciones, con la selección/restauración de área
  existente. El estado y la sincronización permanecen dentro del runtime.

No se ha implementado la forma de establecimiento Harbour con bloque
arbitrario, SCOPED, ni múltiples vínculos hacia un mismo hijo. Continúa
admitida la forma textual de B10 `DbSetRelation(cAlias,cField)` y
`DbAddRelation(cAlias,cField)`, con restricciones previas de índices,
tipos y ciclos. No se ha modificado la sincronización preexistente.

## Puente y Windows

El puente externo invoca `DBRELATION` o `DBRSELECT` con un argumento y
devuelve tipos propios; los items VM se liberan y el texto se copia.
La prueba mock demuestra esa forma de llamada, no Harbour real.
No se habilita creación/limpieza externa de relaciones previamente rechazada.
El marcador `HRDBF_B16C_RELATION_META` evita emitir llamadas nativas a un
blob Windows antiguo. Regenerar antes de compilar (necesario también para
la clase TDBFTable que declara los métodos).

## Pruebas

Linux nativo: generación ASM, Cargo release y prueba de PRG con ensamblador
externo (limitación de ensamblador interno documentada en B16B3).
Las pruebas usan sólo fixtures temporales: dos tipos de índice, inserción
fuera de orden de áreas, expresión propia, cursor padre/hijo, selección
indirecta, cierre/reapertura, consulta clase y restauración del área, bytes
invariantes, argumentos inválidos. Se ejecutó además B10B C y mock de
puente; no se certifica MinGW/Windows real ni Harbour estático/DLL.

Desde la raíz (después de regenerar ASM Windows en Windows):

```powershell
python .\tests\generate_windows_asm.py
cargo build --release
python -u .\tests\dbf-v0008\check_b16c_relations.py --compiler .\target\release\hbc.exe --mingw-bin C:\mingw64\bin
python -u .\tests\dbf-v0008\check_b16c_relations_rdd_mock.py
python -u .\tests\dbf-v0008\check_rdd_symbols.py
```

Los logs individuales sólo corresponden a la rama aislada de relaciones
de V0046; deben repetirse tras la integración con los demás subincrementos.
