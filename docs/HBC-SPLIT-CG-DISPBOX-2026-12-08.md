# HBC-SPLIT-CG-DISPBOX-2026-12-08.md — Round 107 (2026-12-09)

The `dispbox` (`DispBox(top,left,bottom,right[,border[,color]])`)
`Expr::Call` arm of `cg_expr_inner` WAS separable whole and moved to new
`src/cg_dispbox.rs` (141 lines) as dispatcher `handles(id)` +
`cg_dispbox_builtin(...)`, body verbatim, dedent 8. The arm (L15938-15941,
4 lines — the figure inherited from the round-106 note was exact). The
dispatcher sits exactly where the arm was (after the `cg_fread`
dispatcher, before the `fcreate`/`fopen` arm).

Audit (`~/workspace/hr-gate107/audit107.py`): unique among the 122 arms
(filtered by the exact guard text `is_builtin(id,"dispbox") => {`;
round-91 lesson: the same text also appears in other functions — the
`type_expr` guard at L6237, the `apply_moves` guard at L13709 and the
`expr_ty` guard at L16971 — different functions, not this match;
`is_builtin` is exact case-insensitive equality
(`builtin_names.rs`), so the guard cannot match any other builtin).
0 return / break / continue; brace balance 1/1 (blanked: the `{k}` /
`{}` placeholders live inside the one-line `format!` string literal and
are blanked by the stateful scanner); no nested fns; no `process::exit`.
Exactly ONE closure in the body, `|v|v.to_string()` in
`data.iter().map(|v|v.to_string())...` — it uses only its parameter
`v`, so it captures nothing from `cg_expr_inner`'s scope and moves
verbatim (round-103 lesson, audited explicitly). The `.Lbox{k}` label
template: audit107.py searched every `src/*.rs` and the arm itself
(hbc.rs L15940) was the ONLY `.Lbox` mention in the whole tree — no
other template can collide with it (the round-106 note's explicit
check). The match DOES close as the last statement of the function
(match closes L16120, fn L16121) — moot, 0 returns. The body uses `id`
0 times, so the dispatcher takes NO `id` (rounds 82-89, 91, 93-106
pattern); `args` 1, `out` 1 — `env` / `sigs` / `strs` / `target` 0, so
following the round-102 `cg_inkey` precedent the dispatcher keeps the
full canonical parameter list with the unused ones carrying the `_`
prefix (`_env`, `_sigs`, `_strs`, `_target`); `args` keeps `&Vec<Expr>`;
bare `e` 0 times, so no `e` parameter. Both body lines start with
exactly 12 spaces (indent histogram {12: 2}), dedent 8; inverse check
0 lines different; new-module brace balance 3/3 (blanked); joint test
passed (`use super::...` on its own line). The sibling module
`box_gtstd` is imported by name via `use super::{box_gtstd, ...}`
(precedent: `module_static`, `shared_local`, `num_fold`); `fresh_lbl`
likewise.

Reachability (verified against the `type_expr` guard at L6237-6241
before writing this, round-102 lesson): it admits `dispbox` only on
ordinary Linux native (`CURDIR_LINUX_NATIVE`, set from the target only
at L27943 — NOT from `--instrument`, so the arm is exercised in BOTH
gate modes) and only when `box_gtstd::shape(args)` validates (4..=6
literal args, nondegenerate coordinates inside rows 0..23 / columns
0..78, border literal 1/2 or an 8/9-byte literal border). So `render`'s
`shape(args).expect("validated box")` is guaranteed by `type_expr`,
and the arm is a single code path: render the bytes, emit one `.rodata`
`.Lbox{k}` blob plus the write syscall, no branches by argument type,
no Dyn branch, no Windows branches (the Linux-only rejection lives in
`type_expr`, not in this arm — no round-104 Windows-verbatim caveat).

Coverage verified on the before binary BEFORE the move
(`~/workspace/hr-gate107/cov-before/`, all rc 0 in both modes, each
DispBox call emitting exactly 2 `.Lbox` lines):
`tests/box-gtstd/programs/` default.prg (3 calls: 4-arg default border,
numeric border 1, numeric border 2), ascii.prg (2 calls, explicit 9-byte
string borders), adjacent.prg (2 calls, adjacent rows), far.prg (1 call,
far-row offset), zero.prg (1 call, single box at 0,0) and glyphs.prg
(4 calls: `hb_UTF8ToStrBox` borders incl. a 9-byte fill border via
concatenation, and a 6-arg color call) — 13 DispBox calls in total,
covering every `shape`/`render` branch reachable through this arm, so
no new probe was needed. The emitted default.prg .s was also linked and
executed (prints the CP437 box, rc 0). The reject cases in
`tests/box-gtstd/check.py` fail in `type_expr` before codegen, so the
arm never runs for them and they are not gate rows.

Verified: build OK 4m39s release (rustc 1.100.1, 9 warnings — slower
than the usual ~1m30s-2m12s on the shared 1.5-CPU cell); cargo test
--release 142/142; assembler gate (199 programs, list107 = list106 +
6 box-gtstd fixtures): 0 differences in --instrument and in normal
mode (155 with .s in each mode); coverage markers (`.Lbox` counts)
identical before/after in both modes (26 lines per mode); hello +
t1711 byte-exact in both modes (.s/.err/.rc and execution output
identical; the 4 .out diffs are only the embedded before/after path,
round-34 lesson, verified normalizing; hello run output 50 bytes);
instrument manifest 1993/1993 (header instrument true,
gen/linux-full-instrument-r107/, 1993 rows audited pass=true), normal
1992/1993 (header instrument false; only FAIL
tests/t230_registry_guard.prg, the expected instrument-only guard);
label audit 0 collisions (533 templates, 1546 occurrences — +3 vs
round 106 from the `.Lbox{k}` mentions in the new module's docs).

REMOTE UNCHANGED DURING THE ROUND: verified dace2f71
(dace2f7115eb7479dbcb6749e62ba775730ea5e6) at the start and at the end —
no rebase or merge done, as ordered; the next push must rebase onto
dace2f71. No commit, no push. Gate inputs and before binary in
~/workspace/hr-gate107/ (hbc-before, hbc-before.rs, audit107.py,
move107.py, gate107.sh, bytecheck107.sh, list107.txt, cov-before/).

Accumulated unpushed patch: 10 modified files + 97 new notes + 82
new modules; real figure hbc.rs 52,081 (HEAD) -> 29,715 lines. HEAD
local still 45f6b8ca. README and docs/BASELINE-2026-11-13.md intact.

Next candidate (round 108): the `fcreate`/`fopen` arm (now L15940-15947,
8 lines, compound `||` guard); its body uses `id` 1 time
(`is_builtin(id,"fcreate")` for the mode flag), so the dispatcher WILL
take `id: &str` (rounds 90/92/100/105 pattern) — audit first whether
the `temp`/`StrOwn` branch and the Dyn handle path both have fixtures,
and note the guard is a compound `||` preserved character by character
(round-105 lesson).
