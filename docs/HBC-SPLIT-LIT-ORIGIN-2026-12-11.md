# HBC-SPLIT: lit_origin — ronda 202, 2026-12-11

## Qué se movió

La función `lit_origin` de `src/hbc.rs` era separable entera
y se movió a un módulo nuevo `src/lit_origin.rs` (29 líneas,
medidas) con su propia cabecera, misma forma que las rondas
166–201 (un módulo por función, nombre compartido módulo/fn,
`pub(crate) fn`, nombres libres vía `super::`).

- Pre-move (re-medido sobre el árbol actual, commit
  `1a92ed0` + ronda 201 sin commitear, remoto `main` en
  `544247a`): comentario BI1 L17324–L17326 (se queda: describe
  el asm que emite `str_origin_asm`, no este predicado),
  `thread_local! LIT_ORIGIN` L17326 (se queda), fn
  L17327–L17329 (3 líneas). Ningún comentario se mueve con la
  fn.
- Post-splice: `thread_local! LIT_ORIGIN` L17327,
  directamente sobre el comentario BI1b (L17328);
  `mod lit_origin;` tras `mod bigmul_guard_f;` (L177).
- `hbc.rs`: 27.809 → 27.807 líneas (−2 netas: −3 del splice
  + 1 línea `mod`).
- Verbatim: **0 líneas distintas** (comprobación inversa en
  `move202.py`, ANTES de escribir `hbc.rs` — lección ronda 122;
  la única diferencia admitida es el prefijo de visibilidad
  `pub(crate)` en la línea de firma, quitado al reconstruir).

La función: predicado que decide si una variable es de origen
literal — declarada como `LOCAL name := <digits>` y usada solo
como operando por valor (el conjunto `LIT_ORIGIN` lo llena el
análisis `lit_origin_names`, comentario BI1b). Cuando se cumple,
`Str()`/`HB_CStr()` omiten la comprobación de rango
±999999999; si no, se emite (`lea 999999999(%rdi), %r9 / cmp
$1999999998, %r9 / ja hbc_str_origin_limit`).

## Auditoría previa

`~/workspace/hr-gate202/audit202.py` (`AUDIT202 OK`): tramo
único contiguo; 0 break/continue/return (regex con límite de
palabra, comentarios eliminados primero — lección 119);
llaves 2/2; un solo cierre `|s|` en
`LIT_ORIGIN.with(|s| ...)` que captura solo `n`, ligadura del
brazo del match (local del cuerpo) — se mueve verbatim
(lección 120); nombres libres exactamente `LIT_ORIGIN`
(thread_local en hbc.rs) y `Expr` (tipo), ambos vía `super::`;
ninguna etiqueta `.L` en el tramo; los `=>` son brazos de un
match-expresión de una línea, no un despacho por brazos.

Call sites (3, todos cualificados a
`lit_origin::lit_origin(...)`): `str_origin_asm` en hbc.rs
(ahora L17399, dentro del brazo `_ if lit_origin(arg)`),
`src/cg_cstr_dyn.rs:52` (`HB_CStr` con arg Dyn) y
`src/cg_str_dyn_helper.rs:72` (`Str()` con arg Dyn); los dos
módulos Dyn ya importaban el nombre, que tras el movimiento
denota el módulo (precedente ronda 200).

## Cobertura: PASS, en ambos modos, antes y después

`probe202.py` (320 sondas: 8 nuevas p202 + controles
p201…p169): **PROBE202 OK** en el binario before y en el
after; los árboles `probe202-before/` y `probe202-after/`
son byte-idénticos (excluidos `.bin`/`.exe`/`.stdout`,
lecciones 129/34). `measure202.py`: marcador `ja
hbc_str_origin_limit` (1 por llamada comprobada, 0 cuando
`lit_origin` se cumple; `lea 999999999(%rdi), %r9` cuenta
igual) — p202-lit 0, p202-nonlit 1, p202-int 0, p202-bin 0,
p202-two 1, p202-dyn 1, p202-cstr 0, p202-cstr-nonlit 1,
estable en ambos modos. Salidas: lit 12345, nonlit 12346,
int 42, bin 3, two 12345/8, dyn 12345, cstr 12345,
cstr-nonlit 12346 (todas con el ancho 10 de `Str()`).

Detalle de las sondas: `CStr` no existe como builtin — el
builtin es `HB_CStr` (el primer intento de measure con
`CStr(n)` fue rechazado: `unknown function cstr`); las
sondas p202-cstr/p202-cstr-nonlit usan `HB_CStr(n)`.

## Puerta de identidad del ensamblador: PASS, 827/827 en ambos modos

Muestra `~/workspace/hr-gate202/list202.txt` (copia de la
lista 201, 4 workers): 827 programas, 643 con `.s` en
`--instrument` y 645 en normal, **0 diferencias** (`.s` byte
a byte, rc y stderr idénticos). Binario before `f18e5ce4…`
(igual sha que el after de la 201: el árbol no cambió entre
ambas), after `d0fd9594…`.

## Verificación general (rustc 1.100.1, logs en `~/workspace/hr-gate202/`)

- Build OK en 2m54s (after; before reconstruido con
  `touch src/*.rs`, 3m18s, lección 129), **9 warnings** en
  ambos.
- `cargo test --release`: **142/142** (`cargotest202.log`).
- `tools/audit_labels.py`: 0 colisiones (539 plantillas,
  1593 ocurrencias — misma cifra que la base de la 201; el
  tramo movido no tiene etiquetas).
- Hello 50 bytes, t1523 73 bytes, t1534 26 bytes, t1711
  41 bytes, byte-exactos antes/después en ambos modos
  (stdout/stderr/rc).
- Manifiesto `--instrument`: **2010/2010** (header
  `instrument true`; `results.tsv` 2015 líneas = 5 de
  cabecera + 2010 filas de datos, todas `pass=true`).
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

- Nuevo módulo `src/lit_origin.rs` (29 líneas) y nueva
  nota `docs/HBC-SPLIT-LIT-ORIGIN-2026-12-11.md`.
  Modificados: `src/hbc.rs` (splice + línea `mod` +
  cualificación del call site en `str_origin_asm`) y
  `src/cg_cstr_dyn.rs` + `src/cg_str_dyn_helper.rs`
  (1 llamada cualificada cada uno).
- Sobre `1a92ed0` (árbol idéntico al remoto `544247a`), sin
  commitear: **4 ficheros modificados + 2 módulos nuevos +
  2 notas nuevas** (7 entradas en `git status`; `gen/` está
  ignorado). Las rondas siguen acumulándose en local; el
  siguiente push se prepara con otro rebase sobre el main
  remoto.
- Próximo candidato: la siguiente fn codegen tras
  `lit_origin` en el orden de `hbc.rs` (por estudiar
  contra el árbol actual; `lit_origin_names` sigue
  inmediatamente después, L17334+ post-splice, con su
  comentario BI1b encima).
