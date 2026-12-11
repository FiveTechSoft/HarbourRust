# HBC-SPLIT-METHOD-BODY-2026-12-08

Round 46 of the incremental `src/hbc.rs` split (2026-12-08). The METHOD/FUNCTION
body branch of `parse()` was the other large cluster left after the class
clusters (rounds 42-44) and the scan cluster (round 45).

## What moved

Two things, both verbatim, into a new module `src/method_body.rs` (55 lines):

1. `parse_method_body(lines, &mut i, mname, params, cname, &mut methods)
   -> Result<(), String>` — the whole body of a
   `METHOD Name(params) CLASS CName` implementation after the header parse
   (method_header.rs, round 43) and the unknown-class check: clear
   PARSE_MEMVARS, build the `Func` (`{cname}__{mname}`), `parse_stmts` up to
   the closing `return`, append the return statement, push the `MethodDef`,
   advance `i` past the return line. The `parse()` call site is now one line.
2. `closing_ret(rt: &[Tok], rn: usize) -> Result<Stmt, String>` — the
   closing-`return` match (bare `return` / `return NIL` -> `Ret(None)`,
   anything else -> `parse_ret_expr`), which appeared verbatim at three sites
   in `parse()`: the METHOD body, the implicit-main body, and the FUNCTION
   body's `explicit_return` arm. It is now extracted once and shared by all
   three, keeping the three bodies in agreement. The METHOD body uses it
   internally.

`src/hbc.rs`: 49,893 -> **49,873 lines** (-20). No other file changed.

## Separability audit (before touching anything)

The METHOD body branch's only shared state with the rest of `parse()` is
`lines` (read-only), `i` (cursor, advanced past the closing return line),
`methods` (the finished `MethodDef` is pushed) and the values
`mname`/`params`/`cname` — all passed as parameters, so no struct or
signature change was needed. The PARSE_MEMVARS thread-local stays in `hbc.rs`
(`parse()` clears it for every body) and is accessed via `super::`, same
pattern as SCOPES in class_body.rs (round 44) and AMP_STRINGS in
factor_primary.rs (round 34). `parse_stmts` and `parse_ret_expr` resolve via
`super::`; `Func`, `MethodDef`, `Stmt` and `Tok` are imported from `super::`.

Deliberately NOT moved with it:

- The unknown-class check (reads `parse()`'s `classes` before the call).
- The FUNCTION body branch. Its header parsing shares the
  `variadic`/`init`/`exit_hook` locals, and its closing logic adds the
  boundary rule (next `function`/`static` header, BREAK-tail) and the
  `check_init` inner function for INIT/EXIT procedures — a separate, larger
  study. Only its closing-return match is shared via `closing_ret`.
- The implicit-main body itself (only its closing-return match is shared via
  the helper).

## Assembler-identity gate: PASS, 811/811

Same 811-program sample as rounds 42-44 (`/tmp/gate42.sh`): first 30 `pos2`
rows + all class/member/method/oop/self/send/peer manifest rows + every
program whose source declares a class or a METHOD implementation +
t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical before/after
(459 `.s` per side; the other 352 are expected compile rejections).
Before binary sha256 `9655b222…` (identical to the post-round-45 binary:
tree intact between rounds); after binary `36a22bc1…`.

Gate note: the raw `diff -r` of the two output dirs shows noise only in the
`*.stdout` files, because the compiler's stdout embeds the output path
(`/tmp/gate46-before-out/000.s` vs `/tmp/gate46-after-out/000.s`) — the
round-34 lesson. The gate comparison excludes `*.stdout`; `.s`, `.rc`,
`.stderr` and `INDEX.txt` are identical.

## Verification (rustc 1.100.1, PATH exported)

- `cargo build --release`: OK in 1m32s, 9 warnings (unchanged).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument true`,
  row audit 1993 `pass true` (`gen/linux-full-instrument-r46/`).
- Full manifest normal (`--normal`): **1992/1993**, header `instrument
  false`; only failure `tests/t230_registry_guard.prg`, the known
  instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r46/`).
- hello, t1523, t1534, t1711: `exact channels` in both manifests.

## State

Local only, no commit, no push. Accumulated unpushed patch on `45f6b8ca`:
10 modified files (118 insertions / 2517 deletions) + 36 new notes + 22 new
modules. Remote `main` is `dfe1202` (DEL-1, verified in round 41); no rebase
or merge, as instructed — the next push must rebase onto `dfe1202` and
re-verify the full manifest + DEL-1 suite on the rebased tree. README and
`docs/BASELINE-2026-11-13.md` untouched.

Next candidate: the FUNCTION body branch of `parse()` (header parsing +
boundary closing + check_init), the last large cluster of `parse()`; or a
fresh survey of what remains in `hbc.rs` to prioritise the next separable
chunk.
