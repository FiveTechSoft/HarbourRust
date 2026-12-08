# oracle-cmd: command-form DBF probes (D0)

Harness for the USE / GO / SKIP / FIELD arc (docs: DBF-ARC-PLAN, D6 design note). No compiler change.
- `mkfix.py OUTDIR` writes synthetic fixtures: `people.dbf` (12 rows: C10, N6, N9.2, L, D; rows 4 and 9 deleted) and `empty.dbf` (0 rows). Own generator, invented data.
- `probes/*.prg` use the command forms. `probes/*.expected` are captures of the pinned oracle (harbour/core 694428e1, `hbmk2 -gtstd`, binary only).
- `python3 run.py --hbmk2 PATH [--compiler ./hbc] [--record] [--only NAME]`: oracle-stable check (default), `--record` rewrites expectations, `--compiler` reports MATCH / DIFF / REJECT for our build.
Each later D-package adds its probes here BEFORE implementing.

## D1 (USE command)
`probes/d1_*.prg` use only features the compiler has (USE, LastRec, Eof, dbGoto, alias->field, REPLACE); `run.py --compiler`
builds them through `--target=linux` + `as` + `ld` and reports MATCH/DIFF/REJECT. `check_equiv.py HBC` is the D1 gate: the command
forms in `equiv/cmd/use.prg` must emit byte-identical assembly to the literal dbUseArea/dbCloseArea calls in `equiv/fn/use.prg`
on linux, windows, macho and macho-arm64, plus eight named-rejection cases. `use()` stays an ordinary function call (tests t695_strlit and t887_cached_limits define a function named use); `USE (expr)` is not claimed by the command. The two error probes (`d1_use_missing`,
`d1_use_readonly_write`) end in an uncaught runtime error: the oracle prints its error box on stdout, our runtime prints its own
message (pre-existing dbUseArea behaviour, identical for the function form), so they report DIFF by design; they pin the oracle text.

## D2 (FIELD declaration)
`FIELD a, b [IN alias]` (one IN per statement, oracle E0030 otherwise) is a compile-time declaration: marker statements are stripped in
main() into a per-function table before any analysis. Declared names read as `dbffieldref(name[, ALIAS])` and assign as `dbffieldput`,
with the alias when `IN` is given; bare undeclared names keep resolving as fields as before (oracle probe d1_use_forms). Named errors:
LOCAL/STATIC/parameter/MEMVAR/PRIVATE with the same name (oracle E0003), repeated FIELD (E0003), FIELD after an executable statement
or inside an IF/FOR/WHILE block (oracle E0004; PRIVATE before FIELD is that case too). All of these are executed in `negative/` (oracle must refuse with the
stated code in `<name>.code`, and ours must reject): `run.py` reports `oracle-rejects` / `ours REJECTS`. `equiv2/` proves `FIELD qty IN people` reads and writes emit the same assembly as `people->qty`, on 4 targets.
Probes d2_field_basic/precedence/in/assign MATCH the oracle; d2_field_noarea DIFFs by design (error box rendering, as in D1).
Measured, so closed: FIELD together with a MEMVAR/PRIVATE of the same name is a compile error in the oracle (E0003), so no precedence question remains.
Still declared: FIELD of an alias that is not open (runtime message differs, as in D1); runtime changes are outside the patch.

## parked/
`array_data.prg` + oracle output: class `DATA arr INIT {1,2,3}` with `::arr[i]` and `o:arr[2] := 20`. The oracle accepts it;
our compiler does not (DATA INIT is scalar-only by design, objects own scalar casillas). Parked as a subsystem (per-instance
array allocation and release, index through send); it unlocks 1 census test (objarr). Not part of the runner.

## D3: REQUEST

