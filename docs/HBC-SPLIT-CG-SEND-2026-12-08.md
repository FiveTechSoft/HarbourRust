# HBC split: the `Expr::Send` arm of cg_expr_inner — round 79 (2026-12-08)

## What moved

The `Expr::Send` giant of `cg_expr_inner` named in the round-78 handoff:
its single guardless arm, old `hbc.rs` lines 15583–15894, **312 lines**,
moved to a new module `src/cg_send.rs` (390 lines) as a dispatcher:
`pub(crate) fn handles() -> bool` (literal `true`) plus `pub(crate) fn
cg_send_builtin(recv, name, args, e, env, sigs, strs, out, target)` (the
moved arm, verbatim). The arm covers `obj:msg(args)` — the whole
object-message codegen: the `(@x):msg` runtime raise, the
`__enumisfirst`/`__enumislast`/`__enumkey` iterator paths, enum
value/index/key/object reads, the DATA casilla read (compile-time
offset, borrowed Dyn pair, with the fresh-receiver release and the
`fin` closure), method dispatch (virtual/super/class lookup,
`DISPATCH_SLOT`, the method-results `send`/`emit` early exit for Dyn
receivers), and the dbf-result lowering that rebuilds an
`Expr::Call(fname, cargs)` and re-enters `cg_expr_inner` on it. The
guarded `&dyn#` send arm stays in `hbc.rs` directly above the dispatch
arm, so dynamic sends still match first.

`src/hbc.rs`: 30,907 → **30,598 lines** (−309 net: 312 lines out, 2
dispatch lines + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a dispatch arm placed exactly where it stood (after
the `&dyn#` arm, before `Expr::ByRef`):

```rust
Expr::Send(recv, name, args) if cg_send::handles() => { cg_send::cg_send_builtin(recv, name, args, e, env, sigs, strs, out, target); }
Expr::Send(_, _, _) => unreachable!("send handled by cg_send"),
```

plus `mod cg_send;` next to `mod cg_valtype;`.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15409–17311) is one `match e` with 123
  top-level arms. The `Send` arm appears exactly once at top level
  (`~/workspace/hr-gate79/audit79.py`, stateful Rust scanner as in
  rounds 75–78), so one dispatch arm at its position preserves match
  order exactly. The only other `Expr::Send` arm is the guarded
  `&dyn#` one directly above it, and no other dispatcher `handles`
  mentions sends.
- No `break`/`continue` in the span; brace balance 82/82; no nested
  fns; one closure let (`fin`, capturing `fresh_recv`, moves verbatim).
  The 20 `return`s are equivalent in the dispatcher: the match IS the
  last statement of `cg_expr_inner` (closes at old line 17310,
  function at 17311, nothing after), so returning from the dispatcher
  ends the arm and returns from `cg_expr_inner` at the same point
  (round-74 lesson). None of the returns sits inside a closure: the
  only closures are the `CLASSES.with` block, which closes before its
  arm's trailing `return;`, and `fin`, which has no return.
