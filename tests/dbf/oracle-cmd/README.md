# oracle-cmd: command-form DBF probes (D0)

Harness for the USE / GO / SKIP / FIELD arc (docs: DBF-ARC-PLAN, D6 design note). No compiler change.
- `mkfix.py OUTDIR` writes synthetic fixtures: `people.dbf` (12 rows: C10, N6, N9.2, L, D; rows 4 and 9 deleted) and `empty.dbf` (0 rows). Own generator, invented data.
- `probes/*.prg` use the command forms. `probes/*.expected` are captures of the pinned oracle (harbour/core 694428e1, `hbmk2 -gtstd`, binary only).
- `python3 run.py --hbmk2 PATH [--compiler ./hbc] [--record] [--only NAME]`: oracle-stable check (default), `--record` rewrites expectations, `--compiler` reports MATCH / DIFF / REJECT for our build.
Each later D-package adds its probes here BEFORE implementing.

## parked/
`array_data.prg` + oracle output: class `DATA arr INIT {1,2,3}` with `::arr[i]` and `o:arr[2] := 20`. The oracle accepts it;
our compiler does not (DATA INIT is scalar-only by design, objects own scalar casillas). Parked as a subsystem (per-instance
array allocation and release, index through send); it unlocks 1 census test (objarr). Not part of the runner.