`REQUEST name[, name...]` is accepted for a local function and for a closed allowlist of RDD/GT names that the oracle links and that
have no effect in our runtime (DBF, DBFNTX, DBFCDX, DBFFPT, HB_GT_STD, HB_GT_STD_DEFAULT; probes d3_request_list, d3_request_rdd).
Any other name keeps the named rejection (codepage, lang, other GT, preprocessor names). `negative/request_unknown` (code `LINK`):
the oracle fails at link time with an undefined reference, and ours rejects at compile time. HB_GT_XWC_DEFAULT and HB_GT_WIN_DEFAULT also fail
to link on this oracle build, so they stay rejected. Declared: the oracle fails an unknown REQUEST at link time, ours at compile time.

## D4: GO / GOTO / SKIP

`GO|GOTO TOP`, `GO|GOTO BOTTOM`, `GO|GOTO <expr>` and `SKIP [<expr>]` are desugared onto dbGoTop / dbGoBottom / dbGoto / dbSkip (no runtime change).
Probes d4_go_forms, d4_skip_forms, d4_go_empty (empty table) and d4_go_var_names (variables named go/skip) execute identically to the oracle,
including the end sentinels (GO 0, GO -1, GO 99 and GO LastRec()+1 give RecNo = LastRec+1 with Eof and Bof true as the oracle; SKIP past the end and before the top).
Measured: `GO TO ...` / `GOTO TO ...` are Harbour syntax errors (E0030; negative/go_to, negative/goto_to_top) and are rejected by name.
Not covered (named rejection, declared): the parenthesized spelling `go(n)` / `skip(n)` / `GO (n)`, which the oracle also accepts as a command
(parked/d4_paren_forms: kept out because it collides with a user function of that name), `GO RECORD`, `SKIP ... ALIAS/IN` (single work area until D6).

## D5: APPEND BLANK, multi-field REPLACE, DELETE / RECALL

`APPEND BLANK` (dbAppend), `REPLACE f WITH x, g WITH y, alias->h WITH z` (sequential dbffieldput, later fields see earlier writes),
`DELETE` / `RECALL` (current record) and `DELETE|RECALL RECORD <n>` (goes to the record first, as the oracle). Probes d5_append_blank, d5_append_empty,
d5_replace_multi, d5_delete_recall, d5_delete_record execute identically to the oracle, including persistence after USE/reopen.
`run.py` now restores fresh fixtures before running ours, because the oracle run writes to them.
Declared gaps (parked/, no runtime change in D1-D5): REPLACE at Eof (the oracle ignores it, our runtime reports a commit failure: d5_replace_at_eof);
DELETE/RECALL NEXT/ALL/REST/FOR/WHILE scopes (named rejection; oracle behavior recorded in d5_delete_scopes.oracle.out); REPLACE with a wrong-type value (runtime error text differs by design, not probed as equality).

## D6a: work-area table (Linux runtime), SELECT, Select(), Alias(), Used(), CLOSE DATABASES

Runtime (runtime/hrdbf_app.c): the per-area state of the adapter (file snapshot, NTX/CDX order state, position, found flag, base name, shared flag, alias) now lives in
an 8-slot table behind the old names, so slot 0 runs the same code as before. New entry points: select, select_alias, alias_area, selected, used, alias, alias_stage, close_all.
`USE ... NEW` takes the first free slot (oracle-measured); a USE without NEW opens in the selected slot; duplicate alias among open areas is a runtime failure with a named message.
`hrdbf_app_fieldpos` is compiled from C inside the unity build for every target (it must read the selected area) and exported through the SysV→Win64 wrapper.
Compiler: `SELECT n | alias | (expr)`, `CLOSE DATABASES|ALL`, Select([alias]), Alias([n]), Used() (a user function of the same name wins), and the literal ALIAS is staged to the runtime.
Probes executed identically to the oracle: d6_select_basic, d6_select_reuse, d6_max_areas, d6_areas_write (writes, deletes and appends in two areas, persistence after reopen).
Declared limits: 8 areas (the oracle allows 300+: SELECT/USE NEW beyond that is a named runtime failure); `alias->(expr)` and `alias->field` against a non-selected area are D6b
(parked/d6_alias_expr.oracle.out); Used(alias), Select with non-literal alias in USE, locking and RELATION are outside. Windows: SELECT/Select()/Alias()/Used()/CLOSE DATABASES are a named
compile rejection because the committed Windows blob predates this runtime; Windows USE, fields and everything else are unchanged.

