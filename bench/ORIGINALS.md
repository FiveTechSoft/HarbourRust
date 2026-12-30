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
- **Varios compiladores por sesión**: `--candidate ETIQUETA=RUTA` (repetible) mide varios compiladores hbc
  en la misma sesión, con una sola base de Harbour y un solo estado de la máquina. Así se hace la tabla de
  evolución.
- **Aislamiento**: cada original se compila y se ejecuta en su propio directorio, con su copia del `.prg`.
  Nada de directorio compartido entre originales: un `cwd` compartido falsea los originales que escriben
  ficheros. Dentro de ese directorio conviven los binarios; ninguno de los 21 crea ficheros, así que no
  comparten artefacto mutable. Un original futuro que escribiera uno necesitaría un directorio por
  binario.
- **Medición**: `stdout` a `/dev/null`, `stdin` cerrado, mediana de 21 pasadas por binario.
- **Orden alternado**, no sólo emparejado: en las pasadas pares corre Harbour primero y los candidatos
  después, en las impares al revés. Emparejar cancela la deriva monótona, pero deja un sesgo constante de
  "el segundo va mejor" (frecuencia de CPU, caché de `fork`/`exec`) que en filas de 0,14-0,17 ms es una
  fracción grande del número.
- **Corrección en la misma pasada**: se comparan `stdout`, `stderr` y código de salida contra la captura
  del oráculo. Un programa que no coincide se marca `DIFF`, **no se cronometra** y la ejecución sale con
  código 1.
- **Registro**: cada ejecución escribe un `sweep.json` con el esquema `bench/sweep-originals/1`
  (`session_utc`, `reps`, `order`, `programs[]` con `harbour{median_ms,min_ms}` y
  `candidates[]{label,path,median_ms,min_ms,speed,output}`). Las dos tablas de este documento son la
  salida literal de los dos registros archivados en `bench/results/`.

## Tabla: los 21 originales

Sesión `2026-12-30T13:46:15Z`, `main` = `183e4fcb`, compilador construido desde ese commit.
Registro: `bench/results/originals-2026-12-30.json`. Salida literal:

| original | bytes | Harbour (ms) | hbc (ms) | hbc faster | output |
|---|---|---|---|---|---|
| longstr2 | 696 | 1.95 | 1.02 | 1.91x | exact |
| comments | 211 | 1.08 | 0.19 | 5.60x | exact |
| lnlenli2 | 8441 | 0.95 | 0.16 | 6.01x | exact |
| ifinline | 338 | 1.05 | 0.17 | 6.08x | exact |
| while | 108 | 3.40 | 0.53 | 6.43x | exact |
| define | 787 | 1.00 | 0.15 | 6.48x | exact |
| calling | 418 | 1.00 | 0.15 | 6.53x | exact |
| fornext | 462 | 1.02 | 0.15 | 6.60x | exact |
| mem | 148 | 0.95 | 0.14 | 6.61x | exact |
| procline | 165 | 1.00 | 0.15 | 6.64x | exact |
| returns | 352 | 1.00 | 0.15 | 6.68x | exact |
| hello | 78 | 1.01 | 0.15 | 6.72x | exact |
| statfun | 191 | 0.99 | 0.15 | 6.74x | exact |
| arreval | 122 | 0.99 | 0.14 | 6.79x | exact |
| ifelse | 413 | 1.00 | 0.15 | 6.81x | exact |
| nums | 502 | 1.00 | 0.15 | 6.82x | exact |
| procname | 374 | 1.01 | 0.15 | 6.82x | exact |
| exit | 326 | 0.99 | 0.14 | 6.84x | exact |
| t1 | 166 | 5.71 | 0.83 | 6.91x | exact |
| docase | 380 | 0.99 | 0.14 | 6.99x | exact |
| recursiv | 212 | 1.15 | 0.16 | 7.18x | exact |

## Cómo leerla

Casi todos estos programas imprimen poco y terminan enseguida, así que lo que se mide es sobre todo el
**arranque**: Harbour tarda ~0,95-1,00 ms en levantar su máquina virtual, hbc arranca en 0,14-0,16 ms
(binario estático, sin VM). Los ratios agrupados alrededor de 7x no dicen nada sobre calidad de código
generado.

Los tres con trabajo real:

- **t1** (5,71 / 0,83 ms): 16.000 bytes de salida.
- **while** (3,40 / 0,53 ms): 11.000 bytes de salida.
- **longstr2** (1,95 / 1,02 ms): 1,35 MB de salida y una cadena doblada 17 veces hasta 1.310.720 B. Es el
  único **compute-bound** de la lista y la referencia honesta de rendimiento.

## Evolución de longstr2

Sesión `2026-12-30T13:46:22Z`, los cuatro compiladores en la misma ejecución (`--candidate`), una sola
base de Harbour, 21 pasadas con orden alternado. Registro:
`bench/results/longstr2-evolution-2026-12-30.json`. Salida literal:

| program | bytes | candidate | Harbour (ms) | candidate (ms) | faster | output |
|---|---|---|---|---|---|---|
| longstr2 | 696 | b67ea550 | 1.96 | 2.41 | 0.81x | exact |
| longstr2 | 696 | 954a443d | 1.96 | 1.88 | 1.05x | exact |
| longstr2 | 696 | 679adb81 | 1.96 | 1.08 | 1.82x | exact |

`b67ea550` es antes de PERF5, `954a443d` es PERF5 (impresión sin copiar el último ítem Dyn) y `679adb81`
es PERF6 (concatenación leyendo prestadas las dos variables). Base de esa sesión: **Harbour 1,96 ms**,
medida en la misma ejecución.

Los milisegundos absolutos no son comparables entre las dos tablas (son sesiones distintas y la máquina
no es un reloj: la base de Harbour va de 1,85 a 1,96 ms entre ellas). Los ratios se mueven ±0,1 entre
sesiones; dentro de una sesión, la comparación es sólida.

## Cómo se regeneran las dos tablas

Los compiladores y los programas **no** se archivan: se reconstruyen. Lo que sí está en el repo son las
fuentes, los commits y los registros de cada sesión.

Los tres compiladores históricos, desde el propio repo (nunca copies un worktree con `cp -a`: usa
`git worktree add`):

```
for c in b67ea550 954a443d 679adb81; do
  git worktree add "/tmp/hb-$c" "$c"
  ( cd "/tmp/hb-$c" && rustc --edition=2021 -C opt-level=1 -C debuginfo=0 -C strip=symbols \
      src/hbc.rs -o "/tmp/hbc-$c" )
  git worktree remove --force "/tmp/hb-$c"
done
```

Con el mismo `rustc` que usa CI (1.100.x). Comprobado el 30 de diciembre de 2026: el binario reconstruido
desde `b67ea550` con esta receta es **idéntico byte a byte** al que se usó en la sesión de evolución, así
que las dos tablas se pueden rehacer desde el repo sin ningún artefacto guardado.

La tabla de evolución:

```
python3 bench/sweep_originals.py --hbmk2 "$CORE/bin/linux/gcc/hbmk2" --core "$CORE" \
    --output work/evolution --reps 21 --only longstr2 \
    --candidate "b67ea550=/tmp/hbc-b67ea550" \
    --candidate "954a443d=/tmp/hbc-954a443d" \
    --candidate "679adb81=/tmp/hbc-679adb81"
```

La tabla de los 21 (con el compilador de `main`):

```
python3 bench/sweep_originals.py --hbmk2 "$CORE/bin/linux/gcc/hbmk2" --core "$CORE" \
    --output work/sweep --reps 21 --hbc ./hbc
```

`$CORE` es el árbol de Harbour en el commit fijado (`694428e1c12f726675b19324d62167fa77d68185`), que es
un repositorio externo: el repo no lo contiene. Es lo único que hay que traer de fuera, y su commit está
fijado arriba.

## Límites (lo que esta tabla no dice)

- Linux x86-64, una sola máquina, un núcleo efectivo por ejecución. No hay medición de Windows.
- Tiempo de proceso completo: no hay contadores de instrucciones, ciclos ni perfilado por función.
- Sólo los 21 originales que compilan.
- No es una promesa de rendimiento para programas arbitrarios: es lo que hacen estos 21 programas.
- Regenerar una tabla da la misma estructura y los mismos ratios dentro del ruido; **no** da los mismos
  milisegundos al dígito. El registro archivado es la foto de su sesión, no un valor esperado por el
  script.
- Las puertas que pasó cada paquete están en el mensaje de su commit y en el historial de CI del
  repositorio; este documento no las repite como afirmación propia.
