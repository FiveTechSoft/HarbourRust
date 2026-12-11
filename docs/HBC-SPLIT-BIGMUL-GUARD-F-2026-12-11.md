# HBC-SPLIT: bigmul_guard_f — ronda 201 (re-lanzamiento), 2026-12-11

## Qué se movió

La función `bigmul_guard_f` de `src/hbc.rs` era separable entera
y se movió a un módulo nuevo `src/bigmul_guard_f.rs` (55 líneas,
medidas) con su propio comentario FD2e-a de 4 líneas, misma forma
que las rondas 166–200 (un módulo por función, nombre compartido
módulo/fn, `pub(crate) fn`, nombres libres vía `super::`).

- Pre-move (re-medido sobre el árbol post-rebase, commit
  `1a92ed0`, remoto `main` en `544247a`): wrapper de una línea
  `bigmul_guard` L17322 (se queda), comentario FD2e-a L17323–
  L17326, fn L17327–L17342 (16 líneas).
- Post-splice: wrapper L17323 (desplazado +1 por la línea `mod`),
  directamente sobre el comentario BI1; `mod bigmul_guard_f;`
  tras `mod f64_intmul_guard;` (L176).
- `hbc.rs`: 27.828 → 27.809 líneas (−19 netas: −20 del splice
  + 1 línea `mod`).
- Verbatim: **0 líneas distintas** (comprobación inversa en
  `move201.py`, ANTES de escribir `hbc.rs` — lección ronda 122;
  la única diferencia admitida es el prefijo de visibilidad
  `pub(crate)` en la línea de firma, quitado al reconstruir).

La función: guarda de multiplicación entera grande (FD2e-a).
Cuando un operando está fuera de int32 y |producto| > 2^53,
Harbour calcula el producto como DOUBLE y, si está por debajo
de 2^63, lo guarda como entero (cast); a partir de 2^63 se
convierte en double y se mantiene la parada ruidosa (`trap`).
`fac` son los dos factores (registro, operando de memoria o
`$imm`); el resultado reemplaza a `prod`. Estropea %r9, %xmm0,
%xmm1. Emite un `.Lbma{k}:`, un `.Lbmok{k}:` y un `.Lbmd{k}:`
por llamada en nativo Linux; en no-nativo solo emite `.Lbmok`
y retorna antes.

## Auditoría previa

`~/workspace/hr-gate201/audit201b.py` (reconstruida desde cero;
la `audit201.py` del primer intento de la 201 estaba fijada a
las líneas pre-rebase y quedó obsoleta): brazo único contiguo;
0 break/continue, 0 match, 0 `=>`, 1 `return` (`return g;`,
última sentencia de su propio `if !native` — se mueve verbatim,
precedente rondas 186/194/198); llaves 8/8; un solo `|` (el
cierre `|v|` de `ORDINARY_NATIVE.with(|v| v.get())`, que no
captura nada — se mueve verbatim, lección 120); nombres libres
`ORDINARY_NATIVE` (static Cell, hbc.rs L332) y `fresh_lbl`
(hbc.rs L815), ambos vía `super::`; `String` es std. Etiquetas
en el tramo: `.Lbma` ×2, `.Lbmok` ×5, `.Lbmd` ×2 (defs +
saltos en las cadenas de formato), ninguna otra `.L`;
`trap` es solo un parámetro (no aparece `hbc_static_overflow`
en el tramo).

Call sites: un solo sitio directo de `bigmul_guard_f`
(`src/cg_bin_expr.rs:248`, fast path `*` con rhs inmediato),
cualificado a `bigmul_guard_f::bigmul_guard_f(...)` (el
`use super::{..., bigmul_guard_f, ...}` ya existente denota
ahora el módulo — precedente ronda 200); el wrapper
`bigmul_guard` en hbc.rs, cualificado igual. Los demás
llamadores del wrapper (`cg_bin_expr.rs:280/315`,
`cg_dyn_dyn_mul.rs:95`, `cg_index_builtins.rs:107`) llaman a
`bigmul_guard` y no se tocan. Ningún otro fichero `src/*.rs`
llama a la fn `_f`.

## Artefactos previos: obsoletos y reconstruidos

El primer intento de la ronda 201 se paró a mitad el
2026-12-10 para el push, antes del movimiento. Sus artefactos
en `~/workspace/hr-gate201/` se construyeron sobre el árbol
pre-rebase (hbc.rs 27.569 líneas) y estaban obsoletos:

- El binario `hbc-before` guardado tenía sha
  `50fdb386…`; una reconstrucción desde el árbol actual da
  `4a059403…`. Reemplazado por el binario reconstruido
  (build OK 1m29s, 9 warnings; log
  `build201-before-relaunch.log`).
- El `before-tree` guardado tenía hbc.rs de 27.569 líneas.
  Reconstruido con rsync (excluyendo target/.git/gen);
  `diff -q` contra el árbol actual limpio.
