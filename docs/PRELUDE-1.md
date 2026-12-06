# PRELUDE-1: PRG prelude for hbct string functions

Clean-room statement: no Harbour or hbct source was consulted. Every
behavior in `src/prelude.rs` comes from running the oracle binary
(`hbmk2`, `-gtstd`, stdin from /dev/null, one program per probe) on
fixtures written for this package. The PRG text in the table is original.

## Mechanism

`src/prelude.rs` holds a table of (name, PRG source). `prelude::source`
appends the PRG of a function to the program only when the program calls
`name(` (not a method send) and does not define it as FUNCTION or
PROCEDURE. Programs that do not call a table function get no extra text,
so their output is unchanged. The append happens in `main()` right after
`memory_builtin_source`, before `parse`. Two dependencies are explicit:
`Mantissa` pulls `Exponent`, and `WordRepl` pulls `CSetAtMupa` (WordRepl
reads the CSetAtMupa multipass flag).

## Functions

AddAscii, CSetRef, CSetAtMupa, SetAtLike, Exponent, Mantissa, Infinity,
NumLine, RangeRem, RangeRepl, WordRepl. Each has fixtures in
`tests/prelude1/*.prg` with fresh oracle captures in `tests/prelude1/res`
(`tests/prelude1/check.sh HBC`).

## Declared gaps (hbc limits, not claimed equal)

- hbc is statically typed: a parameter cannot mix integer and float
  callers, call arity is strict, and a string passed to a user function is
  moved. So `Mantissa`/`Exponent` fail to compile when called with both
  integer and float arguments, and `RangeRem`/`RangeRepl` take no numeric
  or extra arguments.
- `Infinity(.T.)` is not supported (the oracle returns a true infinity).
- `NumLine` with width 0 hangs and a negative width aborts in the oracle;
  here a width below 1 uses 80.
- Units not unlocked by this package: addascii (reuses a moved string),
  setatlik, expomant, and the Token family, attoken, charsort, tabexpand.
