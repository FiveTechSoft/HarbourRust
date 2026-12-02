# ATPIC2: @ TO / @ CLEAR TO / @ BOX on the gtstd console

Forms: `@ r,c TO r2,c2 [DOUBLE] [COLOR "lit"]`, `@ r,c CLEAR TO r2,c2 [COLOR "lit"]`, `@ r,c,r2,c2 BOX s [COLOR "lit"]` (comma form; the oracle rejects `TO ... BOX`).
All positives equal a fresh oracle capture. Model (probes in this directory): single box DA C4 BF B3 D9 C0, DOUBLE C9 CD BB BA BC C8; COLOR ignored; reversed coordinates draw the same box; single cell = top char, single row/column = a line; BOX string chars 1..8 (index min(i,len)), 9th char fills the interior, empty string draws nothing; cursor after TO/BOX = (first row + 1, first col + 1) from the coordinates as written, after CLEAR TO = (first row, first col); idempotent redraw emits nothing; bare `?` over a damaged row does not repaint; program exit ends the open cursor row with one newline per row the cursor sits below the output row.

Declared gaps (not pinned as passing, named in the LEEME):
- A box (or any @ SAY) whose last output row ends at column 80 gets one extra trailing newline at exit; the oracle prints none. Same root cause as the parked `@ 0,78 SAY "ABCD"` trailing-newline item (probes b12, h2).
- `Row()` / `Col()` inside the SAY expression of an @ SAY read the old cursor (the oracle evaluates after positioning); pre-existing, shown by probes c10/c11.
- neg/: multi-item `?` / `??` in a program with boxes (oracle repaints a damaged row once per item), `TO ... BOX`, first row >= 23 (oracle scrolls) stay named compile rejections, rc pinned.