- `audit201.py`/`audit201.log` y los logs `probe201-before` /
  `measure201-before` antiguos, re-ejecutados desde cero
  (`audit201b.py`, `probe201.py` y `measure201.py` sobre el
  binario before reconstruido). Los scripts `gate201.sh`,
  `list201.txt` (827 programas) y `probes/` (10 sondas p201 +
  controles p200…p169) son independientes de las líneas y se
  reutilizaron tal cual.

## Cobertura: PASS, en ambos modos, antes y después

`probe201.py` (312 sondas: 10 nuevas p201 + controles
p200…p169): **PROBE201 OK** en el binario before y en el
after; los árboles `probe201-before/` y `probe201-after/`
son byte-idénticos (excluidos `.bin`/`.exe`/`.stdout`,
lecciones 129/34). `measure201.py`: 10 sondas p201, ambos
modos, idénticas antes y después — 1 llamada de guarda por
sonda (bma/bmok/bmd = 1/1/1), p201-two = 2/2/2, p201-plus-ctl
= 0/0/0 (control sin `*`), p201-ovf atrapa con la parada
ruidosa (rc 1, "Limit: integer overflow needs numeric
promotion"). Salidas: castback 9000000003 (cast de vuelta
bajo 2^63), dyndyn 42, gen 30, imm 21, imm-dyn 21, index 42,
slot 42.

## Puerta de identidad del ensamblador: PASS, 827/827 en ambos modos

Muestra `~/workspace/hr-gate201/list201.txt` (4 workers):
827 programas, 643 con `.s` en `--instrument` y 645 en
normal, **0 diferencias** (`.s` byte a byte, rc y stderr
idénticos). Binario before `4a059403…`, after `f18e5ce4…`.

## Verificación general (rustc 1.100.1, logs en `~/workspace/hr-gate201/`)

- Build OK en 1m33s, **9 warnings** (`cargo test` y build
  sobre el árbol movido; el before se reconstruyó con
  `touch src/*.rs`, lección 129).
- `cargo test --release`: **142/142** (`cargotest201.log`).
- `tools/audit_labels.py`: 0 colisiones (539 plantillas,
  1593 ocurrencias — misma cifra que la verificación del
  push-prep2; el salto frente a 1548 es del rebase, no de
  esta ronda).
- Hello 50 bytes, t1523 73 bytes, t1534 26 bytes, t1711
  41 bytes, byte-exactos antes/después en ambos modos
  (stdout/stderr/rc).
- Manifiesto `--instrument`: **2010/2010** (header
  `instrument true`; `results.tsv` 2015 líneas = 5 de
  cabecera + 2010 filas de datos, todas `pass=true`).
  La cifra base cambió con el rebase: 1993/1993 era el
  pre-rebase; el push-prep2 ya midió 2010/2010.
- Manifiesto normal (`--normal`, header `instrument
  false` verificado): **2009/2010**; 2015 líneas; único
  FAIL `tests/t230_registry_guard.prg`, el guard
  solo-instrumento conocido.
- Hello, t1523, t1534, t1711 `exact channels` en ambos
  manifiestos.
- Remoto verificado al inicio y al final: `544247a`, sin
  cambios; no se rebasó ni fusionó nada. Sin commit ni
  push. README y `docs/BASELINE-2026-11-13.md` intactos.

## Cambios y estado del parche

- Nuevo módulo `src/bigmul_guard_f.rs` (55 líneas) y nueva
  nota `docs/HBC-SPLIT-BIGMUL-GUARD-F-2026-12-11.md`.
  Modificados: `src/hbc.rs` (splice + línea `mod` +
  cualificación del wrapper) y `src/cg_bin_expr.rs`
  (1 llamada cualificada).
- Sobre `1a92ed0` (árbol idéntico al remoto `544247a`), sin
  commitear: **2 ficheros modificados + 1 módulo nuevo +
  1 nota nueva** (3 entradas en `git status`; `gen/` está
  ignorado). Las rondas siguen acumulándose en local; el
  siguiente push se prepara con otro rebase sobre el main
  remoto.
- Próximo candidato: la siguiente fn codegen tras
  `bigmul_guard_f` en el orden de `hbc.rs` (por estudiar
  contra el árbol actual; el comentario BI1/`lit_origin`
  sigue inmediatamente después, L17324+).

## Caveat post-rebase (no de esta ronda)

Muchas cabeceras de módulos de las rondas 166–200 citan
números de línea de `hbc.rs` pre-rebase que ya no existen
(p. ej. `src/f64_intmul_guard.rs` cita L17106–L17128). Son
prosa histórica del momento del split; reescribirlas todas
es un cambio aparte. Las cabeceras nuevas (esta ronda)
evitan números de línea (lección 187).
