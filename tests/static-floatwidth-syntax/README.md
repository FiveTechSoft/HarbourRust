# Float literal width syntax coverage

Original MIT. Tests-only supplement to90e0c3b9, compiler71f49aad unchanged.
15 exact stdout/stderr/rc triples across3sources x5modes: unary + (adjacent
and spaced), whitespace around token/parentheses/minus, non-boundary positive
and negative wide values and leading-zero integer parts.
15 compile-rejection checks across3sources x5modes: exponent lower/upper and
space INSIDE number. Oracle hbmk2 build rc6 on all3; compiler rc1. These are
not runtime comparisons and do not claim identical diagnostics.

Token contract from lexer: Float strings are contiguous digits.digits or
normalized0.digits. Whitespace is outside tokens; unary + is dropped by factor;
minus folds a negative string. Exponent notation and internal whitespace do
not reach float_literal_width. Its domain is lexer-normalized decimal literals,
not arbitrary numeric text supplied by a caller.

Oracle provenance: harbour/core694428e1c12f726675b19324d62167fa77d68185.
Fresh GTSTD captures distinguish width by spelling and sign. The measured
`12345678901.50` and spaced unary plus print without leading spaces, while
`-(12345678901.50)` and the negative literal print with eight leading spaces.
For `0000000000123.50`, the positive field starts with ten spaces and the
negative field with six. HarbourRust models positive written width and
negative value width in this syntax domain. The captures establish output,
not the reference compiler's implementation. See
[`srcclean1-oracle.md`](../../experiments/validation/srcclean1-oracle.md).
No arbitrary token input support.

No code changed. Existing block capture n+1.0 rejection is generic, unchanged.
No full Linux manifest, performance, FullLLVM or fatal-unwind closure.
