# V0007 FIX01
Apply over V0007 preliminary. The example passed a numeric third argument to UI_BrowseAddCol and zero width. Correct signature: (browse, title, field, width, alignment). The example now uses three columns, three rows, diagnostics and four theme buttons. KMANAGER has a distinct alternating row color and theme changes request native list item redraw. Native selection remains controlled by Windows. No ABI changes. Header colors, rounded buttons, form backgrounds, font and SYSTEM integration remain pending. Search field is visual only.

Validation: Linux mock ABI regression including theme switches and form override, and Win64 assembly with clang. Cargo and native Windows UI not tested here. Expected diagnostics: 3 columns, 3 rows, Cafe, GUI error 0.
