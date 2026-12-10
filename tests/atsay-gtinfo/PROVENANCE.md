# ATSAY with literal hb_gtInfo

Run on Linux: `python3 tests/atsay-gtinfo/check.py /path/to/hbc /path/to/hbmk2`.
All sources are synthetic HarbourRust fixtures, not copied from the Harbour corpus. Reference: Harbour core `694428e1c12f726675b19324d62167fa77d68185`, `hbmk2 -q0 -gtstd`, stdin `/dev/null`, stdout and stderr captured separately, `LC_ALL=C`. The numeric selector IDs are the constants in the pinned public `hbgtinfo.ch` header: FONTSIZE=4, FONTWIDTH=5, DESKTOPROWS=20, DESKTOPCOLS=21, CODEPAGE=25. The reference `hbmk2` binary used for the recorded captures has SHA-256 `3460369511b73a3c7a315da6f3b424a688a5840ce0e041e1c12ed1987fb4800b`.

`expected.json` pins the raw reference streams and exit codes for `literal_gtinfo`, `nested_break` and `recover_using`. The harness builds and runs the reference again; it neither strips whitespace nor merges streams. `uncaught_trace` and the compile-rejection cases pin native behavior from HarbourRust base `67a58243291dcfc88d8225c754be34cb477a534e`, not from the candidate. The `ValType` homonyms fail to type-check on the native base and candidate; Harbour rejects the redefinition with E0008. The uncaught native error pins three frames and rc 1; it is not a Harbour error-parity claim.

This change does not address the pre-existing native runtime failure for `? NIL` in a program that uses `MaxRow()` (`Type error: NIL used as a number` in the screen print helper). This is separate from the terminal addition error used to check callstack preservation.
