# gr1: PadL truncation

`p1.prg` against a fresh oracle-binary capture (`p1.oracle`). Run
`bash tests/gr1/check.sh ./hbc` from the repo root.

Correction of a published behaviour: for a text at least as long as the width,
hbc used to return the RIGHTMOST width bytes (a remembered claim, never
measured against the oracle binary). The oracle returns the LEADING bytes.
The older note in docs/STRING-EXTRA-2026-11-15.md listed two PadL fixes and
did not mention this case; it is unchanged except for a pointer to this file.
