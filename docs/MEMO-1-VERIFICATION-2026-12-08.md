# MEMO-1 verification (independent re-check, 2026-12-08)

Upstream commit `a3a133e` (MEMO-1, already in main) claims: dBASE III memo
tables (version byte `0x83` plus a sibling `.dbt`) open **read-only on Linux**;
memo field `M` (width 10) reads as a character string from 512-byte `.dbt`
blocks, text ending at the first `0x1A`; a block past the end of the file
reads as empty; opening for writing, a non-right-aligned-digit reference,
and a missing `.dbt` are rejected by name. Windows blob unchanged (still
rejects `0x83`).

Re-verified on 2026-12-08 against main `45f6b8ca`, rustc 1.100.1, with the
repo's own fixtures (`tests/dbf-memo/gen.py`, oracle captures):

- `bash tests/dbf-memo/check.sh ./target/release/hbc`: **ALL GREEN, 10/10**
  (7 positives byte-equal to the oracle captures: ok, past_end, zeros,
  block0, padded, dbt_cut, dbt_header_only; 3 named rejections:
  bad_ref_letters, bad_ref_left, no_dbt).
- Read-only, checked directly: sha256 of `mm.dbf`/`mm.dbt` identical before
  and after running the `ok` fixture program.
- Writable open rejected by name: `dbUseArea(..., .F., .F.)` on a memo table
  fails with `hbc: DBF open rejected: memo table (0x83) opened for writing:
  memo tables are read-only in this increment`, exit code 1.
- Linux blob fresh: `python3 tests/dbf/oracle-cmd/verify_linux_blob.py`
  reports 0 STALE; `generated/hrdbf_linux.s` asm_sha256
  `a744729bef6022c0eaa2c30f3919b73117a5ab473bfded6907f3c5311490a211`,
  matching the MEMO-1 commit message.

No bug found, no code change. General verification in the same session:
`cargo build --release` OK (18 warnings, as before), `cargo test --release`
142/142, `tests/samples/hello.prg` byte-exact (50 bytes, stderr empty),
`t1711_dyn_cstr_collision_pos` byte-exact vs its Linux expectation.

Not verified: the Windows side (no Wine here); the documented Windows blob
still rejecting `0x83` is taken from the commit message, not measured.
