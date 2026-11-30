# DC1: Dyn count of Left/Right, Dyn width of PadL

Own synthetic fixtures; oracle behaviour measured on the reference binary
only (fresh captures, `sed 's/[ \t]*$//'` applied like in every other gate).

The bug: for a typed string source and a Dyn count (an untyped LOCAL), the
code generator evaluated the count with the plain path and passed the value
TAG as the count (tag 9 for a small integer copy, so `Left(s, w)` with
`w := 3` printed `Hello`, and `PadL("ab", w)` padded to width 9). The fix
extracts the count by value, reusing the integer extraction that the other
numeric Dyn consumers use.

Measured semantics that the fix pins:

- Integer Dyn counts behave exactly like typed integer counts: negative and
  zero give the empty string, a count beyond the length gives the whole
  string, PadL pads (default space, explicit fill) or keeps the leading
  width bytes (dc_l, dc_r, dc_p, dc_pf).
- A non-numeric Dyn count is asymmetric in Harbour, measured one case at a
  time: `Left` raises an argument error (BASE/1124 dialog; headless the
  dialog waits, which is why no capture is stored for it), while `Right`
  and `PadL` default the count to 0 and return the empty string. hbc keeps
  its registered clean type error for `Left` (dc_nil_l, dc_str_l,
  dc_log_l) and now returns "" for `Right`/`PadL` (dc_nil_r, dc_str_r,
  dc_log_r, dc_nil_p, dc_str_p, dc_log_p).
- dc_arr (typed array element counts) was already equal to the oracle
  before DC1 and is kept as a control.

Boundaries, all unchanged by DC1:

- A Dyn count in a program with a float source stays the FD2c covered LIMIT
  (Harbour truncates a float count; rejecting avoids a wrong integer in
  that shape): dc_fd2c.
- A Dyn source (untyped LOCAL text) with a Dyn count stays a named
  rejection (dc_dynsrc).
- PadR, SubStr, Replicate and Space keep their existing named rejections of
  non-integer counts.

Additional grid dc_grid: 54 calls, nine bounded integer counts from -32 to
32, each assigned as a literal and as an integer arithmetic result, across
Left, Right and PadL. The previous compiler differs; DC1 equals the fresh
oracle capture. Integer-tag and integer-result-tag paths are both covered.
The Left invalid-kind branch frees its source snapshot before raising its
registered type error.

## DC1b complement: per-kind evidence and the float path

Every Dyn kind that can reach the count path in an admitted program now has
fresh oracle evidence, one small program per kind:

- Integer (tags 0/9): the 54-call grid, byte-exact.
- Float (tag 5), DC1c: a declared gap, rejected at runtime. The helper no
  longer converts a float payload; a float that arrives as the count stops
  the program with an identifiable Limit message (naming the builtin) and
  rc=1, after the caller's cleanup. Harbour truncates instead; NO parity is
  claimed. Compile-time: dc_flt1 (w := 3.7),
  dc_flt2 (-3.7), dc_fval (Val("3.7")), dc_fhuge (2.0 ^ 60), dc_fpow
  (2.0 ^ 2000 = +inf) are all the FD2c rejection, and the non-direct
  producers dc_g_ret (function returning 3.7), dc_g_par (untyped parameter
  called with 3.7) and dc_g_div (Dyn division a / b) are also compile-time
  rejections, because the FD1_FLOATY source predicate fires on any of
  `/`, `^`, `**`, `&`, `->`, a digit.digit or .digit token, or a
  float-producing builtin name. No known or tested producer reaches the
  runtime guard; unreachability is NOT proven. The guard was not executed
  in any real case: its wiring is verified in assembly (dc_grid compiled
  to assembly carries the guard, cmp $2 + hbc_panic_exit, at all 54
  Dyn-count sites) and the fatal route is proven separately (the Limit
  route exits rc=1, dc_panicrc). Oracle float
  behaviour kept as information only: 3.7 truncates ("Hel"/"llo"/" ab"),
  -3.7 empty, 2.0 ^ 60 whole string (Left/Right), +inf empty; exponent
  literals 1e19/1.0e19 are rejected by Harbour's own lexer; a finite huge
  PadL width was deliberately not probed (exabyte-scale allocation risk).
- NIL, string, logical (dc_nil_*, dc_str_*, dc_log_*) and array (dc_tarr_*):
  Left is the Harbour argument-error dialog (hbc: registered clean type
  error); Right and PadL return the empty string, capture-exact.
- Date, hash, block and object cannot reach the path: a date count is a
  typed value and gets "`left`/`right` length is an integer" (dc_tdate_l),
  hash and block literals are "type mismatch in assignment" to an untyped
  local (dc_thash_l, dc_tblk_l), and object construction as an untyped
  local is a named rejection (dc_tobj_hbc). Oracle runs of equivalent
  Harbour shapes (hbclass.ch object, hash literal, block, Date()) show the
  same asymmetry: Right/PadL empty, Left the argument-error dialog.

The tag is now compared as the full register (cmp $N, %rax), so no
low-byte-only assumption remains.

Left error-route temporaries, slot by slot: the source snapshot copy at
8(%rsp) is freed on the error branch; the original owned source temporary
was already freed before the count evaluated; an owned Dyn count is
released inside the helper before its flag is read; this arm installs no
sequence landing pad, so nothing else is live. The three-plus-one error
probes exit rc=1 with the registered message.

PadL guard-route slots, from the current normal code (the `padl` arm,
src/hbc.rs): cg_value(args[0]) leaves the source in rax/rdx and the arm
stores the snapshot at (%rsp)/8(%rsp) right after `sub $96, %rsp`. The
Dyn width is then extracted by cg_dyn_count_or_zero, which releases an
owned Dyn count inside the helper before its flag is read. The guard
(cmp $2, %rcx / jne .Ldcfnofloat) fires at that point, BEFORE
`mov %rax, 16(%rsp)` stores the width and BEFORE `movq $0, 32(%rsp)` /
`movq $0, 40(%rsp)` install the fill default: at the guard the fill
slots 32/40 are not yet initialized, and on the guard route they are
neither read nor freed (the route frees only the source temporary, then
`add $96, %rsp` + hbc_panic_exit). The source snapshot is freed on the
guard route only when it is an owned non-Var temporary (`mov (%rsp),
%rdi` + hbc_freestr); a borrowed source needs no free. The fill
argument has not been evaluated at the guard point, so no fill
temporary is live.

## Exact pin list (suite total: 33 checks)

Capture-exact (13): dc_grid (54-call integer grid), dc_l, dc_r, dc_p,
dc_pf, dc_arr, dc_tarr_rp, dc_nil_r, dc_str_r, dc_log_r, dc_nil_p,
dc_str_p, dc_log_p.
Clean runtime errors (4): dc_nil_l, dc_str_l, dc_log_l, dc_tarr_l (rc=1,
registered type error; Harbour shows its argument-error dialog).
Compile-time rejection pins (14): dc_fd2c and the float producers dc_flt1,
dc_flt2, dc_fval, dc_fpow, dc_fhuge, dc_g_ret, dc_g_div (FD2c message);
dc_g_par, dc_tdate_l ("length is an integer"); dc_thash_l, dc_tblk_l
("type mismatch in assignment"); dc_tobj_hbc (named object rejection);
dc_dynsrc (Dyn source + Dyn count).
Route checks (2): dc_panicrc (Limit route exits rc=1 with a Limit message)
and the dc_grid assembly guard-presence check.
Not executed: dc_nil_l/dc_str_l/dc_log_l/dc_tarr_l oracle sides are
argument-error dialogs (partial rc=124 captures in the package, labelled
observations, never expectations).
