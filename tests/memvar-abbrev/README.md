# Contextual PUBLIC and PRIVATE abbreviations

The declaration parser accepts PUBL, PUBLI, PRIV, PRIVA and PRIVAT when they
introduce a declaration whose first name is a literal identifier. Elsewhere,
the spelling remains an ordinary identifier. Existing full keywords are
unchanged. The abbreviated form is bounded to bare names and scalar literal
initializers after `:=`, with the same declarations and ownership as the full
spelling. The initializer separator `=` remains unchanged for full keywords
and remains rejected for abbreviated keywords, including in a declaration list.
Compound RHS evaluation, runtime destination names, arrays and shorter
prefixes are outside this increment. No runtime or ABI changes.

`python3 tests/memvar-abbrev/check.py HARBOUR_ROOT CANDIDATE BASELINE`
compares fresh Harbour 694428e1 outputs. It only compiles `tests/memvar.prg`,
which has keyboard pauses. Harbour generates C; HarbourRust still rejects it
at `PARAMETERS memparam` after the abbreviated declarations, so this is not an
original-program admission.
