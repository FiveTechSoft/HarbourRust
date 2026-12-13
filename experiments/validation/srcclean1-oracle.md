# Numeric behavior rechecked for documentation provenance

Harbour GTSTD oracle: `694428e1c12f726675b19324d62167fa77d68185` on Linux x86-64. Fresh runs of the following self-authored probes on 2026-12-13 exited 0 with empty stderr. Captures below use Python byte-literal notation. Spaces are significant and there is no final LF. These are behavioral observations, not a source translation or a claim about internal representation. The change does not replace any historical test result or broaden compiler support.

- Width: `LOCAL x := 2147483647, a := {}`; then `AAdd(a, x)` and print `x`, `x + 1`, `a[1]` on separate lines. `b'\n 2147483647\n2147483648\n 2147483647'`.
- Literal: `LOCAL x := 9.999999999999999`; print `x`, `9.999999999999999`, `1.0000000000000001`, `0.10000000000000001` on separate lines. `b'\n        10.000000000000000\n        10.000000000000000\n         1.0000000000000000\n         0.10000000000000000'`.
- Operations: `LOCAL a := 1.20, b := 2.345, x := 9007199254740993, i := 6, j := 3`; print `x == 9007199254740992.0`, `a+b`, `a-b`, `a*b`, `a/b`, `i/j`, `6/3` on separate lines. `b'\n.T.\n         3.545\n        -1.145\n         2.81400\n         0.51\n         2.00\n         2'`. The final two fields distinguish runtime division and a folded expression.

- Signed literal width: print the locals initialized to `12345678901.50` and `-12345678901.50`, then `+ 12345678901.50`, `-(12345678901.50)`, `0000000000123.50` and `-0000000000123.50`. `b'\n12345678901.50\n        -12345678901.50\n12345678901.50\n        -12345678901.50\n          123.50\n      -123.50'`.

The four project-authored sources are in [srcclean1-probes](srcclean1-probes/). Reproduce each with `hbmk2 -q0 -gtstd probe.prg` and capture stdout and stderr separately. The 63z/63zc records retain their historical gate scope; this four-probe replay is not a rerun of those full gates.

## Historical assembly captures

These files preserve the original incident records, including source names
that appeared in emitted comments. The files are historical evidence,
not current implementation guidance. This documentation update does not
edit, regenerate or sanitize the captures. SHA-256:

- [20261031-5085ee9/t528-incident/t528_hget.linux.s](20261031-5085ee9/t528-incident/t528_hget.linux.s): `e66f3bc7019c70fb9240ffa068f3f3603f956b94c2febc4d008a5e5a1afaac5f`
- [20261031-5085ee9/t528-incident/t528_hget.windows.s](20261031-5085ee9/t528-incident/t528_hget.windows.s): `f9e2df877e8426dc7e588c6e092e426e4e75f22ae5bb973d4a399d1966772572`
- [20261031-c0b2a31/t760-fail-evidence/t760_f64_nested_call_arg.s](20261031-c0b2a31/t760-fail-evidence/t760_f64_nested_call_arg.s): `7a13ba4483e482c9e683d994d3949b221a648acddeebaf8aaff7b24cbabda42b`
- [20261031-c0b2a31/t760-fail-evidence/t760_f64_nested_call_arg_w.s](20261031-c0b2a31/t760-fail-evidence/t760_f64_nested_call_arg_w.s): `f7da8a37a6f17072d4ce023d5e591362cf6ab54f4bd2ce6715ec8acb7cfe0557`
