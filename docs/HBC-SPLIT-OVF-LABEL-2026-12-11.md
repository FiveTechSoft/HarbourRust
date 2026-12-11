# HBC-SPLIT-OVF-LABEL-2026-12-11

Round 205 (2026-12-11): `ovf_label` was separable whole and moved to a
new module `src/ovf_label.rs`, same shape as rounds 166-204 (one module
per fn, shared module/fn name, `pub(crate) fn`, free names via `super::`).

## Pre-move geometry (re-measured on the current tree)

On top of 1a92ed0 (tree identical to remote 544247a) + rounds 201-204
uncommitted, `hbc.rs` 27,729 lines:

- `bigmul_guard` wrapper L17326 (stays).
- `thread_local! LIT_ORIGIN` L17327 (stays).
- `fn ovf_label() -> String` L17328-L17330 (3 lines).
- `fn ovf_jump` L17331 -- next candidate, stays.

Post-splice: `mod ovf_label;` after `mod str_origin_asm;` (L180).
`hbc.rs`: 27,729 -> **27,727 lines** (-2 net: 3 lines removed plus 1 mod
line). New module `src/ovf_label.rs`: 29 lines (26-line header + 3-line
fn). Verbatim: **0 lines different** (inverse check in `move205.py`,
BEFORE writing `hbc.rs` -- round-122 lesson).

## The fn

`ovf_label` strips the `"jo "` prefix off `ovf_jump()`'s output:

- with an OVF site (an UNTRACED statement -- the site stack pushes
  `Some`) it returns the per-statement label `".Lovs{n}"` (created
  lazily by `ovf_jump`);
- without a site (a traced statement pushes `None`) it returns the
  literal `"hbc_static_overflow"`.

The label is the bigmul guard's trap: the guard emits `jae {trap}` /
`ja {trap}` in its double path, `ovf_jump` emits `jo {label}` for the
imul, and `ovf_stmt_end` emits the stub `.Lovs{n}:` + location + `jmp
hbc_static_overflow` after the function. In practice `ovf_label` never
creates the label itself: at all four call sites an `ovf_jump()` call
immediately precedes it (same statement), so the label already exists
and `ovf_label` only reads it -- but its contract (via `ovf_jump`)
still creates it if called first.

## Audit (~/workspace/hr-gate205/audit205.py, AUDIT205 OK)

Single contiguous fn span; 0 return/break/continue, 0 closures, braces
1/1, no `.L` labels in the span; the only free name is `ovf_jump`
(still in `hbc.rs`, via `super::`). Four call sites, all `let t =
ovf_label();` in other modules, all already importing `ovf_label` via
`super::` (it now denotes the module -- round-200 precedent), qualified
to the module path: `src/cg_bin_expr.rs:248` (imm path), `:280` (slot
path), `:315` (generic spill path) and `src/cg_index_builtins.rs:107`
(`*=` path). No call sites inside `hbc.rs` itself. Note: this makes
`src/cg_index_builtins.rs` a 7th modified file in the accumulated patch
(it was untouched by rounds 201-204).

## Coverage: PASS in both modes, before and after

`probe205.py`, PROBE205 OK on both binaries; `probe205-before/` vs
`probe205-after/` byte-identical excluding `.bin`/`.exe` (round-129
lesson): 348 probes (9 new p205 + 339 controls p204...p169).
Correction: the round-204 report said 340 probes, but `probe204.py`
contains 339 entries -- the count here is measured from the file.

New probes (`~/workspace/hr-gate205/probes/`, markers measured on the
before binary with `measure205.py`, mode-stable; markers are whole-file,
label DEFINITIONS for `.Lovs`, round-135 lesson):

- p205-assign: untraced Assign `a := a * 3` (imm path) -- 1 label def,
  1 `jo .Lovs`, 1 `jae .Lovs`, 1 `ja .Lovs`, statics 0 -- prints 21.
- p205-qout: traced `? a * 3` -- no label, statics 1/1/1 -- prints 21.
- p205-two: two untraced assigns -- 2 label defs, 2 jo, 2 jae, 2 ja --
  prints 21, 42.
