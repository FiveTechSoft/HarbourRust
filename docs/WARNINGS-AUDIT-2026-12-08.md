# Build warnings audit — 2026-12-08

`cargo build --release` (rustc 1.100.1) reported **18 warnings**.
Round 2 had cut 53 → 18 and left these as "intentional scaffolding /
defensive patterns" without a per-item record. This note is that record.

Result of this audit: **9 warnings removed as safe noise, 9 kept as
intentional**. After the cleanup the build reports **9 warnings**,
`cargo test` still 142/142, hello and t1711 byte-exact.

## Removed (9 warnings) — dead code, no behaviour change

| # | Location (at audit time) | What it was | Why it was safe to remove |
|---|---|---|---|
| 1 | `src/hbc.rs:12209` | `unreachable pattern`: `DArrS` alternative in an `AScan` match arm | Shadowed by the `(Ty::DArrS, Ty::Block(..))` arm directly above it; the alternative could never fire. Trimmed the alternative only. |
| 2 | `src/hbc.rs:12210` | `unreachable pattern`: `DArrS` alternative in the next `AScan` arm | Same shadowing as #1. Trimmed the alternative only. |
| 3 | `src/hbc.rs:19417` | `EligW` fields `user_fns` and `ext` never read | `producer_bad` types expressions with `expr_ty` directly and never consults these sets; they were scaffolding from the arena-eligibility design. Removed the fields, the two locals that fed them, and the now-unused `externs` parameter of `arena_eligibility` (plus its call-site argument). |
| 4 | `src/hbc.rs:19433` | `EligW::ty_of` never used | Thin wrapper over `expr_ty` with no callers (see #3). |
| 5 | `src/hbc.rs:39529` | `EXT_DISPATCH_LINUX` never used | Pre-H2.0 name-lookup dispatcher (walked `__start_hbhbr_funcs`). The live EXTERNAL path emits per-name `hbc_fn_<name>` thunks that call `HBHBR_FN_<NAME>` directly (H2.0 decision). Removed the ~84-line const and its comment; fixed the two stale comments that still named `hbc_ext_dispatch` (`src/hbc.rs`, EXTERNS comment and `cg_ext_call` comment) and the stale bullet in `docs/EXTEND-BRIDGE.md`. The dated `docs/EXTEND-BRIDGE-H2-BINDING.md` still describes the old flow as history and was left alone. |
| 6 | `src/pp.rs:33` | `Def.dup` never read | Write-only (`dup: 1` at 13 construction sites). The b37f "one #untranslate removes ONE instance" semantics it claimed to carry actually live in `remove_rule_kind` over `Vec<Cmd>`. Removed the field, its comment, and all 13 initializers. |
| 7 | `src/hasm.rs:494` | `Enc::rexw`, `modrm_operand`, `rex_bits`, `push_rex` never used | Older encoder path, superseded by the free functions `rex_byte` / `rex_for` / `emit_modrm` (`rex_bits` was only called from `push_rex`). `Enc` itself stays: `eval` is used by the live encoder. |
| 8 | `src/hasm.rs:649` | `force8_of` never used | Duplicates the `ext8` closure inside `rex_for`. |
| 9 | `src/module_static.rs:113` | `is_shared_array` never used | No callers anywhere (binary crate, so no external users). The shared-array concept is still documented at `array_base` below it. |

## Kept (9 warnings) — intentional, do not "fix" by deleting

| # | Location | What it is | Why it stays |
|---|---|---|---|
| 1 | `src/hbc.rs:32803` (now 32798) | `Ty::Dyn if false => unreachable!()` in a `match` on the stored value's type | Deliberate defensive assertion: the `Dyn` arm is handled above, and this arm documents that reaching it is a compiler bug (panic) rather than a silent type error (the `_` arm). Deleting it would change panic-vs-type-error behaviour if `Dyn` ever arrived here. |
| 2–6 | `src/dyn_float.rs:3,4,5,8,9` | `KIND`, `HEAP_MARKER`, `HEAP_TAG`, `is_heap`, `bridge_count` never used (in a normal build) | The Dyn kind-5 heap representation contract, documented at the top of the file. They *are* used — by the `#[cfg(test)]` unit tests in the same file (`c_contract_matches_reserved_bits`, `marker_does_not_confuse_other_kinds`, `count_capacity_is_not_a_count`), which pin the constants against `runtime/hrdyn.h`. `cargo build` excludes test code, hence the warnings. (`BRIDGE_HEAP_CAP` and `MAX_ARGC` from the same file are used in production code.) |
| 7 | `src/harm64.rs:2088` | `assemble_macho_arm64` never used (in a normal build) | Convenience wrapper over `assemble_macho_arm64_ext(src, None)`; production calls `_ext` directly. Used by the `#[cfg(test)]` tests in the same file. |
| 8 | `src/hmacho.rs:29` | `from_elf` never used (in a normal build) | Production Mach-O path uses `from_elf_dyld`. `from_elf` is exercised by the `#[cfg(test)]` tests in the same file and by `tests/hasm-sse2/driver.rs`. |
| 9 | `src/hmacho.rs:102` | `darwin_asm` never used (in a normal build) | Exercised by the `#[cfg(test)]` tests in the same file (syscall-number translation checks). |

## Method

Listed with `cargo build --release` after `touch src/*.rs` (rustc
1.100.1), then checked each symbol with `grep` over `src/` and `tests/`
for callers, including `#[cfg(test)]` use. Each removal group was
verified separately with `cargo build --release` + `cargo test
--release` before moving to the next group. Final state: 9 warnings,
142/142 tests, hello and t1711 byte-exact, full Linux-only manifest
re-run (see round-11 report).
