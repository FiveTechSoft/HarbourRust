# MACRO-N3I: macro name terminated by a dot, and text substitution before `&`

The tokenizer now accepts `&name.` (the dot ends the macro name, and a following identifier is appended as text: `&p.5` is `&(p+"5")`) and `prefix&name` (same as `&("prefix"+name)`, `prefix&name.` too). Both then follow the existing macro path, so a PRIVATE/PUBLIC text variable is needed (MACRO-N1) and the result is evaluated by the existing evaluator.

Before, `&n.` stopped with "unterminated dotted word" and `v&i` with "trailing tokens after expression".

Own fixtures (tests/macro-n3i/ok, 10): compile and equal to a fresh capture of the oracle (harbour/core 694428e1c, -gtstd). Not done: `&n..T.` style (a dot followed by another dot), macro inside strings, `&n.` with a LOCAL text variable beyond the existing LOCAL path.
