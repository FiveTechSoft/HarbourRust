# hbnf DOS version fallback on Linux

The Linux Harbour oracle gives an empty string for `ft_DosVer()`.
The compiler handles direct zero-argument calls in native Linux without
threads or macros. Local functions and EXTERNAL keep precedence. Extra
arguments, indirect targets and other profiles retain the previous path.
This does not identify or emulate a DOS installation.

The gate uses the pinned Harbour driver and its unchanged C dependency.
It compares stdout, stderr and exit status in both ELF modes, including
return type, string length, concatenation, repeated calls and a user
implementation. It does not change the census or the `ft_IsShare` profile.
