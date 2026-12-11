# HBC split: `hb_sha1`/`hb_hmac_sha1` arm of `cg_expr_inner` — round 92 (2026-12-09)

The `hb_sha1`/`hb_hmac_sha1` arm of `cg_expr_inner` WAS separable whole
and moved to new `src/cg_hb_sha1.rs` (111 lines) as dispatcher
`handles(id)` + `cg_hb_sha1_builtin(id, args, env, sigs, strs, out,
target)`, body verbatim. The arm (L15891-15910, 20 lines — the figure
inherited from round 91 was exact this time, unlike `hb_cstr` 34≠61
and `padr` 24≠73).

Audit (`~/workspace/hr-gate92/audit92.py`): arm unique among the 122
top-level arms of the match (filtered by the exact guard text
`is_builtin(id,"hb_sha1")`, round-91 lesson — the name also appears in
the `type_expr` guard at L7960, the `apply_moves` guard at L13822 and
the `expr_ty` guard at L17068, other functions, not this match); 0
`return`/`break`/`continue`, 0 bare `e` in the body, `id` 1 time
(L15893, an `is_builtin` read, never cloned), `args` 3 times; braces
11/11; no nested fns; `process::exit` 1 time; the only closures are
`|v|` (the `THREADS` check) and the `||` of the guard itself, neither
shadows `e`; 0 lines the scanner blanks, so no round-79 dedent hazard
(no string-continuation lines); body indent histogram {12: 14, 16: 4},
minimum 12. The dispatcher arm sits exactly where the arm was (after
the `cg_transform` dispatcher, before `hrbase_wait`). The match DOES
close as the last statement of the function (match L16238, fn L16239,
per audit92.py) — the round-88 correction to the round-87 note,
re-confirmed here; a `return` in a moved body would have been
equivalent after all, but this body has 0 returns either way.

Deviations from the rounds 82-91 shape (documented in the module
header):

- The body uses `id` ONCE (L15893, a read — never cloned into a
  `String`), so — like round 90, unlike rounds 82-89, where the body
  used `id` zero times — the dispatcher DOES take `id: &str`: `&str`
  suffices (round-81 lesson; no E0308). `args` keeps the exact bound
  type `&Vec<Expr>` (round-76 lesson).
- The body uses bare `e` ZERO times, so the dispatcher needs NO extra
  `e` parameter (round-77/79/80/84 lesson).
- The body calls `process::exit(1)` under `THREADS` (L15892) — moved
  verbatim with identical effect, and this module has its own `use
  std::process;` (round-75 precedent: hbc.rs imports it privately at
  L132, so a child module cannot rely on `super::process`;
  `cg_hb_flink.rs` does exactly this, round 90). `THREADS` resolves
  via `super::THREADS` (cg_valtype.rs precedent).
- The dedent is the usual 8 spaces (12 -> 4): every body line starts
  with 12 spaces — NOT the 4-space dedent of rounds 84/89, where the
  body sat inside an extra `if` (round-89 lesson: verify the real indent
  level before fixing the dedent). Inverse check: 0 lines different.
- The arm has a guard, so no final `unreachable!` arm is needed — the
  match keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
  arm.

hbc.rs 29,835 -> 29,817 lines (20-line arm replaced by 1 dispatch line,
+1 `mod cg_hb_sha1;` line).

Assembler gate: sample of 94 programs (`~/workspace/hr-gate92/list92.txt`:
round-91 list of 92 + the 2 `hb_sha1` cluster programs
`tests/sha1-linux/snapshot.prg`, `tests/sha1-linux/unwind.prg`): 0
differences in `--instrument` and in normal mode (75 with `.s` in each
mode). Branch coverage (before `.s`, `--instrument`): `call
hbc_hmac_sha1_digest` in both cluster files (1 in snapshot, 3 in
unwind), `call hbc_sha1_hex` in both (1 + 3) — but `call
hbc_sha1_digest` in NEITHER: the cluster only calls `hb_HMAC_SHA1`,
never 1-arg `hb_SHA1`, so the `nstr==1` branch was unexercised (the
`hbc_sha1_digest` hits in the cluster `.s` are only the runtime's own
`.globl` definition, not calls — the round-89 lesson applied: check
branch coverage before accepting the gate). A probe
(`~/workspace/hr-gate92/probe_sha1.prg`: `hb_SHA1(s)`,
`hb_SHA1(s,.T.)`, `hb_SHA1(s,.F.)`, `hb_HMAC_SHA1(s,k)`,
`hb_HMAC_SHA1(s,k,.T.)`, `hb_HMAC_SHA1(s,k,.F.)`) was compiled and run
before/after in both modes: 0 differences in `.s`/`.err`/`.rc` and in
run output (the `.out` diffs are only the embedded before/after path,
round-34 lesson, verified normalizing the path); branch hits in the
before `.s` (`--instrument`): `hbc_sha1_digest` 3x,
`hbc_hmac_sha1_digest` 3x, `hbc_sha1_hex` 6x — all branches exercised.
Run output verified against Python hashlib/hmac: sha1("abc") =
a9993e364706816aba3e25717850c26c9cd0d89d, hmac-sha1(key,abc) =
4fd0b215276ef12f2b3e4c8ecac2811498b656fc.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; bytecheck92.sh exits 1 only for the `.out` diffs,
which are the embedded before/after path, round-34 lesson, verified
normalizing the path — same as rounds 86-88).

New note `docs/HBC-SPLIT-CG-HB-SHA1-2026-12-08.md`. Next candidate:
the `hrbase_wait` arm, verified in the current tree at L15893-15899
(7 lines), with its own study — note it also calls `process::exit(1)`
under `THREADS` (moves verbatim with its own `use std::process;`,
rounds 75/90 precedent), and its body appears NOT to use `id` (the
`id=="hrbase_wait"` is only the guard), so its dispatcher would take
NO `id` parameter (rounds 82-89 shape) — to be confirmed by its own
audit.

Verified: build OK 1m32s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; instrument manifest 1993/1993 (header
instrument true; 1993 rows audited, all pass=true;
gen/linux-full-instrument-r92/); normal 1992/1993 (header instrument
false; only FAIL tests/t230_registry_guard.prg, the expected
instrument-only guard). Label audit 0 collisions (533 templates, 1543
occurrences). Gate inputs and before binary in `~/workspace/hr-gate92/`
(hbc-before, sha a50ffc2d…, hbc-before.rs, audit92.py, move92.py,
gate92.sh, bytecheck92.sh, list92.txt, probe_sha1.prg, probe/,
run-manifest). Accumulated unpushed patch: 10 modified files + 82 new
notes + 67 new modules; real figure hbc.rs 52,081 (HEAD) -> 29,817
lines. HEAD local still 45f6b8ca; remote re-verified at the start and
end: 3657916 (no change). No rebase, commit or push; next push must
rebase onto 3657916. README and docs/BASELINE-2026-11-13.md intact.
Round 93 started (`hrbase_wait` arm of cg_expr_inner).
