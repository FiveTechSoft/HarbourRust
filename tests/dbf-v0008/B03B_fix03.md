# B03B1 fix03
Len accepts dynamic scalar results from FieldGet and internal field references.
The code generator evaluates the expression once, validates string tags and
reads the length header, releasing the owned temporary on both paths.
Existing array and string paths are unchanged. General dynamic function
results are not extended in this increment (array ownership needs review).
Run cargo build --release, gate.ps1, check_len_field.ps1 and check_memo_win.ps1.
No regeneration of Windows assembly is needed after fix02.
Static source review only: Cargo and Windows execution unavailable here.
