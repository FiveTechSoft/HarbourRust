# MACRO-N3C: compound macro lvalue `&name += v`, `-=`, `*=`, `++`, `--`

Extends MACRO-N3L. `&name op= v` is stored as `&name := &name op (v)` and `&name++` / `&name--` as `&name := &name +/- 1`, through the same internal put. The name text is evaluated twice, so the parser admits these forms only when the name text has no call; otherwise the statement keeps its named rejection.

Own fixtures (tests/macro-n3c/ok, 8): compile and equal to a fresh capture of the oracle (harbour/core 694428e1c, -gtstd). Covered: `+=` on numbers and strings, `-=`, `*=`, a computed name, a right side with its own operators, `++`, `--`.

Not done: `/=`, `%=`, `^=` and prefix `++&n`; the statement `&c` with assignment or call text (needs hrmacro.c, parked).
