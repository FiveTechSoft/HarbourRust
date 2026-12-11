# HBC split: `ctod` cluster of `cg_expr_inner` — round 89 (2026-12-09)

The `ctod` cluster of `cg_expr_inner` WAS separable whole and moved to
new `src/cg_ctod.rs` (108 lines) as dispatcher `handles(id)` (guard
`is_builtin` inside) + `cg_ctod_builtin(args, env, sigs, strs, out,
target)`, bodies verbatim. The cluster: Dyn arm L15885-15893 (9 lines)
plus plain arm L15894-15900 (7 lines), 16 lines total — the figures
inherited from round 88 were exact this time, unlike `hb_cstr` 34≠61
and `padr` 24≠73.

Audit (`~/workspace/hr-gate89/audit89.py`): the two arms are the only
`ctod` arms among the 123 arms of the match, and they are contiguous;
0 `return`/`break`/`continue`, 0 uses of `id` or `e` in either body,
`args` 1 (Dyn) + 3 (plain); braces 4/4; no closures or nested fns; the
1 line the scanner blanks is a `//` comment. Both bodies are flat (every
line at indent 12), so the dedent strips 4 spaces per line (12 -> 8,
inside the `if`/`else` branches — not the usual 8, because the
Dyn-first `if` adds one nesting level). No `id` parameter in the
dispatcher (bodies do not use it; rounds 82-88 lesson) and no extra `e`
parameter; `args`: `&Vec<Expr>` exact. Inverse check: 0 lines different
(both bodies). The single dispatch arm sits exactly where the Dyn arm
stood (after the `cg_hb_jsondecode` dispatcher, before the `hb_flink`
arm). `hbc.rs` 29,925 -> 29,911 lines.

Shape note (round-84 `substr` precedent): two arms with different
guards, so the dispatcher keeps the Dyn-first order internally —
`handles(id)` is just `is_builtin(id, "ctod")` and the body opens with
`if args.len()==1 && expr_ty(&args[0],env,sigs)==Ty::Dyn` (the Dyn
guard text verbatim, minus the `is_builtin` part already in `handles`),
Dyn body in the `if` branch, plain body in the `else` branch. The plain
arm's `args[0]` indexing behaves exactly as before (in the original
match the plain arm also indexed `args[0]` with no length check). Both
arms have guards, so no final `unreachable!` arm is needed — the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm.

Re-confirmed in this tree: the `cg_expr_inner` match DOES close as the
last statement of the function (match closes L16328, fn L16329, per
audit89.py) — the round-88 correction to the round-87 note; a `return`
in a moved body would have been equivalent after all; these bodies have
0 returns either way.

Assembler gate: sample of 66 programs (`~/workspace/hr-gate89/list89.txt`:
18 ctod/date-cluster + 48 general non-AFill, incl. t1523/t1534/t1711):
0 differences in `--instrument` and in normal mode (51 with `.s` in
each mode; the 15 without are expected compile rejections, rc 1 on
both sides). Branches exercised (before `.s`, `--instrument`): Dyn
branch in `tests/ctod-dyn/ctod_dyn.prg` (2 `call hbc_ctod`, 6
`.Ldctod` labels incl. `.Ldctod_limit`); plain branch in
`ctod_order_epoch.prg` (216 ctod calls), t1656 (16), t1657 (10),
t1659 (22) and the date-* programs; both neg rows
(`neg_masked_error`, `t1664_ctod_nonstring_neg`) reject rc 1 on both
sides. Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
execution output identical; the 1 `.out` diff is only the embedded
before/after path, round-34 lesson — verified with diff normalizing
the path). Incident: the first gate run used a list that had lost the
18 cluster lines (heredoc printed to stdout instead of into the file
— the `cat` had no `> list89.txt` redirect), so it proved nothing
about the moved arm; caught by the branch-coverage check (0
`hbc_ctod` hits in the before `.s`), list fixed, gate re-run with the
full 66. New note `docs/HBC-SPLIT-CG-CTOD-2026-12-08.md`. Next
candidate: the `hb_flink`/`hb_flinksym`/`hb_flinkread`/`hb_memowrit`/
`hb_dircreate`/`ferror` arm (verified in the current tree at
L15887-15915, 29 lines — verify again in round 90 before citing it);
heads-up: it calls `process::exit(1)` under `THREADS` (L15888), which
moves verbatim with identical effect.

Verified: build OK 1m32s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; instrument manifest 1993/1993 (header
instrument true; 0 false rows; `gen/linux-full-instrument-r89/`),
normal 1992/1993 (header instrument false; only FAIL
`tests/t230_registry_guard.prg`, the expected instrument-only guard).
The 7 ctod rows of the manifest pass. Label audit 0 collisions
(533 templates, 1543 occurrences). Gate inputs and before binary in
`~/workspace/hr-gate89/` (hbc-before, sha 45602da6…, hbc-before.rs,
audit89.py, move89.py, gate89.sh, bytecheck89.sh, list89.txt,
cluster89.txt, run-manifest). Accumulated unpushed patch: 10 modified
files + 79 new notes + 64 new modules; real figure hbc.rs 52,081
(HEAD) -> 29,911 lines. HEAD local still 45f6b8ca; remote re-verified
at the start and end of the round: 3657916 (no change). No rebase, no
commit, no push; next push must rebase onto 3657916. README and
docs/BASELINE-2026-11-13.md intact. Round 90 started (`hb_flink`
cluster of `cg_expr_inner`).
