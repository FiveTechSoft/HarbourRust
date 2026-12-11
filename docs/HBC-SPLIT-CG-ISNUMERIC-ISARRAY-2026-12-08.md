# HBC split: the hb_isnumeric/hb_isarray arm of cg_expr_inner — round 81 (2026-12-08)

## What moved

The hb_isnumeric/hb_isarray arm of `cg_expr_inner` named in the
round-80 handoff: its single guarded arm, old `hbc.rs` lines
15780–15946, **167 lines**, moved to a new module
`src/cg_isnumeric_isarray.rs` (240 lines) as a dispatcher:
`pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray")`,
the guard moved inside) plus `pub(crate) fn
cg_isnumeric_isarray_builtin(id, args, env, sigs, strs, out, target)`
(the moved arm, verbatim). The arm covers `HB_ISNUMERIC(x)` =
(tag == 0) on scalar Dyn casillas, .F. on child-array casillas, and
`HB_ISARRAY(x)` = (tag == 6) on scalar casillas, (ptr != 0) on
child-array casillas. Static types classify at compile time; Dyn
variables dispatch on the runtime tag word (numeric also admits
heap-float kind 5). Index arguments evaluate once with their effects,
bounds-checked exactly like ValType (`hbc_bound_error` on a miss).
The arm carries the DECIMAL_LOCAL_PROFILE early exit, the
shared-local atail / Index2-4 fast paths, and the two closures
`konst` and `classify_tag`.

`src/hbc.rs`: 30,364 → **30,199 lines** (−165 net: 167 lines out, 1
dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a dispatch arm placed exactly where it stood
(after `hb_isstring`, before `valtype`):

```rust
Expr::Call(id, args) if cg_isnumeric_isarray::handles(id) => { cg_isnumeric_isarray::cg_isnumeric_isarray_builtin(id, args, env, sigs, strs, out, target); }
```

plus `mod cg_isnumeric_isarray;` next to `mod cg_dbf_result;`. No
final `unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15411–16768) is one `match e` with 124
  top-level arms. The hb_isnumeric/hb_isarray arm appears exactly
  once at top level (`~/workspace/hr-gate81/audit81.py`, stateful Rust
  scanner as in rounds 75–80), so one dispatch arm at its position
  preserves match order exactly. The only earlier `Expr::Call` arms
  are `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result
  dispatcher (dbf names), `iif`, and `hb_isstring` -- all disjoint
  from `hb_isnumeric`/`hb_isarray`, and no other dispatcher `handles`
  mentions these names.
- 6 `return`, 0 `break`/`continue`; brace balance 35/35; no nested
  fns; two closures (`konst`, `classify_tag`) move verbatim inside the
  dispatcher -- `konst`'s parameter `out` shadows the dispatcher
  parameter of the same name, which is fine. The match IS the last
  statement of `cg_expr_inner` (closes at old line 16767, function at
  16768, nothing after), so the 6 `return`s are equivalent in the
  dispatcher (round-74 lesson).
- Free identifiers, all resolved via `super::`: fns
  `cg_aview_cell`, `cg_expr`, `cg_sarr_root`, `cg_value`, `is_sarr`
  (private fns of hbc.rs, visible to its child modules); re-export
  `is_builtin`; module `shared_local`; const `INTERNAL_VALTYPE`;
  thread-locals `DBF_USED`, `DECIMAL_LOCAL_PROFILE`,
  `ENUM_ARRBASE_USED`, `MACRO_CONTEXT`; types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty`.
- Forced deviations from the usual dispatcher shape:
  (a) the guard moves into `handles(id: &str)` (round-78 lesson),
  unparenthesised (round-54 lesson). The dispatch arm sits exactly
  where the arm stood, so guard order is unchanged.
  (b) the dispatcher takes `id: &str` (not `&String`): the body uses
  `id` exactly once, unshadowed, as `is_builtin(id, "hb_isnumeric")`,
  and `is_builtin` takes `&str`; the body never clones `id` into a
  `String`, so the round-75 `&String` lesson does not apply. `args`
  keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
  (c) `id` IS used in the body, so the parameter keeps its name -- no
  `_id` rename (round-74 lesson does not apply).
  (d) the body uses bare `e` zero times, so the dispatcher needs NO
  extra `e` parameter (round-77 lesson checked and not applicable).
  (e) multiline string literals: 57 string-continuation lines, all at
  indent 0 or 4 (asm text and `");` closers, e.g. the `konst` /
  `classify_tag` bodies and the `format!` bounds checks). The dedent
  strips 8 spaces ONLY from lines starting with 12 spaces; the
  continuation lines stay verbatim (round-79 lesson). The move script
  asserts no blank-in-clean line at indent >= 12 is anything but a
  comment, and the inverse check passes with 0 lines different.
