# transform1: Transform() layout grids against the oracle

Synthetic grids over values x pictures, each call printed as
`"[" + Transform(value, picture) + "]"`. Every `.oracle` is a fresh capture
from the oracle binary (compiled with `-gtstd`, trailing blanks stripped on
both sides by check.sh). Nothing here comes from Harbour sources; the rules
below are measured, and runtime/hrtransform.c is our own MIT code.

## What this round changed

Measured on the oracle, wrong before this round:

- a negative |x| < 1 with a decimal picture overflows to stars; the old code
  dropped the leading zero and printed "-.5" style forms
- a comma slot sitting left of a negative sign prints the sign left of the
  blank fill: " -123", not "- 123"
- "@(" puts the opening parenthesis in the first text column; "@)" hugs the
  number; they are separate flags now
- "@Z" blanks only an exact zero (0.0049 with a 2-decimal picture is not an
  exact zero and prints "0.00"); "@C" appends " CR" only for positive
  non-zero values
- a dot with no decimal slot after it ("99.") prints as a literal and does
  not consume a text column
- "@L" zero-pads with the sign at the left edge: "-01", not "0-1"; the zero
  fill also wins over '*' and '$' template fills

## Grids

- grid_num: 1203 calls, 28 numeric literals x 43 pictures.
- grid_dyn: 80 calls on Dyn-typed LOCALs (runtime type path).
- grid_lj: 272 calls over 16 @L picture forms x 17 values.
- grid_misc: strings, logicals and dates through realistic pictures.

## Declared gaps (gaps.prg, pinned in gaps.ours)

All confined to degenerate bodies; every realistic picture in the grids
matches the oracle.

- "@Z 0" on an exact zero: the oracle blanks the whole result; the blank
  width follows no rule we could fit (widths 1, 2, 3 and 10 observed for
  similar bodies), so the literal '0' still prints here
- "@L" and "@L0" (no digit slots): the oracle zero-fills the default-width
  string ("0000000001", "-000000001"); this compiler prints Str() as-is
- "@Z0"/"@Z9" (flag run not ended by a blank): the oracle falls back to a
  default-width rendering
- strings under "@Z": the oracle blanks them
- logicals with a literal-only picture ("N", "9"): the oracle prints the
  picture literally; this compiler prints T/F
