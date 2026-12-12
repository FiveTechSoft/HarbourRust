# HBC split, round 244 (2026-12-11): parse_stmt_private_to_self

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 243: `parse_stmts` 1,409
(L1277-L2685), `type_expr` 3,302, `real_main` 393,
`check_stmts` 935 still blocked by its post-match observe.
The candidate tail cluster measured exactly 164 lines
(L2517-L2680: KwPrivate/KwPublic, guarded LParen
`(@o):name := e`, ColonColon, IncTok, DecTok, Macro,
unguarded LParen, guarded KwSelfTok with its two leading
comment lines — eight arms, then the `t =>` fallback),
a clean separable tramo by the rounds 239-243 precedent:
each pattern/guard reproduced verbatim in its own
replacement arm dispatching one fn, free locals only the
`parse_stmts` parameters plus per-line `n`/`toks`, no
products beyond the `out` pushes, `i` advances and
thread-local writes the arms already make.

## Move

The eight arms (164 lines, L2517-L2680, no blank lines:
PRIVATE/PUBLIC memvar declarations, multi-name with
optional initializer; `(@o):name := e` onto SendSet over
RefEval; `::name :=` / `::name++` / `::slot[i] :=` /
`::name op=` onto SelfSet/SelfGet with the `::name /=`
rejection and the parse_send fallback; `++x` / `--x`
onto Assign of x +/- 1 recording INCDEC_LINES;
`&name :=` / `&(text) op=` / `&name++` macro stores onto
`__mvput`, other macro statements rejected via macro_m1;
a parenthesized expression onto CallStmt; `Self:name :=`
/ `Self:M(...)` onto the parse_send assignment form or
SendStmt) moved verbatim modulo a 4-space dedent to new
`src/parse_stmt_private_to_self.rs` (275 lines with
header), `pub(crate) fn`, free names via `super::`. No
multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly. Eight
replacement arms (28 lines, L2518-L2545) preserve match
order and every guard exactly: each reproduces its own
pattern/guard verbatim in its own position (guarded
LParen spans three lines, KwSelfTok keeps its two comment
lines plus its guard, the other six one line each) before
dispatching to the same fn — combining the unguarded
tokens into one or-pattern would move the unguarded
LParen arm ahead of the guarded one and of
ColonColon/IncTok/DecTok/Macro in the caller, so it is
not used; the extracted match keeps the original arm
order. `mod parse_stmt_private_to_self;` at L220. The
extracted match closes with a wildcard `unreachable!`
arm (round-226 precedent); every guard is checked in
both places, so nothing else reaches it.

Audit: 8 `return`, all `return Err` (propagated by `?`
in all eight replacement arms, same Err leaves
`parse_stmts`); 1 break, inside the Macro arm's own for
loop scanning for the closing paren, moved verbatim;
5 continues, every one targeting the `parse_stmts` while
loop — 3 standalone (IncTok, DecTok, Macro, each
finishing after advancing `i`) and 2 inline in the
KwSelfTok arm (after a successful
parse_send_assign_stmt, after pushing a SendStmt) —
becoming `return Ok(());`, equivalent because nothing
follows the match inside that loop, so falling out of
the replacement arm reaches the next iteration exactly
as `continue` did. Those 5 tokens are the only rewritten
tokens in the span; braces 69/69. The KwPrivate/KwPublic,
guarded LParen, ColonColon and unguarded LParen arms
fall out of the match, so the fn ends with a trailing
`Ok(())` after the match (reachable, round-243
precedent; build stays at 9 warnings first try).
Thread-locals: `MACRO_CONTEXT` set and
`PARSE_MEMVARS`/`AMP_MEMVARS` inserted into by the
KwPrivate/KwPublic arm, `INCDEC_LINES` inserted into by
the IncTok/DecTok arms, unchanged, all defined in
hbc.rs. Closures capture only arm parameters/locals
(thread-local closures capture the memvar name or line
number by reference; the `matches!` guards capture
nothing). Free names: types Expr, Stmt, Tok; fns
check_ident, check_global_ident, parse_expr_tokens;
modules macro_m1, parse_send, self_slot; thread-locals
MACRO_CONTEXT, PARSE_MEMVARS, AMP_MEMVARS, INCDEC_LINES.
Four of the six dispatcher parameters are used; `lines`
is not and the KwPrivate/KwPublic and Macro arms each
shadow `depth` with their own counter, so both are
`_lines`/`_depth` to keep the dispatcher signature. The
inverse check (re-indent + un-rewrite) compares 0 lines
different before writing.

hbc.rs 18,738 -> 18,603 (-135 net); `parse_stmts` now
L1278-L2550 (1,273 lines).

## Verification (gate in ~/workspace/hr-gate244/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 845 = 12 new p244 (private-public,
  refsend, coloncolon, incdec-paren, macro, self,
  reject-private, reject-colondiv, reject-inc,
  reject-dec, reject-macro, reject-self; markers are the
  exact raw stdout with 244-specific strings including
  Chr(92) backslashes — live PRIVATE multi-name + PUBLIC,
  dead-code `(@o244):name244 := e` over an object
  variable, live `::n244 :=`/`::n244++`/`::n244 +=`,
  live `++x244`/`--y244` with a parenthesized-expression
  statement, live `&nm244 :=` and `&("mv244") +=`, live
  `Self:n244 :=`/`Self:Bump()`/`Self:n244 +=` — measured
  on the before binary, mode-stable; the six reject
  probes are rejected inside the arms) + 833 controls.
  PASS before and after, both modes, logs byte-identical.
- Assembler gate: 1,432 programs (1,420 + 12 new),
  0 differences in both modes (1,113 with .s instrument,
  1,115 normal; .s absent on both sides counts identical,
  .stdout excluded; 10 list entries absent on both sides,
  pre-existing).
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions; template multiset
  identical before/after (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (instrument=false, only
  t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r244.

## Next

`parse_stmts` 1,273 (L1278-L2550): what remains is the
pre-match static/wait handling, the early arms
(KwInit/KwFunction/KwReturn/KwElseif..KwEndswitch,
~45 lines before the round-239 dispatch arm) and the
generic Ident arm alone, 1,058 lines (L1460-L2517, needs
sub-cluster slicing inside the arm, not arm extraction);
else `type_expr` 3,302 builtin-if runs, or `real_main`
393 byref prescan (~75) / CLI+preprocess (~220);
`check_stmts` 935 stays blocked by its post-match
observe.
