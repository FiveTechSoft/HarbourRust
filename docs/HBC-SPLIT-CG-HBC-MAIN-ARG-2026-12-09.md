# HBC-SPLIT-CG-HBC-MAIN-ARG — round 131 (2026-12-09)

The `hbc_main_arg` arm of `cg_expr_inner` was separable whole and moved
to new `src/cg_hbc_main_arg.rs` (137 lines, measured) as dispatcher
`handles` + `cg_hbc_main_arg_builtin`, same shape as rounds 54–130.
Single arm in `cg_expr_inner` placed exactly where it was (after the
`cg_hbc_set_datefmt` dispatcher, before the inline `hbc_quit` arm);
`mod cg_hbc_main_arg;` after `mod cg_hbc_set_datefmt;`.
`hbc.rs`: 29,479 → 29,476 lines (-3 net: 5-line arm → one-liner + mod line).

The arm (old lines 15776–15780, 5 lines, 1 arm, 1 name — the figure
inherited from the round-130 note was exact): the index comes from a
literal first argument, or 0 for anything else; the runtime call
returns an owned copy of argv[i] (tag 4) or NIL (tag 1) past the last
one.

## Audit

`~/workspace/hr-gate131/audit131.py`, before touching anything: single
contiguous arm among the 74 top-level `Call` arms; 0 return/break/
continue, 0 closures, braces 3/3; `id` 0 times in the body → dispatcher
WITHOUT `id`, and the guard inspects ONLY `id`, so `handles` is the
plain one-parameter form `handles(id: &str) -> bool` (round-115
precedent); the body uses `args` 1 and `out` 1 times, `env`/`sigs`/
`strs`/`target` 0 times, bare `e` 0 times — so the dispatcher takes
only (`args`, `out`), the smallest dispatcher signature of the
round-54–131 runs (round-116 precedent: `cg_memvar_read` took
`args`/`strs`/`out`); `args` keeps `&Vec<Expr>`. Verbatim: 0 lines
different (inverse check in `move131.py`, BEFORE writing `hbc.rs` —
round-122 lesson). No CODE mention of `"hbc_main_arg"` in any
`src/cg_*.rs` dispatcher. The other `hbc_main_arg` mentions in
`hbc.rs` are in other functions (checker admission L8022,
`main_params_as_nil_locals` L10993, `apply_moves` L13865, `expr_ty`
L16712) or in comments / the runtime epilogue (`.data` L23546, argv
recording L23593) — none of them is a `handles`. `cg_expr_inner`
ends L15880 post-splice; the match closes as the last statement of
the function (moot here, 0 returns).

This is the LAST inline `Call` arm of `cg_expr_inner` in the forward
march of rounds 120–131: every remaining `Call` arm in the match is
either a dispatcher one-liner or an inline one/two-liner (`date`,
`hb_milliseconds`, `seconds`, `time`, `altd`/`ctinit`/`ctexit`,
`hbc_blocknil`, `hbc_quit`), plus the `@dynchain`/`@dynchain_d` arm
(L15608, a different shape) and the non-`Call` tail arms.

## Coverage: PASS, in both modes, before and after

