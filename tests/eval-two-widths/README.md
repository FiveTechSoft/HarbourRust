# Two arities in a private local Eval sequence

Native Linux can reuse a local name for two output block literals with different arities in a straight-line declaration and reassignment sequence. The reused proof associates every exact-arity statement Eval with its reaching literal. The reassignment becomes an internal local at the original statement position, and later direct calls use that typed local. No change is made to general assignment, the evaluator, runtime ownership, code generation, or the ABI.

This cut only covers two versions with the same parameter family (all literal strings or all literal integers), at least one call each, no captures, and the same existing NIL return kind. A visible block identity, an alias, an escape, a flow join, a late declaration and a wrong argument count stay outside the proof. No argument is synthesized; an omitted argument is not an empty string. The full Harbour `codebloc.prg` is still outside this cut.

Run with the candidate, its base, and pinned Harbour GTSTD:

```
python3 tests/eval-two-widths/check.py ./candidate ./base /path/to/hbmk2
```
