# HBC-SPLIT-CG-STR-HBNTOS-2026-12-09

Round 128 (2026-12-09): the generic `str` / `hb_ntos` arm of `cg_expr_inner`
moved to `src/cg_str_hbntos.rs` (165 lines, measured) as dispatcher
`handles` + `cg_str_hbntos_builtin`, same shape as rounds 54-127.

## The arm

Old lines 15740-15766 pre-move (27 lines, 2 names -- the figure
inherited from the round-127 note was exact):

```rust
Expr::Call(id,args) if is_builtin(id,"str") || is_builtin(id,"hb_ntos") => {
    cg_expr(&args[0],env,sigs,strs,out,target);
    // ains piece 1b step (c): Dyn cell -> integer via the verified
    // tag-0 guard (both runtimes; other tags raise the clean
    // registered type error). `str` never sees Dyn (its checker
    // still requires I64); the conditional is inert for it.
    if expr_ty(&args[0],env,sigs)==Ty::Dyn { out.push_str("    call hbc_dyn_to_i64\n"); }
    if is_builtin(id,"hb_ntos") {
        out.push_str("    mov %rax, %rdi\n    call hbc_str_int_plain\n");
    } else {
        out.push_str("    mov %rax, %rdi\n");
        if args.len()==2 {
            out.push_str("    sub $16, %rsp\n    mov %rdi, (%rsp)\n");
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rsi\n    mov (%rsp), %rdi\n    add $16, %rsp\n");
        } else {
            // BI1: the default width of Str(n) depends on the value's origin ...
            out.push_str(&str_origin_asm(&args[0]));
        }
        out.push_str("    call hbc_str_int_field\n");
    }
}
```

`str` renders the integer field (`hbc_str_int_field`, width from
`str_origin_asm`, optional explicit width in `args[1]`); `hb_ntos`
renders the plain decimal image (`hbc_str_int_plain`).

BI1 (default width of `Str(n)`, comment in the arm): a literal keeps
its written width (max(10, digits+1)), an arithmetic result gets 10
when -999999999 <= n <= 9999999999 and 20 otherwise (oracle
tests/bi1), a variable/call has an unknown origin: loud stop outside
+-999999999 (where every origin gives width 10). `str_origin_asm`
emits `xor %esi, %esi` (literal / literal-origin), `mov $-2, %rsi`
(Bin) or the `lea 999999999(%rdi), %r9` loud-stop check (other).

## Audit

`~/workspace/hr-gate128/audit128.py`, before touching anything:

- Single contiguous arm among the 74 top-level `Call` arms of
  `cg_expr_inner`; the only arm whose guard mentions `"str"` or
  `"hb_ntos"`.
- 0 `return` / 0 `break` / 0 `continue` (word-boundary regex on
  comment-stripped text, round-119 lesson); 0 closures; braces 6/6.
- The guard inspects ONLY `id`, so `handles` is the plain
  one-parameter form `handles(id: &str) -> bool` (round-115
  precedent). The BODY uses `id` 1 time (the
  `is_builtin(id, "hb_ntos")` branch choice), so the dispatcher DOES
  take `id` (round-121 precedent).
- The body uses `args` 5, `env` 3, `sigs` 3, `strs` 2, `out` 9 and
  `target` 2 times -- every parameter is used, so NONE carries the
  `_` prefix. `args` keeps `&Vec<Expr>`. Bare `e` 0 times, so no
  extra `e` parameter.
- Free identifiers only via `super::`: `cg_expr` (hbc.rs L15104
  post-splice), `str_origin_asm` (L19145), `expr_ty` (L16504),
  `is_builtin` (re-exported at hbc.rs L136), `Ty`.
- The `cg_expr_inner` match closes as the last statement of the
  function (fn ends L15916 post-splice) -- moot here, 0 returns.
- Order: the four sibling dispatchers before this arm all have
  guards disjoint from it by type -- `cg_str_dyn` (str + Dyn),
  `cg_str_f64` (str + `str_needs_f64`), `cg_hb_ntos_f64` (hb_ntos +
  F64), `cg_ntos_dyn` (hb_ntos + Dyn) -- so a Dyn or F64 `str` /
  `hb_ntos` still hits them first and a statically typed integer
  still falls through to this generic arm. The dispatch arm sits
  exactly where the arm was (after the `cg_hb_cstr` dispatcher,
  before the `cg_substr` dispatcher); `mod cg_str_hbntos;` after
  `mod cg_hb_cstr;`.
