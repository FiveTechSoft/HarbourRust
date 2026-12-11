# HBC-SPLIT-CG-FREAD-2026-12-08.md — Round 106 (2026-12-09)

The `fread` (`FRead(handle, @buffer, count)`) `Expr::Call` arm of
`cg_expr_inner` WAS separable whole and moved to new `src/cg_fread.rs`
(130 lines) as dispatcher `handles(id)` + `cg_fread_builtin(...)`, body
verbatim, dedent 8. The arm (L15936-15942, 7 lines — the figure
inherited from the round-105 note was exact). The dispatcher sits
exactly where the arm was (after the `cg_file` dispatcher, before the
`dispbox` arm).

Audit (`~/workspace/hr-gate106/audit106.py`): unique among the 122 arms
(filtered by the exact guard text `is_builtin(id,"fread") => {`;
round-91 lesson: the same text also appears in another function — the
`type_expr` guard at L6222 — a different function, not this match;
`is_builtin` is exact case-insensitive equality
(`builtin_names.rs`), so the guard cannot match `freadstr`, whose own
arm sits at L15977). 0 return / break / continue; braces 5/5; no
nested fns; no `process::exit`. Exactly ONE closure in the body,
`|v|v.name==*vn` in `env.iter().rev().find(...)` — it uses only its
parameter `v` and `vn`, a local bound on the previous line INSIDE the
moved body, so it captures nothing from `cg_expr_inner`'s scope and
moves verbatim (round-103 lesson, audited explicitly). The `Dyn`
marker is a one-line `if expr_ty(...)==Ty::Dyn {out.push_str(...)}`
(L15938), no return / exit. No multi-line string literal, no
string-continuation lines. The match closes as the last statement of
the function (match L16125, fn L16126) — moot, 0 returns. The body
uses `id` 0 times, so the dispatcher takes NO `id` (rounds 82-89, 91,
93-105 pattern); `args` 4, `env` 3, `sigs` 2, `strs` 1, `out` 3,
`target` 1 — none prefixed `_`; `args` keeps `&Vec<Expr>`; bare `e`
0 times, so no `e` parameter. All body lines start with exactly 12
spaces (indent histogram {12: 5}), dedent 8; inverse check 0 lines
different; new-module brace balance 7/7 (blanked); joint test passed
(`use super::...` on its own line).

Reachability (verified against the `type_expr` guard at L6222-6236
before writing this, round-102 lesson): exactly three arguments;
handle I64 or a Dyn Var; buffer `@owned_local_string` (ByRef, StrOwn,
not byref/ro/static, not a module binding); count a literal Int in
0..1048576. So the `if let Expr::Int(n)` else-branch (emit nothing)
is unreachable in admitted code, and `unreachable!("checked")` /
`.expect("checked")` move verbatim — both guaranteed by `type_expr`.
Two code paths: I64 handle (plain `cg_expr`, no dyn call) and Dyn
handle Var (`call hbc_dyn_to_i64`), then the read call with
`mov $n, %edx`.

Coverage verified on the before binary BEFORE the move (4 fixtures
in the gate list plus new probes): `tests/fread-linux/programs/`
contract.prg (4x `hbc_fileio_read`), edge.prg (5x), boundary.prg
(43x), copy.prg (5x), order.prg (1x), ownership.prg (4x) — 62 `FRead`
calls, all with I64 handles — plus probe106-dyn in
`~/workspace/hr-gate106/probes/` (Dyn handle Var: `LOCAL h` then
`h:=-1`, 1x `call hbc_dyn_to_i64` immediately followed by the
`hbc_fileio_read` call sequence, rc 0 in both modes). The 65
`hbc_dyn_to_i64` calls in boundary.prg's .s come from other arms (Dyn
literal materialisation in `?` output items), not from `FRead` — the
probe's adjacency check is what pins the fread Dyn branch. The
reject fixtures nested-array.prg / nested-hash.prg exercise the
`type_expr` rejection before codegen. No Windows branches in this
arm.

Verified: build OK 2m12s release (rustc 1.100.1), 9 warnings;
cargo test --release 142/142; assembler gate (193 programs, list106 =
list105 + 4 fread fixtures + 2 fread rejects + probe106-dyn):
0 differences in --instrument and in normal mode (149 with .s in
each mode); coverage markers identical before/after in both modes;
hello + t1711 byte-exact in both modes (.s/.err/.rc and execution
output identical; the 4 .out diffs are only the embedded
before/after path, round-34 lesson, verified normalizing; hello run
output 50 bytes); instrument manifest 1993/1993 (header instrument
true, gen/linux-full-instrument-r106/, 1993 rows audited pass=true),
normal 1992/1993 (header instrument false; only FAIL
tests/t230_registry_guard.prg, the expected instrument-only guard);
label audit 0 collisions (533 templates, 1543 occurrences).

REMOTE CHANGED DURING THE ROUND: verified d13f5f7 at the start,
dace2f7115eb7479dbcb6749e62ba775730ea5e6 at the end — no rebase or
merge done, as ordered; the next push must now rebase onto
dace2f71, NOT d13f5f7. No commit, no push. Gate inputs and before
binary in ~/workspace/hr-gate106/ (hbc-before, hbc-before.rs,
audit106.py, move106.py, gate106.sh, bytecheck106.sh, list106.txt,
probes/, cov-before/).

Accumulated unpushed patch: 10 modified files + 96 new notes + 81
new modules; real figure hbc.rs 52,081 (HEAD) -> 29,717 lines. HEAD
local still 45f6b8ca. README and docs/BASELINE-2026-11-13.md intact.

Next candidate (round 107): the `dispbox` arm (now L15938-15941,
4 lines, single `format!` line); its body uses `id` 0 times
(dispatcher without id) and calls `box_gtstd::render(args)` plus
`fresh_lbl()` — audit first whether the `.Lbox{k}` template collides
with any other label template (the label audit already covers it:
0 collisions) and verify coverage of the box-rendering path.
