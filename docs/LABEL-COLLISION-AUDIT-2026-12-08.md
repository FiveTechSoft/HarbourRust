# Label-collision audit — 8 December 2026

This is a dated audit note. It records two real assembler-label
collisions found in rounds 4–5, the fixes, and the re-audit that shows
zero collisions afterwards. It does not rewrite
`docs/BASELINE-2026-11-13.md`, which is a dated record of the 13–14
November 2026 integration state.

## Why labels can collide

Every generated label that needs a fresh number comes from one global
counter, `fresh_lbl()` (`src/hbc.rs:1061-1062`, `LBL_ID`, an
`AtomicUsize` starting at 0, incremented on every call). A label is a
literal prefix plus the decimal counter, for example `.Lft24` or
`.Lcsi28`. Two different templates collide when some counter assignment
renders both to the same string: template A with prefix `.Lft2` at
counter 4 renders `.Lft24`, and template B with prefix `.Lft` at
counter 24 renders `.Lft24` as well. The assembler then fails with
`symbol '.Lft24' is already defined`, and the program does not build
at all. The failure is loud (a build error, never a wrong program),
but it is still a real bug: a correct program is rejected.

## Method

All `.L...` label templates were extracted from `src/*.rs` — literal
prefix plus one or more counter slots written as `{name}` (Rust
format) or `@K@` (manual substitution). Templates whose slot holds a
string (for example `{fname}`) are not `fresh_lbl()` counters and were
excluded. Two checks were run over the extracted templates:

- Brute force: render every template with k in 0..999 (one slot),
  0..99 x 0..99 (two slots), 0..29^3 (three slots), and look for
  duplicate rendered names across different templates.
- Syntactic: template A can collide with template B, for some counter
  value regardless of range, when one literal prefix extends the other
  by digits only and the suffixes match.

The check is reproducible with the committed script
`tools/audit_labels.py` (exit 0 when no collision is found, 1
otherwise). The original round-5 audit counted 559 template
fragments, 1564 occurrences and 533 pure-integer skeletons; an
independent re-run for this note counted 533 distinct templates and
1543 occurrences with the same extraction rules, and the same result:
zero collisions after the fixes below.

## Collision 1: AFill (round 4)

| | |
| --- | --- |
| Templates | `.Lft@K@` vs `.Lft2@K@`, in the AFill template (`src/hbc.rs`, around line 33740) |
| Rendered clash | counter 4 on `.Lft2` and counter 24 on `.Lft` both render `.Lft24` |
| Trigger | `tests/t1523_afill_dyn_pos.prg`: its five AFill calls take counters 4, 24, 44, 69, 75, so 4 and 24 collide exactly; `tests/t1534_afill_cellrhs_pos.prg` fails the same way |
| Failure | `as` rejects the generated `.s`: `symbol '.Lft24' is already defined` |
| Fix | `.Lft2@K@` became `.Lftb@K@` (`src/hbc.rs:33778`, `33780`; two lines), the same renaming criterion as collision 2: replace the ambiguous trailing digit by a letter |
| Verification | Both programs compile (ELF direct and `--instrument` plus `as`/`ld`), run byte-exact against their `.linux.out` expectations, and the full Linux-only manifest went 1992/1992 after the fix |

## Collision 2: Dyn `hb_CStr` (round 5)

