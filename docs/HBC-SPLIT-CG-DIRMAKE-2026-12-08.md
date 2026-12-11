# HBC split: `dirmake` arm of `cg_expr_inner` (round 104, 2026-12-09)

The `dirmake` (`DIRMAKE(x)` / `DIRMAKE()`) `Expr::Call` arm of
`cg_expr_inner` WAS separable whole and moved to new
`src/cg_dirmake.rs` (139 lines) as dispatcher `handles(id)` +
`cg_dirmake_builtin(args, env, sigs, strs, out, target)`, body verbatim,
dedent 8. The arm (L15932-15958, 27 lines — the figure inherited from
round 103 was exact). The dispatcher sits exactly where the arm was
(after the `cg_inkey` dispatcher, before the `file` arm).

Audit (`~/workspace/hr-gate104/audit104.py`): unique among the 122 arms
of the match (filtered by the exact guard text
`is_builtin(id,"dirmake") => {`, round-91 lesson); 0 return/break/
continue, 0 `process::exit`, 0 closures, no nested fns; braces 17/17.
The `Dyn` branch was audited separately: 0 return / 0 `process::exit`.
The three `// cg_data_value owns...` comment lines (L15946-15948)
blank out under the stateful scanner, so they look like
string-continuation lines to a naive check; they are comments, moved
verbatim, and the arm has no multi-line string literal (the
`dm=format!(...)` template is one physical line), so no round-79 dedent
hazard. The match closes as the last statement (L16179, function
L16180) — moot here anyway, since the body has 0 returns. The body
uses `id` 0 times, so the dispatcher takes NO `id` parameter (rounds
82-89, 91, 93-103 pattern); `args` 2, `env` 5, `sigs` 5, `strs` 4,
`out` 14, `target` 7 — all used, no `_` prefix. `handles` keeps the
plain `is_builtin(id,"dirmake")` guard exactly. Free identifiers all
resolve via `super::` (`expr_ty`, `cg_value`, `cg_data_value`,
`fresh_lbl`, `dyn_expr_owned`, `cg_concat_drop`,
`cg_dyn_stack_release`, `cg_f64_load`; types `Ty`, `Target`, `Expr`,
`CgLocal`, `Sig`). Inverse check: 0 lines different; new module brace
balance 19/19 (blanked). The `use` joint test (round-103 lesson)
passed: the `use super::{...}` line sits on its own line.

Reachability (verified against the `type_expr` guard at L8037-8050
before writing this, round-102 lesson): `dirmake` admits zero or one
scalar argument of type Str|StrOwn|Dyn|I64|Bool|F64|Date; more than one
argument and static aggregates are rejected before codegen. The four
code paths are: empty args (mov $-2 Linux / $-3 Windows); Str|StrOwn
(`cg_value` + call `hbc_dirmake`, with a `hbc_freestr` release when the
value is a StrOwn temporary); Dyn (`cg_data_value` + tag checks against
2 and 4, fallthrough mov $-2); else — I64/Bool/Date via `cg_value`, F64
via `cg_f64_load` — (mov $-2).

Coverage verified on the before binary BEFORE the move (round-92
lesson), all in `~/workspace/hr-gate104/list104.txt` (174 programs):
`tests/dirmake-win/programs/basic.prg` (10x Str call, 1x Dyn call —
`DIRMAKE("nul"+Chr(0)+"tail")` — 1x empty, else `DIRMAKE(7)` and
`DIRMAKE(.t.)`), `paths.prg` (24x Str/StrOwn), `bytes-lengths.prg`
(17x StrOwn) and `dyn-try.prg` (6x Dyn, else `DIRMAKE(1.5)` F64 and
`DIRMAKE(Date())`), plus six probes in
`~/workspace/hr-gate104/probes/` — probe104-empty (`DIRMAKE()` ->
mov $-2), probe104-int (`DIRMAKE(7)` -> mov $-2), probe104-bool
(`DIRMAKE(.t.)` -> mov $-2), probe104-f64 (`DIRMAKE(1.5)` -> mov $-2),
probe104-dyn (local Dyn -> 1x call `hbc_dirmake`, 3x `.Ldirmake_str`,
1x mov $-2) and probe104-nil (`DIRMAKE(NIL)` -> Dyn branch: 1x call,
3x labels). Finding from the probes, not assumed: NIL literals type
as Dyn, so `DIRMAKE(NIL)` takes the Dyn branch (in basic.prg that is
the single `.Ldirmake_str1` call; in dyn-try.prg it is one of the 7
`hbc_dirmake` calls, 6 of which carry Dyn labels — the 7th is
`DIRMAKE(boom())`, whose inferred return is Str). All six probes rc 0
in both modes. The `matches!(target,Target::Windows)` branches
(mov $-3) are carried verbatim; the Linux gate cannot exercise them,
as in prior rounds — the Windows side is static-only in this VM.

Verified: build OK 1m28s release (rustc 1.100.1), 9 warnings; cargo
test --release 142/142; assembler gate (174 programs): 0 differences
in --instrument and in normal mode (135 with .s in each mode);
coverage markers re-verified identical in the after .s (dirmake calls,
`.Ldirmake_str` labels and `mov $-2` counts match before/after in both
modes); hello + t1711 byte-exact in both modes (.s/.err/.rc and
execution output identical; the 4 .out diffs are only the embedded
before/after path, round-34 lesson, verified normalizing); instrument
manifest 1993/1993 (header instrument true,
gen/linux-full-instrument-r104/, 1993 rows audited pass=true), normal
1992/1993 (header instrument false; only FAIL
tests/t230_registry_guard.prg, the expected instrument-only guard);
label audit 0 collisions (533 templates, 1543 occurrences). Remote
re-verified at the start (3657916) and at the end: it MOVED during the
round to d13f5f751db91307b0566af12627612758bded22 — noted, NOT rebased;
next push must rebase onto d13f5f7 (not 3657916).

Gate inputs and before binary in `~/workspace/hr-gate104/`
(hbc-before, sha b4e925a007ea09ba…, hbc-before.rs, audit104.py,
move104.py, gate104.sh, bytecheck104.sh, list104.txt, probes/,
cov-before/). No commit, no push, no rebase. Accumulated unpushed
patch: 10 modified files + 94 new notes + 79 new modules; real figure
hbc.rs 52,081 (HEAD) -> 29,751 lines. HEAD local still 45f6b8ca.
README and docs/BASELINE-2026-11-13.md intact. Incident: the runtime
restarted mid-build after the move; the move was verified intact and
the build re-run cleanly (1m28s, 9 warnings).

Next candidate (round 105): the `file` arm (now L15934-15964, 31
lines, guard `is_builtin(id,"file") || id=="hrfile_setdefault" ||
id=="hrfile_setpath"`). Its body uses `id` 3 times
(`setter=id!="file"` plus two `id=="hrfile_setpath"` tests), so the
dispatcher WILL take `id: &str` (rounds 90, 92, 100 pattern), and the
compound `||` guard must be preserved character by character. No
return/`process::exit` in the span (checked). Same three-branch shape
as dirmake (Str / Dyn / else, plus the setter tail), with `.Lfile_*`
labels in the Dyn branch — verify coverage of the setter and
non-setter Dyn paths before moving it.
