# HBC-SPLIT-CG-DATE-TIME — 2026-12-09 (ronda 133)

Familia de one-liners de fecha/hora de `cg_expr_inner` movida a un
módulo despachador, misma forma que las rondas 54–132.

## Qué se movió

- Nuevo `src/cg_date_time.rs` (156 líneas, medidas): despachador
  `handles` + `cg_date_time_builtin`, con los cuatro brazos
  `date`, `hb_milliseconds`, `seconds` y `time`.
- Un solo brazo de despacho en `cg_expr_inner`, en la posición del
  brazo `date` (post-splice L15749, tras el despachador `cg_padr`,
  antes de `cg_errorlevel`); los otros tres brazos se eliminaron.
  `mod cg_date_time;` tras `mod cg_padr;` (L92).
- `src/hbc.rs`: 29.472 → 29.462 líneas (−10 netas: 12 líneas
  eliminadas, 1 de despacho + 1 de `mod`).
- Verbatim: **0 líneas diferentes** (comprobación inversa en
  `move133.py`, ANTES de escribir `hbc.rs` — lección de la ronda 122).
- Auditoría: PASS, 384 comprobaciones en `~/workspace/hr-gate133/audit133.py`.

## Decisión de diseño: no eran una corrida contigua

Los cuatro brazos NO forman una corrida contigua: el despachador
`errorlevel` está entre `date` y `hb_milliseconds` (vieja L15751) y
se queda. Siguiendo el precedente de la ronda 121, la familia
colapsa en UN solo brazo de despacho en la posición de `date`. Esto
reordena los tres brazos posteriores por delante de `errorlevel`,
provablemente idéntico en salida porque las cuatro guardas son
disjuntas dos a dos (`is_builtin` es igualdad exacta
insensible a mayúsculas; cuatro nombres distintos) y la guarda de
`errorlevel` es disjunta de las cuatro. La lista de puerta
(106 programas) incluye deliberadamente 8 fixtures de errorlevel
para verificarlo empíricamente.

## Cobertura (binario antes y después, ambos modos; FAILURES: 0)

Probes nuevas en `~/workspace/hr-gate133/probes/`:

- `probe133-date`: 4 `call hbc_date_today` (`? Date()` 1 +
  `ValType(Date())` 1 + `Date() = Date()` 2).
- `probe133-ms`: 1 llamada; ejecución `\nN\n.T.`.
- `probe133-seconds`: 1 llamada; ejecución `\nN\n.T.\n.T.`.
- `probe133-mixed`: `dAtE()` + `SeCoNdS() >= 0`
  (`is_builtin` es insensible a mayúsculas).
- 4 rechazos de compilación con error nombrado: `Date(1)`,
  `Seconds(1)`, `Time(1)`, `hb_MilliSeconds(1)`.
- Fixtures: `t1662`/`t1093` (9 llamadas a date cada una;
  ejecución `\n.T.\nD\n.F.\n.F.\n.F.`), `seconds.prg` (4 llamadas;
  comprobación estructural de ejecución), `milliseconds/basic.prg`
  (2 llamadas; ejecución comprobada por patrón),
  `time-func` (1 llamada, solo marcadores).
- `tests/fd1/builtins-probe/hb_milliseconds.prg` NO es cobertura
  (no compila solo: "line 3: hash keys are strings"); SÍ está en
  la puerta, rechazado idénticamente.
- El primer probe de time falló porque `ValType(Time())` se
  rechaza ("`ValType` over this expression is not measured in this
  PoC"); reescrito con `? Time()` + `LOCAL t := Time()` +
  `? Len(t)`.

Corrección del comprobador: `MSBASIC_RE` pedía `a-n` igual a `0`;
`a-n` es un delta de reloj de pared de pocos ms (0 en la pasada
before, 1 en una pasada after). El patrón ahora acepta `\d+`.

## Hallazgo preexistente (NO regresión, NO en los brazos movidos)

El builtin `Time()` **no puede enlazar en Linux en este checkout**,
verificado en el binario ANTES en ambos modos. El brazo emite
`call hbc_time_str` correctamente, pero no se emite ninguna
definición: en un programa solo-`Time()` ni `TZ_LINUX` ni
`TIME_LINUX` se añaden al `.s`; con un compañero `Date()`/`Seconds()`
el texto del helper SÍ se añade, pero su etiqueta `hbc_time_str:`
queda pegada al final de una línea de comentario `#` en `TIME_LINUX`
de `src/asm_helpers.rs` (L12492: "...formats 00:00:00.hbc_time_str:"),
así que no se define ninguna etiqueta. Ensamblador interno:
"símbolo no definido: hbc_time_str"; GNU `ld`: "undefined reference
to `hbc_time_str'". Arreglar el append o la línea de la etiqueta es
un cambio aparte, no hecho en esta ronda. Ningún programa pos2 del
manifiesto llama al builtin `Time()` — el único que lo menciona,
`tests/user-overrides/internal_valtype.prg`, define su propio `Time()`
de usuario que devuelve "T" — coherente con que el manifiesto siga
en verde. La cobertura de `time` es por tanto solo de marcadores en
el `.s` (2 llamadas en probe133-time, 1 en el fixture time-func);
sin ejecución en Linux.

## Puerta de identidad del ensamblador

- 106 programas, 79 con `.s`, **0 diferencias** en modo
  `--instrument` y en modo normal
  (`gate-instrument.log`, `gate-normal.log`).
- Bytecheck: hello (50 bytes) y t1711 (41 bytes) byte-exactos en
  ambos modos salvo la ruta before/after embebida en la salida del
  compilador (lección de la ronda 34, verificada por normalización).
- Árboles de cobertura before/after byte-idénticos (excluidos
  `.bin`/`.exe`, lección de la ronda 129).

## Verificación general

- Build OK en 1m32s, rustc 1.100.1, **9 warnings**, 0 errores.
  Binario after sha `3ef735f7…` (before `9d28daf2…`).
- `cargo test --release`: **142/142** (`cargotest133.log`).
- `tools/audit_labels.py`: 533 plantillas, **0 colisiones**,
  1548 ocurrencias (sin cambio).
- Manifiesto `--instrument`: **1993/1993**, 1993 filas de datos,
  todas `pass=true`, header `instrument true`.
- Manifiesto normal: **1992/1993**, 1993 filas, header
  `instrument false`; único FAIL `t230_registry_guard` (guarda
  solo-instrumento, esperado, no es regresión).
- Incidente: la primera pasada del manifiesto normal murió a mitad
  (1934 filas) por un reinicio del servicio; el reinicio también
  vació `/tmp` (binario del runner perdido, lección de la ronda 64).
  Runner reconstruido y manifiesto re-ejecutado entero desde cero:
  1992/1993. El árbol quedó intacto.
- Remoto verificado al inicio y al final: `920a742`, sin cambios.
  Sin rebase ni merge. Sin commit ni push.

## Estado del parche acumulado

10 ficheros modificados + 123 notas nuevas + 108 módulos nuevos;
`hbc.rs` 52.081 (HEAD) → 29.462 líneas.

## Siguientes candidatos (verificados contra el árbol post-splice)

- `altd`/`ctinit`/`ctexit` (L15762) y `hbc_blocknil` (L15765):
  one-liners inline que quedan, cada uno con su propio estudio.
- Brazo `@dynchain`/`@dynchain_d` (L15610, un estudio mayor).
- Brazos no-`Call` de la cola.
