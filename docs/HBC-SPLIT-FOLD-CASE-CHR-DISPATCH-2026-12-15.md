# HBC split round 329: fold_case_chr whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-328
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
THIRD round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 330. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-328 (hbc.rs 10,028 lines;
census329.log in ~/workspace/hr-gate329/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them five whole bodies tie
at 27 lines: win_thread_helpers,
val_quiet_arg, operr_rewrite,
fold_case_chr and compute_int_only.
fold_case_chr goes first as the
smallest blast radius of the five: a
pure predicate over a token slice with
no shared state, no helper calls and
one call site, where val_quiet_arg
recurses through two helpers,
operr_rewrite mutates the emitted
output and mints labels,
compute_int_only touches thread-locals
and unsafe, and win_thread_helpers
embeds thread helper text in emitted
programs.

What it does: it folds a SWITCH CASE
label made of string literals and
Chr(<int literal>) segments joined by
'+', requiring at least one Chr
segment. A string segment containing
'&' is deferred (Harbour can treat the
join as macro text); a Chr byte must
parse as u8, be ASCII and not be '&'
itself, so the folded text fits the
existing UTF-8 string label
representation byte-for-byte, embedded
NUL included. Anything else - a
variable, an expression, a second
argument, a trailing or doubled '+', a
non-ASCII or out-of-range byte -
returns None and the caller falls back
to the Asc, integer and array folds or
the E0055 rejection; the caller also
owns the 255-byte limit (E0056),
duplicate detection (E0070) and the
CASE_CHR_SITE mark that later rejects
an EXTERNAL Chr declaration.

## Move

Whole body (span 27, body 25) to
src/fold_case_chr_dispatch.rs (156
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move329.py re-indents and
compares 0/25 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
10,028 -> 10,005 lines. Call site
untouched (the one in the SWITCH arm
of parse_stmt_for_while_switch_if,
reached only after the plain
string-join fold has failed, which
already calls the hbc.rs wrapper by
name through super::).

Audit: return type Option<String>.
Every exit is an explicit return
inside the loop (the folded text via
saw_chr.then_some when the tokens run
out, None on any segment or separator
that does not match, None from the
'?' on the u8 parse of a Chr
argument), so the wrapper tail call
returns exactly what the original
returned on every path. No break or
continue anywhere in the body; the
loop only advances the token slice. No
thread-local or static is read or
written and no declaration moves; the
only free name is the type Tok,
through super:: (the pub(crate)
re-export in hbc.rs), matched in the
same order as before.

## Verification (~/workspace/hr-gate329/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in
  both modes (before vs after binary).
- Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset identical (554
  distinct, 1,592 occurrences by the
  labels329.py count).
- Coverage: 3,105 probes (73 new p329:
  43 run - Chr alone/lower/mixed/
  spaces/leading-zero, str+Chr/
  Chr+str/Chr+Chr/str+Chr+str/
  Chr+str+Chr/three-Chr/chain-10,
  empty-string segments, NUL alone and
  mid-label, tab/LF/space/bang/
  percent/quotes/backslash/tilde/DEL/
  SOH/US/plus-sign bytes, miss to
  OTHERWISE, second case, empty-case
  fallthrough, 255-byte label,
  dyn/helper/in-helper selectors, two
  switches, sibling contrasts
  str-join/plain-str/Asc/int-fold/
  array-fold/plain-int; 30 reject
  exact in both modes - Chr(38)/128/
  255/256/huge/negative/expr/var/
  str-arg/two-args/no-args, Chr+var/
  var+Chr, ampersand in either
  segment, trailing/leading/double
  plus, parenthesized Chr, Chr+int/
  int+Chr/Chr-Chr, other function,
  256-byte label E0056, duplicates vs
  literal/Chr/str-join E0070, EXTERNAL
  Chr, user Chr function reserved,
  otherwise-first; markers exact .byte
  folded-byte line, last chunk for the
  255-byte label, and call hbc_chr
  count from the runtime selector)
  PASS before/after in both modes,
  logs 10,423 lines each and
  byte-identical (the documented
  p323-memvarnum-dbf flake line also
  matched this round; its stdout is
  still not exact-checked since round
  324).
- Assembler-identity gate: 4,043
  programs (round-328 list 3,970 + 73
  p329 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,700 (2,657 + 43) with .s
  instrument, 2,742 (2,699 + 43) normal.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data
  rows, 0 false); normal 2009/2010
  (header false, 2,015 lines, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin refs/heads/main),
unmoved.

Accumulated patch on b6d86578, batch
327-336 round 3 of 10: 7 git status
entries (M src/hbc.rs +6/-77, 10,005
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch and
fold_case_chr_dispatch; notes for
rounds 327, 328 and 329). The chain
continues with round 330; push
preparation at batch close.

Next re-measured (census329-after.log):
win_thread_helpers, val_quiet_arg,
operr_rewrite and compute_int_only
tied at 27; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe),
real_main 447.
