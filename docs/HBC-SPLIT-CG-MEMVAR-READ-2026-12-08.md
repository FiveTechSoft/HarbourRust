# HBC split: `INTERNAL_MEMVAR_READ` arm of `cg_expr_inner` (round 116, 2026-12-09)

The `INTERNAL_MEMVAR_READ` `Expr::Call` arm of `cg_expr_inner` moved whole
from `src/hbc.rs` to new `src/cg_memvar_read.rs` (95 lines), body verbatim,
dedent 8. The dispatcher sits exactly where the arm stood (after the
`cg_strtran_space_builtins` dispatcher, before the `__mvput` arm);
`mod cg_memvar_read;` after `mod cg_strtran_space_builtins;`.

## The arm

Single arm L15962-15966 (5 lines), confirmed by
`~/workspace/hr-gate116/audit116.py` — the figure inherited from the
round-115 note was exact. Guard, verbatim:

```rust
Expr::Call(id,args) if id==INTERNAL_MEMVAR_READ=>{
```

Body: the literal name from `args[0]` (`Expr::Str`, else
`unreachable!("internal literal name")`) is registered in `strs`, the
memvar context is emitted with `cg_memvar_context(out)`, and the name is
looked up at runtime with `hrmacro_lookup` (`lea .Lstr{ix}(%rip), %rsi`,
`mov $len, %edx`, `call hrmacro_lookup`).

## Separability audit (audit116.py, before touching anything)

