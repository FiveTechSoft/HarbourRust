# HBC split: the Call dbf-result arm of cg_expr_inner — round 80 (2026-12-08)

## What moved

The Call dbf-result arm of `cg_expr_inner` named in the round-79
handoff: its single guarded arm, old `hbc.rs` lines 15679–15914,
**236 lines**, moved to a new module `src/cg_dbf_result.rs` (304
lines) as a dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`dbf_result(id).is_some()`, the guard moved inside) plus
`pub(crate) fn cg_dbf_result_builtin(id, args, env, sigs, strs, out,
target)` (the moved arm, verbatim). The arm covers every call whose
id has a dbf result type: `dbusearea` on both paths (the !hb_rdd
alias-stage + open, and the hb_rdd open6), `dbseek`/`ordlistadd`
(Dyn seek via `hrdbf_app_seek_dyn` with the owned-cell release,
StrOwn release on the plain path), `fieldget` / `dbskip`,
`dbappend` / `dbcommit` / `dbdelete` / `dbrecall`, `dbsetfound`,
`dbaliasexpr` (alias-enter, fail, select/restore), `dbselect`,
`dbselectalias`, `dbusedfn`, `dbcloseall`, `dbselectfn`,
`dbaliasfn`, `dbgoto`, `dbsetorder`, `fieldput` (owned Dyn cell +
stack release), `ordcreate`, `ordsetfocus`, `dbffieldput` under
hb_rdd, `dbffieldref` (alias-enter + fieldpos + get, area restore),
and the fallback `_` arm (`dbclosearea`/`dbgotop`/`dbgobottom`/
`ordlistclear`/`found`/`recno`/`lastrec`/`fcount`/`bof`/`eof`/
`deleted`).

`src/hbc.rs`: 30,598 → **30,364 lines** (−234 net: 236 lines out, 1
dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a dispatch arm placed exactly where it stood
(after `Expr::Var`, before `iif`):

```rust
Expr::Call(id, args) if cg_dbf_result::handles(id) => { cg_dbf_result::cg_dbf_result_builtin(id, args, env, sigs, strs, out, target); }
```

plus `mod cg_dbf_result;` next to `mod cg_send;`. No final
`unreachable!` arm was needed: the arm is guarded, so the match keeps
its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15410–17002) is one `match e` with 124
  top-level arms. The dbf-result arm appears exactly once at top
  level (`~/workspace/hr-gate80/audit80.py`, stateful Rust scanner as
  in rounds 75–79), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arm is
  `@dynchain`/`@dynchain_d` (L15556–15574), whose ids are disjoint
  from every `dbf_result` id, and no other dispatcher `handles`
  mentions dbf names.
- No `return`/`break`/`continue` in the span; brace balance 90/90;
  no nested fns; one closure (`flag`, `|e: &Expr|`, moves verbatim --
  its `e` is a closure parameter shadowing the outer expression, so
  the dispatcher needs NO extra `e` parameter, round-77 lesson
  checked and not applicable). The match IS the last statement of
  `cg_expr_inner` (closes at old line 17001, function at 17002,
  nothing after), which would make returns equivalent in the
  dispatcher (round-74 lesson) -- moot here, there are none.
