# HBC split: hb_threadstart arm of cg_expr_inner (round 67, 2026-12-08)

The `hb_threadstart` arm of `cg_expr_inner` was separable whole and
moved to a new module `src/cg_threadstart_builtins.rs` (293 lines) as
dispatcher `handles` + `cg_threadstart_builtin`, same shape as rounds
54-66. One arm in `cg_expr_inner` placed exactly where `hb_threadstart`
was. `hbc.rs`: **33,503 -> 33,259 lines** (-244 net).

## What moved

Old `hbc.rs` lines 17569-17814 (246 lines, 1 arm, 1 name), the arm
right after the round-66 hash run:

- Marshal block: 88 + 16*cells bytes, tid slot written by
  `hbc_thread_boot` (gettid(2), F3: hb_threadID). Each argument becomes
  a Dyn casilla (strings deep-copied, objects retained); the thunk
  converts to the callee's convention on the new thread.
- Static-name path: the published static/lifted path byte for byte
  (`hbc_alloc`, `hbc_thunk_<name>` in the 32-byte slot).
- Dynamic-name path: runtime name lookup, ASCII case-fold without
  modifying the source, lookup stops at NUL/space/tab or 63 bytes,
  unknown/incompatible names fail closed
  ("hb_threadStart: unknown or unsupported function name").
- Literal argument marshalling (F3 (a)): Str/Int/Log/Nil as explicit
  Dyn casillas, no `cg_expr` (Expr::Str unreachable there, Expr::Int
  leaves the format half of the i64 channel stale).
- The Dyn/Obj/Str/StrOwn argument paths (`cg_i64_tagged`,
  `cg_dyn_clone_if_str`, `hrobj_retain`, `hbc_strcpy` with the StrOwn
  temporary freed after the call), padding of unprovided cells with
  NIL, and the `hbc_thread_start` call with its success/failure
  branches (`.Lthf`/`.Lthd`).
- Thunk generation (`THUNK_TEXT`, once per referenced function):
  converts the marshalled Dyn casillas to the callee's parameter
  convention and normalises its return to a Dyn casilla for the
  joiner.

## Separability audit (before touching anything)

- Single contiguous arm, match order preserved.
- `"hb_threadstart"` hits exactly one top-level guard of
  `cg_expr_inner` (checked programmatically over the 146 top-level
  arms); the other `hb_threadstart` occurrences in the file are in
  other functions (`expr_ty` at 20780, `parse_stmts`/`check_stmts`
  thread detection, `thread_sig_supported` uses) or in comments.
  The eleven earlier dispatcher `handles` disjunctions do not include
  it (the `threadstart` hit in `src/cg_hash_builtins.rs` is a comment
  in that module's header naming this arm as the next candidate).
- No `return`/`break`/`continue` in the span (the only "return" is
  inside a comment about the thunk normalising its return), so no
  dispatcher-return equivalence argument is needed.
- Free identifiers only via `super::`: `cg_dyn_clone_if_str`,
  `cg_expr`, `cg_i64_tagged`, `cg_value`, `dyn_expr_owned`, `expr_ty`,
  `fresh_lbl`, `is_builtin`, `obj_fresh`, `thread_sig_supported`, the
  `CLASSES` and `THUNK_TEXT` thread-locals (same pattern as
  `BLOCK_CAPTURES` in round 61), and the AST/codegen types `CgLocal`,
  `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: **0 lines different** (inverse reconstruction checked
  before writing anything).

## Incidents

- The first build failed with `this file contains an unclosed
  delimiter` at the end of the new module: the move script wrote the
  chain-closing `}` but not the function-closing `}` for
  `cg_threadstart_builtin` (the header opens the function, the chain
  close only closes the `if`). One line appended, build clean.
  Lesson: the move-script template must close both the chain and the
  function; verify brace balance of the new module before building.
  The script at `~/workspace/hr-gate67/move67.py` is fixed.
- The gate's first pass ran with `--instrument` (copied from the
  round-66 gate script) and 91 of 124 programs failed identically
  with "--instrument is not supported with threads in this
  increment" -- the moved arm was never reached. A second pass
  without `--instrument` was run over the same 124-program sample:
  107 `.s` per side, 17 expected rejections, 0 differences. Lesson:
  when the moved code is rejected under `--instrument`, the gate
  must also run in normal mode, or the gate proves nothing about
  the moved arm.

## Assembler-identity gate: PASS, 124/124 (both modes)

Sample (`~/workspace/hr-gate67/`, 4 workers, inputs and outputs in
the persistent workspace per the round-64 lesson): 30 first `pos2` +
the 91 `.prg` of `tests/` mentioning `hb_threadstart` as a word
(case-insensitive) + t1523/t1534/t1711. `.s` byte for byte, rc and
stderr identical; `*.stdout` excluded as in round 34.

- `--instrument` pass: 33 `.s` per side, 91 expected rejections
  (all "--instrument is not supported with threads"), 0 differences.
  The moved arm is not exercised in this mode.
- Normal pass (no `--instrument`): 107 `.s` per side, 17 expected
  rejections (object-valued DATA + threads, the
  `threads-start/negative/*` rows, `tstatic1/2_neg_n1`,
  `variadic-header/thread-limit`, `stress`, `block_variable`), 0
  differences. This is the pass that exercises the moved arm.

Before binary `b93a1962...` (post-round-66, saved at
`~/workspace/hr-before-r67/hbc` -- same sha as the round-66 after
binary, confirming the tree was untouched); after binary
`f896ecab...`. `atokens_spec_adapted.prg` is not in this sample, so
each gate pass took only a few seconds.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, **9 warnings** (no change).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes vs its Linux expectation), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`, since
  the emitted `.s` defines its own `_start`).
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditoría fila a fila (1249 exact channels +
  616 expected compile rejections + 127 legacy pos trims + 1 cli
  exact channels = 1993 data rows, all `pass=true`, in
  `gen/linux-full-instrument-r67/results.tsv`); hello, t1523, t1534,
  t1711 `exact channels`.
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo
  `tests/t230_registry_guard.prg`, el guard solo-instrumento
  conocido -- no es regresión, no se tocó.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 57 new notes +
42 new modules** (109 entries in `git status`; `git diff --stat`
reads 4,006 insertions / 23,019 deletions, diff-alignment noise
as in rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
33,259). Remote still at `69fc839` (Win64 ABI, verified by fetch in
this round); no rebase or merge, as instructed. README and
`docs/BASELINE-2026-11-13.md` untouched. No commit, no push.

## Next candidates

The arm right after this run is `hb_threadjoin` (line 17571), then
the remaining `hb_h*` arms (from `hb_hscan`, line 18109), and then
the big arms (`Expr::Send` 312, `valtype` 331, `Call` dbf-result
236, generic `Call` 385, `Bin` 263), each with its own study, no
forcing.