### D6a2 amendments (after C2 review of D6a)

- `select(n)` / `select (n)` written as a statement is the command only when the program does not define its own function `select`; otherwise it calls that function (probe d6_select_paren for the command, ours-only/user_select_function for the function). Harbour itself refuses a definition of Select/Alias/Used (E0008, "Redefinition of predefined function"); hbc keeps accepting it as it did before D6a.
- Rename rule: Select()/Alias()/Used() become the DBF calls in every program unless that program defines a function of that name or declares it EXTERNAL (published behavior: a definition wins). A function of that name in another module cannot exist in a valid Harbour program (E0008, measured). EXTERNAL Select cannot be linked here at all (hbc_ext_argc is undefined on the D5 build and on this one), so that branch is by construction, not by execution.
- Cap and name errors have no oracle counterpart (300+ areas), so they are ours-only checks: `python3 check_ours_only.py --compiler ./hbc` (USE NEW and SELECT 0 with 8 areas open, SELECT out of range, duplicate alias, SELECT of an unknown alias, user `select`). Each prints a named runtime failure and exits 1.
- Single-area behavior against the D5 build: `python3 exec_compare.py . <D5 hbc> <new hbc>` runs the 22 d1..d5 probes with both and compares stdout, stderr, exit code and the bytes of every .dbf/.cdx/.ntx/.fpt left behind (22 identical, 0 different).
- Blob: `python3 tests/dbf/oracle-cmd/verify_linux_blob.py` (from the repo root) checks every recipe dependency hash and asm_sha256; regenerating with `python3 tests/generate_linux_asm.py` (gcc 11.4.0 Ubuntu 22.04) leaves generated/ byte-identical.

### D6b: alias->field and alias->(expr) against any open area (Linux)