- Free identifiers, all resolved via `super::`: fns
  `cg_data_value`, `cg_dyn_stack_release`, `cg_value`, `dbf_result`,
  `expr_ty`, `hb_rdd` (private fns of hbc.rs, visible to its child
  modules); thread-locals `DBF_ALIASES`, `DBF_FIELD_SITE`; types
  `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Forced deviations from the usual dispatcher shape:
  (a) the guard moves into `handles(id: &str)` (round-78 lesson);
  the dispatch arm sits exactly where the arm stood, so guard order
  is unchanged.
  (b) the dispatcher takes the bindings with EXACTLY the types the
  match binds (`id: &String`, `args: &Vec<Expr>`): the body uses
  `id.as_str()` seven times, which only types through `&String`
  (round-75 and round-76 lessons). With the exact bound types the
  body stays 100% verbatim (inverse check: 0 lines different).
  (c) `id` IS used in the body (7 times, never shadowed), so the
  parameter keeps its name -- no `_id` rename (round-74 lesson does
  not apply); the first build kept warnings at 9.
- No true multiline string literal lives in the span (all asm strings
  use `\n` escapes on one line; verified with a stateful scan, 0
  lines ending inside a string), so the round-79 dedent hazard does
  not apply. All 234 body lines start with 12 spaces, no empty
  lines: the dedent is clean, and the inverse check passed with 0
  lines different. The new module's brace balance is 92 pairs
  (stateful scanner, comments and strings blanked).

## Move

`~/workspace/hr-gate80/move80.py` (same shape as move79.py, with
the span invariants asserted before writing anything). First
attempt compiled clean: build OK, warnings still 9, no revert
needed. The before-tree (`~/workspace/hr-gate80/before-tree`,
rsync excluding target/`.git`/`gen/`, round-69 lesson) was built
from the saved `hbc-before.rs` (sha
`768e4b18f304770ee33279fc53ac7307844cfe58807ef29e156fec35a471ed2d`)
to produce the before binary
(`~/workspace/hr-gate80/hbc-before`, sha
`86e9ba58f82b46468f14aa272c6aece3ea1fea8ba4510e0b1987d058367ff6ba`).
Gate entries and binaries live in `~/workspace/hr-gate80`
(persistent, round-64 lesson), not /tmp.

## Verification

- Build OK 1m27s release (rustc 1.100.1), 9 warnings; `cargo test`
  142/142.
- hello and t1711 byte-exact in normal and --instrument modes
  (`.s`/`.err`/`.rc` and run channels identical; hello 50 bytes,
  t1711 41 bytes, "1.75 0.25 1.5"). The 4 `.out` differences in the
  byte check are only the embedded before/after path (round-34
  lesson, not a code difference).
- Assembler gate, --instrument mode (`~/workspace/hr-gate80/
  gate80.sh`, list of 2283 programs: round-79 list + the full dbf
  cluster of 183 `.prg` + t1523/t1534/t1711): **2283 programs, 1530
  `.s` per side, 0 differences** (`.s`, rc, stderr identical).
- Assembler gate, normal mode, dbf cluster only (round-67 lesson):
  **183 programs, 131 `.s` per side, 0 differences**.
- t1523/t1534 compile rc 0 in both modes, both binaries.
- Full manifest in --instrument mode: **1993/1993** row-audited
  (header instrument true; 1249 exact channels + 616 expected
  compile rejections + 127 legacy pos trims + 1 cli = 1993;
  records `gen/linux-full-instrument-r80`).
- Full manifest in normal mode: **1992/1993** (header instrument
  false; the single FAIL is `tests/t230_registry_guard.prg`, the
  expected instrument-only guard, not a regression).
- Label audit: 0 collisions (533 templates, 1543 occurrences).
- Branch exercise in the instrument gate (`call hrdbf_app_*` in the
  after `.s`): 129 `.s` files. `get` 465, `alias` 467, `fieldpos`
  415, `close_all` 277, `recno` 242, `select` 225, `alias_enter`
  208, `open`/`alias_stage` 202 each, `render` 169, `eof` 155,
  `skip` 109, `close` 107, `goto` 94, `top` 65, `selected` 63,
  `delete` 62, `found`/`fieldput` 54 each, `bof` 53, `lastrec` 47,
  `deleted` 46, `seek` 38, `order_add` 30, `select_alias` 27,
  `used`/`set_found` 22 each, `append` 9, `alias_area` 7,
  `seek_dyn` 6. `dbcommit` was not in the list, so it was probed
  separately (`~/workspace/hr-gate80/probe-dbf-uncovered.prg`,
  `dbCommit()` + `dbCommit(1)`): 2x `call hrdbf_app_commit`, `.s`
  identical in both modes.

## Coverage limits (pre-existing, not regressions)

- The hb_rdd() branches (`dbusearea` open6, `dbffieldput` with
  `alias_select`/`put`/`area_restore`) cannot be exercised on Linux:
  `HB_RDD` is set only by the `--harbour-rdd` CLI flag, which
  requires `--target=windows` + MinGW gcc + a Harbour 3.2 install,
  none of which exists in this VM (round-59 finding). The code moved
  verbatim with an exact inverse check, so there is no behavioral
  risk from the move itself.
- `ordcreate`/`ordsetfocus` are rejected by the checker on the
  native path ("outside this DBF increment", hbc.rs L6043) and are
  only accepted under `--harbour-rdd`; no `.prg` in `tests/` calls
  them. Their codegen branches are therefore unreachable here too,
  by design, and moved verbatim like the rest.

## Next candidates

In match order, the remaining giants of `cg_expr_inner`, each with
its own study: the hb_isnumeric/hb_isarray arm (167 lines,
L15780–15946), then `Expr::Call` arms further down (hb_cstr,
substr, padr, hb_atokens, hb_jsonencode, file, and the str/hb_ntos
Dyn arms). The hb_isstring arm (L15769, 11 lines) sits directly
before hb_isnumeric and is a small separate arm.
