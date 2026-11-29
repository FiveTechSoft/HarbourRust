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
`hrdbf_app_fieldpos` moved into the runtime on Linux (it must read the selected area); Windows keeps the standalone generated/hrdbf_fieldpos.s.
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
