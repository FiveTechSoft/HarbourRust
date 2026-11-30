# `&name` inside string literals (M-A)

Harbour treats `&name` (an ampersand followed by a letter or underscore, an optional closing dot) in a
string literal as macro text. Measured with the oracle (ms02, ms03, ms04 and probes r/q in the package):

- a PRIVATE/PUBLIC variable of that name holding a string is substituted at run time:
  `"t1 &v1. m"` -> `t1 A m`, `"a&&v1"` -> `a&A`, `'single &v1. q'` -> `single A q`, `"cat" + " &_v."` -> `cat U`;
- a missing variable, or one that is not a string (`&n` with `n := 5`), leaves the text alone;
- a declared LOCAL of that name is compile error E0042 ("Macro of declared symbol");
- text that does not match stays literal (`&1`, `& x`, `x&`, `&&`, `AT&T` with no variable T).

Before this package hbc printed the text unchanged in every case (a silent miscompile for the first group).

Rule now: the parser records every `&name` in a string literal; after the whole program is parsed, a named
rejection is raised when that name is also bound anywhere in the program (PRIVATE, PUBLIC, MEMVAR, LOCAL,
STATIC, a parameter, a loop variable). Text no variable of that name can bind compiles and stays literal,
equal to Harbour (ms01).

Declared limits (named rejection, Harbour capture):

- ms02: PRIVATE string substitution (Harbour substitutes).
- ms03: false reject. The program binds a name used as `&name`, but at run time the variable is not a
  string (or does not exist yet), so Harbour leaves the text literal, e.g. `private n := 5` and `"6 &n x"`.
  The same applies to a program that binds a variable `t` and prints `"AT&T"`, when `t` is not a string.
- ms04: LOCAL of that name; Harbour refuses to compile (E0042), hbc refuses by name too.

Probed with the oracle: bracket strings `[&v]` and escape strings `e"a &v"` also trigger E0042 with a LOCAL
`v`. Only the bracket form is exercised on the hbc side (ms01); `e"..."` is not tested. Names bound only at run time through facilities hbc does not
compile (`__MvPublic`, macro lvalues) cannot occur in a program hbc accepts.

    python tests/macro-string/check.py --compiler target/release/hbc --hbmk2 /path/to/hbmk2
