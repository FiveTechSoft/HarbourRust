# Manifest in both compiler modes

30 de diciembre de 2026. Este documento entró con la puerta en `679adb81` y se
actualizó con el endurecimiento en `524a061f` (rama `tools/manifest-modes-hardening`,
sobre `6a99582c`), más un commit de limpieza posterior que sólo toca comentarios y
estilo. Los resultados de la sección final son de ese endurecimiento.

`tests/manifest.txt` se ejecuta con `tools/run_native_manifest.rs`. Hasta hoy la
puerta se corría en un solo modo (el runner instrumenta por defecto con
`--instrument`), así que el backend default sin traza no tenía una puerta
completa: la cobertura de ese modo venía de los originales y de sondas sueltas.

`tools/check_manifest_modes.py` lo cierra: corre el manifiesto **dos veces**,
instrumentado y con `--normal`, y exige, en cada modo

- que exista la línea de resumen y que su **aritmética cierre**:
  `passed + líneas FAIL == total`. El runner imprime los totales y las líneas
  por caso por separado, así que una línea FAIL perdida daría un resumen
  incompleto que cuadra a simple vista; esta comprobación es la que lo detecta;
- que no haya **dos líneas FAIL para la misma fila** (colapsarían en un conjunto
  y esconderían un fallo duplicado);
- que el **código de salida** cumpla el contrato del runner: `0` si pasó todo,
  `1` si falló algún caso, y cualquier otro (`2` es la ruta de error del propio
  runner) es un fallo de la puerta, no un resultado;
- que el conjunto de fallos sea **exactamente** el declarado en `--normal`, y
  vacío en instrumentado;
- y, entre modos, el mismo número de filas.

Si una fila declarada empieza a pasar, la puerta también falla: la declaración
se quedó vieja y hay que actualizarla. No hay lista de exclusiones silenciosa.

## Las reglas de la puerta se prueban

`python3 tools/check_manifest_modes.py --self-test` corre once casos sintéticos
contra la lógica de la puerta, sin compilador ni manifiesto: un resumen que no
cierra, una línea FAIL perdida, una línea FAIL duplicada, un código de salida de
error del runner, un "pasó todo" con código de fallo, un run sin resumen, un
fallo no declarado en `--normal`, una fila declarada que ya pasa, un fallo en el
modo instrumentado (el único que tiene que estar completamente limpio) y dos
modos con distinto número de filas. Los once rotos tienen que fallar la puerta;
el caso limpio tiene que pasarla. Comprobado que el caso del instrumentado tiene
dientes: quitando esa regla del código, el self-test falla.

## Limitación declarada

| fila | por qué |
|---|---|
| `tests/t230_registry_guard.prg` | fila `posx` que espera la guarda de memoria agotada **con traza**: rc 1, `Out of memory` y su callstack. Sin `--instrument` el programa sale con rc 0 e imprime **11 bytes**: el salto de línea de `?` más `17000` alineado a la derecha en el campo de 10 columnas (5 espacios + 5 dígitos), medido con `od -c` sobre la salida real. Igual en el compilador anterior a este cambio (`b67ea550`) y en el actual. Es una limitación de la fila, no del compilador. |

La fila **no se toca**: se declara. Arreglarla (o reescribirla para los dos
modos) es un incremento aparte, con su propia evidencia.

## Cómo se corre

```
rustc -O tools/run_native_manifest.rs -o work/manifest-runner
python tools/check_manifest_modes.py --self-test
python tools/check_manifest_modes.py --compiler ./hbc --runner work/manifest-runner --output work/ci-manifest
```

Los dos modos se lanzan en paralelo: la puerta completa cuesta lo que un
manifiesto, no dos. En una máquina de dos núcleos eso son unos dos minutos.

Cuando se enganche al pipeline, el paso debe correr también `--self-test`: son
milisegundos y cubren las reglas de la propia puerta.

Esta herramienta la corremos nosotros. Engancharla al pipeline es un cambio de
`.github/workflows/native-ci.yml`, que es del dueño del repo: vive en una rama
aparte (`ci/manifest-modes-step`) y no entra hasta que él lo autorice. Cuando
entre, irá sólo en Linux, porque las expectativas de `--normal` en Windows no
están capturadas todavía.

## Resultado con este compilador

- instrumentado: **2012 / 2012**, 0 fallos, rc 0.
- `--normal`: **2011 / 2012**, con `t230_registry_guard` como único fallo
  declarado, rc 1.
- `--self-test`: los 11 casos en su sitio.

## Hueco conocido (incremento aparte)

Ni esta puerta ni `tools/run_native_manifest.rs` fijan **cuántas filas** debe
tener el manifiesto: un `tests/manifest.txt` truncado pasaría, porque la
aritmética cierra contra el total que el propio runner imprime. El arreglo es un
número esperado de filas que las dos partes comparen. El mecanismo ya vive en
`tests/run_macho_arm64.py`, que fija el inventario de esa batería (no las filas de
este manifiesto): es de ahí de donde hay que sacar la forma, no el número. Es un
incremento propio, no de este paquete.
