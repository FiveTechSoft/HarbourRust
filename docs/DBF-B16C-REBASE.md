# B16C — RDD y relaciones, rebase sobre respaldo del usuario V0042

El ZIP del usuario denominado V0042 contiene las fuentes B16B1, B16B2 y B16B3,
incluidos los cambios de fileio/Android posteriores. El trabajo histórico V0046
sobre B16B3 no se superpuso completo; se extrajeron únicamente las diferencias
del subsistema DBF, preservando Directory() y las demás funciones nuevas.

Funcionalidades nuevas y comprobadas en Linux nativo:
- RddSetDefault([cDriver]), DbSetDriver([cDriver]), valor anterior propio, driver omitido/NIL en dbUseArea.
- USE ... VIA "DBFCDX"/"DBFNTX"; alias omitido o vacío.
- DbRelation(n), DbRSelect(n), introspección de vínculos por ordinal de inserción.
- Métodos en TDBFTable con restauración de área; cadena propia e independiente de la relación.
- Mocks del puente a Harbour y del ABI Win64 con GCC ms_abi; no sustituyen ejecución PE/Harbour.
- Sin cambios a GUI visual, servidor, login, Android o sintaxis declarativa existente.

Pruebas en Linux aisladas de B16C (ver logs en docs/evidence/DBF-B16C-REBASE):
cargo build release, B16C drivers/relations PRG, mocks de ambas funciones, nuevo
mock de callbacks Win64 (RDD toma callback SysV; relación toma callback Win64
adaptado), 65/65 símbolos RDD, B10B runtime C y generación ASM Linux. Las pruebas
PRG usaron --external-as, por limitación histórica del ensamblador interno.

No se ejecutó Windows real, MinGW ni Harbour real. Es obligatorio regenerar
ASM de Windows con python tests/generate_windows_asm.py antes de cargo build
--release; las nuevas funciones exigen marcadores HRDBF_B16C_RELATION_META
y HRDBF_B16C_DEFAULT_DRIVER. El driver por defecto no modifica formato de creación
DBF ni el driver de una tabla abierta. No se implementaron DBFCREATE con apertura/alias,
drivers distintos de NTX/CDX, DbSetRelation con callback arbitrario/SCOPED,
filtros de captura general ni otras funciones avanzadas de filtros. Se conservan
el motor relacional y filtro B10/B12 existentes. No afirmar compatibilidad integral.

Los informes DBF-V0046-B16C-DRIVERS y DBF-V0046-B16C-relaciones documentan
alcance funcional, modos Windows y limitaciones; sus resultados históricos
no equivalen a pruebas acumuladas de este rebase.

Regresiones adicionales de esta base aislada: B16B1, B16B2, B16B3 pasaron
en Linux, junto con B10B PRG y B12B2 PRG (filtro y formas inválidas) usando
un wrapper --external-as. El intento inicial B10B con ensamblador interno
falló en punpcklqdq (limitación previa, documentada desde B16B3).
Directory() y metadata de Directory() compilaron a ASM Windows con el
compilador rebasado; no se ejecutaron en Windows.
