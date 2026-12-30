# Manifest in both compiler modes

30 de diciembre de 2026. `main` = `679adb81`.

`tests/manifest.txt` se ejecuta con `tools/run_native_manifest.rs`. Hasta hoy la
puerta se corría en un solo modo (el runner instrumenta por defecto con
`--instrument`), así que el backend default sin traza no tenía una puerta
completa: la cobertura de ese modo venía de los originales y de sondas sueltas.

`tools/check_manifest_modes.py` lo cierra: corre el manifiesto **dos veces**,
instrumentado y con `--normal`, y exige

- instrumentado: **0 fallos**;
- `--normal`: fallos exactamente en el conjunto declarado más abajo, y en
  ninguno más;
- el mismo número de filas en los dos modos.

La segunda condición es la importante. Si una fila declarada empieza a pasar, la
puerta también falla: la declaración se quedó vieja y hay que actualizarla. No
hay lista de exclusiones silenciosa.

## Limitación declarada

| fila | por qué |
|---|---|
| `tests/t230_registry_guard.prg` | fila `posx` que espera la guarda de memoria agotada **con traza**: rc 1, `Out of memory` y su callstack. Sin `--instrument` el programa sale con rc 0 e imprime 11 bytes, igual en el compilador anterior a este cambio (`b67ea550`) y en el actual. Es una limitación de la fila, no del compilador. |

La fila **no se toca**: se declara. Arreglarla (o reescribirla para los dos
modos) es un incremento aparte, con su propia evidencia.

## Cómo se corre

```
rustc -O tools/run_native_manifest.rs -o work/manifest-runner
python tools/check_manifest_modes.py --compiler ./hbc --runner work/manifest-runner --output work/ci-manifest
```

Los dos modos se lanzan en paralelo: la puerta completa cuesta lo que un
manifiesto, no dos. En una máquina de dos núcleos eso son unos dos minutos.

Esta herramienta la corremos nosotros. Engancharla al pipeline es un cambio de
`.github/workflows/native-ci.yml`, que es del dueño del repo: vive en una rama
aparte (`ci/manifest-modes-step`) y no entra hasta que él lo autorice. Cuando
entre, irá sólo en Linux, porque las expectativas de `--normal` en Windows no
están capturadas todavía.

## Resultado con este compilador

- instrumentado: **2012 / 2012**, 0 fallos.
- `--normal`: **2011 / 2012**, con `t230_registry_guard` como único fallo
  declarado.
