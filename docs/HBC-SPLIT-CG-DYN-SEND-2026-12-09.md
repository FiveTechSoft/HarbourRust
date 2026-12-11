# HBC-SPLIT-CG-DYN-SEND-2026-12-09

Round 136 (2026-12-09): the `&dyn#` `Expr::Send` arm of
`cg_expr_inner` moved to `src/cg_dyn_send.rs` as dispatcher
`handles` + `cg_dyn_send_builtin`, same shape as rounds 54-135.
Local, no commit, no push.

## What moved

- Single arm, pre-move L15613-L15621 (9 lines: 1 guard, 7-line
  body, 1 closing line, 1 name), confirmed by
  `~/workspace/hr-gate136/audit136.py` -- the figure inherited from
  the round-135 note (L15613) was exact.
- One dispatch arm in `cg_expr_inner` placed exactly where the arm
  stood (after the `cg_dynchain` dispatch arm, before the `cg_send`
  dispatch arm); `mod cg_dyn_send;` after `mod cg_dynchain;`
  (L116).
- `hbc.rs`: 29,441 -> **29,434 lines** (-7 net: 9-line arm ->
  one-liner + mod line).
- Verbatim: **0 lines different** (inverse check in `move136.py`,
  BEFORE writing `hbc.rs` -- round-122 lesson). The module body was
  extracted from the module file, re-indented by 8 and compared line
  by line with the original span body.
- The arm is the FIRST `Send` arm moved (every round-54-135 arm was
  a `Call` arm); it is the inline arm immediately after the
  round-135 splice.

## Audit (audit136.py)

- Single contiguous arm, found by exact guard text
  `Expr::Send(recv, name, _) if name.starts_with("&dyn#") => {`.
  Correction: the same guard text also appears in `expr_ty`
  (L16514 pre-splice), a mirror arm that types the lowered expr --
  the audit restricts the guard search to the `cg_expr_inner` span
  (L15466-L15845), so it hits exactly once.
- 0 `return` / 0 `break` / 0 `continue`; exactly ONE closure --
  `|m|` in the `DYN_SEND_LOWER` lookup -- which captures only
  `name` (a dispatcher parameter) and `ci` (a body local), so it
  moves verbatim (round-120 lesson). Braces 3/3 in the span.
- Body uses `recv` 1, `name` 1, `env` 2, `sigs` 2, `strs` 1, `out` 1
  and `target` 1 times -- every parameter is used, so NONE carries
  the `_` prefix. The third pattern field is `_`, so the dispatcher
  takes NO `args`. Bare `e` ZERO times, so NO extra `e` parameter
  (round-77/79/80/84 lesson).
- Free names: `expr_ty`, `DYN_SEND_LOWER`, `cg_expr_inner`, `Ty` --
  all imported by name via `use super::{...}` (precedent:
  cg_send.rs imports `cg_expr_inner` and `expr_ty`;
  cg_hbc_quit.rs imports a thread-local by name).
- No CODE mention of `"&dyn#"` exists in any src/cg_*.rs
  dispatcher, so no earlier `handles` claims these sends.

## Dispatcher shape

- `handles(name: &str) -> bool` is the plain one-parameter form
  (round-115 precedent): `name.starts_with("&dyn#")`. The
  dispatcher does NOT take `id` (there is no `id` in a `Send`
  pattern at all).
- The dispatcher takes `recv` as `&Expr` plus `name`, `env`, `sigs`,
  `strs`, `out`, `target` -- seven values, no `args`, no `e`.
- Forced deviation, found by the first build (E0308): `name` is
  `&String`, not `&str` -- the body clones it into the
  `(String, u32)` map key (`name.clone()`), and `&str::clone`
  would give `&str`. `handles` still takes `&str` (the call site
  passes `&String`, which deref-coerces). The body itself is
  untouched by this fix; only the dispatcher signature line and a
  header comment changed.
- The dispatch arm is placed exactly where the arm stood -- after
  the `cg_dynchain` dispatch arm, before the `cg_send` dispatch
  arm -- preserving match order. That order matters:
  `cg_send::handles()` takes no arguments, so the `&dyn#` arm must
  stay before it.
- `cg_expr_inner` closes at L15845 pre-splice (fn starts L15466);
  the match is its last statement, so a `return;` in a moved span
  would be equivalent -- moot here, the body has 0 returns.

## Reachability

- The AST still holds the `Send` when it reaches codegen --
  `type_expr` (hbc.rs L9901 post-splice) admits the send, calls
  `lower_dyn_send` (L5825) and stashes the lowered
  `@dynchain`/`@dynchain_d` Call in `DYN_SEND_LOWER` keyed by
  `(name, ci)`, but does NOT rewrite the AST. So every
  `obj:&name(...)` site reaches this arm, which replays the lowered
  expr through `cg_expr_inner` (landing in the `cg_dynchain`
  dispatcher, round 135). `expr_ty` L16507 post-splice mirrors it:
  a `Send` with a `&dyn#` name types as the lowered expr, or
  `Ty::Dyn` when no lowering is stashed. The feature is Linux-only
  -- `lower_dyn_send` L5829 rejects it at compile time on
  Windows/Mach-O/LLVM.

## Semantics

