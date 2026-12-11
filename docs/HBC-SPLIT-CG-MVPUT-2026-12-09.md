# HBC-SPLIT-CG-MVPUT-2026-12-09

Round 117 (2026-12-09): the `__mvput` arm of `cg_expr_inner` was
separable whole and moved to new `src/cg_mvput.rs` (105 lines) as
dispatcher `handles` + `cg_mvput_builtin`, same shape as rounds
54-116. Single arm in `cg_expr_inner` placed exactly where
`__mvput` was. `hbc.rs` 29,669 -> 29,655 lines.

## The arm

Old `hbc.rs` lines 15964-15979 (16 lines, 1 arm, 1 name -- the
figure inherited from the round-116 note was exact): MACRO-N3L, put
the value into the memvar named by a runtime string. The name and
the value are materialized as Dyn cells on the stack (`cg_data_value`
twice), the name tag must be 4 (string) or the `.Lmxpbad` branch
releases both cells and raises a clean argument error, and the value
is stored with `hrmacro_put`; the result in `%eax` is tested against
the `.Lmxpfail` branch, which calls `hbc_val_arg_error`.

## Separability audit (audit117.py, before touching anything)

- Single contiguous arm, match order preserved; `"__mvput"` hits
  exactly one top-level guard of `cg_expr_inner` (checked
  programmatically over the 83 top-level arms). The other `__mvput`
  mentions in `hbc.rs` (L3595 the generator, L7365 `type_expr`,
  L13919 `apply_moves`, L16877 `expr_ty`) are in other functions,
  not this match. No other dispatcher's `handles` mentions the name
  (checked over every `src/*.rs`; the hits in `cg_memvar_read.rs`
  are comments pointing at this round).
- 0 `return` / `break` / `continue`, 0 closures, braces 7/7.
- `id` 0 times in the body -> dispatcher WITHOUT `id`, `handles`
  in the plain one-parameter form `handles(id: &str) -> bool`
  (round-115 precedent). All other parameters used, no `_` prefix;
  `args` keeps `&Vec<Expr>`.
- Free vars only via `super::` (`cg_data_value`,
  `cg_dyn_stack_release`, `cg_memvar_context`, `fresh_lbl`).
- Verbatim: 0 lines different (inverse check in move117.py, before
  writing anything).

## Coverage (before binary, before the move, both modes: PASS)

`covcheck117.py`, `~/workspace/hr-gate117/cov-before/`:
`&("name") := value` is produced only by the macro-lvalue parser
(`hbc.rs` ~L3595, MACRO-N3L). 4 new probes in
`~/workspace/hr-gate117/probes/` -- success (`&("x1") := 42`
prints 42), Dyn name (`&(d) := 7` with `d := "x1"` prints 7),
bad Dyn name (untyped param holding 42 -> runtime "Argument
error", rc 1, the `.Lmxpbad` path), unknown name
(`&("nosuchvar123") := 42` runs rc 0 printing 0) -- plus the 7
`tests/macro-n3l/ok/` fixtures, all compiling with `call
hrmacro_put` and the `.Lmxpbad`/`.Lmxpfail`/`.Lmxpend` labels in
the `.s`. Coverage re-verified identical on the after binary: PASS
(`cov-after/` byte-identical to `cov-before/`, including the `.run`
files).

Corrections against the `.s`: the emitted code has TWO `call
hrmacro_put` sites in the success probe -- the first is the
`PRIVATE x1 := 0` declaration, the second is the moved arm (with
the `.Lmxpbad2`/`.Lmxpfail2`/`.Lmxpend2` labels); the classifier
counts label definitions, not raw call sites. The first badname
probe (`LOCAL d := 42; &(d) := 1`) was rejected at compile time
("macro lvalue name must be a string") because a local `:= 42`
types `I64`, not `Dyn`; the probe was rewritten with an untyped
procedure parameter, which IS Dyn, and then the runtime `.Lmxpbad`
path fired as intended.

Nuance, documented honestly: `hrmacro_put`
(`runtime/hrmacro.c:731`) returns `void` and aborts fatally via
`raise_status` on failure, so the `%eax` test and the `.Lmxpfail`
branch after the call are defensive -- the labels are emitted
(present in the `.s`) but the branch is unreachable in practice,
because a failing put never returns. The `.Lmxpbad` branch (name
tag != 4) IS reachable and is exercised by the badname probe.

## Assembler gate: PASS, 55/55 in both modes

`~/workspace/hr-gate117/gate117.sh` (4 workers, inputs/outputs in
the persistent workspace): 30 first `pos2` + 7 macro-n3l fixtures
+ macro/macro-m1/macro-n1/macro-n3c/macro-n3i/macro-n3v/macro-string
tests + memvar-read fixtures + t1523/t1534/t1711. `.s` byte for
byte, rc and stderr identical (52 `.s` per side; the other 3 are
expected compile rejections; `*.stdout` excluded as in round 34).
Before binary `2fdee4bd...` (post-round-116, `~/workspace/hr-before-r117/hbc`).

## Verification (rustc 1.100.1)

- Build OK 3m15s, **9 warnings**, 0 errors (`build117.log`).
- `cargo test --release`: **142/142** (`cargotest117.log`).
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes; the 4 `.out` diffs
  are only the embedded before/after path, round-34 lesson,
  verified normalizing) (`bytecheck117.log`).
- Label audit: **0 collisions** (533 templates, 1546 occurrences,
  same as rounds 107-116) (`audit117.log`).
- Instrument manifest **1993/1993** (header `instrument true`,
  `gen/linux-full-instrument-r117/`); rows counted: `results.tsv`
  has 1998 lines = 5 header + **1993 data rows**, all `pass=true`
  (round-115 lesson: count the rows before affirming the figure).
- Normal manifest **1992/1993** (`--normal`, header `instrument
  false` verified, `gen/linux-full-normal-r117/`); rows counted:
  1998 lines = 5 header + **1993 data rows**; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard. The runner exits 1 for that single expected failure.
- hello, t1523, t1534, t1711 `pass=true` in both manifests.
- Remote verified at the start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 118)

The `__mvexist` arm, L15966-15971 (6 lines, verified on the lines
spliced by move117.py): temp/StrOwn shape over `args[0]` with
`cg_value`; the body seems to use `id` 0 times (dispatcher
without id -- verify, do not assume) and needs temp vs non-temp
coverage in both modes. After it comes the `&` (macro eval) arm,
MACRO-N1, a bigger study.