`covcheck131.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, excluding the linked `.bin`/`.exe` files per the
round-129 lesson): 7 probes in `~/workspace/hr-gate131/probes/` — main
with 2 params run with 2 args (`? a, ? b` → "hello" "world", indices
[1,2]), the same program with no args (→ NIL NIL), main with 3 params
run with 1 arg (→ "only" NIL NIL, indices [1,2,3]) and with 4 args
(the 4th is not visible through the params), non-Int first argument
(`procedure main(a)` + `LOCAL n := 2`, `? hbc_main_arg(n)` → "PROG",
indices [1,0] — argv[0] is overridden to "PROG" in the runner so the
value is deterministic), no-params main (zero markers) and implicit
main (zero markers) — plus a direct user call `hbc_main_arg(1)` /
`hbc_main_arg(2)` (indices [1,2] in the `.s`; see the pre-existing
finding below) — plus the fixtures
`tests/main-params/programs/main_params_nil.prg` (3 sites, output
byte-exact vs `expected/main_params_nil.linux.out`) and
`main_params_assign.prg` (2 sites, vs
`expected/main_params_assign.linux.out`),
`tests/main-args/main_args.prg` (6 sites, indices 1–6; PCount 3 with
3 args, 0 with none, 7 with 7 args) and
`tests/main-arg-empty/basic.prg` (2 sites, run with one empty arg →
"C .T. U .T.") and `tests/exit-hooks/rebase-main-argv.prg` (2 sites).

Runs use hbc direct build with argv[0] overridden to "PROG"
(`subprocess.run(..., executable=exe)`), so `hbc_main_arg(0)` is
deterministic. `?` prints "\n" + the value; strings print unpadded,
numbers in a field of 10, NIL as "NIL", no trailing newline.

Marker note (rounds 108/110/114/118/123 lesson): the marker is the
PAIR `mov $N, %edi` immediately followed by `call hbc_main_arg` — a
plain `call hbc_main_arg` count is WRONG because it also matches
`call hbc_main_argcount` (the PCount call): `main_args.prg` has 6
main_arg sites + 1 argcount, and a plain `grep -c` reads 7.

## Pre-existing findings, NOT regressions, NOT in the moved arm

(1) A direct user call `hbc_main_arg(n)` compiles to `.s` (the arm
emits the call) but does NOT link: the `MAIN_ARG_LINUX` helper is only
emitted when `MAIN_ARGS_USED` is set (main params at L10992, or
`PCount()` in main at L28094), so the `.s` has no `hbc_main_arg:`
definition and both hbc's own assembler ("símbolo no definido:
hbc_main_arg") and gcc ("undefined reference to `hbc_main_arg`")
fail. The checker admits the call (`type_expr` L8022 returns
`Ok(Ty::Dyn)`), so the compiler accepts a program it cannot link.
Pinned by `covcheck131.py` (link-failure assertion) on both binaries;
fixing the emission gate is a separate change.

(2) A program that calls `main()` itself panics the compiler (rc 101,
"panicked at src/hbc.rs:16765:34: checked" on the before binary,
16762:34 on the after binary — the line shifts by the splice):
`expr_ty` looks `main` up in `sigs` and panics on `None`, even though
`main_params_as_nil_locals` explicitly keeps main's parameters real
"when the program itself calls main". Pre-existing; NOT in the moved
arm; fixing the lookup is a separate change. (Not in the gate list:
the panic message embeds the `hbc.rs` line number, which shifts by
the splice, so stderr differs by design.)

## Assembler gate: PASS, 48/48 in both modes

`~/workspace/hr-gate131/list131.txt`: 30 first `pos2` + the 9
main-args/main-params/main-arg-empty/exit-hooks fixtures + 6 probes +
t1523/t1534/t1711. `.s` byte for byte, rc and stderr identical (46
`.s` per side in each mode; the other 2 are the expected compile
rejections `tests/main-arg-empty/limit-byref.prg` and
`limit-computed.prg`). Before binary `e987028f…` (post-round-130,
`~/workspace/hr-gate131/hbc-before`), after binary `9fa1d0cc…`.

Incident: the gate script copied from round 130 still defaulted to
`list130.txt`; fixed to `list131.txt` before running (the `sed`
that renamed the gate directory did not touch the list name).

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate131/`)

- Build OK in 1m40s, **9 warnings** (`build131.log`); `cargo test
  --release`: **142/142** (`cargotest131.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107–130)
  (`audit131-labels.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after `.s` path, round-34 lesson, verified by
  direct diff (`bytecheck131.log`).
- Manifest `--instrument`: **1993/1993**, header `instrument true`,
  row-audited (1998 lines = 5 header + 1993 data rows, all
  `pass=true`, `gen/linux-full-instrument-r131/`).
- Manifest normal (`--normal`, header `instrument false` verified):
  **1992/1993**; 1998 lines = 5 + 1993 rows, last index 2023; only
  FAIL `tests/t230_registry_guard.prg`, the known instrument-only
  guard; the runner exits 1 for that single expected failure
  (`gen/linux-full-normal-r131/`).
- Hello, t1523, t1534, t1711 `pass=true` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no rebase
  or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

Post-splice line numbers in the note and the module were corrected
BEFORE reporting (round-124 lesson): fn end L15880, type_expr L8022,
expr_ty L16712, call site L10993, apply_moves L13865, comment L10976,
MAIN_ARGS_USED set L10992, PCount L28094, `.data` L23546, argv
recording L23593 — all verified against the tree. The module was
rebuilt after the comment-only corrections with identical sha
(`9fa1d0cc…`), so the gate results still stand.

## State

On `45f6b8ca`, uncommitted: **10 modified files + 121 new notes +
106 new modules** (237 entries in `git status`; `git diff --stat`
is alignment noise — the real figure is `hbc.rs` 52,081 (HEAD) →
29,476). Remote still `920a742`; the next push must rebase onto
`920a742`.

## Next candidate

The `hbc_quit` arm (L15778 post-splice), the inline arm immediately
after the splice. After it, the remaining inline one-liners:
`date` (L15747), `hb_milliseconds` (L15751), `seconds` (L15754),
`time` (L15757), `altd`/`ctinit`/`ctexit` (L15771),
`hbc_blocknil` (L15774) — plus the `@dynchain`/`@dynchain_d` arm
(L15608, a bigger study) and the non-`Call` tail arms. Each with its
own study, no forcing.
