# HBC split: `file` arm of `cg_expr_inner` (round 105, 2026-12-09)

The `file` (`FILE(x)` / `hrfile_setdefault` / `hrfile_setpath`)
`Expr::Call` arm of `cg_expr_inner` WAS separable whole and moved to
new `src/cg_file.rs` (156 lines) as dispatcher `handles(id)` +
`cg_file_builtin(id, args, env, sigs, strs, out, target)`, body
verbatim, dedent 8. The arm (L15934-15964, 31 lines — the figure
inherited from round 104 was exact). The dispatcher sits exactly
where the arm was (after the `cg_dirmake` dispatcher, before the
`fread` arm).

Audit (`~/workspace/hr-gate105/audit105.py`): unique among the 122 arms
of the match, filtered by the exact COMPOUND guard text
`is_builtin(id,"file") || id=="hrfile_setdefault" ||
id=="hrfile_setpath" => {` (round-91 lesson: the same text also
appears in other functions — the `type_expr` guard at L8051, the
`apply_moves` guard at L13841 and the `expr_ty` guard at L17003 —
different functions, not this match); 0 return/break/continue,
0 `process::exit`, 0 closures in the body, no nested fns; braces
18/18. The two `||` matches in the whole span are the logical-OR
operators of the compound guard on the head line, not closures —
audited explicitly in the body only (round-103 caution). The `Dyn`
branch was audited separately: 0 return / 0 `process::exit`. The arm
has no multi-line string literal and no string-continuation lines, so
no round-79 dedent hazard. The match closes as the last statement
(L16154, function L16155) — moot here anyway, since the body has
0 returns. The body uses `id` THREE times (L15935
`let setter=id!="file"`, L15941 and L15954
`if id=="hrfile_setpath"{1}else{0}`), so the dispatcher DOES take
`id: &str` (rounds 90, 92, 100 pattern; all three uses are plain
comparisons, no clone, so `&str`, not `&String` as in round 75);
`args` 1, `env` 5, `sigs` 5, `strs` 4, `out` 21, `target` 4 — all used,
no `_` prefix. `handles` keeps the compound guard character by
character, with NO added parentheses (round-105 lesson: parenthesised
guards trip `unused_parens` in `if` position). Free identifiers all
resolve via `super::` (`expr_ty`, `cg_value`, `cg_data_value`,
`fresh_lbl`, `cg_dyn_stack_release`, `cg_f64_load`, `is_builtin`;
types `Ty`, `Target`, `Expr`, `CgLocal`, `Sig`). Inverse check:
0 lines different; new module brace balance 20/20 (blanked). The
`use` joint test (round-103 lesson) passed: the `use super::{...}`
line sits on its own line.

Reachability (verified against the `type_expr` guard at L8051-8057
before writing this, round-102 lesson): `file` / `hrfile_setdefault`
/ `hrfile_setpath` admit exactly one scalar argument of type
Str|StrOwn|Dyn|I64|Bool|F64|Date; more than one argument and static
aggregates are rejected before codegen. `file` returns Ty::Bool, the
setters Ty::Dyn. The code paths are: Str|StrOwn (`cg_value` + call
`hrfile_app_exists`, or `hrfile_app_set` with edi 0 for default / 1
for path, with a `hbc_freestr` release when the value is a StrOwn
temporary); Dyn (`cg_data_value` + tag checks against 1 for NIL, 4
and 2 for strings, `.Lfile_*` labels; setters jump to `.Lfile_set`
with esi/edx zeroed for NIL); else — I64/Bool/Date via `cg_value`,
F64 via `cg_f64_load` — (xor eax, then mov $1 for setters). There are
no Windows branches in this arm, so no round-104 Windows-verbatim
caveat applies.

Coverage verified on the before binary BEFORE the move (round-92
lesson), all in `~/workspace/hr-gate105/list105.txt` (186 programs):
`tests/file-compat/file_basic.prg` (27x `hrfile_app_exists`, 2x
`hrfile_app_set`, Dyn via `File(NIL)`, else via `File(1)` /
`File(.T.)`), `file_glob.prg` (37x exists, else via `File(1.5)` /
`File(Date())`), `file_memory.prg` (Dyn setter 4x `.Lfile_notnil` /
`.Lfile_set`), `file_owned.prg` (StrOwn temp 28x `hbc_freestr`, Dyn
str/int/bool/float/nil, setter StrOwn, setter Dyn str/int/nil),
`file_paths.prg` (10x set, Str setters) and `file_boundary.prg`
(StrOwn temp 32x freestr), plus five probes in
`~/workspace/hr-gate105/probes/` for the one path no fixture covers
(setter + else branch): probe105-set-int (`set default to (7)` ->
xor + mov $1), probe105-set-f64 (`set path to (1.5)` -> movsd + xor
+ mov $1), probe105-set-bool (`set default to (.T.)`),
probe105-set-date (`set default to (Date())`) and probe105-set-nil
(`set default to (NIL)` -> Dyn setter; literal NIL types as Dyn,
round-104 lesson: 1x set, 2x `.Lfile_notnil` / `.Lfile_set`). All five
probes rc 0 in both modes.

Verified: build OK 1m32s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; assembler gate (186 programs): 0 differences
in --instrument and in normal mode (144 with .s in each mode); hello +
t1711 byte-exact in both modes (.s/.err/.rc and execution output
identical; the 4 .out diffs are only the embedded before/after path,
round-34 lesson, verified normalizing); instrument manifest 1993/1993
(header instrument true, gen/linux-full-instrument-r105/, 1993 rows
audited pass=true), normal 1992/1993 (header instrument false; only
FAIL tests/t230_registry_guard.prg, the expected instrument-only
guard); label audit 0 collisions (533 templates, 1543 occurrences).
Remote re-verified at the start and at the end: d13f5f7
(d13f5f751db91307b0566af12627612758bded22), UNCHANGED during the round
— noted, NOT rebased; next push must rebase onto d13f5f7.

Gate inputs and before binary in `~/workspace/hr-gate105/`
(hbc-before, sha f7ca267f…, hbc-before.rs, audit105.py, move105.py,
gate105.sh, bytecheck105.sh, list105.txt, probes/, cov-before/).
No commit, no push, no rebase. Accumulated unpushed patch: 10 modified
files + 95 new notes + 80 new modules; real figure hbc.rs 52,081
(HEAD) -> 29,722 lines. HEAD local still 45f6b8ca. README and
docs/BASELINE-2026-11-13.md intact.

Next candidate (round 106): the `fread` arm (now L15936-15942,
7 lines, guard `is_builtin(id,"fread")`). Its body uses `id` 0 times,
so the dispatcher will take NO `id` (rounds 82-89, 91, 93-104
pattern); it contains `unreachable!("checked")` and `.expect("checked")`
on the ByRef lookup, both moving verbatim. Audit first whether the
`args[2]` `Expr::Int` guard and the `expr_ty==Ty::Dyn` call cover
every path, and verify coverage of the Dyn / non-Dyn branches before
moving it.
