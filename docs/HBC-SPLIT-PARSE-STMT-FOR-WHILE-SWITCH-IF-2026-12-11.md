# HBC split, round 239 (2026-12-11): parse_stmt_for_while_switch_if

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice

Re-measured after round 238: `real_main` 393 lines,
`parse_stmts` 2,494 (L1272-L3765), `type_expr` 3,302,
`check_stmts` 935 still blocked by its post-match observe
(a signal-returning design would have to prove the observe
runs identically on every path; not needed while cleaner
clusters exist). In `real_main` the byref prescan (~75,
nested fns) is below the 200-450 band and CLI+preprocess
(~220) has the wider splice (many Copy flags, `pos`
borrows). `parse_stmts` is one `while` loop over lines
with a single `match toks[0].clone()`; its arm clusters
measured: KwFor..KwIf 334 (control flow, no guards),
KwLocal..do 217, do..use 330 (guarded Ident arms),
go..memvar 302 (21 outer-loop continues), tail 165. The
KwFor/KwWhile/KwSwitch/KwIf cluster is the best separable
200-450 tramo: four unguarded arms, free locals only the
`parse_stmts` parameters `lines`/`i`/`out`/`depth` plus
per-line `n` (Copy) and `toks` (`&Vec<Tok>` borrowed from
`lines`, kept as `&Vec` so the inline-IIF arm's
`toks.clone()` stays verbatim; shared borrows for
`lines`/`toks`, mutable `i`/`out`), no products beyond
the `out` pushes and `i` advances the arms already make.

## Move

The four arms (334 lines, L1353-L1686, no blank lines:
FOR EACH lockstep/DESCEND/hb_HKeys-hidden-local and
counted FOR with literal/dynamic STEP, WHILE, SWITCH
case collection with folded literals and duplicate
checks, IF/ELSEIF/ELSE folding plus inline-IIF and
comma-sequence conditions) moved verbatim modulo a
4-space dedent to new
`src/parse_stmt_for_while_switch_if.rs` (419 lines with
header), `pub(crate) fn`, free names via `super::`. No
multiline-string continuation lines (0 odd-quote lines,
min indent 12), so every line dedents cleanly. Single
or-pattern replacement arm where KwFor stood (L1353);
`mod parse_stmt_for_while_switch_if;` at L215. The
extracted match closes with a wildcard `unreachable!`
arm (round-226 precedent).

Audit: 36 `return`, all `return Err` (propagated by `?`
in the replacement arm, same Err leaves `parse_stmts`);
3 break and 1 continue internal to arm loops, unchanged;
2 continue target the `parse_stmts` while loop (for-each
done L1436, inline IIF L1643) and become
`return Ok(());` — equivalent because nothing follows
the match inside that loop, so falling out of the
replacement arm reaches the next iteration exactly as
`continue` did. Those two tokens are the only rewritten
tokens in the span; braces 129/129; 2 thread-local
accesses (`CASE_CHR_SITE`, `FOR_INLINE_BLOCKS`)
unchanged, thread-locals stay defined in hbc.rs;
closures capture only arm parameters/locals. The inverse
check (re-indent + un-rewrite) compares 0 lines
different before writing.

hbc.rs 19,818 -> 19,488 (-330 net); `parse_stmts` now
L1273-L3435 (2,163 lines).

## Verification (gate in ~/workspace/hr-gate239/)

- Build release (cargo from ~/.cargo/bin, full touch):
  OK, 9 warnings, before and after.
- cargo test --release: 142/142.
- Coverage probes: 783 = 12 new p239 (forstep,
  foreach, foreach-hkeys, while, switch, ifelse,
  reject-for-noeach, reject-foreach-count,
  reject-switch-dup, reject-case-nonlit,
  reject-if-noendif, reject-while-noenddo; markers are
  the exact raw stdout with 239-specific strings
  including a Chr(92) backslash — FOR STEP literal +
  dynamic sums, FOR EACH single/multi-lockstep/DESCEND,
  hb_HKeys assigning body, WHILE sum, SWITCH
  fall-through with folded integer/string case literals,
  IF/ELSEIF/ELSE + inline IIF — measured on the before
  binary, mode-stable; the six reject probes are
  rejected inside the arms) + 771 controls. PASS before
  and after, both modes, logs byte-identical.
- Assembler gate: 1,370 programs (1,358 + 12 new),
  0 differences in both modes (1,082 with .s instrument,
  1,084 normal; .s absent on both sides counts identical,
  .stdout excluded).
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions, before and after;
  template multiset identical.
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (instrument=false, only
  t230_registry_guard), records in
  gen/linux-full-{instrument,normal}-r239.

## Next

`parse_stmts` 2,163 (L1273-L3435): next arm clusters
KwLocal..do (~217) or do..use (~330, guarded Ident
arms — or-pattern must reproduce the guards exactly,
likely a dispatcher fn taking `id`), else `type_expr`
3,302 (L5740-...) builtin-if runs, or `real_main` 393
byref prescan (~75) / CLI+preprocess (~220);
`check_stmts` 935 (L10401-...) stays blocked by its
post-match observe.