- p205-slot: untraced `a := a * b` (slot path) -- 1 each -- prints 42.
- p205-gen: untraced `a := a * (b + 1)` (generic spill path) -- 1 label
  def, TWO `jo .Lovs{n}` (the spill path re-checks), 1 jae, 1 ja --
  prints 48.
- p205-index: `a[1] *= 7` (cg_index_builtins site) is a TRACED statement
  -- no label, statics 1/1/1 -- prints 42.
- p205-plus-ctl: `a := a + 3` emits `ovf_jump` (add overflow) but NO
  bigmul guard -- 1 label def, 1 jo, 0 jae/ja -- prints 10. This is the
  discriminator: `+` reaches `ovf_jump` but never `ovf_label`.
- p205-dyn-ctl: Dyn `*` goes through `cg_dyn_dyn_mul`, whose trap is its
  own `.Lcsbm{k}` -- 0 ovf markers of any kind -- prints 21.
- p205-ovf: untraced assign overflows i64: `jo .Lovs0` fires -> stub ->
  `hbc_static_overflow`, rc 1 with the overflow message + callstack at
  line 3 (the assign).

## Assembler gate: 874/874 PASS in both modes

`gate205.sh` / `list205.txt`: the 827-program list of rounds 201-204
plus the 47 unique p201-p205 probe files (deduped by basename -- the
p203 files also sit in `hr-gate204/probes/`). 690 with `.s` in
`--instrument`, 692 in normal, 0 differences; before binary
`ada0a2ca...` (same sha as the round-204 after binary -- the tree was
unchanged between rounds; rebuilt from the current tree and compared),
after binary `5962817d...`.

## Verification

- Build OK 1m28s rustc 1.100.1, 9 warnings (`build205-after.log`; the
  before binary was built the same way with `touch src/*.rs`,
  round-129 lesson, in 1m27s).
- `cargo test --release`: **142/142** (`cargotest205.log`).
- Hello byte-exact (50 bytes), t1711 (41 bytes), t1523 (73 bytes), t1534
  (26 bytes), before vs after identical in both modes
  (`bytecheck205.log`).
- Label audit 0 collisions (539 templates, 1595 occurrences, +2 vs
  rounds 201-204 -- the two `.Lovs{n}` mentions in the new module's
  header comment, round-120 lesson: the audit counts comment text, not
  a new template or collision).
- Instrument manifest **2010/2010** row-audited (header `instrument
  true`; `results.tsv` 2015 lines = 5 header + 2010 data rows, all
  `pass=true`).
- Normal manifest **2009/2010** (header `instrument false`; 2015 lines;
  2009 rows `pass=true`, only FAIL `t230_registry_guard`).
- Remote verified at start and end: 544247a, no changes; no rebase or
  merge. No commit, no push. Gate inputs and before binary in
  `~/workspace/hr-gate205/`.

On top of 1a92ed0 (tree identical to remote 544247a), uncommitted: 7
modified files (`src/hbc.rs`, `src/cg_bin_expr.rs`, `src/cg_cstr_dyn.rs`,
`src/cg_str_dyn_helper.rs`, `src/cg_hb_cstr.rs`, `src/cg_str_hbntos.rs`,
`src/cg_index_builtins.rs`) + 5 new modules + 5 new notes (17 `git
status` entries; `gen/` ignored). Rounds keep accumulating locally; the
next push is prepared with another rebase over remote main.

Next candidate: the next codegen fn after `ovf_label` in `hbc.rs` order:
`ovf_jump` (L17329 post-splice), then `ovf_stmt_end` (L17344
post-splice). When `ovf_jump` moves in round 206, the call in
`ovf_label.rs` must qualify to `ovf_jump::ovf_jump()` (noted in the
module header).

## Lesson of this round

After generating a probe file with a raw-string transform, verify the
escapes with Python (`chr(92)` counts), not with a shell `grep` full of
backslashes: my `grep -c '\\\\n'` check returned a spurious 0 while the
file visibly contained `\n` literals (shell-quoting artifact), and the
Python check is the one that proved 0 doubled escapes and 584 single
ones. The transform itself was safe because the inserted block was a raw
string (round-204 lesson applied).
