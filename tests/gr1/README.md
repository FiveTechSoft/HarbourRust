# gr1: PadL truncation

`p1.prg` against a fresh oracle-binary capture (`p1.oracle`). Run
`bash tests/gr1/check.sh ./hbc` from the repo root.

Correction of a published behaviour: for a text at least as long as the width,
hbc used to return the RIGHTMOST width bytes (a remembered claim, never
measured against the oracle binary). The oracle returns the LEADING bytes.
The older note in docs/STRING-EXTRA-2026-11-15.md listed two PadL fixes and
did not mention this case; it is unchanged except for a pointer to this file.

## Rejected, not modelled (named compile errors, 3 manifest rows `tests/gr1_neg_*`)
The oracle accepts a numeric first argument (PadL(12345, 3) is "123", PadL(3.5, 6)
is "   3.5") and a dynamic text variable. hbc rejects both with "`PadL` expects a
string". No parity is claimed for them.

## Documentation sweep (whole tree, PadL claims about keeping the start or end)
Searched all .md, .rs, .s, .txt, .sh and .py files. The only statements about
which end is kept were: the hbc_padl runtime comment (corrected in GR1) and the
PadC row in docs/STRING-EXTRA-2026-11-15.md (LEFTMOST bytes, already right and
oracle-pinned). The other PadL mentions (docs/STRING-INVENTORY, docs/README,
tests/dyn-*/README.md, tests/fd1/builtins-probe/measured-table.txt) make no
claim about truncation.