| | |
| --- | --- |
| Templates | `.Lcsi{k}` in `cg_cstr_dyn`, `hb_CStr(Dyn)` (`src/hbc.rs:27403`, label at 27406/27411), vs `.Lcsi1{k}` / `.Lcsi2{k}` in `cg_dyn_dyn_plus` (`src/hbc.rs:29006`, labels at 29021) and `cg_dyn_dyn_mul` (`src/hbc.rs:29053`, labels at 29061), Dyn+Dyn `+`/`-`/`*` |
| Rendered clash | counter 8 on `.Lcsi2` and counter 28 on `.Lcsi` both render `.Lcsi28` |
| Trigger | A Dyn float addition followed by `hb_CStr` of the operands (new regression fixture `tests/t1711_dyn_cstr_collision_pos.prg`, see below). The intermediate `hb_CStr` consumes exactly one `fresh_lbl`, which puts the `cg_cstr_dyn` counter on 28, over `.Lcsi2{8}` |
| Failure | Before the fix, `as` failed with `symbol '.Lcsi28' is already defined` (`.Lcsi28:` defined twice in the generated `.s`, around line 1140) |
| Fix | `.Lcsi1{k}` became `.Lcsia{k}` and `.Lcsi2{k}` became `.Lcsib{k}` (`src/hbc.rs:29021`, `29061`; two lines, eight renames). `.Lcsi{k}` itself was not touched |
| Verification | The trigger compiles, `as`/`ld` succeed, the labels are now distinct (`.Lcsia8`, `.Lcsib8`, `.Lcsi27`, `.Lcsi28`, each defined once), it runs with exit 0 and output `1.75  0.25  1.5`, and the full Linux-only manifest stayed 1992/1992 |

## Result after the fixes

- Brute-force collisions: **0**. Syntactic collisions: **0**.
- No occurrence of the old names (`.Lft2`, `.Lcsi1`, `.Lcsi2`)
  remains anywhere in `src/` (grep, 8 December 2026).
- The only literal prefixes ending in a digit are `.Llen16/18`,
  `.Llenc16` and `.Lwt8/9/18/19`, and none of them has a partner
  template it could collide with (there is no `.Llen1`, `.Lwt`,
  `.Llenc1`, and so on).

## Regression fixtures

- Collision 1 is pinned by the existing manifest rows
  `t1523_afill_dyn_pos` and `t1534_afill_cellrhs_pos` (`pos2`).
- Collision 2 is pinned by the new manifest row
  `t1711_dyn_cstr_collision_pos` (`pos2`, added with this note):
  `tests/t1711_dyn_cstr_collision_pos.prg` with Linux and Windows
  expectations under `tests/expectations/qout/`. It is the round-5
  trigger verbatim. Adding it grows the manifest by one row (data
  rows 1992 to 1993, executable rows 1374 to 1375), so
  `EXPECTED_MANIFEST_ROWS` in `tests/run_macho_arm64.py` was bumped
  1374 to 1375 with a comment line, in the same style as the
  previous increments recorded above that constant; the README
  inventory counts (2007 rows, 1374 executable, dated to main
  `2a10dc2`) need a one-line sync at push time.

## Limits

- Linux x86-64 only: every run above was compiled and executed on
  Linux x86-64. The Windows expectations (`*.windows.out`) were not
  executed here. Wine is not installed in this environment, so no
  Wine run was made and no native Windows run is claimed for the
  fixture.
- The audit covers label templates extractable as literal `.L...`
  text with `{...}` / `@K@` slots in `src/*.rs`. Labels assembled
  from dynamic format strings outside that extraction are outside
  the audit.
- Zero collisions is a statement about label *names*, not about
  label correctness in general: a label can still be wrong (point
  at the wrong place) without colliding.
- The audit is a snapshot: any new label template added later
  should be re-checked with `tools/audit_labels.py` before landing,
  because a new `.Lx2`-style suffix can reintroduce the same shape
  of collision silently.

## Note

- The baseline record in `docs/BASELINE-2026-11-13.md` is preserved
  as written; this note is an addition dated 8 December 2026, not a
  revision of it.
- The audit script `tools/audit_labels.py` is committed with this
  note so the check survives: the round-5 audit scripts lived in
  `/tmp` and were lost when the VM restarted.
- If a collision reappears, the failing `as` message names the
  duplicated label, and the two templates that render it are found
  by grepping that label's prefix in `src/`.

Audited 8 December 2026.