- Unique among the 122 top-level arms of the `cg_expr_inner` match,
  filtered by the exact guard text (round-91 lesson). The guard is a plain
  `==` against the `INTERNAL_MEMVAR_READ` const (`"\0memvar_read"`,
  builtin_names.rs:32), so it cannot match any other builtin. The other
  `INTERNAL_MEMVAR_READ` mentions in hbc.rs (L7375 type_expr, L13777
  apply_moves, L16879 expr_ty) are in other functions, not this match, and
  the re-export at L123 is just the `pub(crate) use` line. No other
  dispatcher's `handles` mentions the name (checked programmatically over
  every src/*.rs).
- 0 `return` / 0 `break` / 0 `continue`; brace balance 2/2; no nested fns;
  no `process::exit`; ZERO closures in the body. The audit flags 0
  string-continuation lines: the single `push_str` string line has its own
  trailing newline (round-60 lesson); the audit's blanked-text
  `hrmacro_lookup` "MISSING" marker lives inside that string literal,
  which the stateful scanner blanks — the raw span line L15965 confirms it
  is present (round-115 lesson).
- Body uses `id` ZERO times (only the guard does), so — like rounds 82-89,
  91, 93-99, 101-104, 106-107 and 109-115 — the dispatcher takes NO `id`
  parameter. The guard inspects ONLY `id`, so `handles` is the plain
  one-parameter form: `handles(id: &str) -> bool` (round-115 precedent).
- Body uses `args` 1, `strs` 2 and `out` 2 times, and `env` / `sigs` /
  `target` ZERO times — so the dispatcher takes ONLY `(args, strs, out)`,
  every parameter used, NONE carries the `_` prefix. `args` keeps the exact
  bound type `&Vec<Expr>` (round-76 lesson). Bare `e` ZERO times, so no
  extra `e` parameter (round-77/79/80/84 lesson).
- Body indent histogram {12: 3}: the 3 body lines all start with 12 spaces,
  so the dedent strips the usual 8 spaces per line (12 -> 4, the
  function-body level). The inverse check in move116.py proves 0 lines
  different.
- The match DOES close as the last statement of the function (match closes
  L16075, fn L16076, per audit116.py) — moot here anyway, since the body
  has 0 returns. The name `cg_memvar_read` has no double underscore, so no
  round-98 `non_snake_case` hazard.
- The arm has a guard, so no final `unreachable!` arm is needed — the match
  keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm.

## Reachability

Verified against the parser before writing this (round-102 lesson): the arm
is produced only by `factor_primary_ident` (factor_primary.rs:108-114) for
the explicit MEMVAR-read syntax `m->name` / `memvar->name`
(case-insensitive `m`/`memvar`, then `->` and a literal identifier;
`check_global_ident` on the name; requires ordinary Linux native, else a
named compile error; sets MACRO_CONTEXT). `type_expr` at hbc.rs L7375
returns `Ok(Ty::Dyn)` for it; `expr_ty` at L16879 likewise. The sibling
`Expr::Var` arm at L15680 emits the same `hrmacro_lookup` call for a
plain-name read of an off==0 memvar slot — a DIFFERENT arm, not moved here,
and the coverage check distinguishes the two by the `m->` syntax in the
source, not by the symbol alone (round-108/110/114 lesson).

## Coverage (before binary, before the move, both modes)

`~/workspace/hr-gate116/cov-before/`, covcheck116.py, all rc 0 in both
modes. 3 new probes in `~/workspace/hr-gate116/probes/` (one `m->` site
each, link+run, expected stdout):

- str: `m->greeting` over a PUBLIC string -> `hola`
- case: `M->GrEeTiNg` (mixed case) -> `hola`
- num: `memvar->total` over a PUBLIC number -> `42 N`

Plus the 6 `tests/memvar-read/` fixtures (scalars 5 lookups = 5 `m->`
sites, scope 2=2, ownership 2=2) and the 3 `limit-*` fixtures, which are
rejected identically in both modes with named errors (`limit-indexed`:
trailing tokens; `limit-store`: statement not in the subset;
`limit-dynamic`: explicit MEMVAR read requires a literal identifier).

Correction against the `.s` (round-108/110/114 lesson):
`tests/memvar/context-macro/fixtures/mixed.prg` has 1 `m->` site but 2
`call hrmacro_lookup` sites. Both lookups are 1-char names (.Lstr116,
.Lstr120): the second is a plain read of the PRIVATE `v`
(`Str(v)`, binding.int) through the sibling `Expr::Var` off==0 arm, not
the moved arm. The classifier carries that as an expected-lookups override
(mixed.prg: 2). Coverage re-verified identical on the after binary: PASS
(cov-after.log, FAILURES: 0).

## Assembler gate: PASS, 43/43 in both modes

Sample (`~/workspace/hr-gate116/list116.txt`, 4 workers): 30 first `pos2`
+ the 6 `.prg` in `tests/` mentioning `m->` / `memvar->` as a word + the
memvar-read fixtures + 3 probes + t1523/t1534/t1711. `.s` byte-for-byte, rc
and stderr identical (40 `.s` per side; the other 3 are expected compile
rejections; `*.stdout` excluded as in round 34). Before binary
`6cc259df…` (post-round-115, `~/workspace/hr-before-r116/hbc`), after
`2fdee4bd…`. `atokens_spec_adapted.prg` is not in this sample, so the gate
took ~7 s per mode.

## Bytecheck: PASS (modulo the round-34 path artifact)

hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; hello 50 bytes; t1711 `1.75 0.25 1.5`). The 4 `.out`
diffs are only the embedded before/after output path
(`...before.s` vs `...after.s` in the compiler's stdout line), verified
identical after normalizing that path — the round-34 lesson, same as
round 114.

## Verification (rustc 1.100.1)

- Build OK 3m14s release, 9 warnings, 0 errors (build116.log);
  `cargo test --release` **142/142** (cargotest116.log).
- `tools/audit_labels.py`: **0 collisions** (533 templates, 1546
  occurrences, unchanged vs rounds 107-115).
- Instrument manifest **1993/1993** (header `instrument true`,
  `gen/linux-full-instrument-r116/`), row-audited: 1993 data rows, 1993
  pass, 0 fail; hello, t1523, t1534, t1711 `exact channels`.
- Normal manifest **1992/1993** (`--normal`, header `instrument false`
  verified, `gen/linux-full-normal-r116/`), row-audited: 1993 data rows,
  1992 pass, 1 fail — only `tests/t230_registry_guard.prg`, the expected
  instrument-only guard.
- Remote verified at the start and end: `920a742`, no changes; no rebase
  or merge. No commit, no push. README and `docs/BASELINE-2026-11-13.md`
  intact.

## Incidents

- The first normal-manifest run was killed mid-way by a service restart:
  `gen/linux-full-normal-r116/results.tsv` had only 581 data rows when
  checked. The tree was verified intact (hbc.rs 29,669 lines, after binary
  still `2fdee4bd…`), the partial record was deleted, and the manifest was
  re-run from scratch (3m44s): 1992/1993, row-audited. Round-115 lesson:
  count the rows in results.tsv (1993) before affirming the figure — a
  truncated record must never be reported as a result.
- The first list builder parsed `tests/manifest.txt` splitting on tabs and
  found 0 `pos2` rows; the manifest is space-separated (kind in column 1,
  path in column 2). Corrected; the 30 first `pos2` rows are in the sample.

## Next candidate (round 117)

The next inline arm after the splice is L15964-15979 (verified in the
spliced lines by move116.py — not a pre-splice estimate):
`Expr::Call(id,args) if id=="__mvput"=>{` (16 lines, MACRO-N3L: put the
value into the memvar named by a runtime string) — the NEXT candidate
(round 117); audit its separability (return/break/continue, closures, id
uses, branch coverage) before moving it.
