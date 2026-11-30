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
