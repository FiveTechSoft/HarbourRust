# fdtrunc1 — Dyn float counts and widths truncate toward zero (FD2c + DC1)

Delegated decision of the parent agent (2026-12-03 arc): where the oracle
truncates a float count/width toward zero, implement that truncation in the
Dyn extraction instead of rejecting the program. Probed first against the
Harbour oracle (one case per program, `-gtstd`, BEGIN SEQUENCE wrappers, stdin
from /dev/null, timeouts):

- Left/Right/SubStr/PadL/PadR/PadC with a Dyn count or width: integers exact;
  floats truncate toward zero (2.7 -> 2, 2.0 -> 2, 0.5 -> 0, -1.5 -> -1,
  100.9 -> 100); out-of-range floats land on the cvttsd2si indefinite value
  INT64_MIN, whose empty-string results match the oracle for 2^2000 and
  -2^2000 (2^60 takes the whole string, also matching).
- PadL/PadR/PadC with a width that truncates to zero or negative yield "".
- Non-numeric Dyn values keep the registered behavior: Left and SubStr raise
  the catchable argument error (oracle dc_nil_l/dc_str_l/dc_log_l family);
  Right/PadL/PadR/PadC default the count to 0, an empty result (oracle
  dc_str_r/dc_log_r/dc_str_p/dc_log_p).

hbc changes (the Dyn-count paths share text across targets; the windows emit
gate verifies):

- cg_loaded_count_or_zero: a float tag unpacks the payload and truncates
  toward zero with cvttsd2si (was: the tag word itself served as the count,
  so a float count behaved as a huge value). The tag is compared as the low
  byte, like every other float-tag site: hbc_float_new sets the sign bit on
  its tag. RCX stays the kind flag (1 = invalid non-numeric, value 0).
- Left/Right/PadL codegen: the FD2c float Limit block is deleted; Left keeps
  the catchable argument error for a non-numeric count, Right/PadL keep the
  default-to-0 behavior.
- SubStr codegen: new Dyn position/length arm on the string-source path; each
  numeric argument is extracted by its own type (Dyn via the tag dispatch,
  typed integer directly); a non-numeric raises the catchable argument error.
- PadR/PadC codegen: a Dyn width goes through cg_dyn_count_or_zero.
- Typing: the FD2c rejections for a Dyn length of Left/Right, a Dyn width of
  PadL and the Dyn exclusions of SubStr/PadR/PadC are removed. The array
  index / generic integer FD2c rejection (Harbour raises a type error there,
  it does not truncate) stays, as does the statically-float "length is an
  integer" rejection (dc_g_par).

Fixtures h_*: each output equals a fresh oracle capture (stripped .oracle and
raw .raw). The Dyn value is a LOCAL declared without a value and assigned per
case, so it keeps the tagged union; the same cases run inside BEGIN SEQUENCE
wrappers so the oracle's argument errors are caught instead of hanging on a
headless dialog.
