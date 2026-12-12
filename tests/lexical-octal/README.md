# Three-digit octal escapes in source literals

The source lexer accepts `\ooo` with three octal digits and a value no
larger than 255 inside `e"..."`. The full decoded literal must be valid
UTF-8. The existing string representation and emitter stay unchanged:
ASCII controls, including NUL, count as one byte; a multibyte UTF-8
character can be written with one octal escape per byte.

One- and two-digit octal, values above 255, hexadecimal escapes, and
invalid UTF-8 remain rejected. Preprocessor stringification and M1's
lexer for expanded macro text retain their prior rules. This does not
admit the original HBAMF test: it still needs arbitrary byte strings and
its AMF/HBTEST dependencies.

Run `check.py` with the candidate compiler, baseline compiler, pinned
Harbour `hbmk2`, the Harbour source root, and a fresh output directory.
The gate compares both ELF modes to fresh Harbour bytes.
