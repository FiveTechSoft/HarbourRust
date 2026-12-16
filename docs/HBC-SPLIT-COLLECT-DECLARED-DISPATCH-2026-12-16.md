# HBC split round 344: collect_declared whole body (2026-12-16)

Local only, on e2cfbbc9 plus the rounds 337-343 patch (push-prep11;
rounds 327-336 confirmed pushed as remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no rebase/merge. This is the EIGHTH
round of the 337-346 batch: rounds accumulate uncommitted in local; push
preparation comes at batch close (transplant onto the then-current
remote HEAD plus full re-verification), per Antonio's standing
instruction of 2026-12-14 to push everything pending without waiting to
be told.

Remote HEAD cb68eac by ls-remote at the start and cb68eac by ls-remote
at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on e2cfbbc9 plus the rounds 337-343 patch (hbc.rs 9,919
lines; census344.log in ~/workspace/hr-gate344/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below them
compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands alone at
23, and method_lookup, main, free_vars, collect_declared, cg_num and
cg_f64_operand tie at 21. collect_declared goes next as the smaller
blast radius: compute_int_only writes four thread-locals the checker
reads program-wide and dereferences raw pointers under unsafe;
expr_mentions is called from all over the checker and codegen;
data_store_check writes the DATA_OBJ thread-local and alias_prepare
writes ALIAS_INFO; the finalize_threads pair rewrites the whole emitted
assembly for threaded programs, and its Windows leg is only reached on
the Windows target; receiver_pin_class reads the CLASSES table and is
called from the checker, the pin pass and method-results; method_lookup
also reads CLASSES and is called from checker, codegen and method-
results; main is the process entry point with the borrow-retry child-
process dance; free_vars is called from the checker and block-body
analysis; cg_num and cg_f64_operand emit assembly (fresh labels,
numeric-local lowering) from codegen call sites. This collector has
three external call sites (real_main_prepare twice, for the FIELD-
conflict check and the DBF field-rewrite declared set, and
foreach_local_epochs once, for its taken-name set) and only ever inserts
declared names into the HashSet the caller hands it.

What it does: walk a statement list and insert every declared name into
out: Local, Static, MemvarSet, MemvarDecl, MemvarUse, For and ForEach
loop variables and CatchBind in the first match, every ForEachMulti
variable in its own arm; then recurse into If branches,
While/For/ForEach/ForEachMulti bodies, Switch arms and otherwise, and
Try body, catch (inserting the catch variable first when present) and
finally. Every other statement shape declares and recurses nothing.

## Move

Whole body (span 21, body 19) to src/collect_declared_dispatch.rs (151
lines with header), verbatim modulo a uniform four-space dedent; inverse
check in move344.py re-indents and compares 0/19 lines different, 0
exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper with the
signature intact plus one `mod` line: 9,919 -> 9,902 lines. Call sites
untouched (real_main_prepare and foreach_local_epochs already call the
hbc.rs wrapper by name).

Audit: the return type is unit and there is no return, break or continue
in the body, so the wrapper tail call is exact on every path. No closure
and no nested fn moves. Recursion goes through super::collect_declared,
the hbc.rs wrapper, in the same order and number of calls as before. No
thread-local or static is read or written and no declaration moves. Free
names via super::: the fn collect_declared itself and the type Stmt. out
is inserted into in place through the same inserts in the same order.

## Verification (~/workspace/hr-gate344/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test --release
  142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary). - Labels: audit 553
  templates, 1,645 occurrences, 0 brute-force and 0 syntactic collisions
  before/after; template multiset identical (554 distinct, 1,592
  occurrences by the labels344.py count). - Coverage: 4,051 probes (50
  new p344: 16 run ok - FIELD with other
  local/static/for/foreach/while/switch/try/memvar/private declarations,
  two FIELD names, FIELD IN alias, uppercase FIELD, helper FIELD, no-
  field and plain controls, with hbc_fn_main / hbc_print_i64 markers and
  exact stdout; 30 reject exact in both modes, all FIELD E0003 conflicts
  - local/static/memvar/private/public/for/foreach/foreach-multi/catch-
  bind declarations, param neighbour, helper local, second FIELD name,
  and locals nested in if/else/while/for/foreach/foreach-multi/switch
  arm/otherwise/try/catch/finally bodies; 4 winplain windows compiles)
  PASS before/after in both modes, logs 13,485 lines each, byte-
  identical (no p323-memvarnum-dbf flake this round). - Assembler-
  identity gate: 4,993 programs (round-343 list 4,943 + 50 p344 probes,
  all by absolute path, none missing, no duplicates; remote unmoved, no
  new upstream .prg), 0 differences in both modes; 3,334 (3,314 + 20)
  with .s instrument and 3,397 (3,377 + 20) normal - the 30 rejects emit
  no .s in either mode, the 16 run and 4 winplain probes do. - Manifest
  instrument 2010/2010, row-counted (results.tsv 2,015 lines, header
  instrument true, 2,010 true rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard false, known).

Remote HEAD cb68eac at start and cb68eac at end (git ls-remote origin
HEAD).

Accumulated patch on e2cfbbc9, batch 337-346 round 8 of 10: 17 git
status entries (M src/hbc.rs +16/-166, 9,902 lines; new modules
stmts_use_dbf_dispatch, alias_hazard_dispatch, cg_strformat_dispatch,
cg_default_setter_dispatch, retain_readonly_argv_dispatch,
collect_dyn_index_roots_dispatch, collect_blocks_expr_dispatch and
collect_declared_dispatch; the eight round notes).

Next re-measured (census344-after.log): compute_int_only alone at 27,
then expr_mentions at 26, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main, free_vars,
cg_num and cg_f64_operand at 21; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
