# valpar1 — value parity for Right, hb_base64Decode, hb_DiskSpace on non-string Dyn arguments

Delegated decision of the parent agent (2026-12-03 front): where hbc stopped and
the oracle returns a value, implement value parity. Probed first against the
Harbour oracle (one case per program, `-gtstd`, BEGIN SEQUENCE wrappers, stdin
from /dev/null, timeouts):

- Right(x, n) for x in 14 non-string value classes (NIL, numbers, logicals,
  date, array, hash, codeblock, large integer) crossed with 9 count shapes:
  all 126 cases return an empty string, type "C", no error.
- hb_base64Decode(x) non-string: empty string, no error.
- hb_DiskSpace(x, sel 0..3) non-string: type N, positive, equal to
  hb_DiskSpace(".", sel) and hb_DiskSpace("/", sel) on the probe host (current
  directory's filesystem). "" and a nonexistent path return 0. hbc measures "."
  there; the fixture prints the ValType/sign classification because the live
  filesystem number is not stable between runs.

hbc changes (Linux only; these Dyn consumers do not exist on other targets):

- hb_base64Decode codegen: the non-string Dyn path releases the Dyn value and
  yields an empty string (was a named fatal Limit).
- hb_DiskSpace codegen: the non-string Dyn path measures "." (was a named
  fatal Limit).
- cg_dyn_string_slice (Right only): the non-string Dyn path yields an empty
  string with the count still evaluated in source order (was a named fatal
  Limit; Left keeps the SEQERR3 catchable-error behavior).

Fixtures h_*: each output equals a fresh oracle capture (stripped .oracle and
raw .raw). h_right_*/h_b64_* seed the Dyn parameter with a string and an
integer so the parameter stays Dyn; h_disk_* use the PROCEDURE Main(c) scalar
Dyn path with c reassigned a scalar literal.

Pinned-test updates (same semantics, new expected value):

- tests/dyn-string-slice/diagnostic.py: the 10 Right non-string cases are now
  exact Harbour parity (empty string). The 10 Left cases were stale since
  SEQERR3 (they pinned the pre-SEQERR3 fatal Limit); they now assert the
  SEQERR3 catchable-error parity. 4 RHS-catch cases unchanged.
- tests/base64-decode/check.py: runtime-nil is now exact Harbour parity
  (empty string) instead of the named fatal Limit.
- tests/dyn-diskpath/limits.py: the 4 retag cases (nil/int/double/logical)
  now assert rc 0 and the N-positive classification instead of the named
  fatal Limit.