- For each dynamic-send site, the arm replays the lowered chain:
  per-candidate conditional jumps on `lower(name-expr) == "cand"`
  to `.Ldyny{k}_{i}`, a loud stop (or catchable Harbour error 1004
  inside BEGIN SEQUENCE) at `.Ldynsm{k}` when no candidate
  matches, and one `.Ldyne{k}:` join label per site (round-135
  note for the chain shape).

## Coverage: PASS, both modes, before and after

`covcheck136.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, excluding the linked `.exe` files per the round-129
lesson -- `as` records the input `.s` path as an STT_FILE symbol
in the linked binary, so binaries differ by directory even when
the `.s` files are byte-identical): 5 probes in
`~/workspace/hr-gate136/probes/` -- the 4 round-135 probes
(`dyn_value` -> 1 site, 1 candidate, "\n        42";
`dyn_discard` -> 1 site @dynchain_d, 2 candidates, "\n         5";
`dyn_varname` -> 1 site, 3 candidates, "\n         5";
`dyn_nested` -> 3 sites, 6 candidates, "\n         8") plus NEW
`dyn_expr` (`? o:&("Twice")(21) + 1` -> 1 site, 1 candidate,
"\n        43": the dynamic send in value position inside a `Bin`,
a path the round-135 probes did not cover) -- plus the dyndisp
fixture family (`bash tests/dyndisp/check.sh`: 3 positives
byte-exact vs their oracles, 11 named compile rejections, 4 loud
stops, 4 target rejections -- ALL GREEN, on both binaries).

Coverage note: the moved arm emits NOTHING of its own, so its
observable effect is exactly the `@dynchain` emission. The
classifier counts only the label DEFINITIONS `.Ldyne{k}:` (sites)
and `.Ldyny{k}_{i}:` (candidates) -- the jump targets repeat the
same text, so a flat grep would double-count (rounds
108/110/114/118/123 lesson). Every `obj:&name(...)` site reaches
this arm (see Reachability), and there is no other producer of
`@dynchain` Calls, so `@dynchain` sites == Send-arm sites.

## Assembler-identity gate: PASS, 56/56 in both modes

Sample (`~/workspace/hr-gate136/list136.txt`): 30 first `pos2` +
the 5 probes + the dyndisp family (3 positives + 15 rej) +
t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
(45 `.s` per side in each mode; the other 11 are the expected
compile rejections -- the 11 named dyndisp rejections; the 4
loud-stop fixtures do compile and produce `.s`).

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate136/`)

- Build OK in 1m29s, **9 warnings** (`build136.log`, after binary
  sha `7b5b9f08…`); before binary built with a full rebuild
  (`touch src/*.rs`, round-129 lesson) in 1m30s, sha `fe878455…`
  (identical to the round-135 after binary: no tree change since).
- `cargo test --release`: **142/142** (`cargotest136.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1554
  occurrences, unchanged vs round 135 -- this module contains no
  `.L` tokens at all, so it adds nothing to the count).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes (`bytecheck136.log`; the 4 `.out`
  diffs are only the embedded before/after path, round-34 lesson,
  verified normalizing).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1998 lines = 5 + 1993 rows, all `pass=true`,
  `gen/linux-full-instrument-r136/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; 1998 lines, last index 2023; only FAIL
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (`gen/linux-full-normal-r136/`).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Incidents

- The first `move136.py` run failed its inverse assert and wrote
  NOTHING (round-122 lesson working as designed): the script added
  4 extra spaces when assembling the module body -- the dedented
  lines already carry the correct 4-space function-body indent.
  Fixed the assembly line, re-ran, inverse check 0 lines different.
- The first build failed with E0308 (see Dispatcher shape): the
  dispatcher took `name: &str`, but the verbatim body clones it
  into a `(String, u32)` key. Fixed by taking `name: &String`;
  the body is untouched.
- Post-splice line numbers in the module header were corrected
  BEFORE reporting (round-124 lesson): `expr_ty` mirror arm
  L16514 -> L16507, `type_expr` Send arm L9900 -> L9901,
  `lower_dyn_send` L5824 -> L5825, Linux-only rejection L5828 ->
  L5829 (the `mod` line shifts everything after L116 by +1, the
  arm removal shifts everything after L15613 by -8). Rebuilt
  after the comment-only corrections with identical sha
  (`7b5b9f08…`), so the gate results stand.
- The `bytecheck136.sh` final echo still prints "bytecheck135:
  PASS" (the round number in the echo text was not renamed by the
  sed adaptation) -- cosmetic only; the script ran against the
  round-136 binaries and directories.

## Changes and accumulated patch state

- New module `src/cg_dyn_send.rs` (78 lines, measured) and new note
  `docs/HBC-SPLIT-CG-DYN-SEND-2026-12-09.md`. Only `hbc.rs`
  changes in this round (1 `mod` line + the dispatch arm).
- On `45f6b8ca`, uncommitted: **10 modified files + 126 new notes
  + 111 new modules** (247 `git status` entries; `git diff
  --stat` is alignment noise -- the real figure is `hbc.rs`
  52,081 (HEAD) -> 29,434). Remote still `920a742`; the next push
  must rebase onto `920a742`.
- Next candidate: the non-`Call` tail arms of `cg_expr_inner`,
  each with its own study, no forcing -- `Int` (L15620
  post-splice), `Nil`, `Log`, `LNot`, `LAnd`/`LOr`/`Cmp`, `Inc`,
  `Var`, ... -- starting with the arm immediately after the
  splice, the `Int` arm (L15620 post-splice).