Before D6b, `alias->field` read the field of the SELECTED area whatever the alias said (probe d6b_alias_field_read showed it: people->name returned the selected area's value). Now on Linux the alias selects its own area for the access and the selection is restored afterwards (runtime hrdbf_app_alias_enter + hrdbf_app_select). This changes the result of programs that read/write `alias->field` of a non-selected area: they now match the oracle (the old result was wrong); single-area programs are unchanged.
Forms: `alias->field` read, `REPLACE alias->field WITH x` and `alias->field := x` (the value expression is evaluated in the selected area, then the alias area is entered), `alias->(expr)` as expression or statement (nested forms too). Probes identical to the oracle: d6_alias_expr, d6b_alias_field_read, d6b_alias_field_write, d6b_alias_expr_types.
A closed or never opened alias is the runtime error BASE/1002 (ours-only/alias_expr_closed, alias_field_closed; the oracle prints its own error box). Windows: alias->(expr) is a named rejection (blob predates it); alias->field on Windows is unchanged (and still reads the selected area there).

### D6b2 additions (after C2 review of D6b)

- Evaluation order (probe d6b_eval_order, oracle-identical): `REPLACE people->qty WITH qty + 1` with another area selected evaluates the value in the SELECTED area, then writes in the alias area; same for `people->qty := qty + 1` and for multi-field REPLACE with mixed alias/plain fields (qty existing in both areas with different values).
- Renamed alias (probe d6b_alias_renamed, identical): `USE people NEW ALIAS y` then `y->name` is valid; the closed alias case is ours-only/alias_field_closed and alias_expr_closed. Oracle capture for a closed alias: stderr `Error BASE/1002  Alias does not exist: PA` + `Called from MAIN(8)`, exit code 1, plus its error box on stdout (the box is why uncaught errors are not in the byte-identical set); our stderr text and exit code are identical to it.
- Mach-O: `python3 check_targets.py --compiler ./hbc --base <older hbc>` compiles every d1..d6 probe for macho and macho-arm64. The d1..d5 probes give the same first error as the D5 build (instruction index normalised), the d6 probes (SELECT, Select(), alias->(expr), alias->field on other areas) are all rejected, none compiled; DBF on those targets stays unsupported by the pre-existing blockers (Intel `push forma`, ARM64 `rep stosl`), recorded in targets.expected. Reading the guards: the new parser forms are target independent, the Windows-only rejections are the named D6a messages, and the runtime calls are emitted only for Linux.
- `(cAlias)->(...)` (alias held in a variable) and macro aliases are NOT supported: declared gap.

### D7: COUNT, SUM, LOCATE, CONTINUE (Linux)

Expanded by the parser into DO WHILE loops over SKIP (no new runtime loop). Runtime: one entry, hrdbf_app_set_found (LOCATE sets Found()). Oracle-identical probes: d7_count, d7_sum, d7_locate, d7_scan_more.
Measured rules: default scope ALL from the top; REST/NEXT/WHILE start at the current record; a command ends at Eof except NEXT, which stays ON the last processed record (GO 2, COUNT NEXT 3 gives RecNo 4); RECORD n goes to n; WHILE stops on the first failing record; LOCATE not found leaves Eof, Found() false.
Declared limits: COUNT needs TO; SUM needs an equal number of expressions and variables; AVERAGE and TOTAL are outside; CONTINUE works for a LOCATE earlier in the SAME function (the condition is expanded again; named rejection otherwise, and after LOCATE ... NEXT); the loop variable of the expansion is a hidden LOCAL, so SUM/COUNT targets must be declared (hbc rejects assignment to undeclared names, Harbour creates a private: pre-existing, measured by d7_count's `m`); Windows: LOCATE is a named rejection (blob), COUNT/SUM expand to existing calls.
The oracle captures for the closed-alias error are in oracle-captures/ (stderr and exit code of the oracle binary).

## D7b (after C2 review of D7)
- LOCATE ... RECORD n now has its own single-test loop (the EXIT had no loop); oracle probe d7b_locate_record (plain, inside FOR and DO WHILE). LOCATE RECORD without FOR stays a named rejection; RECORD with WHILE is a named rejection; CONTINUE after LOCATE ... RECORD is a named rejection.
- CONTINUE binds to the LOCATE written last, Harbour to the one executed last. Accepted: one LOCATE per function, or several LOCATE none inside an IF/DO WHILE/FOR block (probes d7_locate, d7_scan_more, d7b_continue_scope). Rejected by name: several LOCATE with one of them in a block (ours-only/locate_two_branches; oracle probe d7b_two_locates shows the executed-last behavior and is a named rejection here), and a LOCATE inside a block after a CONTINUE inside a block (ours-only/locate_after_deep_continue).
- CONTINUE re-evaluates FOR/WHILE with the CURRENT values of the variables (oracle d7b_continue_scope). Harbour does not allow LOCAL after statements, so shadowing cannot come from Harbour programs; hbc allows block-scoped LOCAL, so a LOCAL redeclaring a name of the condition after the LOCATE is a named rejection (ours-only/continue_shadow).
- COUNT/SUM target inside its own FOR condition: the target is zeroed first and read while running, as Harbour (oracle d7b_target_in_for).
- Rejections with ours-only tests: SUM with unequal expression/target counts (sum_count_mismatch), SUM with two scopes (sum_two_scopes).
- User functions named Sum/Count/Locate called with parentheses are unaffected (oracle c7_collision). A bare statement line `count x`, `sum x`, `locate for` is the command; a user procedure cannot be called that way in Harbour either (not probed beyond the parenthesized form).

## D8: direct ELF assembler gaps hit by the DBF runtime blob
- Measured: the two forms the assembler rejected in generated/hrdbf_linux.s were `pushq m64` ("push forma") and `rep stosl` ("mnemónico no soportado: rep stosl"). Added `push m64` (FF /6), `pop m64` (8F /0), `rep stosl` (F3 AB), `rep stosq` (F3 48 AB). Encodings checked against GNU as bytes in the unit test gcc_emitted_forms_match_gnu_bytes and, for the forms the blob uses, in objdump of the produced ELF (ff 75 08, ff 74 10 08, f3 ab).
- check_direct_elf.py: each probe and ours-only program built with the direct ELF assembler gives the same stdout, stderr, exit code and .dbf bytes as the .s + as + ld build of the same compiler (53 same, 15 rejected by both with named errors). With the D7b compiler the direct ELF build of every DBF program failed.
- Mach-O Intel shares the assembler, so DBF programs would now assemble there; the DBF blob is Linux-only (raw syscalls), so Mach-O Intel now rejects any program that uses it with a named error. The text of that rejection changes from "Mach-O Intel: push forma" to "Mach-O Intel: DBF programs are not supported on this target (the DBF runtime is Linux-only)". targets.expected re-recorded; check_targets skips the base comparison on macho for that reason. Mach-O ARM64 still fails in its own translator (rep stosl), unchanged.
- Census: 171 -> 170 failing (dbeval compiles). No output-equivalence claim: the original needs a test.dbf fixture the harness does not have (the oracle fails the same way).

## D8a: CLOSE, CLOSE alias, REQUEST inside a body

`CLOSE` (selected area) is dbCloseArea() and `CLOSE <alias>` is `alias->(dbCloseArea())`; both desugar onto existing calls (no runtime change) and
`check_equiv.py` pins the assembly equality on four targets. Probes d8_close_cur, d8_close_alias and d8_request_body execute identically to the oracle
(two different tables; the oracle's same-file double open behaves differently and is not claimed). d8_close_unknown_alias ends in BASE/1002 (the oracle error box vs our plain
error: DIFF by design, as d1_use_missing). `REQUEST` of the incorporated RDD/GT names inside a function body is inert, as at file level.
Not covered (still the generic rejection): CLOSE INDEX / ALTERNATE / FORMAT / PROCEDURE, `CLOSE (expr)`.

## D8b: SEEK, SET INDEX TO, SET ORDER TO, USE ... INDEX

All four desugar onto calls that already exist (no runtime change): `SEEK e` is dbSeek(e), `SEEK e SOFTSEEK` is dbSeek(e, .T.),
`SET INDEX TO [f]` is ordListClear() then ordListAdd("f") (bare form: only the clear), `SET ORDER TO n` is dbSetOrder(n), and `USE x INDEX f [...]`
is the dbUseArea call followed by ordListAdd("f"). `check_equiv.py` pins the assembly equality (the function forms are written on one line because the
expansion shares one line number) on four targets. The index fixture ordsrc_n.ntx (order on NAME of the unsorted synthetic ordsrc.dbf) is built by the
oracle in `run.py` from `fixture_index.prg`; it is never stored. Probes d8_seek_forms, d8_set_index, d8_use_index execute identically to the oracle.
d8_seek_noindex is the oracle error box (DBFNTX/1201 Workarea not indexed) against our plain error: DIFF by design.
Not covered (named rejection): an index list (`INDEX a, b`, `SET INDEX TO a, b`), `SEEK ... LAST`, `SET ORDER TO TAG`, `SEEK (expr)` with parentheses (stays the ordinary call
syntax), `SET SOFTSEEK`/`SET EXACT` (the SET commands stay rejected), a shared open with an index (existing guard: index lock protocol). The index reader only admits NTX orders on one character field.
