# HBC-SPLIT-CG-FCREATE-FOPEN-2026-12-08 (round 108)

The `fcreate`/`fopen` arm of `cg_expr_inner` WAS separable whole and moved
to new `src/cg_fcreate_fopen.rs` (157 lines) as dispatcher `handles(id)` +
`cg_fcreate_fopen_builtin(id, args, env, sigs, strs, out, target)`, body
verbatim, dedent 8. The arm (L15940-15947, 8 lines — the figure inherited
from round 107 was exact). The dispatcher sits exactly where the arm was
(after the `cg_dispbox` dispatcher, before the `fwrite` arm).

Audit (`~/workspace/hr-gate108/audit108.py`): unique among the 122 arms
(filtered by the exact compound guard text
`is_builtin(id,"fcreate") || is_builtin(id,"fopen") => {`); 0
return/break/continue; braces 4/4 (blanked); no `process::exit`; 0
closures in the body (the single `||` the whole-span scan reports is the
guard's logical OR, round-105 lesson); no nested fns; no
string-continuation lines. The body uses `id` exactly once (L15944:
`if is_builtin(id,"fcreate"){578}else{0}`), so the dispatcher DOES take
`id: &str` (rounds 90/92/100/105 pattern); `args` 1, `env` 2, `sigs` 2,
`strs` 1, `out` 5, `target` 1 — all used, no `_` prefix; `e` 0 times. The
compound guard is preserved character by character, no added parentheses
(round-54 lesson). The `hbc_fileio_open` template is the ONLY mention of
itself in all of `src/*.rs` — no collision possible. The match closes
L16118 as the last statement of `cg_expr_inner` (fn L16119) — moot, 0
returns.

Reachability, verified against the `type_expr` guard at L6249-6263 before
writing this (round-102 lesson): admitted only on ordinary Linux native
(`CURDIR_LINUX_NATIVE`, set from the target only — NOT from
`--instrument`, so the arm is exercised in BOTH gate modes), exactly 1
argument of type `Str` or `StrOwn`; `expr_ty` (L16973) returns `Ty::I64`
for both.

Coverage verified on the before binary BEFORE the move
(`~/workspace/hr-gate108/cov-before/`, `covcheck108.py`, all rc 0 in both
modes, sites classified positionally by the preceding `mov $578, %edx` vs
`mov $0, %edx` and by the `hbc_freestr` right after the
`mov %rax, 8(%rsp)` store) — no new probe needed:
- `fcreate` (`mov $578`) vs `fopen` (`mov $0`): both, in several fixtures.
- `temp` true (StrOwn non-`Var` arg → `hbc_freestr` after the open):
  `FCreate(Lower("OWN.DAT"))` in `tests/fileio-linux/programs/ownership.prg`,
  `FCreate(Replicate("a",4097))` in `bounds.prg`.
- `temp` false: string literals (`basic.prg`, `paths.prg`), a `Var`
  holding a `StrOwn` (`FCreate(s)` in `paths.prg`), and a user function
  returning `Ty::Str` (`FCreate(PathName(c))` in `effects.prg` — `PathName`
  is a user fn returning a literal; the first covcheck expectation for it
  was wrong and was corrected against the emitted `.s`, not assumed).
- `tests/memoread/binary.prg` contributes 1 `FOpen`; its second
  `hbc_fileio_open` site is another arm (`mov $2048,%edx` +
  `mov %rax,%r12`) and is excluded as OTHER-ARM by the positional check.
The `tests/fileio-linux/reject/` cases fail in `type_expr` before codegen,
so the arm never runs for them and they are not gate rows.

Incident: none. `/tmp` was cleaned before the gate (old weights dirs
`ws22-iso`/`ws22-r16` + `run-manifest106/107`, 256M → 508M free).

Next candidate (round 109): the `fwrite` arm (now L15942-15951, 10 lines,
single `is_builtin(id,"fwrite")` guard); its body uses `id` 0 times, so
the dispatcher will take NO `id`; it has a Dyn handle branch
(`hbc_dyn_to_i64`) and the same `temp`/`hbc_freestr` shape on `args[1]`.

Verified: build OK 1m55s release (rustc 1.100.1), 9 warnings; cargo test
--release 142/142; assembler gate (206 programs, round-107 list + 6
fileio-linux programs + tests/memoread/binary.prg): 0 differences in
--instrument and in normal mode (162 with `.s` in each mode); coverage
markers identical before/after in both modes (re-checked positionally
after the move via the gate itself); hello + t1711 byte-exact in both
modes (`.s`/`.err`/`.rc` and execution output identical; hello 50 bytes;
the 4 `.out` diffs are only the embedded before/after path, round-34
lesson, verified normalizing); instrument manifest 1993/1993 (header
instrument true, `gen/linux-full-instrument-r108/`, 1993 rows audited
`pass=true`), normal 1992/1993 (header instrument false; only FAIL
`tests/t230_registry_guard.prg`, the expected instrument-only guard);
label audit 0 collisions (533 templates, 1546 occurrences — unchanged
vs round 107); remote `dace2f71` unchanged during the round (verified at
the start and end); no rebase or merge. No commit, no push. Gate inputs
and before binary in `~/workspace/hr-gate108/` (`hbc-before`, sha
`eada9595…`, `hbc-before.rs`, `audit108.py`, `move108.py`, `gate108.sh`,
`bytecheck108.sh`, `list108.txt`, `cov108.sh`, `covcheck108.py`,
`cov-before/`). Accumulated unpushed patch: 10 modified files + 98 new
notes + 83 new modules; real figure hbc.rs 52,081 (HEAD) -> 29,709 lines.
HEAD local still 45f6b8ca; next push must rebase onto `dace2f71`. README
and `docs/BASELINE-2026-11-13.md` intact.
