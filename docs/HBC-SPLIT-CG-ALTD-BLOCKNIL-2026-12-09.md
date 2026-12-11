# HBC-SPLIT-CG-ALTD-BLOCKNIL-2026-12-09

Round 134 (2026-12-09): the `altd`/`ctinit`/`ctexit` + `hbc_blocknil`
arms of `cg_expr_inner` were separable together as a small run and
moved to new `src/cg_altd_blocknil.rs` (108 lines, measured) as
dispatcher `handles` + `cg_altd_blocknil_builtin`, same shape as
rounds 54-133. A single arm in `cg_expr_inner` placed exactly where
the first arm was (after the `cg_hbc_set_datefmt` dispatcher, before
the `cg_hbc_main_arg` dispatcher); `mod cg_altd_blocknil;` after
`mod cg_hbc_set_datefmt;`. `hbc.rs`: 29,462 -> 29,458 lines (-4 net:
6-line run -> one-liner + mod line).

The arms (old lines 15762-15767, 6 lines, 2 arms, 4 names -- the
figures inherited from round 133 were exact): both bodies are the
identical one-liner `out.push_str("    xor %eax, %eax\n");` -- a
no-op returning 0. `ALTD()`/`CTINIT()`/`CTEXIT()` are the debugger /
CT-library entry points, unimplemented in this increment;
`hbc_blocknil` only types a declaration (see below).

Audit (`~/workspace/hr-gate134/audit134.py`): single contiguous run
among the top-level `Call` arms, found by exact guard text; 0
return/break/continue, 0 closures, braces 2/2; the bodies use ONLY
`out` (1 time each); `id` appears only in the guards. The two
guards are disjoint (the exact name `hbc_blocknil` can never satisfy
`is_builtin(id, "altd"|"ctinit"|"ctexit")`), so collapsing them into
one dispatcher arm placed exactly where the first arm stood
preserves match order. No CODE mention of `"altd"`, `"ctinit"`,
`"ctexit"` or `"hbc_blocknil"` exists in any `src/cg_*.rs`
dispatcher (the hits in `cg_hbc_main_arg.rs`, `cg_hbc_quit.rs` and
`cg_hbc_set_datefmt.rs` are comments only), so no earlier `handles`
claims these names. Verbatim: 0 lines different (inverse check in
`move134.py`, BEFORE writing `hbc.rs` -- round-122 lesson). The
dispatcher takes NO `id` (bodies use it 0 times) and only `out`;
`handles` is the plain one-parameter form (round-115 precedent).
The only free name is `is_builtin` (`src/builtin_names.rs`), which
reads the `USER_FUNC_NAMES` thread-local: it returns false when the
user defined a function with that name, so a user `ALTD()` call
never reaches this arm.

Reachability (verified against the checker before writing, round-102
lesson): `type_expr` at `hbc.rs` L8018 admits
`altd`/`ctinit`/`ctexit` only as a STATEMENT -- the value form is
rejected with "`ALTD()` is accepted only as a statement in this
increment (it has no value here; a user function ALTD overrides
it)" -- and `expr_ty` L16700 returns `Ty::I64` for them.
`hbc_blocknil` is generated internally by `bare_block_locals`
(`hbc.rs` L3946): a bare `LOCAL cb` whose first mention is
`cb := <call>` to a user function whose last statement returns a
block literal is typed through `hbc_blocknil(call)`, which emits no
code and no call; `type_expr` L8026 and `expr_ty` L16695 return the
type of `args[0]` for it. All line numbers above are post-splice,
verified against the tree (round-124 lesson); the dispatch arm is
at L15763 post-splice (the move script prints the pre-insertion
index -- round-125 lesson -- verified directly with grep).

Coverage: PASS in both modes, before and after (`covcheck134.py`,
FAILURES: 0; `cov-after/` byte-identical to `cov-before/`,
including the `.run` files, excluding the linked `.exe` files per
the round-129 lesson): 4 new probes in
`~/workspace/hr-gate134/probes/` -- ALTD() statement (`"\na\nb"`),
mixed-case AlTd() statement (`"\na\nb"`, `is_builtin` is
case-insensitive), ctinit()/ctexit() statements (`"\nx\ny"`), and
the hbc_blocknil probe (bare LOCAL + call to a function returning
`{|| 42}`, `"\nok"`) -- plus 4 compile rejections with the named
error (altd_value_print/assign/return, ctinit_value) and 3
fixtures: `tests/altd-stmt/altd_stmt.prg` (1 site, `"\na\nb"`),
`tests/altd-user/altd_user.prg` (0 sites -- user override --
`"\nbefore\nuser altd\nafter"`) and `tests/ct1/ct_basic.prg`
(2 sites, run matches `ct_basic.oracle`).

Marker note (rounds 108/110/114/118/123 lesson): the marker is
`xor %eax, %eax`, but that instruction also occurs in runtime
helpers (heap spinlock, rep stosb zeroing), so the classifier
counts it ONLY inside the `hbc_fn_main:` ... `.Lret_main:`
segment: 1 ALTD() site -> 1, 2 ct sites -> 2, 1 hbc_blocknil
site -> 1, user override -> 0. The first `xor` in main (L616 in
the probe .s) sits between the `? "a"` and `? "b"` output code;
the other three xors in the file are in heap helpers.

Assembler gate 50/50 PASS in both modes (30 first pos2 + the 8
`.prg` mentioning ALTD()/ctinit()/ctexit() + ct1 family +
cls_altd_quit + 4 probes + t1523/t1534/t1711; 46 `.s` per side in
each mode; the other 4 are expected compile rejections).

Verified: build OK 1m33s rustc 1.100.1, 9 warnings
(`build134.log`, full rebuild via `touch src/*.rs`, round-129
lesson), after binary sha `87c38a9b...` (before `3ef735f7...`),
cargo test 142/142 (`cargotest134.log`), hello byte-exact (50
bytes) and t1711 byte-exact (41 bytes) in both modes (the 4 `.out`
diffs are only the embedded before/after path, round-34 lesson,
verified normalizing), audit 0 collisions (533 templates, 1548
occurrences, unchanged vs rounds 107-133), instrument manifest
1993/1993 row-audited (header `instrument true`; `results.tsv`
1998 lines = 5 header + 1993 data rows, all `pass=true`),
normal 1992/1993 (header `instrument false`; 1998 lines = 5 +
1993 rows; only FAIL `t230_registry_guard`, the expected
instrument-only guard; the runner exits 1 for that single
expected failure), remote verified at start and end: `920a742`,
no changes; no rebase or merge. No commit, no push. Gate inputs
and before binary in `~/workspace/hr-gate134/`. Accumulated
unpushed patch: 10 modified files + 124 new notes + 109 new
modules; real figure `hbc.rs` 52,081 (HEAD) -> 29,458 lines.

Next candidates, verified against the post-splice tree: the
`@dynchain`/`@dynchain_d` arm (L15611, a bigger study -- it uses
`fresh_lbl`, `cg_cond_jump` and a per-candidate label family),
and the non-`Call` tail arms of `cg_expr_inner`.