- Verbatim: **0 lines different** (inverse check in `move128.py`,
  BEFORE writing `hbc.rs` -- round-122 lesson). One subtlety the
  inverse check had to handle: the body contains a multi-line
  string literal (L15746-15747) whose continuation line `"); }`
  carries NO leading spaces, so dedent strips 8 spaces only from
  lines that start with them, and the reconstruction re-indents
  only the lines that were dedented.
- `hbc.rs`: 29,537 -> **29,512 lines** (-25 net: 27-line arm ->
  one-liner + `mod` line; the `mod` line is at line 89, before
  `cg_expr_inner`, so the net -25 is +1 mod, -26 arm).

## Reachability

Verified against the checker before writing (round-102 lesson):
`type_expr` L7731 (post-splice) admits `str` with 1-3 args (arg 0
I64|F64, or Dyn for `str` -- `check_str_num_args` L16017, which
also sets the STR_DYN flag; width/dec must be I64) and L7740 admits
`hb_ntos` with exactly 1 arg of type I64|F64|Dyn; `expr_ty` returns
`Ty::StrOwn` for both. The arm is exercised whenever the first
argument types I64, in BOTH gate modes, with no target gate on this
path.

## The inert Dyn conditional (documented honestly)

The inner conditional

```rust
if expr_ty(&args[0],env,sigs)==Ty::Dyn { out.push_str("    call hbc_dyn_to_i64\n"); }
```

is INERT in practice. A first argument that types Dyn is always
grabbed first by the earlier dispatchers (`cg_str_dyn` for `str`,
`cg_ntos_dyn` for `hb_ntos`), and a Dyn EXPRESSION argument types
I64, not Dyn: `hb_ntos(n + 1)` with `PRIVATE n` goes through this
generic arm with `hrmacro_lookup` + `hbc_dyn_to_i64` +
`hbc_str_int_plain`, where the `hbc_dyn_to_i64` is the Bin's own
operand conversion, not this conditional (round-127 lesson). The
checker comment at L7743-7748 still describes the conversion as
the tag-0 guard for a Dyn argument; the conditional stays verbatim
as defensive code.

## Coverage

PASS in both modes, before and after (`covcheck128.py`,
`FAILURES: 0`; `cov-after/` byte-identical to `cov-before/`,
including the `.run` files). 11 new probes in
`~/workspace/hr-gate128/probes/`:

| probe | result | markers |
|---|---|---|
| `Str(42)` | `"        42"` | 1 `hbc_str_int_field` |
| `LOCAL n := 42`, `Str(n)` | `"        42"` | 1 field |
| `Str(n, 5)` | `"   42"` | 1 field (2-arg path) |
| `Str(1 + 2)` | `"         3"` | 1 field (folded to `Int(3)` by round-15 numeric folding: literal-origin path) |
| `Str(n + 1)`, `LOCAL n := 41` | `"        42"` | 1 field + `mov $-2, %rsi` (Bin origin) |
| `Str(Len("abcd"))` | `"         4"` | 1 field + `lea 999999999(%rdi), %r9` (unknown-origin loud-stop check) |
| `hb_ntos(42)` | `"42"` | 1 `hbc_str_int_plain` |
| `hb_ntos(n)` | `"42"` | 1 plain |
| `hb_ntos(n + 1)`, `PRIVATE n := 40` | `"41"` | 1 plain + 1 `hbc_dyn_to_i64` (Bin conversion) + 1 `hrmacro_lookup` |
| `LOCAL f := 1.5`, `Str(f)` | `"         1.5"` | ZERO field/plain, f64 arm |
| `Str(PRIVATE n)` (Dyn-arm control) | `"        42"` | 5 `.Lsdyn` label defs, 0 dyn_to_i64 -- hits `cg_str_dyn` (round 124), NOT this arm |

Plus 4 negative compile controls rejected with the named error
(`hb_ntos(n, 2)`, `hb_ntos("hi")`, `Str(n, 1, 2, 3)`,
`` `str` argument 1 must be an integer or a float in this
increment `` for `Str("hi")`).

Plus 6 fixtures (counts measured on the before binary, not
assumed):

- `tests/dyn-dyn-plus/context/c2-hbntos.prg`: `hb_ntos((a+b))`
  with Dyn locals -- the Bin converts both operands (2
  `dyn_to_i64`) and types I64, so the single site is this generic
  arm (plain=1, 0 trim, 0 `.Lnt*`).
- `tests/round-bb/programs/round_probes_owned.prg`: 3 F64 hb_ntos
  sites only (trim=3, str_f64=6); 0 generic markers.
