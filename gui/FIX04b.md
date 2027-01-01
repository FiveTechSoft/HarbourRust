# Fix04b — Marco de pila de ACTION

Aplicar sobre V0005 + Fix03 + Fix04. Corrección puntual del compilador;
no modifica login.prg ni el visor, las conexiones, las clases, la sintaxis
declarativa, PASSWORD REVEAL ni el ABI nativo.

## Diagnóstico
En Fix04 se compiló correctamente el login de objetos, pero pulsar
Ingresar hizo que el programa terminara. La inspección del código reveló
un fallo concreto: cg_cond_jump reserva tres temporales de marco usando
aview_scratch al comparar un resultado Dyn propietario (por ejemplo
oPass:Value) contra una cadena. emit_block_dispatch todavía usaba el
cursor del marco de la función exterior y reservaba solo los captures,
parámetros y metadatos en el propio bloque. Por tanto los temporales
podían escribirse por debajo de la pila efectivamente reservada y ser
sobrescritos por llamadas.

El codeblock ahora comienza con su propio cursor, calcula el tamaño
efectivo de los temporales mediante el mismo mecanismo .set/Lavframe de
las funciones normales, y restaura el cursor exterior al terminar su
emisión. La definición .set queda en el propio bloque para el pruner.
El cambio protege tanto la comparación de objetos como otros emisores
que reserven temporales dentro de codeblocks. No se añaden STATIC.

## Pruebas
- Nuevo test de Rust, block_frame_reserves_owned_dyn_comparison_scratch:
  emite una comparación Dyn con el ABI de un getter, verifica que todos
  los offsets negativos de rbp están dentro del marco reservado,
  alineación y restauración del cursor de la función.
- Nuevo probe GUI con timer de 150 ms: una comparación errónea, escritura
  de la propiedad del edit y comparación correcta al segundo tick;
  muestra PASS Fix04b solamente con resultado 7 y contadores 2/1.
- Ejecutadas aquí: run_mock.sh y run_mock.sh --login (GCC): correctas.
  El mock no ejecuta código producido por el compilador nuevo.
- Pendiente: Rust/cargo y ejecución real Windows no disponibles en este
  entorno. El defecto de marco está identificado por inspección; no se
  atribuye de forma definitiva el cierre observado hasta probar Windows.

## Windows
    powershell -ExecutionPolicy Bypass -File tests/gui-native/run_fix04b.ps1
    .\target\gui-native\object_action_frame_fix04b.exe
    .\vmysl_hr.exe

Probar acceso correcto/incorrecto, Cancelar, X y visor. GET VAR
bidireccional sigue pendiente según FIX04.md.
