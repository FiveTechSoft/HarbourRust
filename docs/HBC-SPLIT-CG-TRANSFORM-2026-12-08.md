# HBC split: `transform` arm of `cg_expr_inner` — round 91 (2026-12-09)

The `transform` arm of `cg_expr_inner` WAS separable whole and moved to
new `src/cg_transform.rs` (133 lines) as dispatcher `handles(id)` +
`cg_transform_builtin(args, env, sigs, strs, out, target)`, body
verbatim. The arm (L15889-15939, 51 lines — the figure inherited from
round 90 was exact this time, unlike `hb_cstr` 34≠61 and `padr`
24≠73).

Audit (`~/workspace/hr-gate91/audit91.py`): arm unique among the 122
top-level arms of the match; 0 `return`/`break`/`continue`, 0 bare `e`
in the body, `id` 0 times, `args` 10 times; braces 15/15; no nested fns;
no `process::exit`; the 6 lines the scanner blanks are all `//`
comments, so no round-79 dedent hazard (no string-continuation lines);
body indent histogram {12: 26, 16: 13, 20: 10}, minimum 12. The
dispatcher arm sits exactly where the arm was (after the `cg_hb_flink`
dispatcher, before `hb_sha1`). Audit nuance, worth keeping: the first
audit run matched 2 arms because the string `transform` also appears in
the `cg_str_transform_builtins` dispatcher name (L16147, a different
set of names: replicate/trim/upper/lower/left/right/...); the audit was
narrowed to `is_builtin(id,"transform")` and then matched exactly one
arm — filter on the guard text, not on the builtin name alone.

Deviations from the rounds 82-90 shape (documented in the module
header):

- The body uses `id` ZERO times, so — like rounds 82-89 — the
  dispatcher takes NO `id` parameter at all (round-74/82 lesson: no
  `_id` rename, no warning). `args` keeps the exact bound type
  `&Vec<Expr>` (round-76 lesson).
- The body uses bare `e` ZERO times, so the dispatcher needs NO extra
  `e` parameter (round-77/79/80/84 lesson). There are no closures in
  the body at all (the `|` characters are `Ty::I64|Ty::F64`
  alternations inside `matches!` and the nested `match vt`).
- The dedent is the usual 8 spaces (12 -> 4): every body line starts
  with 12 spaces — NOT the 4-space dedent of rounds 84/89, where the
  body sat inside an extra `if` (round-89 lesson: verify the real indent
  level before fixing the dedent). Inverse check: 0 lines different.
- The arm has a guard, so no final `unreachable!` arm is needed — the
  match keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
  arm.

hbc.rs 29,884 -> 29,835 lines (51-line arm replaced by 1 dispatch line,
+1 `mod cg_transform;` line).

Assembler gate: sample of 92 programs (`~/workspace/hr-gate91/list91.txt`:
round-90 list of 76 + all 16 `transform` cluster programs —
`tests/transform-bb/programs/*.prg` (7), `tests/transform-bb/reject/*.prg`
(3), `tests/transform1/grid_*.prg` + `gaps.prg` (5),
`tests/fd1/builtins-probe/transform.prg`): 0 differences in
`--instrument` and in normal mode (73 with `.s` in each mode). Branch
coverage (before `.s`, `--instrument`): `call hbc_tr_apply` in 12 files
(3484 calls), `call hbc_tr_dims` 1628 calls, `call hbc_str_f64` in 9
transform-cluster files — the arm is well exercised in both modes, so
the round-67 worry does not bite here.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; the 1 `.out` diff — t1711 `--instrument` — is only
the embedded before/after path, round-34 lesson, verified normalizing
the path).

New note `docs/HBC-SPLIT-CG-TRANSFORM-2026-12-08.md`. Next candidate:
the `hb_sha1`/`hb_hmac_sha1` arm, verified in the current tree at
L15891-15910 (20 lines), with its own study — note it calls
`process::exit(1)` under `THREADS`, which moves verbatim with its own
`use std::process;` (round-75/90 precedent), and it uses `id` in the
body, so its dispatcher will take `id: &str` (round-90 lesson).

Verified: build OK 1m31s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; instrument manifest 1993/1993 (header
instrument true; 1993 rows audited, all pass=true;
gen/linux-full-instrument-r91/); normal 1992/1993 (header instrument
false; only FAIL tests/t230_registry_guard.prg, the expected
instrument-only guard). Label audit 0 collisions (533 templates, 1543
occurrences). Gate inputs and before binary in `~/workspace/hr-gate91/`
(hbc-before, sha 8c811a46…, hbc-before.rs, audit91.py, move91.py,
gate91.sh, bytecheck91.sh, list91.txt, run-manifest). Accumulated
unpushed patch: 10 modified files + 81 new notes + 66 new modules; real
figure hbc.rs 52,081 (HEAD) -> 29,835 lines. HEAD local still 45f6b8ca;
remote re-verified at the start and end: 3657916 (no change). No
rebase, commit or push; next push must rebase onto 3657916. README and
docs/BASELINE-2026-11-13.md intact. Round 92 started (`hb_sha1`/
`hb_hmac_sha1` arm of cg_expr_inner).