- `tests/round-bb/programs/round_probes_fixes.prg`: field=4 from
  hb_CStr int paths (`cg_hb_cstr` emits `str_int_field`), plain=2
  from the 2 Dyn hb_ntos sites' int branches (lnt=6 = 2 sites x 3
  labels); no generic site.
- `tests/val-bb/programs/val_spec_adapted.prg`: plain=3 = 2
  generic int hb_ntos + 1 Dyn-branch int call; trim=15 = 14 F64 +
  1 Dyn; lsdyn=15 labels from Dyn str sites; field=7 mixed (Dyn
  str int paths + generic str sites). Runs rc 1 by design: after
  50 passing cases it reaches the documented "Limit: Val() of a
  number with an integer part above 2^53", line 383.
- `tests/str-decimals/strfmt.prg`: field=2 = the 2 generic int
  2-arg Str sites (round 125: `Str(-7, 1)` and
  `Str(hb_memcheck(), 3)`); str_f64=86.
- `tests/str-concat-assign/programs/accumulate.prg`: field=1, one
  generic str site.

Marker note (rounds 108/110/114/118/123 lesson):
`hbc_str_int_field` is ALSO emitted by `cg_str_dyn` (Dyn str int
path) and by `cg_hb_cstr` (hb_CStr int path), and
`hbc_str_int_plain` is ALSO the int branch of `cg_ntos_dyn`, so
neither call pins this arm on its own -- they pin it only in
programs with no Dyn str/hb_ntos sites and no hb_CStr sites, which
is the case for all probes here except the strdyn control (a Dyn
site by design).

## Assembler gate

**493/493 PASS in both modes** (`~/workspace/hr-gate128/list128.txt`,
4 workers): 30 first `pos2` + the 449 `.prg` mentioning `Str(` or
`hb_ntos(` + fixtures + 11 probes + t1523/t1534/t1711. `.s` byte
for byte, rc and stderr identical (417 `.s` per side in
`--instrument`, 418 in normal; the rest are expected compile
rejections). The one extra `.s` in normal mode is
`tests/threads/programs/ts01_str_dyn.prg` -- a thread program
rejected under `--instrument` (round-67 lesson), so it only
compiles in normal mode. The atokens program's `.s` is identical
both sides, 24,269,993 bytes. Before binary `c9c52300…` (post-round
127), after binary `80b792e9…`.

## Verification

- Build OK 1m29s, rustc 1.100.1, **9 warnings**, 0 errors
  (`build128.log`; the log was captured on a re-run after
  `cargo clean -p hbc` and replays the same 9 warnings -- the
  binary sha is identical, `80b792e9…`, so the gate results stand).
  The post-splice line numbers in the module header were corrected
  BEFORE reporting (round-124 lesson) and the binary rebuilt with
  identical sha.
- `cargo test --release`: **142/142** (`cargotest128.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-127) (`audit128.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after path (round-34 lesson), verified
  normalizing (`.s`/`.err`/`.rc` and execution output identical).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows, all `pass=true`,
  `gen/linux-full-instrument-r128/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; 1993 data rows counted (round-115
  lesson); only FAIL `tests/t230_registry_guard.prg`, the known
  instrument-only guard; the runner exits 1 for that single
  expected failure (`gen/linux-full-normal-r128/`).
- Hello, t1523, t1534, t1711 `pass=true` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Incidents

- The first normal-mode gate run was killed midway by a runtime
  restart: `gate-normal.log` was empty and only the atokens
  program was missing (492 of 493 programs had completed on both
  binaries). The tree was verified intact (`hbc.rs` 29,512, after
  binary still `80b792e9…`) and only the missing atokens runs were
  completed manually with the gate script's exact invocation,
  followed by the gate script's exact comparison loop over
  `list128.txt`: 493 programs, 418 with `.s`, 0 differences. The
  gate script itself was NOT re-run (it deletes both output
  directories at start).
- While completing atokens, a `cmd1 && cmd2 & cmd3 & wait` shell
  line backgrounded the whole `&&` chain including the variable
  assignments, so the second background subshell never ran and the
  after-binary atokens outputs were missing entirely (the before
  run had completed, rc 0, 24,269,993-byte `.s`). Lesson: never
  mix `&&` chains with `&` backgrounding in one line; run each
  background job as its own plain command with absolute paths.
  The after atokens run was then executed alone (5m00s, rc 0,
  24,269,993-byte `.s`, identical to before's).

## Next candidate

The `errorlevel` arm (L15747 post-splice), then `descend`
(L15760) and `hbc_main_arg` (L15809). Each with its own study, no
forcing.