- No true multiline-string hazard beyond (e): the new module's brace
  balance is 37 pairs (stateful scanner, comments and strings
  blanked).

## Move

`~/workspace/hr-gate81/move81.py` (same shape as move80.py, with
the span invariants asserted before writing anything). First
attempt compiled clean: build OK, warnings still 9, no revert
needed. The before binary (`~/workspace/hr-gate81/hbc-before`, sha
`5d5d20fcd9944e2548b7834efd1437ec9fcfe751977be2f61b2d062eeaa49a83`)
was built from the unmodified tree (saved
`~/workspace/hr-gate81/hbc-before.rs`, sha
`fd72ca29986a3fad5d12d10e55d97060c3a324fea19058ff792a343d9346fdf8`).
Gate entries and binaries live in `~/workspace/hr-gate81`
(persistent, round-64 lesson), not /tmp.

## Verification

- Build OK 1m31s release (rustc 1.100.1), 9 warnings; `cargo test`
  142/142.
- hello and t1711 byte-exact in normal and --instrument modes
  (`.s`/`.err`/`.rc` and run channels identical; hello run output
  "resultado de z: 32 / hola desde una funcion...", t1711 "1.75 0.25
  1.5"). The 4 `.out` differences in the byte check are only the
  embedded before/after path (round-34 lesson, not a code difference).
- Assembler gate, --instrument mode (`~/workspace/hr-gate81/
  gate81.sh`, list of 2316 programs: round-80 list + 33 new
  isnumeric/isarray cluster programs): **2316 programs, 1553 `.s`
  per side, 0 differences** (`.s`, rc, stderr identical).
- Assembler gate, normal mode, isx cluster only (round-67 lesson):
  **55 programs, 40 `.s` per side, 0 differences**.
- t1523/t1534/t1711 compile rc 0 in both modes, both binaries
  (t1711 also via the byte check; t1523/t1534 via the instrument
  gate).
- Full manifest in --instrument mode: **1993/1993** row-audited
  (header instrument true; 1249 exact channels + 616 expected
  compile rejections + 127 legacy pos trims + 1 cli = 1993;
  records `gen/linux-full-instrument-r81`).
- Full manifest in normal mode: **1992/1993** (header instrument
  false; the single FAIL is `tests/t230_registry_guard.prg`, the
  expected instrument-only guard, not a regression).
- Label audit: 0 collisions (533 templates, 1543 occurrences).
- Branch exercise in the instrument gate (after `.s`): 134 `.s`
  files emit the `cmp $6, %r10` HB_ISARRAY tag-6 classify; within
  the 55-program isx cluster, 22 emit it and 20 emit the isnumeric
  classify (`cmp $9, %r10` / `test %r10, %r10`); 563 `.s` emit
  `hbc_bound_error` (bounds-checked index path).

## Coverage limits (pre-existing, not regressions)

- The `hb_rdd()`-adjacent paths do not apply to this arm; nothing
  in it is Windows-only. The shared-local and DECIMAL_LOCAL_PROFILE
  early exits are exercised by the shared-ains / shared-predicate
  cluster programs in the gate (identical `.s` on both sides).

## Next candidates

In match order, the remaining `Expr::Call` arms of `cg_expr_inner`,
each with its own study: the small `hb_isstring` arm directly
before the dispatch (11 lines, L15770–15780), then `hb_cstr`
(L15806, 61 lines), `substr` (L15868, 70 lines + its Dyn one-liner
L15867), `padr` (L15938, 73 lines), `hb_atokens` (L16011, 85
lines), `hb_jsonencode` (L16096, 52 lines), and further down the
`file` arm and the `str`/`hb_ntos` Dyn arms.
