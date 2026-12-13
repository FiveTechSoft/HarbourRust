# HBC split, round 278 (2026-12-12): aview_expr_safe_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (tree
identical to remote `d30a3bb`, rounds 226-277 pushed);
remote `d30a3bb` verified by ls-remote at start and end of
the completion work, unmoved. No commit, push, rebase or
merge. First round of the new batch on the pushed tree.

## Interruption and completion

The original round-278 agent was killed by a runtime
restart ("restart drain", SIGTERM) mid-verification, with
the move already written (`M src/hbc.rs` +
`?? src/aview_expr_safe_dispatch.rs`, no note yet) and
`verify278.sh` stopped inside the normal-mode manifest
(635 log lines, partial results.tsv of 640 lines; kept as
`manifest-normal278.partial.log`). The completion agent
first confirmed no orphan process was writing to the repo
or `~/workspace/hr-gate278/`, then re-checked every piece
instead of trusting the inherited logs: the inverse check
was re-run against `before-tree`, the assembler-gate output
trees were re-compared file by file, probe logs and trees
were re-compared, and build (touch), cargo test, bytecheck
and both label audits were re-executed (`*-recheck.log`).
Inherited as valid after that checking: before/after build
logs, cargo test, bytecheck, labels, both gate runs, both
probe runs and the instrument manifest. Re-executed
because missing/truncated: the normal manifest (partial
output dir removed first; the runner refuses an existing
output), plus the recheck runs above.

## Choice / design study

Re-measured after round 277: `aview_expr_safe` 65 lines
(body 63 under a one-line signature, eleven recursive call
lines / twelve calls in its Set/Call/Bin/Cmp/LAnd/LOr/
LNot/Seq arms, seven external call lines all in
`aview_stmts_safe`, six fn-level early returns in the Call
arm plus one inside the sig-forwarding closure, no
break/continue, no thread-locals/statics), `real_main`
393, `check_stmts` 935, `emit_asm_inner` the large
remaining span. Candidates studied: (1) `aview_expr_safe`
whole body, recursion through the wrapper via `super::`;
(2) `real_main` still needs a non-self-referential span
(`pos` borrows `args`/`default_output`); (3) `check_stmts`
still needs the enum-observe design for its post-match
observe; (4) `emit_asm_inner` would need a separable
contiguous sub-span study. Chosen: the whole
`aview_expr_safe` body — the read-only array-view safety
check for one expression: it decides whether parameter
`p` may be received as an ArrayViewReadOnly given how `e`
uses it. The whole view is admitted only where `whole`
holds (Len, or forwarding to a parameter already marked
aview in `sigs`); a cell `p[i]` only where `cell` holds
(Print, cell classification ValType/HB_IsArray/
HB_IsNumeric in strict mode, HB_NToS, bounded IIf,
immediate-output calls); ByRef/Inc on `p`, multi-index
and compound-index on `p`, array/hash/block literals and
sends mentioning `p`, and calls to unknown functions
mentioning `p` are all rejected; a call that does not
mention `p` is admitted at once. `strict` separates the
measured contract from intent mode, where whole-view
classification still counts as a read, not an escape.
Splitting any arm out would thread `p`, `sigs` and the
strict/whole/cell flags through a new signature for no
gain; the whole-body inputs are already exactly the
caller's.

## Move

The 63 body lines moved verbatim modulo a uniform
four-space dedent to new `src/aview_expr_safe_dispatch.rs`
(150 lines with header): `pub(crate) fn
aview_expr_safe_dispatch(...)` with the original signature.
Zero exempt lines: no blank lines, no column-0 lines, no
backslash-ending lines, no odd-quote lines, no raw or
multiline string literals. Inverse check 0 of 63 different
— in move278.py before writing, and re-run by the
completion agent against `before-tree/src/hbc.rs`
(signature at its line 2779). `hbc.rs` keeps the
`aview_expr_safe` wrapper (signature intact, one delegating
line, 3 lines total), so all eighteen call lines resolve
exactly as before; the recursion resolves through the
wrapper via `super::`, one extra delegating frame per
nesting level, same arguments, same result.
`mod aview_expr_safe_dispatch;` after
`mod borrow_stmts_ok_dispatch;`. hbc.rs 11,583 -> 11,522
(-61 net); aview_expr_safe 65 -> 3. Module and fn share
the name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references and flags. The six fn-level
early returns, all in the Call arm, leave the helper with
the same value they left the original fn; the seventh
return sits inside the sig-forwarding closure and still
leaves only that closure, which moved verbatim with the
body and captures only dispatcher parameters and body
locals. No break/continue. No side effects and no
thread-locals: the span only reads the expression tree and
the signature table and calls `aview_mentions`,
`expr_mentions`, `is_builtin`, `is_output_call` and the
wrapper, in the same short-circuit order as before. Free
names via `super::`: types `Expr`, `Sig`; fns
`aview_expr_safe` (the wrapper), `aview_mentions`,
`expr_mentions`, `is_builtin`, `is_output_call`.

## Verification

- Coverage probes: 1,410 (19 new p278 + 1,391 controls),
  PASS before and after in both modes, logs byte-identical
  (probe output trees identical excluding .bin/.exe/
  .stdout; 4,074 files each side, 0 diffs, re-compared on
  completion). New p278 probes exercise the span: Len
  whole-view, cell classification + HB_NToS, bounded IIf,
  output call, sig forwarding, arithmetic/logic recursion,
  Set expression, Print cell, whole-view ValType, AAdd
  mutator, multi-index, cell Inc, array/hash/block literals
  mentioning the view, and rejects for ByRef, Inc, return
  of the view and unknown callee. Exact raw stdout with
  Chr(92) escapes.
- Assembler gate: 1,997 programs (1,978 + 19 new; list =
  round-277 list plus the 19 p278 probes, 10 entries absent
  on disk counting identical on both sides), 0 differences
  both modes (1,398 .s instrument, 1,408 normal; absent
  both sides = identical, .bin/.exe/.stdout excluded).
  Output trees re-compared file by file on completion:
  0 differences.
- Build release: 9 warnings before and after (full
  compiles; after-build re-run on touch of hbc.rs and the
  new module during completion, still 9).
- cargo test --release: 142/142 (re-run on completion).
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B (re-run on completion).
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after, logs
  identical; template multiset identical (539 / 1,547).
  Both re-run on completion.
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines, 2,010 true
  rows counted), normal 2009/2010 (header
  instrument=false, results.tsv 2,015 lines, 2,009 true /
  1 false, only t230_registry_guard; re-run to completion
  after the restart truncated the first attempt).
- Remote d30a3bb at start and end, unmoved. Gate in
  ~/workspace/hr-gate278/. On 38da628 uncommitted:
  `M src/hbc.rs` + `?? src/aview_expr_safe_dispatch.rs` +
  this note (3 git status entries).

## Next candidate

`arena_eligibility` 63 whole-body (multi-line signature,
body 57, one external call line, continue-only loops, no
early return; types Func/Sig/EscReport/ArenaFn via
`super::`); then `round_lowering_gap` 58 whole-body
(recursion through the wrapper, `&dyn Fn` parameter);
real_main 393 non-self-referential span; check_stmts 935
enum-observe pending; emit_asm_inner large remaining span.
