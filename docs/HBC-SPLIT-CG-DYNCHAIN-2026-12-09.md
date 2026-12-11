# HBC-SPLIT-CG-DYNCHAIN-2026-12-09

Round 135 (2026-12-09): the `@dynchain`/`@dynchain_d` `Expr::Call` arm
of `cg_expr_inner` moved to `src/cg_dynchain.rs` as dispatcher
`handles` + `cg_dynchain_builtin`, same shape as rounds 54-134.
Local, no commit, no push.

## What moved

- Single arm, pre-move L15611-15629 (19 lines: 1 guard, 17-line body,
  1 closing line, 2 names), confirmed by
  `~/workspace/hr-gate135/audit135.py` -- the figure inherited from
  the round-134 note (L15611) was exact.
- One dispatch arm in `cg_expr_inner` placed exactly where the arm
  stood (after the `SelfGet` arm, before the `&dyn#` `Send` arm);
  `mod cg_dynchain;` after `mod cg_setcursor;` (L115).
- `hbc.rs`: 29,458 -> **29,441 lines** (-17 net: 19-line arm ->
  one-liner + mod line).
- Verbatim: **0 lines different** (inverse check in `move135.py`,
  BEFORE writing `hbc.rs` -- round-122 lesson). The module body was
  extracted from the module file, re-indented by 8 and compared line
  by line with the original span body.
- The arm is the FIRST `Call` arm moved that sits EARLY in the match
  (before every round-54-134 dispatcher arm); the dispatch arm
  preserves match order by construction.

## Audit (audit135.py)

- Single contiguous arm, found by exact guard text
  `Expr::Call(id, a) if id == "@dynchain" || id == "@dynchain_d" => {`.
- 0 `return` / 0 `break` / 0 `continue`; exactly ONE closure --
  `|b|` in `msg.bytes().map(|b| b.to_string())` -- which captures
  nothing (only its own parameter), so it moves verbatim (round-120
  lesson). Braces 20/20 in the span.
- Body uses `id` 1, `a` 6, `env` 3, `sigs` 3, `strs` 3, `out` 7 and
  `target` 3 times -- every parameter is used, so NONE carries the
  `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson). Bare `e` ZERO times, so NO extra `e` parameter
  (round-77/79/80/84 lesson).
- Free names: `fresh_lbl`, `cg_cond_jump`, `cg_send_discard`,
  `cg_expr`, `Expr`, `CmpOp` -- all imported by name via
  `use super::{...}`. `Ty` is NOT needed.
- No CODE mention of `"@dynchain"` or `"@dynchain_d"` exists in any
  `src/cg_*.rs` dispatcher (the hits in `cg_ctod.rs`,
  `cg_dbf_result.rs`, `cg_dirmake.rs`, `cg_dispbox.rs`,
  `cg_fclose.rs`, `cg_fcreate_fopen.rs` and `cg_file.rs` are comments
  only), so no earlier `handles` claims these names.

## Dispatcher shape

- `handles(id: &str) -> bool` is the plain one-parameter form
  (round-115 precedent): `id == "@dynchain" || id == "@dynchain_d"`.
- The dispatcher DOES take `id` (the body uses it once:
  `let disc = id == "@dynchain_d";`) and all seven values (`id`,
  `a`, `env`, `sigs`, `strs`, `out`, `target`) -- the widest
  dispatcher signature of the round-54-135 runs.
- `cg_expr_inner` closes at L15845 post-splice (fn starts L15466);
  the match is its last statement, so a `return;` in a moved span
  would be equivalent -- moot here, the body has 0 returns.

## Reachability

- The arm is generated ONLY by `lower_dyn_send` (hbc.rs L5865):
  `obj:&name(...)` on a receiver of a declared class lowers to
  `Call("@dynchain", [name, Str(cand), call, ...])`, one (name, call)
  pair per candidate method of that name and arity; a variable name
  keeps every same-arity method as a candidate (no `const_name`
  filter).
- `type_expr` at L5868 admits `@dynchain_d` (statement position,
  branches typed under STMT_SEND, result `Ty::I64`) and L5877 admits
  `@dynchain` (all candidate branches must return the SAME type, else
  the named error "can reach return different types ... not in this
  increment"); `expr_ty` L16512-16513 mirrors it (`@dynchain_d` ->
  I64, `@dynchain` -> type of `a[2]`).
- The dynamic send itself is admitted at L5907 (`Send` with a
  `&dyn#` name): receiver must be a declared class, else the named
  error "`obj:&name(...)` needs a receiver of a declared class"; the
  whole feature is Linux-only -- L5828 rejects it at compile time on
  Windows/Mach-O/LLVM ("only supported on the Linux target ...").

## Semantics

