# Rendimiento de los originales reales (proceso completo)

Medición de `tests/*.prg` del árbol Harbour fijado: el mismo fichero sin tocar, compilado por Harbour y
por hbc, ejecutado entero. Responde a "¿el programa arranca y termina antes?", que es la pregunta útil
para el usuario, y **no** a "¿el código generado es mejor?".

Esto es distinto de `bench/METHODOLOGY.md`, que mide microbenchmarks sintéticos (b1/b2/b3) para comparar
calidad de código generado. Aquí se mide el proceso completo de programas reales.

## Protocolo

- **Oráculo fijado**: Harbour `694428e1c12f726675b19324d62167fa77d68185` (Harbour 3.2.1dev), Linux
  x86-64, `hbmk2 -q0 -gtstd`.
- **hbc**: el compilador construido con la receta de release
  (`rustc --edition=2021 -C opt-level=1 -C debuginfo=0 -C strip=symbols`), backend default.
- **Programas**: los 21 originales de `tests/` que compilan hoy. Los demás fallan en compilación por
  sintaxis o features que siguen congeladas: es frente de sintaxis, no de rendimiento.
- **Aislamiento**: cada original se compila y se ejecuta en su propio directorio, con su copia del `.prg`.
  Nada de directorio compartido entre originales: un `cwd` compartido falsea los originales que escriben
  ficheros. Dentro de ese directorio conviven los dos binarios; ninguno de los 21 crea ficheros, así que
  no comparten artefacto mutable. Un original futuro que escriba uno necesitaría un directorio por
  binario.
- **Medición**: `stdout` a `/dev/null`, `stdin` cerrado, mediana de 21 pasadas por binario.
- **Orden alternado**, no sólo emparejado: en las pasadas pares corre Harbour primero y hbc después, en
  las impares al revés. Emparejar cancela la deriva monótona, pero deja un sesgo constante de "el segundo
  va mejor" (frecuencia de CPU, caché de `fork`/`exec`) que en filas de 0,14-0,17 ms es una fracción
  grande del número.
- **Corrección en la misma pasada**: se comparan `stdout`, `stderr` y código de salida contra la captura
  del oráculo. Una fila que no coincide se marca `DIFF`, **no se cronometra** (un programa que imprime
  otra cosa no es un dato de tiempo) y la ejecución sale con código 1.

## Cómo se corre

```
python3 bench/sweep_originals.py \
    --hbc ./hbc \
    --hbmk2 /ruta/core/bin/linux/gcc/hbmk2 \
    --core /ruta/core \
    --output work/sweep --reps 21
```

Imprime la tabla, deja `work/sweep/sweep.json` y sale con código 1 si algún original no es byte-exacto.
`--only longstr2,while` mide un subconjunto.

## Tabla: los 21 originales

Sesión del 30 de diciembre de 2026, `main` = `679adb81`, compilador construido desde ese commit.
Registro completo, tal cual lo escribió el script: `bench/results/originals-2026-12-30.json`.
Salida literal de esa sesión:

| original | bytes | Harbour (ms) | hbc (ms) | hbc faster | output |
|---|---|---|---|---|---|
| longstr2 | 696 | 1.85 | 0.97 | 1.91x | exact |
| lnlenli2 | 8441 | 0.95 | 0.16 | 6.09x | exact |
| procline | 165 | 0.98 | 0.15 | 6.41x | exact |
| fornext | 462 | 1.00 | 0.15 | 6.57x | exact |
| calling | 418 | 0.99 | 0.15 | 6.57x | exact |
| mem | 148 | 0.94 | 0.14 | 6.64x | exact |
| define | 787 | 0.98 | 0.15 | 6.66x | exact |
| procname | 374 | 0.98 | 0.15 | 6.66x | exact |
| nums | 502 | 0.97 | 0.14 | 6.73x | exact |
| returns | 352 | 0.98 | 0.14 | 6.75x | exact |
| ifinline | 338 | 0.98 | 0.14 | 6.76x | exact |
| comments | 211 | 0.97 | 0.14 | 6.80x | exact |
| while | 108 | 3.36 | 0.49 | 6.82x | exact |
| statfun | 191 | 0.98 | 0.14 | 6.83x | exact |
| docase | 380 | 0.99 | 0.14 | 6.85x | exact |
| t1 | 166 | 5.71 | 0.83 | 6.85x | exact |
| arreval | 122 | 1.04 | 0.15 | 6.86x | exact |
| hello | 78 | 0.97 | 0.14 | 6.86x | exact |
| recursiv | 212 | 0.98 | 0.14 | 6.92x | exact |
| ifelse | 413 | 0.98 | 0.14 | 6.98x | exact |
| exit | 326 | 0.98 | 0.14 | 7.04x | exact |

## Cómo leerla

Casi todos estos programas imprimen poco y terminan enseguida, así que lo que se mide es sobre todo el
**arranque**: Harbour tarda ~0,95-1,00 ms en levantar su máquina virtual, hbc arranca en 0,14-0,16 ms
(binario estático, sin VM). Los ratios agrupados alrededor de 7x no dicen nada sobre calidad de código
generado.

Los tres con trabajo real:

- **t1** (5,71 / 0,83 ms): 16.000 bytes de salida.
- **while** (3,36 / 0,49 ms): 11.000 bytes de salida.
- **longstr2** (1,85 / 0,97 ms): 1,35 MB de salida y una cadena doblada 17 veces hasta 1.310.720 B. Es el
  único **compute-bound** de la lista y la referencia honesta de rendimiento.

## Evolución de longstr2 (sesión aparte)

Los tres binarios anteriores no están en el repo: hay que construirlos desde `b67ea550`, `954a443d` y
`679adb81`. Esta tabla viene de **una sola sesión** con los cuatro binarios, orden alternado, 21 pasadas;
registro completo en `bench/results/longstr2-evolution-2026-12-30.json`.

Base de esa sesión: **Harbour 2,214 ms** (medida en la misma sesión; difiere de los 1,85 ms de la tabla de
arriba porque es otra sesión y la máquina no es un reloj). Los milisegundos absolutos **no** son
comparables entre las dos tablas; sí lo son los ratios, que es lo que se usa aquí.

| hito | ms | vs Harbour (base 2,214 ms) |
|---|---|---|
| Harbour | 2,214 | 1,00x |
| hbc `b67ea550` (antes de PERF5) | 2,659 | 0,83x |
| hbc `954a443d` (PERF5: impresión sin copiar el último ítem Dyn) | 2,094 | 1,06x |
| hbc `679adb81` (PERF6: concatenación leyendo prestadas las dos variables) | 1,069 | 2,07x |

## Límites (lo que esta tabla no dice)

- Linux x86-64, una sola máquina, un núcleo efectivo por ejecución. No hay medición de Windows.
- Tiempo de proceso completo: no hay contadores de instrucciones, ciclos ni perfilado por función.
- Sólo los 21 originales que compilan.
- No es una promesa de rendimiento para programas arbitrarios: es lo que hacen estos 21 programas.
- Las puertas que pasó cada paquete están en el mensaje de su commit (manifiesto, originales exactos,
  sondas) y en el historial de CI del repositorio; este documento no las repite como afirmación propia.
