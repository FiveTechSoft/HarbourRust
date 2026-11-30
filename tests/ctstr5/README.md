# ctstr5: AtRepl

Own synthetic grid (`c5.prg`) against a fresh oracle-binary capture (`c5.oracle`).
Run `bash tests/ctstr5/check.sh ./hbc` from the repo root. Rules are listed in
`check.sh`. Only typed string, integer and logical arguments and NIL literals
are accepted; anything else is a named compile error (`tests/tct5_neg_*`).
