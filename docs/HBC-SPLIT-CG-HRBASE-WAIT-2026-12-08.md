# HBC split: `hrbase_wait` arm of `cg_expr_inner` — round 93 (2026-12-09)

The `hrbase_wait` (bare `WAIT`, with or without a prompt string) arm of
`cg_expr_inner` WAS separable whole and moved to new
`src/cg_hrbase_wait.rs` (90 lines) as dispatcher `handles(id)` +
`cg_hrbase_wait_builtin(args, _env, _sigs, strs, out, _target)`, body
verbatim. The arm (L15893-15899, 7 lines — the figure inherited from
round 92 was exact this time, unlike `hb_cstr` 34≠61 and `padr` 24≠73).

Audit (`~/workspace/hr-gate93/audit93.py`): arm unique among the 122
top-level arms of the match (filtered by the exact guard text
`id=="hrbase_wait"`, round-91 lesson — the name also appears in the
parser guards at L1252-1253, the `type_expr` guard at L7969, the
`apply_moves` guard at L13824 and the `expr_ty` guard at L17051, other
functions, not this match); 0 `return`/`break`/`continue`, 0 bare `e`
in the body, `id` 0 times in the body (only the guard), `args` 1 time,
`env`/`sigs`/`target` 0 times, `strs` 2 times, `out` 2 times; braces
4/4; no nested fns; `process::exit` 1 time; the only closure is `|v|`
(the `THREADS` check), which does not shadow `e`; 0 lines the scanner
blanks, so no round-79 dedent hazard (no string-continuation lines);
body indent histogram {12: 3, 16: 2}, minimum 12. The dispatcher arm
sits exactly where the arm was (after the `cg_hb_sha1` dispatcher,
before `hbc_set_decimals`). The match DOES close as the last statement
of the function (match L16220, fn L16221, per audit93.py) — the
round-88 correction to the round-87 note, re-confirmed here; a `return`
in a moved body would have been equivalent after all, but this body has
0 returns either way.

Deviations from the rounds 82-92 shape (documented in the module
header):

- The body uses `id` ZERO times (only the guard does), so — like rounds
  82-89 and 91, unlike rounds 90/92 — the dispatcher takes NO `id`
  parameter, and `handles` is the plain `==` of the original guard (not
  `is_builtin`: the guard was a plain equality, and the semantics must
  stay byte-identical). `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson).
- The body uses `env`, `sigs` and `target` ZERO times (it only touches
  `args`, `strs`, `out`), so — first time for these three params — they
  are underscore-prefixed (`_env`, `_sigs`, `_target`) to keep the
  uniform dispatcher signature without raising the warning count
  (round-74 lesson: the `_id` precedent in `cg_cell_inc.rs` /
  `cg_valtype.rs`). The build stays at 9 warnings.
- The body uses bare `e` ZERO times, so the dispatcher needs NO extra
  `e` parameter (round-77/79/80/84 lesson). The only closure is `|v|`.
- The body calls `process::exit(1)` under `THREADS` — moved verbatim
  with identical effect, and this module has its own `use std::process;`
  (round-75 precedent: hbc.rs imports it privately at L132, so a child
  module cannot rely on `super::process`; `cg_hb_flink.rs` and
  `cg_hb_sha1.rs` do exactly this, rounds 90/92). `THREADS` resolves
  via `super::THREADS` (cg_valtype.rs precedent).
- The dedent is the usual 8 spaces (12 -> 4, 16 -> 8): every body line
  starts with 12 or 16 spaces — NOT the 4-space dedent of rounds 84/89,
  where the body sat inside an extra `if` (round-89 lesson: verify the
  real indent level before fixing the dedent). Inverse check: 0 lines
  different.
- The arm has a guard, so no final `unreachable!` arm is needed — the
  match keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
  arm.

hbc.rs 29,817 -> 29,812 lines (7-line arm replaced by 1 dispatch line,
+1 `mod cg_hrbase_wait;` line).

Assembler gate: sample of 96 programs (`~/workspace/hr-gate93/list93.txt`:
round-92 list of 94 + the 2 `hrbase_wait` cluster programs
`tests/base2/programs/wait.prg` (bare `WAIT`) and
`tests/pty1/ok/p_wait.prg` (`WAIT "tecla"`)): 0 differences in
`--instrument` and in normal mode (77 with `.s` in each mode). Branch
coverage (before `.s`, both modes): `call hbc_base_wait` 1x in
`wait.prg`, `call hbc_base_wait_prompt` 1x in `p_wait.prg` (plus its
`.Lstr` prompt) — BOTH branches of the arm exercised by the cluster
itself, so no probe program was needed (unlike round 92, where the
cluster only exercised the HMAC branch and `probe_sha1.prg` had to be
added; the round-92 lesson applied: check coverage before accepting
the gate). No other program in the sample emits a wait call.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; bytecheck93.sh exits 1 only for the `.out` diffs,
which are the embedded before/after path, round-34 lesson, verified
normalizing the path — same as rounds 86-88, 92).

New note `docs/HBC-SPLIT-CG-HRBASE-WAIT-2026-12-08.md`. Next candidate:
the `hbc_set_decimals` arm, verified in the current tree at L15895-15898
(4 lines), with its own study — it reads `args[0]` as an `Expr::Int`
and emits a single `movq`; its body appears NOT to use `id` (only the
guard), `env`, `sigs` or `target`, so its dispatcher would likely take
NO `id` parameter and underscore-prefix the unused ones — to be
confirmed by its own audit.

Verified: build OK 1m30s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; instrument manifest 1993/1993 (header
instrument true; 1993 rows audited, all pass=true;
gen/linux-full-instrument-r93/); normal 1992/1993 (header instrument
false; only FAIL tests/t230_registry_guard.prg, the expected
instrument-only guard). Label audit 0 collisions (533 templates, 1543
occurrences). Gate inputs and before binary in `~/workspace/hr-gate93/`
(hbc-before, sha 5bd346cc…, hbc-before.rs, audit93.py, move93.py,
gate93.sh, bytecheck93.sh, list93.txt). Accumulated unpushed patch: 10
modified files + 83 new notes + 68 new modules; real figure hbc.rs
52,081 (HEAD) -> 29,812 lines. HEAD local still 45f6b8ca; remote
re-verified at the start and end: 3657916 (no change). No rebase,
commit or push; next push must rebase onto 3657916. README and
docs/BASELINE-2026-11-13.md intact. Round 94 started
(`hbc_set_decimals` arm of cg_expr_inner).
