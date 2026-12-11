# HBC split: `hb_jsondecode` arm of `cg_expr_inner` — round 88 (2026-12-09)

The `hb_jsondecode` arm of `cg_expr_inner` WAS separable whole and moved
to new `src/cg_hb_jsondecode.rs` (86 lines) as dispatcher `handles(id)`
(guard `is_builtin` inside) + `cg_hb_jsondecode_builtin(args, env, sigs,
strs, out, target)`, body verbatim. The arm (L15883-15893, 11 lines — the
figure inherited from round 87 was exact this time, unlike `hb_cstr`
34≠61 and `padr` 24≠73).

Audit (`~/workspace/hr-gate88/audit88.py`): unique among the 123 arms of
the match; 0 `return`/`break`/`continue`, 0 uses of `id` or `e` in the
body, 3 of `args`; braces 2/2; no closures or nested fns; the 2 lines the
scanner blanks are `//` comments. Documented nuance: body indent is
12 on 8 lines and 16 on 1 (inside the `if own_s` block), so the dedent
strips 8 from every line and the 16-space line lands at 8 — correct
inside its block. No `id` parameter in the dispatcher (body does not use
it; rounds 82-87 lesson) and no extra `e` parameter; `args`:
`&Vec<Expr>` exact. Inverse check: 0 lines different. The dispatcher
arm sits exactly where the arm was (after the `cg_hb_jsonencode`
dispatcher, before `ctod`). `hbc.rs` 29,934 -> 29,925 lines.

Correction to the round-87 note: the `cg_expr_inner` match DOES close as
the last statement of the function (match closes L16337, fn L16338, per
audit88.py), not L16387/L16454 — so a `return` in a moved body would
have been equivalent after all; this body has 0 returns either way.

Assembler gate: sample of 57 programs (`~/workspace/hr-gate88/list88.txt`:
8 jsondecode-cluster + jsonencode_bb + hello + t1523/t1534/t1711 + 45
general non-AFill): 0 differences in `--instrument` and in normal mode
(42 with `.s` in each mode). Branches exercised: `call hbc_json_decode`
in 8 `.s` of the cluster in instrument mode (30 calls; jsondecode_bb
alone has 10), and all 8 also contain the `own_s` release path
(`hbc_freestr` after the call). Hello + t1711 byte-exact in both modes
(`.s`/`.err`/`.rc` and execution output identical; the 1 `.out` diff is
only the embedded before/after path, round-34 lesson — verified with
diff normalizing the path). New note
`docs/HBC-SPLIT-CG-HB-JSONDECODE-2026-12-08.md`. Next candidate: `ctod`
(Dyn arm, now L15885-15893, 9 lines; then the plain `ctod` arm,
L15894-15900, 7 lines) — each with its own study.

Verified: build OK 1m32s release (rustc 1.100.1), 9 warnings; cargo test
--release 142/142; instrument manifest 1993/1993 (header instrument
true; 1993 rows audited, all pass=true; `gen/linux-full-instrument-r88/`),
normal 1992/1993 (header instrument false; only FAIL
`tests/t230_registry_guard.prg`, the expected instrument-only guard).
The 8 json rows of the manifest pass. Label audit 0 collisions
(533 templates, 1543 occurrences). Gate inputs and before binary in
`~/workspace/hr-gate88/` (hbc-before, sha 816859ed…, hbc-before.rs,
audit88.py, move88.py, gate88.sh, bytecheck88.sh, list88.txt, manifest
logs, run-manifest). Accumulated unpushed patch: 10 modified files +
78 new notes + 63 new modules; real figure hbc.rs 52,081 (HEAD) ->
29,925 lines. HEAD local still 45f6b8ca; remote re-verified at the start
and end of the round: 3657916 (no change). No rebase, no commit, no
push; next push must rebase onto 3657916. README and
docs/BASELINE-2026-11-13.md intact. Round 89 started (`ctod` arms of
`cg_expr_inner`).
