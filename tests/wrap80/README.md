# tests/wrap80

A `?` whose first row is exactly 80 columns (after `SetPos`, or after earlier `@ r,c SAY` output) leaves the gtstd cursor wrapped on the next row in the oracle. hbc left it at column 80 of the same row, so a following `?`, `??`, bare `?` or the end of the program produced one newline too few (rows 0 to 20), and on rows 21 to 23 the scroll was lost.

119 programs: 7 start positions (SetPos 0,0 / 1,0 / 3,5 / 21,0 / 22,0 / 23,0 / 0,1) x 17 follow-ups (80, 160, 79, 81 chars, 80 + blank, then `?`, `??`, bare `?`, `@ SAY`, SetPos). Each has a fresh oracle capture, stripped (.oracle) and raw (.raw). check.sh compares both, so the trailing newline is pinned.

Before this change 42 of the 119 differed from the oracle even after the usual strip (a missing blank line, a `??` overwriting column 79) and 65 differed raw. After: 0 and 0.

Not touched: `@ r,c SAY` of exactly 80 columns (no trailing newline in the oracle, equal), `?` without any `@ SAY`/SetPos in the program (native path, already equal).
