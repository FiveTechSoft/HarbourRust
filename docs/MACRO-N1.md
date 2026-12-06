# MACRO-N1: macro text read from a PRIVATE or PUBLIC variable

`&c`, `&(c)`, `IF &c`, `DO WHILE &c` and `? &c` now compile when the text is a memvar (a value whose type is only known at run time). Before, the compiler rejected them with "macro text must be a string".

Run time: if the memvar holds a string, it is evaluated by the same evaluator that already served LOCAL strings. If it holds any other type, the program raises "Argument error" (the same failure path as Val with a non-string argument). The oracle opens a dialog for this error and hbc does not; this is the registered failure-mode difference and is not claimed equal.

Measured against the oracle (harbour/core 694428e1c, `-gtstd`): 14 own fixtures in `tests/macro-n1/ok`, 9 already equal with the base and 5 new (`c02`, `c03`, `c09`, `c19`, `c20`). `tests/macro-n1/check.sh HBC` and `check_oracle.sh` compare them.

Not done, each measured as a failing own fixture: `&n.` and `v&i` text interpolation, `&x := v` and statement `&c`, calls inside macro text (`Len`, user functions), assignment inside macro text, codeblock and array literals in macro text, undeclared variable and syntax errors as run-time errors (the oracle shows a dialog), `FOR` with a PRIVATE loop variable.
