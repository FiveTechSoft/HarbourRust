# Source-order `OTHERWISE` in scalar SWITCH

In the ordinary Linux profiles, a SWITCH with an integer literal or
variable selector checked as I64 can put OTHERWISE before a CASE. Labels
must all resolve to signed 32-bit integers, including folded labels. This
range check does not apply to a final OTHERWISE. Bodies in this release contain only plain `?` with
one short printable ASCII literal (including the existing equivalent
statement `QOut`), or `EXIT`, or are empty. There are no
new state changes or bindings between the possible entries. To avoid
opening terminal behavior, `??` is outside this cut. Cases still undergo
the normal constant-label parsing and duplicate checks.

Dispatch compares once against the original cases, chooses a matching CASE
or the OTHERWISE entry, and then falls through along the source order.
`EXIT` still leaves the switch. No extra copies, evaluation or changes to
ownership, the terminal runtime, or the format of values. Non-Linux, LLVM,
macros, threads, noninteger and state-changing cases are outside this cut.
An early OTHERWISE is not present in the pinned `tests/switch.prg`;
that original is only an unchanged control.
