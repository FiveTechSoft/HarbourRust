# Exact signed remainder for typed integer operands

The `%` operator on two native I64 operands uses the exact signed integer
remainder only when it fits the shared narrow display band from -999999999
to 999999999, after computing both inputs once. The output still uses the
existing double result pair. Outside that band the original floating path
consumes the same values. The band is intentionally narrower than the range
of exactly representable integers and does not add a formatting fix. Literal
folding, mixed/dynamic operands, MOD(), decimal metadata, runtime zero
fallback, and error presentation keep the existing routes. Division by -1
never enters IDIV, including MIN/-1 (the pinned Harbour process traps for
that pair; this native compiler retains the old 0.00 fallback).

`python3 tests/integer-remainder/check.py HARBOUR_ROOT CANDIDATE BASELINE`
checks fresh Harbour captures for ordinary signs, integer boundaries, zero,
and evaluation order, and preserves baseline output for the known differences.
No claim about a new original or nondefault decimal metadata.
