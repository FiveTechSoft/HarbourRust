# Native x86-64 Linux typed SubStr bounds

Existing typed string `SubStr` accepts a statically F64 start or count in the
non-threaded, non-macro native Linux profile. Mixed I64/F64 is supported, not
mixed Dyn/F64. A typed nonliteral source requires literal or variable bounds;
with a string literal source, checked bounds may run code. The source is never
moved and the result owns its bytes. A temporary source is released after use.

GCC Harbour x86-64 oracle conversion truncates toward zero. Signed overflow,
infinity and NaN convert to the signed minimum on the pinned Linux toolchain;
therefore they act as a clamped starting position or an empty count. This is
not a portability claim about other Harbour builds or targets. Only the new
call shape uses F64 conversion; I64-only and Dyn paths are unchanged.

An effectful bound with a nonliteral source remains rejected. Without that
cut, a caught break could abandon the retained source snapshot. Borrowing the
constant string in the effectful path needs no cleanup or sequence pad. The
separate original `hbmisc/tests/bubbleb.prg` is not unlocked by this change.