- Free identifiers, all resolved via `super::`: fns
  `cg_darrdyn_literal`, `cg_data_value`, `cg_dyn_clone_if_str`,
  `cg_dyn_free_old`, `cg_expr`, `cg_expr_inner`, `cg_f64_load`,
  `cg_obj_slot_read`, `cg_value`, `data_lookup`, `dyn_expr_owned`,
  `dyn_live_cg`, `expr_ty`, `fresh_lbl`, `method_lookup`,
  `nullable_objs`, `obj_fresh`, `refeval_root`, `virtual_lookup`
  (private fns of hbc.rs, visible to its child modules); module
  `method_results`; thread-locals `CLASSES`, `DISPATCH_SLOT`,
  `ENUM_END_EMIT`, `ENUM_INDEX_EMIT`, `ENUM_KEY_EMIT`, `ENUM_OBJ_EMIT`,
  `ENUM_SYNTH_SEND`, `ENUM_VALUE_EMIT`, `FEDATAWB_USED`; types
  `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Forced deviations, documented in the module:
  (a) the arm was guardless, so `handles()` takes no arguments and
  returns literal `true` (round-75 generic-call shape, and the
  `cg_index_builtins::handles()` precedent).
  (b) the dispatcher takes the bindings with EXACTLY the types the
  match binds (`recv: &Box<Expr>`, `name: &String`,
  `args: &Vec<Expr>`): the body uses `(**recv).clone()` twice, which
  only types through `&Box<Expr>` (round-76 lesson).
  (c) the body uses bare `e` four times
  (`method_results::send(e)`, `dyn_live_cg(e, env)`,
  `method_results::emit(e, ...)`, `expr_ty(e, ...)`), so the
  dispatcher takes an extra `e: &Expr` parameter (round-77 lesson).
  (d) the moved arm was the ONLY guardless `Expr::Send` arm of the
  match, so guarding it would make the match non-exhaustive (E0004,
  round-75 lesson): the trailing `Expr::Send(_, _, _) =>
  unreachable!(...)` arm follows the dispatcher.
- Move-script incident (worth keeping for the next round): the first
  run of `move79.py` failed its dedent assertion on a multi-line
  string literal — asm continuation lines such as
  `    xor %edx, %edx` carry only 4 spaces of indentation inside the
  string. The script now strips 8 spaces only from lines starting
  with 12 spaces and leaves string-continuation lines untouched
  (verified: all 10 continuation lines in the span have exactly 4
  leading spaces, none starts with 12). A second failure was the
  inverse check: the re-indent added 12 spaces back instead of the 8
  stripped. Both fixed in `~/workspace/hr-gate79/move79.py`; the
  inverse check then passed with 0 lines different, and the new
  module's brace balance is 84 pairs (stateful scanner, comments and
  strings blanked).

## Verification

- Build OK 1m29s rustc 1.100.1, 9 warnings — the same 9 as before the
  move (8 dead-code items plus the pre-existing `unreachable pattern`
  at `Ty::Dyn if false` in hbc.rs, verified identical in
  `hr-gate79/hbc-before.rs`). No new warning.
- `cargo test --release`: 142/142.
- Assembler gate 2103/2103 identical in `--instrument` mode
  (`~/workspace/hr-gate79/gate79.sh`, list = round-78 list of 1862 +
  241 Send-cluster programs: classes, send, method, enum, setget,
  foreach, fe; 1399 `.s` per side, 0 differences; rc and stderr
  identical; `.s` absent on both sides counts as identical). Send
  branches exercised across the list (method dispatch, enum
  iteration, DATA reads, virtual/super sends).
- Normal-mode pass over the 468-program Send cluster
  (`list-send.txt`): 468 programs, 265 `.s` per side, 0 differences
  (round-67 lesson: the arm must also be exercised outside
  `--instrument`).
- `hello` and `t1711` byte-exact in both modes (`.s`, `.err`, `.rc`
  and linked-run output identical; hello run output 50 bytes, t1711
  `"1.75 0.25 1.5"`). The bytecheck script also flags the compiler's
  own `.out`, whose only difference is the embedded before/after
  output path (`...before.s` vs `...after.s`) — the round-34 lesson,
  not a code difference.
- `t1523`/`t1534` compile rc 0 in both modes.
- Full manifest in `--instrument` mode: **1993/1993**, row-audited
  from `gen/linux-full-instrument-r79/results.tsv` (header
  `instrument\ttrue`; kinds cli 1, neg 616, pos2 1163, pos 57,
  posneg 1, posx2 8, posx 70, posxe 9, streams2 66, streams 2).
- Full manifest in normal mode (`--normal`, header `instrument
  false`): **1992/1993** — the single miss is `t230`, the expected
  instrument-only guard (legacy pos trims, final LF only), not a
  regression.
- Before binary saved in `~/workspace/hr-gate79/hbc-before` (sha
  `2f97db51…`), after binary sha `86e9ba58…`.

## Accumulated patch

10 modified files + **69 new notes** + **54 new modules**; real figure
hbc.rs 52,081 (HEAD) → 30,598 lines. Remote still `ea61271`
(verified by `ls-remote`); no rebase done; next push must rebase onto
`ea61271`.

## Next candidate

The remaining giants of `cg_expr_inner`, each with its own study: the
Call dbf-result arm (236 lines, L15679–15914) and the
`hb_isnumeric`/`hb_isarray` arm (167 lines, L16014–16180).