- For each candidate (name, call) pair, in order, the arm emits a
  `cg_cond_jump` on `lower(name-expr) == "cand"` to
  `.Ldyny{k}_{i}`; if no candidate matches, it jumps to the
  `.Ldynsm{k}` stop block -- inside BEGIN SEQUENCE a catchable
  "Message not found" (Harbour error 1004 via `hbc_seq_throw_error`),
  outside a sequence a loud stop (write the message to fd 2, exit
  60/1). Then each `.Ldyny{k}_{i}:` label emits its candidate call
  (`cg_expr`, or `cg_send_discard` when `disc`, i.e. statement
  position) and jumps to `.Ldyne{k}:`. The `fresh_lbl` counter `k`
  makes the whole `.Ldyny`/`.Ldynsm`/`.Ldyne` family unique per site.

## Coverage: PASS, both modes, before and after

`covcheck135.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, excluding the linked `.exe` files per the round-129
lesson): 4 new probes in `~/workspace/hr-gate135/probes/` --
`dyn_value` (`? o:&("Twice")(21)` -> 1 site, 1 candidate,
"\n        42"), `dyn_discard` (`o:&m(5)` statement -> 1 site
@dynchain_d, 2 candidates, "\n         5"), `dyn_varname`
(`x := o:&m(5)` value position -> 1 site, 3 candidates,
"\n         5"), `dyn_nested` (`? o:&m(o:&m(2))` -> 3 sites, 6
candidates, "\n         8") -- plus the dyndisp fixture family
(`bash tests/dyndisp/check.sh`: 3 positives byte-exact vs their
oracles, 11 named compile rejections, 4 loud stops, 4 target
rejections -- ALL GREEN, on both binaries).

Marker note (rounds 108/110/114/118/123 lesson): the marker is the
label DEFINITIONS `.Ldyne{k}:` (one per site) and `.Ldyny{k}_{i}:`
(one per candidate) -- the jump targets repeat the same text, so a
flat grep would double-count. `? <number>` prints the number
right-aligned in a field of 10.

Coverage corrections against my expectations, not against the code:
(1) a value-position chain whose candidates return different types
is a NAMED compile rejection (dyndisp rej/mixed_types fixture); the
first dyn_varname probe returned `::n` (Dyn) from Add and I64 from
the others and was rejected -- all three now return Dyn (parameter
/ Dyn arithmetic). (2) the nested probe has 3 sites / 6 candidates,
not 2/4: each outer candidate branch re-evaluates the argument
expression, so the inner chain is emitted once per outer candidate
(k=2 in the Twice branch, k=3 in the Thr branch).

## Assembler gate: PASS, 55/55 in both modes

Sample (`~/workspace/hr-gate135/list135.txt`): 30 first `pos2` + the
19 dyndisp fixtures (3 positives + 16 rej) + 4 probes + t1523/t1534/
t1711. `.s` byte for byte, rc and stderr identical (44 `.s` per side
in each mode; the other 11 are the expected compile rejections --
the 11 named dyndisp rejections). Before binary `87c38a9b...`
(post-round-134), after binary `fe878455...`.

## General verification (rustc 1.100.1, logs in `~/workspace/hr-gate135/`)

- Build OK in 2m27s (full rebuild via `touch src/*.rs`, round-129
  lesson), **9 warnings** (`build135.log`); after binary sha
  `fe878455...`, identical across the first build and the logged
  rebuild (comment-only fix to the module header in between did not
  change the binary -- verified by sha).
- `cargo test --release`: **142/142** (`cargotest135.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, **1554
  occurrences**, +6 vs rounds 107-134 -- the new module's header
  comment mentions the `.Ldyny`/`.Ldynsm`/`.Ldyne` label family,
  and the audit also counts comment text, round-120 lesson; no new
  template, no collision).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes (`bytecheck135.log`); the `.out`
  comparison normalizes the embedded before/after `.s` path
  (round-34 lesson).
- Manifest `--instrument`: **1993/1993**, header `instrument true`,
  row-audited (1998 lines = 5 + 1993 rows, all `pass=true`,
  `gen/linux-full-instrument-r135/`).
- Manifest normal (`--normal`, header `instrument false` verified):
  **1992/1993**; 1998 lines, last index 2023; only FAIL
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (the runner exits 1 for that single expected failure).
- Hello, t1523, t1534, t1711 `pass=true` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no rebase
  or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Accumulated patch

- New module `src/cg_dynchain.rs` (137 lines) and this note (175
  lines). Only `hbc.rs` changes in this round (1 `mod` line + the
  dispatch arm).
- Over `45f6b8ca`, uncommitted: **10 modified files + 125 new notes
  + 110 new modules** (245 `git status` entries); the real figure
  is `hbc.rs` 52,081 (HEAD) -> **29,441 lines**. Remote still
  `920a742`; the next push must rebase onto `920a742`.
- Next candidate: the `&dyn#` `Send` arm (L15613 post-splice), the
  inline arm immediately after the splice -- then the remaining
  non-`Call` tail arms of `cg_expr_inner` (`Int`, `Nil`, `Log`,
  `LNot`, `LAnd`/`LOr`/`Cmp`, `Inc`, `Var`, ...), each with its own
  study, no forcing.
