# HBC split round 332: operr_rewrite whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-331
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
SIXTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 333. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-331 (hbc.rs 9,959 lines;
census332.log in ~/workspace/hr-gate332/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them two whole bodies tie
at 27 lines: operr_rewrite and
compute_int_only. operr_rewrite goes
first as the smaller blast radius of
the two: it rewrites only the emitted
text tail its caller hands it and
mints labels, where compute_int_only
writes four thread-locals that the
checker reads program-wide and
dereferences raw pointers under
unsafe.

What it does: it rewrites the plain
error jumps emitted since `start` into
stubs that record the operator code in
hbc_err_op first, so the BASE
argument-error dispatch (operr_helper,
round 328) can name the operator. It
is a no-op off Linux (operr_enabled
also excludes both Mach-O modes) and
when start is past the end. A
conditional jump to hbc_type_error -
or to the hbc_len_error,
hbc_val_arg_error or hbc_strarg_error
variants, normalized to hbc_type_error
for matching - becomes the inverted
jump to a fresh .Lopok label, the movq
of the code, and a jmp to the original
target; a plain jmp becomes movq plus
jmp to the original target; a call to
hbc_divarg_error or hbc_val_arg_error
gets the movq inserted before it and
is otherwise kept; every other line,
including other call ..._error lines,
passes through unchanged. Sites
already rewritten no longer match the
conditional forms, though a stub's jmp
line can be rewritten again by an
enclosing operator, which is why a
nested (n * 2) + 1 failure reports the
outer code (measured, p332). Callers:
cg_expr_dispatch for Bin/Call/Inc/Cmp
and cg_f64_load for Bin/Call in float
context, each passing the output
length from before the expression was
emitted; six call sites in all.

## Move

Whole body (span 27, body 25) to
src/operr_rewrite_dispatch.rs (173
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move332.py re-indents and
compares 0/25 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,959 -> 9,936 lines. Call sites
untouched (the four arms in
cg_expr_dispatch and the two in
cg_f64_load, which already call the
hbc.rs wrapper by name).

Audit: return type unit and the body
ends with out.push_str(&res);, so the
wrapper tail call returns exactly what
the original returned on every path.
The two early `return;`s return from
the dispatch fn instead of the
original, equivalent because the
wrapper does nothing after the call
and the caller observes only `out`,
not yet touched on either early path
(the split_off happens after both
guards). No break anywhere; the one
`continue` stays inside the for loop
it belonged to, moved whole with it.
No thread-local or static is read or
written directly and no declaration
moves: the shared state stays behind
the two helpers, operr_enabled (reads
the Mach-O flags) and fresh_lbl (the
label counter), called in the same
order and number of times as before.
Free names via super::: the type
Target and the fns operr_enabled and
fresh_lbl.

## Verification (~/workspace/hr-gate332/)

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
  labels332.py count).
- Coverage: 3,291 probes (68 new p332:
  34 run ok with a Dyn operand assigned
  a good value - operators + - * / % ^,
  negation, inc/dec/preinc/predec, cmp
  lt/le/gt/ge, builtins
  Abs/Int/Max/Round/Val/Len/Upper,
  string-plus, nested
  (n+1)+1/(n*2)+1/(n^2)+1, two ops,
  in-helper, float-context f64
  add/div/Int, typed and
  non-simple-operand siblings with no
  stub; 24 runfail with NIL Dyn
  operand, exact BASE code text and
  trace - same operators/builtins,
  string-plus-int strarg target, nested
  failures reporting the outer code,
  second-op, in-helper, stdout-before;
  markers exact: .Lopok
  jump/definition counts, movq code
  into hbc_err_op, jmp/call
  hbc_type/len/strarg/divarg/val_arg
  _error and leftover plain conditional
  jumps; 6 winplain windows siblings
  where the rewrite is disabled off
  Linux - zero .Lopok, zero recorded
  code, plain jumps kept; 4 reject
  exact in both modes - Len(int), typed
  string-plus-int, Max arity,
  Abs(string)) PASS before/after in
  both modes, logs 11,003 lines
  each, byte-identical except the one
  documented p323-memvarnum-dbf flake
  line (instrument instance, before N,
  after A; its stdout is not
  exact-checked since round 324,
  markers and assembler gate exact).
- Assembler-identity gate: 4,229
  programs (round-331 list 4,161 + 68
  p332 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,812 (2,748 + 64) with .s
  instrument and 2,875 (2,811 + 64)
  normal - the 4 rejects emit no .s in
  either mode.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 data rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin refs/heads/main),
unmoved.

Accumulated patch on b6d86578, batch
327-336 round 6 of 10: 13 git status
entries (M src/hbc.rs +12/-152, 9,936
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch,
win_thread_helpers_dispatch and
operr_rewrite_dispatch; notes for
rounds 327, 328, 329, 330, 331 and
332). The chain continues with round
333; push preparation at batch close.

Next re-measured (census332-after.log):
compute_int_only alone at 27, then
prescan_numeric, expr_mentions and
cg_default_value at 26; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
