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

Package MAb (C2 review of MA) adds one program per form and fixes in 3 insertions in hbc.rs (RECOVER USING at two parse sites, FIELD names), MAc a fourth (file-level STATIC):

- Forms, one program each, all rejected by name where Harbour substitutes: single quotes (ms05), brackets (ms06),
  e"..." (ms07), concatenated literals (ms08), `a&&v1` with v1 bound (ms09).
- `&(`, `&{` and `&[` inside a literal are not macro text: Harbour leaves them literal and hbc equals it (ms11).
- Bug fixed: a RECOVER USING variable (ms10) and a FIELD name (ms12) of the same name were not counted as bound
  names, so hbc accepted both. Harbour substitutes the RECOVER USING string (`t zz`) and gives E0042 for FIELD.
  Both are now named rejections.
- E0042 in Harbour, named rejection in hbc: FIELD (ms12), block parameter (ms13, `{|v1| "t &v1."}`), FOR EACH variable (ms14),
  function parameter (ms15).
- False reject (ms16): `MEMVAR v` never assigned; Harbour leaves the text literal.
- PARAMETERS (ms17): Harbour substitutes (`t q`); hbc rejects PARAMETERS in that position for another reason.

Package MAc (second C2 round):

- ms18: block parameter `{|v1| "t &v1."}` with no PRIVATE. Harbour E0042. hbc rejects the block body shape
  ("codeblock bodies ...") before the macro rule, so the block parameter is not what pins it; ms13 (with a PRIVATE) is.
- ms19: file-level STATIC `v` with "&v.": Harbour E0042. hbc ACCEPTED it (false accept, silent miscompile). Fixed
  (fourth insertion in hbc.rs: module STATIC names count as bound).
- ms20: TRY/CATCH e is an hbc extension; Harbour core gives E0020/E0030 syntax errors, so a Harbour capture of
  substitution cannot exist. The catch variable already counts as bound (same insertions as RECOVER USING); pinned as
  an hbc-only rejection.

    python tests/macro-string/check.py --compiler target/release/hbc --hbmk2 /path/to/hbmk2
