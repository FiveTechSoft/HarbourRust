# Full manifest in --instrument mode (2026-12-08)

The complete Linux-only manifest (`tests/manifest.txt`, 1993 data rows)
had been verified at **1993/1993 in normal mode** only. The full pass in
`--instrument` mode had never been run.

Re-run on 2026-12-08 against main `45f6b8ca` plus the accumulated
uncommitted patch (BUILDING.md, MEMO-1 note, warnings audit + cleanup),
rustc 1.100.1, freshly rebuilt `target/release/hbc`:

- `rustc --edition=2021 -O tools/run_native_manifest.rs -o /tmp/run-manifest`
- `/tmp/run-manifest --compiler ./target/release/hbc --manifest tests/manifest.txt --output gen/linux-full-instrument-r13 --target linux`
  (`--instrument` is the runner's default; no `--normal` flag)
- Result: **1993 / 1993 passed**, 0 failures. Records in
  `gen/linux-full-instrument-r13/` (`results.tsv`, header
  `instrument\ttrue`); per-row audit: 1993 rows with `pass=true`,
  none `false`.

No failures, so no fix and no regression fixture was needed. The
instrumented build changes no program's observable stdout/stderr on any
manifest row.

General verification in the same session: `cargo build --release` OK
(9 warnings, as after round 11), `cargo test --release` 142/142,
`tests/samples/hello.prg` byte-exact (50 bytes) in both normal and
`--instrument` modes, `t1711_dyn_cstr_collision_pos` byte-exact vs its
Linux expectation in both modes.
