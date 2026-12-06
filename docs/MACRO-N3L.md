# MACRO-N3L: macro lvalue `&name := expr` and `&(text) := expr`

The statement stores the value into the PRIVATE/PUBLIC variable whose name is the text (a string literal, a LOCAL or memvar string, or a concatenation). It creates a PRIVATE when the name is new, like the oracle. A LOCAL of the same name is not touched (the oracle keeps it at its old value; fixture f02). The value may be an integer, float, string, logical or date expression.

Implementation: the parser turns the statement into an `IF` with an internal `__mvput(name, value)` condition and empty branches, so no new statement kind is added. Code generation calls the existing memvar put routine. A name that is not a string, or a name the memvar store refuses, raises "Argument error" (the oracle shows a dialog: registered failure-mode difference, not claimed equal).

Own fixtures (tests/macro-n3l/ok, 7): compile and equal to a fresh capture of the oracle (harbour/core 694428e1c, -gtstd).

Not done, each still rejected by name or measured as different: statement `&c` with assignment or call text (needs the macro evaluator in hrmacro.c, parked), `&n += v`, `&n++`.
