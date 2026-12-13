// Text blobs (.s, .c, .h) are pattern-patched and split on "\n" at compile time; a CRLF copy (a Windows
// checkout with core.autocrlf and no eol attribute) silently changed the output (R5: the object-data patch
// panicked; R5b: the GTSTD WAIT helper kept its raw `syscall`). Refuse to build with a CR in any of them.
macro_rules! lf_str {
    ($p:literal) => {{
        const S: &str = include_str!($p);
        const fn no_cr(b: &[u8]) -> bool { let mut i = 0; while i < b.len() { if b[i] == 13 { return false; } i += 1; } true }
        const _: () = assert!(no_cr(S.as_bytes()), "text blob contains CR (CRLF checkout): set eol=lf for it (see .gitattributes)");
        S
    }};
}
mod prelude;
mod hbmk2;
mod class_var;
mod atsay;
mod setcolor;
mod method_arrays;
mod method_results;
mod shared_local;
mod timestamp;
mod bin_concat;
mod optional_empty;
mod optional_block;
mod cell_len;
mod float_lit;
mod num_fold;
mod block_ret;
mod local_eval_string;
mod eval_call_scope;
mod visit;
mod tok_shape;
mod tokenizer;
mod scan_line;
mod dbf_scan;
mod parse_send;
mod self_slot;
mod parse_params;
mod class_header;
mod method_header;
mod method_body;
mod function_body;
mod class_body;
mod file_decls;
mod implicit_main;
mod static_decl;
mod static_eval;
mod pin_params;
mod cg_str_builtins;
mod cg_str_builtin_helper;
mod str_builtin_kinds;
mod str_builtin_arity;
mod str_builtin_ty;
mod str_needs_f64;
mod check_str_num_args;
mod cg_char_builtins;
mod cg_bin_builtins;
mod cg_str_transform_builtins;
mod cg_num_at_builtins;
mod cg_is_output_call;
mod cg_asc_dyn;
mod cg_asc;
mod cg_strtran_space_builtins;
mod cg_memvar_read;
mod cg_mvput;
mod cg_mvexist;
mod cg_macro_eval;
mod cg_pad_val_builtins;
mod cg_array_builtins;
mod cg_date_math_builtins;
mod cg_mod_chr_round_builtins;
mod cg_len_builtins;
mod cg_hash_builtins;
mod cg_threadstart_builtins;
mod cg_thread_builtins;
mod cg_mutex_builtins;
mod cg_hash_scan_builtins;
mod cg_afill_array_builtins;
mod cg_bit_misc_builtins;
mod cg_eval_pcount_builtins;
mod cg_cell_inc_builtins;
mod cg_generic_call_builtins;
mod cg_index_builtins;
mod cg_bin_expr;
mod cg_valtype;
mod cg_default_builtins;
mod cg_abs_dyn;
mod cg_minmax_dyn;
mod cg_str_dyn;
mod cg_str_dyn_helper;
mod cg_str_f64;
mod cg_str_f64_helper;
mod cg_hb_ntos_f64;
mod cg_ntos_dyn;
mod cg_ntos_dyn_helper;
mod cg_send;
mod cg_dbf_result;
mod cg_iif;
mod cg_isnumeric_isarray;
mod cg_hb_isstring;
mod cg_hb_cstr;
mod cg_cstr_dyn;
mod cg_str_hbntos;
mod cg_substr;
mod cg_padr;
mod cg_date_time;
mod cg_errorlevel;
mod cg_descend;
mod cg_hb_atokens;
mod cg_hb_jsonencode;
mod cg_hb_jsondecode;
mod cg_ctod;
mod cg_hb_flink;
mod cg_transform;
mod cg_hb_sha1;
mod cg_hrbase_wait;
mod cg_hbc_set_decimals;
mod cg_hbc_set_datefmt;
mod cg_altd_blocknil;
mod cg_hbc_main_arg;
mod cg_hbc_quit;
mod cg_hbc_set_epoch;
mod cg_hbc_set_century;
mod cg_setcentury;
mod cg_set_date_mask;
mod cg_hbc_set_fixed;
mod cg_set;
mod cg_setcursor;
mod cg_dynchain;
mod cg_dyn_send;
mod cg_int;
mod cg_nil;
mod cg_log;
mod cg_lnot_dyn;
mod cg_lnot;
mod cg_land_lor_cmp;
mod cg_inc;
mod cg_var;
mod cg_darrnew;
mod cg_darr1_literal;
mod cg_darrdyn_literal;
mod cg_darr2_literal;
mod cg_darr3_literal;
mod cg_blocklit;
mod cg_seq_set_self;
mod cg_f64_scalars;
mod cg_f64_seq_calls;
mod cg_f64_bin;
mod cg_expr_i64_var;
mod cg_value;
mod cg_array_value;
mod expr_ty;
mod byref_names_in;
mod concat_assigned_in;
mod collect_byref_variants;
mod dyn_live_ck;
mod dyn_live_cg;
mod cg_dyn_free_old;
mod cg_ext_call;
mod obj_fresh;
mod iif_mixed;
mod cg_iif_tagged;
mod dyn_expr_owned;
mod cg_dyn_stack_release;
mod cg_dyn_clone_if_str;
mod cg_concat_snapshot;
mod cg_concat_snapshot_ex;
mod hash_cell_borrow;
mod const_array_init;
mod cg_str_cmp_inline;
mod cg_str_contains;
mod cg_dbf_scalar_container;
mod cg_send_discard;
mod cg_persistent_scalar;
mod cg_persistent_store;
mod arena_return_rewind;
mod expr_may_raise_or_call;
mod stmt_may_raise_or_call;
mod f64_intmul_guard;
mod bigmul_guard_f;
mod lit_origin;
mod lit_origin_names;
mod str_origin_asm;
mod ovf_label;
mod ovf_jump;
mod ovf_stmt_end;
mod cg_foreach_obj;
mod cg_stmt_if_while;
mod cg_stmt_for;
mod cg_stmt_foreach;
mod cg_stmt_foreach_multi;
mod cg_stmt_try;
mod cg_stmt_catchbind_break;
mod cg_stmt_exit_loop_memvar;
mod cg_stmt_asize_ains_adel;
mod cg_stmt_afill;
mod cg_stmt_asize_sub;
mod cg_stmt_hash;
mod cg_stmt_arrset;
mod type_expr_seq_var;
mod type_expr_bin_cmp;
mod type_expr_arrlit_index4;
mod type_expr_blocklit_hashlit;
mod type_expr_call_hash;
mod type_expr_call_strfile;
mod type_expr_call_arrtype;
mod type_expr_call_thread;
mod type_expr_call_mutex2;
mod type_expr_call_datearr;
mod type_expr_call_evalval;
mod type_expr_call_sqrtatokens;
mod type_expr_call_jsoncurdir;
mod type_expr_call_replicateround;
mod type_expr_call_defaultgtinfo;
mod type_expr_call_dbfresult;
mod type_expr_call_sigtail;
mod type_expr_dispatch;
mod apply_moves_dispatch;
mod cg_func_dispatch;
mod finalize_trace_dispatch;
mod parse_stmts_dispatch;
mod parse_units_dispatch;
mod layout_locals_dispatch;
mod build_class_table_dispatch;
mod cg_expr_inner_dispatch;
mod check_block_body_inner_dispatch;
mod stmt_mentions_dispatch;
mod emit_block_dispatch;
mod escape_analysis_dispatch;
mod emit_strings_dispatch;
mod foreach_lv_readonly_dispatch;
mod prescan_dyn_dispatch;
mod borrow_stmts_ok_dispatch;
mod check_stmt_ret_for;
mod check_stmt_foreach_multi_loop;
mod check_stmt_aaddsub_asizesub3;
mod check_stmt_hdel_hmerge;
mod check_stmt_arrset_memvarset;
mod cg_print_items;
mod cg_cond_jump;
mod cg_stmt_print_ret_switch;
mod cg_stmt_aadd;
mod cg_stmt_send_local;
mod cg_stmt_assign;
mod real_main_emit;
mod real_main_pass1;
mod foreach_local_epochs;
mod real_main_prepare;
mod parse_stmt_for_while_switch_if;
mod parse_stmt_local_question_exit_loop_do;
mod parse_stmt_break_begin_try_field_use;
mod parse_stmt_go_to_delete;
mod parse_stmt_replace_dbcreate;
mod parse_stmt_private_to_self;
mod parse_stmt_builtin_mutate;
mod parse_stmt_set_bracket;
mod parse_stmt_ident_tail;
mod cg_iif_out_rawdyn;
mod cg_concat_drop;
mod cg_dyn_dyn_plus;
mod cg_dyn_dyn_mul;
mod cg_string_dyn_concat;
mod cg_mul_snapshot;
mod cg_value_all_strings;
mod cg_inkey;
mod cg_dirmake;
mod cg_file;
mod cg_fread;
mod cg_dispbox;
mod cg_fcreate_fopen;
mod cg_fwrite;
mod cg_fclose;
mod cg_hb_memoread;
mod cg_freadstr;
mod expr_levels;
mod expr_low;
mod expr_shape;
mod factor;
mod factor_primary;
mod ident_check;
mod asm_helpers;
mod data_tables;
pub(crate) use visit::{foreach_assign_to_writeback, stmt_line, visit_expr_mut, visit_expr_ref, visit_stmts_mut, visit_stmts_ref};
pub(crate) use tokenizer::Tok;
pub(crate) use ident_check::{check_global_ident, check_ident};
pub(crate) use factor::{AIDX_NAME, AIDX_USED};
pub(crate) use dbf_scan::{dbf_scan_expand, LAST_LOCATE, SCAN_ST};
pub(crate) use pin_params::pin_params;
pub(crate) use asm_helpers::{MAIN_ARG_LINUX, MAIN_ARG_WINDOWS, THREAD_HELPERS_LINUX, WIN_THREAD_EMU, MUTEX_HELPERS_LINUX, MACRO_SHIMS, MACRO_FAIL_LINUX, MACRO_FAIL_WINDOWS, OPERR_LINE_PARSE, REG_ALLOC_L, REG_FREE_L, REG_BAD_L, REG_ALLOC_W, REG_FREE_W, REG_SFREE_W, REG_HFREE_W, REG_BAD_W, REG_DATA, CTOR_HELPERS, ARRAY3_HELPER, HASH_CLEAR_KEEPCASE_HELPER, HASH_HELPERS, FEDATAWB_HELPER_LINUX, FEDATAWB_HELPER_WINDOWS, SARR_HELPERS, SEQ_MACRO_MARK, SEQ_MACRO_UNWIND, STR_F64_HELPER, F64_HELPER, IDLESLEEP_LINUX, IDLESLEEP_WIN, CONSOLE_NUL_HELPER, WIN_HELPERS, ARENA_LINUX, ARENA_WINDOWS, CURDIR_LINUX_HELPER, CURDIR_DARWIN_HELPER, DATE_PORT_HELPERS, TZ_LINUX, DATE_TODAY_LINUX, DATE_TODAY_DARWIN, DATE_TODAY_WINDOWS, SECONDS_LINUX, SECONDS_DARWIN, SECONDS_WINDOWS, ASORT_BLOCK_HELPER, ATOKENS_HELPER, DESCEND_HELPER, TIME_LINUX, TIME_DARWIN, TIME_WINDOWS, OS_UNAME_LINUX_HELPER, MILLISECONDS_LINUX};
pub(crate) use data_tables::{OPERR_TABLE, RTL_HB_NAMES};
mod builtin_names;
pub(crate) use builtin_names::{is_bitindex, is_bitop, is_builtin, is_output_call, USER_FUNC_NAMES, INTERNAL_CELL_INC, INTERNAL_CDPSELECT, INTERNAL_DECL_ARRAY, INTERNAL_GTINFO, INTERNAL_MEMVAR_READ, INTERNAL_SETTERMCP, INTERNAL_STOD, INTERNAL_STR_ARRAY, INTERNAL_STR_PRELUDE, INTERNAL_VALTYPE};
mod method_valtype;
mod box_gtstd;
mod llvm_darwin;
// hbc - PoC compiler: Harbour syntax (closed subset) -> x86-64 assembly.
//
// Pipeline: hbc does tokenizing, parsing, semantic analysis (types AND
// ownership/move checking) and code generation itself. The only external
// tools in the pipeline are the system assembler and linker (GNU binutils).
// The produced executables are freestanding: no VM, no libc, no external
// runtime; I/O is two small hand-written syscall helpers emitted into every
// binary. rustc is used to build hbc itself (the compiler's implementation
// language), never to compile Harbour programs.
//
// Targets: compiler host by default: Linux ELF, Windows PE32+, macOS Mach-O.
// macOS Intel is experimental; native ARM64 code generation still rejects.
// Explicit --target=linux|windows overrides it for cross-compilation.
// linux emits freestanding ELF assembly (raw syscalls);
// windows emits Win64 assembly that calls kernel32 (GetStdHandle /
// WriteFile / ExitProcess) and is assembled/linked with mingw-w64
// binutils. The analysis passes and the internal value convention
// (i64 in rax, Str ptr+len in rax/rdx) are target-independent; only the
// process entry and the two print helpers change.
//
// Fail-closed: tokenizer + parser validate every token; only a known AST is
// ever analyzed or emitted. No raw user text ever reaches the output.
//
// Type contract: integers are i64 (Copy, like Rust), strings are (ptr, len)
// slices of .rodata (they move on assignment; they do not copy, like Rust's
// String ownership). Printing borrows; it does not move.

use std::env;
use std::fs;
use std::process;

thread_local! {
    static STATIC_FN_IDX: std::cell::RefCell<Vec<usize>> = std::cell::RefCell::new(Vec::new());
    // Per-unit module STATIC scoping (the statics1/statics2 pair
    // increment). Harbour compiles every --with file as its own module:
    // E0004 fires when a STATIC follows code in the SAME file (oracle
    // probe s3), and same-named statics in different units are distinct
    // slots (oracle probe scope1). Boundaries are 1-based inclusive
    // emitted-line ranges, one per unit, recorded at the preprocessing
    // stage from source line counts - never from origin paths, so
    // #include and macro-expanded lines belong to the including unit.
    // A line outside every range is synthetic (prelude/builtins) and
    // owns no module statics.
    static UNIT_BOUNDARIES: std::cell::RefCell<Vec<(usize, usize)>> = std::cell::RefCell::new(Vec::new());
    // Function/method name -> unit index, recorded during parse. A
    // cross-unit name collision with any module STATIC present makes the
    // slot lookup ambiguous and is a named rejection at bind time.
    static FUNC_UNITS: std::cell::RefCell<std::collections::HashMap<String, usize>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static FUNC_UNIT_AMBIGUOUS: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}
// Unit of a 1-based emitted source line; synthetic lines (prelude and
// appended builtins, past every recorded range) map to None.
pub(crate) fn unit_of_line(n: usize) -> Option<usize> {
    UNIT_BOUNDARIES.with(|v| v.borrow().iter().position(|(s, e)| n >= *s && n <= *e))
}
pub(crate) fn set_unit_boundaries(b: Vec<(usize, usize)>) {
    UNIT_BOUNDARIES.with(|v| *v.borrow_mut() = b);
}
// Record the unit that owns a freshly parsed function or method. A name
// already recorded for a DIFFERENT unit flags ambiguity; the parse-end
// check rejects only when module statics exist, so single-unit programs
// and static-free multi-unit programs are unaffected.
pub(crate) fn note_func_unit(name: &str, unit: usize) {
    FUNC_UNITS.with(|v| {
        let mut v = v.borrow_mut();
        match v.insert(name.to_string(), unit) {
            Some(old) if old != unit => FUNC_UNIT_AMBIGUOUS.with(|c| c.set(true)),
            _ => {}
        }
    });
}
pub(crate) fn func_unit(name: &str) -> Option<usize> {
    FUNC_UNITS.with(|v| v.borrow().get(name).copied())
}
pub(crate) fn func_unit_ambiguous() -> bool {
    FUNC_UNIT_AMBIGUOUS.with(|c| c.get())
}
pub(crate) fn reset_func_units() {
    FUNC_UNITS.with(|v| v.borrow_mut().clear());
    FUNC_UNIT_AMBIGUOUS.with(|c| c.set(false));
}
thread_local! {
    // Frame owners use a separate linked stack, never a language TRY slot.
    static FRAME_UNWIND: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // Addresses of mixed-type iif nodes that sit in a position whose
    // consumer takes ownership of the tagged cell (output argument,
    // assignment/initializer of a dynamic variable, return value).
    static MIXED_IIF_OK: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn allow_mixed_iif(e: &Expr) {
    if matches!(e, Expr::Call(id, _) if is_builtin(id, "iif")) {
        MIXED_IIF_OK.with(|s| { s.borrow_mut().insert(e as *const Expr as usize); });
    }
}
thread_local! {
    static DIRMAKE_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    static DYNPLUS_NODES: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static INKEY_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // QUIT anywhere in the program: _start records the stack pointer at
    // the call into Main so QUIT can return there (normal exit path).
    static EXIT_QUIT_ROUTE: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static ERRORLEVEL_USED: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static EXIT_LLVM_MODE: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static STR_ORIGIN_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    static QUIT_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // main's parameters read the command-line arguments (hbc_main_arg).
    static MAIN_ARGS_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // main is entered only from _start and this target delivers the
    // command line (main_params_as_nil_locals).
    static MAIN_DELIVERS: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // PCount() in main reads the argument count (hbc_main_argcount).
    static MAIN_PCOUNT_ARGS: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    static FILE_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    static FILE_PATH_LINE: std::cell::Cell<Option<usize>> = const {std::cell::Cell::new(None)};
}
thread_local! {
    // Literal aliases of the program's dbUseArea calls (upper case) and a
    // per-program counter for field-reference labels.
    static DBF_ALIASES: std::cell::RefCell<Vec<String>> = std::cell::RefCell::new(Vec::new());
    static DBF_FIELD_SITE: std::cell::Cell<usize> = std::cell::Cell::new(0);
    // --harbour-rdd (docs/HARBOUR-RDD-2026-11-16.md): the DBF seam
    // (hrdbf_app_*) is served by runtime/hrharbour_rdd.c over Harbour 3.2's
    // own VM + RDD, linked by src/hbrdd.rs. Off by default.
    static HB_RDD: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}
fn hb_rdd() -> bool { HB_RDD.with(|v| v.get()) }
thread_local! {
    static CG_MEMVAR_NAMES: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // names a PRIVATE/PUBLIC statement bound in the function being parsed
    // M-A: string literals with `&name` seen by the parser, and every name the program can bind as a memvar/local.
    static CASE_CHR_SITE: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    static CASE_ASC_SITE: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    static AMP_STRINGS: std::cell::RefCell<Vec<(String, usize)>> = std::cell::RefCell::new(Vec::new());
    static AMP_MEMVARS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static PARSE_MEMVARS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static RAW_TERMCP_USE: std::cell::Cell<Option<usize>> = const {std::cell::Cell::new(None)};
    static LITERAL_GT_USE: std::cell::Cell<Option<(usize, &'static str)>> = const {std::cell::Cell::new(None)};
    static LITERAL_CDPSELECT_USED: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    static MACRO_CONTEXT: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // Str(Dyn) seen by the checker. Single-thread programs validate it
    // through the macro context (hrmacro_str_check); threaded programs use
    // the context-free hbc_str_dyn_fail path instead (emit_asm decides).
    static STR_DYN: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // Str(Dyn) of the generated ATSAY prelude only: no macro context, but the guards and FRAME_UNWIND keep the contract they had when this counted as STR_DYN.
    static STR_PRELUDE: std::cell::Cell<bool> = const {std::cell::Cell::new(false)};
    // I2 (Goose hybrid): true while emit_asm must carry the scope arena.
    static ARENA_ACTIVE: std::cell::Cell<bool> = std::cell::Cell::new(false);
    // I2: per-function arena routing map (set after eligibility; consumed by cg).
    static ARENA_MAP: std::cell::RefCell<std::collections::HashMap<String, ArenaFn>> =
        std::cell::RefCell::new(std::collections::HashMap::new());
    // I2 codegen state: the current function's routing map (None: arena off
    // here), and the pending root flag consumed by the concat arm.
    static ARENA_CUR: std::cell::RefCell<Option<ArenaFn>> = std::cell::RefCell::new(None);
    static CG_ARENA_ROOT: std::cell::Cell<bool> = std::cell::Cell::new(false);
}
thread_local! {
    // Compiler admission flag only, never emitted user mutable state.
    static DBF_NATIVE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static DBF_WINDOWS: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static DBF_USED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static SET_CONSOLE_LINE: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    static DIRMAKE_WIN: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static DYN_SEND_LINUX: std::cell::Cell<bool> = const { std::cell::Cell::new(true) };
    static INKEY_WIN: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static LLVM_CONSOLE_SIDECAR: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    // Direct string-local copies currently have a Linux x86-64 AOT helper.
    static LLVM_STRING_COPY: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static LLVM_NIL_STRING_LOCALS: std::cell::RefCell<std::collections::BTreeMap<String,std::collections::BTreeSet<String>>> = const { std::cell::RefCell::new(std::collections::BTreeMap::new()) };
    static CURDIR_LINUX_NATIVE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
// Ordinary native backend (Linux or Windows, not Mach-O, not LLVM).
static ORDINARY_NATIVE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static MACHO_MODE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static MACHO_ARM64: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

// The preprocessor is part of hbc: every compile runs it automatically
// (shared engine in pp.rs; hpp is only a standalone debug frontend).
#[path = "pp.rs"]
mod pp;
mod hasm;
mod dyn_float;
mod hpe;
mod hmacho;
mod vas;
mod macro_m1;
mod prune;
mod peep;
mod loopreg;
mod module_static;
mod hbrdd;

#[derive(Clone, Copy, PartialEq, Debug)]
enum Ty { NumLocal, F64, I64, Str, Bool, Date, Arr(usize), Block(usize, BRet), DArr, DArrU, DArr2, DArr3, DArr4, DArrS, StrOwn, Dyn, Hash, DArrRef, DArrRef2, RefI64, RefDyn, RefStrOwn, DArrDyn, AView, Obj(u32) }

// What a codeblock body's LAST expression returns (original t1.prg piece):
// Int = an i64 in %rax; Nil = a payload-free Dyn NIL pair (%rax=1, %rdx=0,
// oracles t1a-t1h: eval returns NIL). StrOwn uses the ordinary native pair
// (pointer in %rax, length in %rdx). The kind travels WITH the type so a
// block's runtime return convention is never assumed from a variable or a
// block id: assignment, parameter passing and function returns carry it,
// and routes that would mix kinds are named rejections, not miscompiles.
#[derive(Clone, Copy, PartialEq, Debug)]
enum BRet { Int, Nil, Bool, StrOwn }

thread_local! {
    static FOR_INLINE_BLOCKS: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static MODULE_SCALAR_GETTERS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn module_scalar_getter(e:&Expr)->bool {
    matches!(e,Expr::Call(id,aa)if aa.is_empty()&&MODULE_SCALAR_GETTERS.with(|m|m.borrow().contains(id)))
}

// Dyn is the tagged-union value for any route that can carry NIL (probes
// n1/n2/n3): a 16-byte {tag, payload} pair. Integer tag 0 is runtime
// display provenance, tag 9 literal/copy provenance, and tag 1 is NIL.
// No integer payload is reserved. Scalar I64 slots also use 16 bytes
// (value plus display provenance). In registers a Dyn travels
// as rax=tag, rdx=payload (the Str ptr/len convention reused); on the
// stack the tag is the first word, payload the second.

#[derive(Clone, Copy, PartialEq, Debug)]
enum CmpOp { Eq, EqEq, Ne, Lt, Le, Gt, Ge, Contains } // EqEq: == measured for integers (hk124) and DArr identity (hk126)

thread_local! {
    // lowered `o:&m(args)` per (site id, receiver class): the ordinary static if-chain
    static DYN_SEND_LOWER: std::cell::RefCell<std::collections::HashMap<(String, u32), Expr>> = std::cell::RefCell::new(std::collections::HashMap::new());
}

static BLOCK_ID: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

// Compiler version. Bumped to the release tag's version (without the "v")
// just before each release is published - a step of the release pipeline;
// between releases it carries the next version with a "-dev" suffix.
// `hbc --version` prints "hbc <HBC_VERSION>" on stdout and exits 0.
const HBC_VERSION: &str = "0.11.8";

// Set only while a bare call STATEMENT is type-checked: a procedure-style
// call (no return value) is legal in statement position (hk216) even
// though its result cannot be USED in an expression. Single-threaded
// compiler; the flag is reset right after the call returns.
thread_local! {
    static CALL_STMT_CTX: std::cell::Cell<bool> = std::cell::Cell::new(false);
}

// f64 literal constants for the current program (rodata .Lf64cN), cleared
// per compilation unit where `strs` is created.
thread_local! {
    static F64_CONSTS: std::cell::RefCell<Vec<u64>> = std::cell::RefCell::new(Vec::new());
}

fn f64_const(bits: u64) -> usize {
    F64_CONSTS.with(|c| { let mut v = c.borrow_mut(); v.push(bits); v.len() - 1 })
}
// Numeric literal view for Harbour's compile-time constant fold (probes hk291/hk296/hk298):
// Float/FloatV are doubles with their written/folded dec; Int is a long
// (dec 0). Returns (value, dec).
// INKEY timeout in whole milliseconds: only a finite literal from 0.01 s (the
// oracle waits forever below that) to one day, rounded to the nearest ms.
// Dyn+Dyn runtime '+' is typed Dyn only for nodes the checker marked at a
// consumer that already accepts a Dyn cell (print item, assignment to a Dyn
// slot, and '+' operand chains below those). Every other Dyn+Dyn keeps the
// numeric route and its I64 type, so integer contexts are unchanged.
// Dyn op I64 and I64 op Dyn ('*', '+', '-'): a Dyn operand may hold a float at run time, which the integer
// extraction cannot multiply. At a marked Dyn consumer the product takes the Dyn*Dyn route, the
// static integer operand entering it as an integer cell.
fn mul_mixed_tys(op: char, ta: Ty, tb: Ty) -> bool {
    matches!(op, '*' | '+' | '-') && ((ta == Ty::Dyn && matches!(tb, Ty::I64 | Ty::F64)) || (matches!(ta, Ty::I64 | Ty::F64) && tb == Ty::Dyn))
}
fn dynplus_marked(e: &Expr) -> bool {
    DYNPLUS_NODES.with(|v| v.borrow().contains(&(e as *const Expr as usize)))
}
fn mark_dynplus(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) {
    let _ = mark_dynplus_rec(e, env, sigs, n);
}
// Numeric builtin argument that may be a Dyn (a variable, a call result or an
// arithmetic expression with a Dyn operand). The arithmetic node takes the Dyn
// route (marked) so a float payload is added/multiplied by kind, and the
// consumer unpacks the resulting cell by kind. Other types keep their rules.
fn dyn_num_arg_ty(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    mark_dynplus(e, env, sigs, n);
    type_expr(e, env, sigs, n)
}
// Returns the node ids it inserted. A '+' child stays marked only when its
// parent is itself a Dyn consumer: Dyn+Dyn (marked) or string+Dyn concat.
// A parent on the numeric route (e.g. `a+b+1`) un-marks its children so no
// owned Dyn string temporary reaches an integer conversion.
fn mark_dynplus_rec(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Vec<usize> {
    let mut ins: Vec<usize> = Vec::new();
    // A comparison accepts Dyn cells on either side (its helpers dispatch on the tags), so arithmetic operands keep their marks.
    if let Expr::Cmp(_, a, b) = e {
        ins.extend(mark_dynplus_rec(a, env, sigs, n));
        ins.extend(mark_dynplus_rec(b, env, sigs, n));
        return ins;
    }
    if let Expr::LAnd(a, b) | Expr::LOr(a, b) = e {
        ins.extend(mark_dynplus_rec(a, env, sigs, n));
        ins.extend(mark_dynplus_rec(b, env, sigs, n));
        return ins;
    }
    if let Expr::LNot(a) = e {
        ins.extend(mark_dynplus_rec(a, env, sigs, n));
        return ins;
    }
    if let Expr::Bin(mop @ ('+' | '-' | '*'), a, b) = e {
        let mut kids = mark_dynplus_rec(a, env, sigs, n);
        kids.extend(mark_dynplus_rec(b, env, sigs, n));
        // The two type_expr calls below are SPECULATIVE: they only feed the
        // route decision. type_expr is not pure - typing a call marks its heap
        // arguments moved, and the real typing pass visits these nodes again
        // and would see a use-after-move (oracle regression: F( G( s ) + "y", 1 )
        // with a Dyn parameter). Snapshot and restore the moved flags so the
        // speculation leaves no trace; the marks in DYNPLUS_NODES stay (they
        // are the point of the walk). Evidence collection into sigs is
        // monotone and idempotent, so it needs no restore.
        let saved_moved: Vec<bool> = env.iter().map(|v| v.moved).collect();
        let ta = type_expr(a, env, sigs, n);
        let tb = type_expr(b, env, sigs, n);
        for (v, s) in env.iter_mut().zip(saved_moved.iter()) { v.moved = *s; }
        let strish = |t: &Result<Ty, String>| matches!(t, Ok(Ty::Str | Ty::StrOwn));
        let dynt = |t: &Result<Ty, String>| matches!(t, Ok(Ty::Dyn));
        let mixed = matches!((&ta, &tb), (Ok(x), Ok(y)) if mul_mixed_tys(*mop, *x, *y));
        let dd = !DBF_USED.with(|v| v.get()) && ((dynt(&ta) && dynt(&tb)) || mixed);
        let sd = *mop == '+' && ((strish(&ta) && dynt(&tb)) || (dynt(&ta) && strish(&tb)));
        if dd {
            ins.extend(kids);
            let id = e as *const Expr as usize;
            DYNPLUS_NODES.with(|v| v.borrow_mut().insert(id));
            ins.push(id);
        } else if sd {
            ins.extend(kids);
        } else {
            DYNPLUS_NODES.with(|v| { let mut m = v.borrow_mut(); for k in kids { m.remove(&k); } });
        }
    }
    ins
}

// Load a float value into %xmm0 (value) and %rdi (packed metadata:
// Harbour item length in the high bits, dec in the low 16): literals,
// F64 locals and checked +,-,*,/ arithmetic on numeric values (phase 2). (EVERY numeric division is a
// double with dec = SET DECIMALS, 2 by default - oracle hk292 prints 5.00
// for variable 10/2 while the compiler fold prints 5 for literal 10/2,
// compile-time division fold, oracle hk291). Everything else is
// rejected by the checker before codegen.
// Dyn division extracts a double by kind. Owned temporaries must be
// released on BOTH success and caught-error paths; borrowed locals stay
// untouched. Caught runtime errors remain description strings in this
// increment, not Harbour Error objects (registered runtime divergence).
fn cg_dyn_owned_release32(owned: bool, k: usize, out: &mut String) {
    if owned {
        out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_release\n");
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Ldivarr{k}\n    mov 8(%rsp), %rdi\n    call hbc_freestr\n    jmp .Ldivfreed{k}\n.Ldivarr{k}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Ldivobj{k}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Ldivfreed{k}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Ldivfreed{k}\n.Ldivobj{k}:\n"));
        if CLASSES.with(|c| !c.borrow().is_empty()) {
            out.push_str(&format!("    @HBC_TAG_KIND@cmpq $13, (%rsp)@HBC_TAG_END@\n    jne .Ldivfreed{k}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Ldivfreed{k}\n    call hrobj_release\n"));
        }
        out.push_str(&format!(".Ldivfreed{k}:\n"));
    }
}

// Dyn operand of a numeric builtin or `%`: the double is taken BY KIND (a
// float payload through hbc_float_unpack, integer tags converted), owned
// temporaries are released, and a NIL/string/logical/array payload is the clean
// registered type error (Harbour's dialog is the registered difference).
fn cg_dyn_f64(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_div_operand(e, env, sigs, strs, out, target);
    out.push_str("    test %rax, %rax\n    jne hbc_type_error\n    xor %ecx, %ecx\n");
}
// Int(Dyn): integer tags are returned exactly, a float payload truncates toward zero.
fn cg_dyn_int_trunc(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(e, env, sigs, strs, out, target);
    cg_loaded_int_trunc(dyn_expr_owned::dyn_expr_owned(e),out);
}
fn cg_loaded_int_trunc(owned:bool,out:&mut String) {
    let k=fresh_lbl();
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 24(%rsp)\n");
    out.push_str(&format!("    cmp $5, %al\n    je .Ldivfloat{k}\n    test %rax, %rax\n    je .Ldivint{k}\n    cmp $9, %rax\n    je .Ldivint{k}\n    movq $1, 24(%rsp)\n    movq $0, 16(%rsp)\n    jmp .Ldivsave{k}\n.Ldivfloat{k}:\n    call hbc_float_unpack\n    cvttsd2si %xmm0, %rax\n    mov %rax, 16(%rsp)\n    jmp .Ldivsave{k}\n.Ldivint{k}:\n    mov %rdx, 16(%rsp)\n.Ldivsave{k}:\n"));
    cg_dyn_owned_release32(owned, k, out);
    // Tag 9 carries literal/copy integer display provenance; tag 0 and
    // truncated floats are runtime results. Read the saved tag after release.
    out.push_str("    mov 24(%rsp), %rcx\n    mov 16(%rsp), %rax\n    xor %edx, %edx\n    cmpq $9, (%rsp)\n    sete %dl\n    add $32, %rsp\n    test %rcx, %rcx\n    jne hbc_type_error\n");
}

// Dyn count of Left/Right/PadL. Integer tags are exact. Harbour defaults a
// non-numeric count to 0 in Right/PadL (an empty result; oracle probes
// dc_str_r/dc_log_r/dc_str_p/dc_log_p and the DC1b per-kind probes
// dc_tarr_*/dc_thash_*/dc_tblk_*/dc_tobj_*), while Left raises an argument
// error there (the registered difference). RCX is the kind flag: 1 = invalid
// non-numeric (value 0; Left throws after releasing its snapshot). A FLOAT
// count truncates toward zero, exactly Harbour's behavior (measured: 2.7 -> 2,
// 0.5 -> 0, -1.5 -> -1, 100.9 -> 100; out-of-range floats land on the
// cvttsd2si indefinite value INT64_MIN, whose empty-string results match the
// oracle for 2^2000 and -2^2000). The tag is compared as the low byte, like
// every other float-tag site: hbc_float_new sets the sign bit on its tag, so
// a full-register compare against 5 would miss boxed floats. Date, hash,
// block and object counts are named
// rejections elsewhere in typing, so the reachable invalid kinds are NIL,
// string, logical and array.
fn cg_dyn_count_or_zero(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(e, env, sigs, strs, out, target);
    cg_loaded_count_or_zero(dyn_expr_owned::dyn_expr_owned(e),out);
}
fn cg_loaded_count_or_zero(owned:bool,out:&mut String) {
    let k=fresh_lbl();
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 24(%rsp)\n");
    out.push_str(&format!("    cmp $5, %al\n    je .Ldzfloat{k}\n    test %rax, %rax\n    je .Ldzint{k}\n    cmp $9, %rax\n    je .Ldzint{k}\n    movq $1, 24(%rsp)\n    movq $0, 16(%rsp)\n    jmp .Ldzsave{k}\n.Ldzfloat{k}:\n    call hbc_float_unpack\n    cvttsd2si %xmm0, %rax\n    mov %rax, 16(%rsp)\n    jmp .Ldzsave{k}\n.Ldzint{k}:\n    mov %rdx, 16(%rsp)\n.Ldzsave{k}:\n"));
    cg_dyn_owned_release32(owned, k, out);
    out.push_str("    mov 24(%rsp), %rcx\n    mov 16(%rsp), %rax\n    xor %edx, %edx\n    add $32, %rsp\n");
}
fn cg_div_operand(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(e, env, sigs) != Ty::Dyn {
        cg_f64_operand(e, env, sigs, strs, out, target);
        out.push_str("    xor %eax, %eax\n");
        return;
    }
    cg_expr(e, env, sigs, strs, out, target);
    let k=fresh_lbl();
    let owned=dyn_expr_owned::dyn_expr_owned(e);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 24(%rsp)\n");
    out.push_str(&format!("    cmp $5, %al\n    je .Ldivfloat{k}\n    test %rax, %rax\n    je .Ldivint{k}\n    cmp $9, %rax\n    je .Ldivint{k}\n    movq $1, 24(%rsp)\n    xorpd %xmm0, %xmm0\n    jmp .Ldivsave{k}\n.Ldivfloat{k}:\n    call hbc_float_unpack\n    jmp .Ldivsave{k}\n.Ldivint{k}:\n    cvtsi2sd %rdx, %xmm0\n.Ldivsave{k}:\n    movsd %xmm0, 16(%rsp)\n"));
    cg_dyn_owned_release32(owned, k, out);
    // Return invalid-kind flag in RAX, not an early throw: the caller
    // must evaluate BOTH operands before reporting the argument error.
    out.push_str("    mov 24(%rsp), %rax\n    movsd 16(%rsp), %xmm0\n    add $32, %rsp\n    mov $2, %ecx\n");
}

// Discard a completed prefix immediately. Nothing remains pending when the
// following expression throws; variables are borrowed and never released here.
fn cg_seq_discard(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let t = expr_ty::expr_ty(e, env, sigs);
    if t == Ty::F64 { cg_f64_load(e, env, sigs, strs, out, target); }
    else { cg_value::cg_value(e, env, sigs, strs, out, target); }
    if t == Ty::StrOwn && !matches!(e, Expr::Var(_)) {
        out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");
    }
}

// Scoped copies for named string arguments of scalar calls evaluated by
// ValType. Uses the established owned-copy boundary, never shared storage.
thread_local! { static VALTYPE_SCALAR_COPY: std::cell::Cell<usize> = const { std::cell::Cell::new(0) }; }
struct ValtypeScalarCopy;
impl ValtypeScalarCopy {
    fn enter() -> Self { VALTYPE_SCALAR_COPY.with(|v|v.set(v.get()+1)); Self }
}
impl Drop for ValtypeScalarCopy {
    fn drop(&mut self) { VALTYPE_SCALAR_COPY.with(|v|v.set(v.get()-1)); }
}
fn valtype_scalar_copy(id:&str,a:&Expr,sigs:&[Sig]) -> bool {
    VALTYPE_SCALAR_COPY.with(|v|v.get()>0) && matches!(a,Expr::Var(_))
        && sigs.iter().any(|s|s.name==id && matches!(s.ret,Some(Ty::I64|Ty::Bool|Ty::F64|Ty::Str|Ty::StrOwn)))
}

// Narrow ValType arithmetic frontier: no direct division, sequence, inline
// assignment, indexing or new storage behavior. Calls keep their own checks.
fn valtype_float_arithmetic(e: &Expr) -> bool {
    match e {
        Expr::Bin('+' | '-' | '*', a, b) => valtype_float_arithmetic(a) && valtype_float_arithmetic(b),
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Var(_) | Expr::Call(..) => true,
        _ => false,
    }
}

fn cg_f64_load(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let op_start = out.len();
    cg_f64_load_inner(e, env, sigs, strs, out, target);
    if let Expr::Bin(_, a, b) = e {
        if operr_simple(a) && operr_simple(b) { if let Some(c) = operr_code_for_expr(e) { operr_rewrite(target, out, op_start, c); } }
    }
    if let Expr::Call(id, args) = e { if args.iter().all(operr_simple) { if let Some(c) = operr_builtin_code(id, args.len()) { operr_rewrite(target, out, op_start, c); } } }
}
fn cg_f64_load_inner(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match e {
        Expr::Set(..) => unreachable!("inline `:=` is restricted to integer/logical values in this increment (checked)"),
        Expr::Seq(es) if cg_f64_seq_calls::handles_f64_seq() => { cg_f64_seq_calls::cg_f64_seq_builtin(es, env, sigs, strs, out, target); }

        Expr::Float(txt, dec) if cg_f64_scalars::handles_float() => { cg_f64_scalars::cg_float_builtin(txt, dec, out); }
        Expr::FloatV(bits, dec) if cg_f64_scalars::handles_floatv() => { cg_f64_scalars::cg_floatv_builtin(bits, dec, out); }
        Expr::Var(v) if cg_f64_scalars::handles_f64_var() => { cg_f64_scalars::cg_f64_var_builtin(v, env, out); }
        Expr::Bin(op, a, b) if cg_f64_bin::handles_f64_bin() => { cg_f64_bin::cg_f64_bin_builtin(op, a, b, env, sigs, strs, out, target); }
        Expr::Call(..) | Expr::Send(..) if cg_f64_seq_calls::handles_f64_call_send() => { cg_f64_seq_calls::cg_f64_call_send_builtin(e, env, sigs, strs, out, target); }
        _ => unreachable!("float expressions are literals, locals, calls or checked +,-,*,/ arithmetic"),
    }
}

// Load one operand of float arithmetic: value into %xmm0, its Harbour
// dec metadata into %ecx (0 for integers). Integers
// convert with cvtsi2sd like the VM's (double)n reads (oracle hk300:
// 2^53+1 rounds to 2^53 and compares .T. against 9007199254740992.0).

// Returns payload in rax and kind/format word in rdx. Pure scalar copies only.
fn cg_num(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match expr_ty::expr_ty(e,env,sigs) {
        Ty::F64 => {cg_f64_load(e,env,sigs,strs,out,target);out.push_str("    movq %xmm0, %rax\n    mov %rdi, %rdx\n");},
        Ty::NumLocal => match e {
            Expr::Var(id) => {let v=env.iter().rev().find(|v|v.name==*id).unwrap();out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n",v.off,v.off-8));},
            Expr::Bin(op,a,b) => {
                let (aa,bb,ee)=num_temps(a,b,env,sigs,strs,out,target);
                let l=fresh_lbl();let d=fresh_lbl();
                out.push_str(&format!("    mov -{}(%rbp), %rdx\n    or -{}(%rbp), %rdx\n    cmp $1, %rdx\n    ja .Lnfloat{}\n    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rcx\n",aa.off-8,bb.off-8,l,aa.off,bb.off));
                let ins=match op {'+'=>"add",'-'=>"sub",'*'=>"imul",_=>unreachable!("checked numeric-local op")};
                out.push_str(&format!("    {} %rcx, %rax\n    jo .Lnfloat{}\n    xor %edx, %edx\n    jmp .Lndone{}\n.Lnfloat{}:\n",ins,l,d,l));
                let ex=Expr::Bin(*op,Box::new(Expr::Var(aa.name.clone())),Box::new(Expr::Var(bb.name.clone())));
                cg_f64_load(&ex,&ee,sigs,strs,out,target);
                out.push_str(&format!("    movq %xmm0, %rax\n    mov %rdi, %rdx\n.Lndone{}:\n",d));
            },
            _=>unreachable!("numeric-local expression rejected before lowering"),
        },
        Ty::I64 => {cg_expr(e,env,sigs,strs,out,target);},
        _=>unreachable!("checked numeric local input"),
    }
}
fn num_temps(a: &Expr,b: &Expr,env: &[CgLocal],sigs: &[Sig],strs: &mut Vec<String>,out: &mut String,target: Target)->(CgLocal,CgLocal,Vec<CgLocal>){
    let off=AVIEW_FRAME_END.with(|c|{let x=c.get()+32;c.set(x);x});let id=fresh_lbl();
    let aa=CgLocal{name:format!("__num_a_{}",id),ty:Ty::NumLocal,off};
    let bb=CgLocal{name:format!("__num_b_{}",id),ty:Ty::NumLocal,off:off-16};
    cg_num(a,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",aa.off,aa.off-8));
    cg_num(b,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",bb.off,bb.off-8));
    let mut ee=env.to_vec();ee.push(aa.clone());ee.push(bb.clone());(aa,bb,ee)
}

fn cg_f64_operand(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(e,env,sigs)==Ty::NumLocal {
        cg_num(e,env,sigs,strs,out,target);
        let l=fresh_lbl();let d=fresh_lbl();
        out.push_str(&format!("    cmp $1, %rdx\n    ja .Lnopfloat{}\n    cvtsi2sd %rax, %xmm0\n    xor %ecx, %ecx\n    jmp .Lnopdone{}\n.Lnopfloat{}:\n    movq %rax, %xmm0\n    movzwl %dx, %ecx\n.Lnopdone{}:\n",l,d,l,d));
    } else if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
        cg_f64_load(e, env, sigs, strs, out, target);
        out.push_str("    mov %rdi, %rcx\n    movzwl %cx, %ecx\n");
    } else if expr_ty::expr_ty(e, env, sigs) == Ty::Dyn {
        cg_dyn_f64(e, env, sigs, strs, out, target);
    } else {
        cg_expr(e, env, sigs, strs, out, target);
        // D5 fix: a Dyn casilla carries the tag in %rax and the PAYLOAD in
        // %rdx; without the extraction the conversion read the tag (9 for
        // an integer casilla) as the value - `local x` / `x := 100` /
        // `? x ^ 2` printed 81.00 instead of 10000.00 ( Harbour runs the
        // payload; regression t1675). NIL payload -> clean type error,
        // Harbour's dialog is the registered difference.
        out.push_str("    cvtsi2sd %rax, %xmm0\n    xor %ecx, %ecx\n");
    }
}
thread_local! {
    static TRACE_ORIGINS: std::cell::RefCell<Vec<(String, usize)>> = std::cell::RefCell::new(Vec::new());
    static TRACE_BLOCK_LINES: std::cell::RefCell<std::collections::HashMap<usize, usize>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static PROC_LINES: std::cell::RefCell<Vec<usize>> = std::cell::RefCell::new(Vec::new());
    static PROC_NAME: std::cell::RefCell<String> = std::cell::RefCell::new(String::new());
    // CUR_FN: the function whose body is being checked/emitted right now
    // (hb_PValue exposes ITS declared parameters - multiarg). IN_BLOCK:
    // set while a codeblock body is checked/emitted, where hb_PValue is a
    // named rejection (it would expose the block's own parameters).
    static CUR_FN: std::cell::RefCell<String> = std::cell::RefCell::new(String::new());
    static THREADSTATIC_LINES: std::cell::RefCell<Vec<usize>> = std::cell::RefCell::new(Vec::new());
    static CUR_PARAMS: std::cell::RefCell<Vec<String>> = std::cell::RefCell::new(Vec::new());
    static RETAGGED_DATE: std::cell::RefCell<Vec<(String, String)>> = std::cell::RefCell::new(Vec::new());
    static IN_BLOCK: std::cell::Cell<bool> = std::cell::Cell::new(false);
    // Codeblock captures (bounded increment: direct codeblock literals in
    // AScan). The checker resolves each free name in the enclosing scope,
    // registers the resolved captures and the per-parameter element types
    // per block id; codegen reads both when emitting the block function
    // and its call sites. CAPTURE_MODE is None outside AScan's block
    // argument (captures stay a named rejection everywhere else).
    static PERSISTENT_BLOCK_RETURNS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // CLOSURE-1: ids of block literals that are the whole body of a factory function
    // (`FUNCTION F(a) RETURN {|| a }`). Their captured parameters are copied BY VALUE
    // into a heap environment, which is exact because nothing can reassign them.
    static ESCAPE_BLOCKS: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // Names an escaping block assigns: its own environment slot is written back on exit.
    static ESCAPE_MUT: std::cell::RefCell<std::collections::HashMap<usize, Vec<String>>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static PERSISTENT_INTEGER_BLOCKS: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static BLOCK_CAPTURES: std::cell::RefCell<std::collections::HashMap<usize, Vec<(String, Ty)>>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static BLOCK_PARAM_TYS: std::cell::RefCell<std::collections::HashMap<usize, Vec<Ty>>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static CAPTURE_MODE: std::cell::Cell<Option<u8>> = std::cell::Cell::new(None); // 0: integer elements, 1: string elements
    // Comparator mode (ASort's bOrder block): EVERY block parameter is an
    // element (x and y), not just the first one.
    static COMPARATOR_MODE: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static TRACE_LINE: std::cell::Cell<usize> = std::cell::Cell::new(0);
    static PROC_METADATA_LINES: std::cell::Cell<bool> = std::cell::Cell::new(true);
    static TRACE_OFFSET: std::cell::Cell<usize> = std::cell::Cell::new(0);
}
fn new_block_id() -> usize { BLOCK_ID.fetch_add(1, std::sync::atomic::Ordering::SeqCst) }

// Diagnostic records are native-frame locals, not a value stack or evaluator.
fn trace_location(name: &str, line: usize, strs: &mut Vec<String>, out: &mut String) {
    let (path, original) = TRACE_ORIGINS.with(|m| m.borrow().get(line.saturating_sub(1)).cloned())
        .unwrap_or_else(|| ("<unknown>".to_string(), line));
    let proc_line = PROC_LINES.with(|v| v.borrow().get(line.saturating_sub(1)).copied()).unwrap_or(original);
    TRACE_LINE.with(|v| v.set(proc_line));
    let text = format!("  at {} ({}:{})\n", name, path, original);
    let len = text.len();
    let id = strs.len(); strs.push(text);
    let off = TRACE_OFFSET.with(|o| o.get());
    // r11 is scratch in generated code; flags and value registers survive.
    out.push_str(&format!("    lea .Lstr{}(%rip), %r11\n    mov %r11, -{}(%rbp)\n    movq ${}, -{}(%rbp)\n", id, off - 8, len, off - 16));
    if PROC_METADATA_LINES.with(|v|v.get()) { out.push_str(&format!("    movq ${}, -{}(%rbp)\n", proc_line, off - 24)); }
}
fn trace_link(off: usize, strs: &mut Vec<String>, out: &mut String) {
    TRACE_OFFSET.with(|o| o.set(off));
    out.push_str(&format!("    mov hbc_trace_top(%rip), %r11\n    mov %r11, -{}(%rbp)\n    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n    lea -{}(%rbp), %r11\n    mov %r11, hbc_trace_top(%rip)\n", off, off - 8, off - 16, off));
    // Borrowed canonical language name. Diagnostic text layout stays unchanged.
    let name = PROC_NAME.with(|v| v.borrow().clone());
    let ix = strs.len(); let len = name.len(); strs.push(name);
    out.push_str(&format!("    movq $0, -{}(%rbp)\n    lea .Lstr{}(%rip), %r11\n    mov %r11, -{}(%rbp)\n    movq ${}, -{}(%rbp)\n", off - 24, ix, off - 32, len, off - 40));
    if MACRO_CONTEXT.with(|c|c.get()) {
        out.push_str(&format!("    mov -{}(%rbp), %r11\n    test %r11, %r11\n    jz 71f\n    mov 48(%r11), %r10\n71:\n    mov %r10, -{}(%rbp)\n    mov %r10, %rdi\n    call hrmacro_enter\n    mov %rax, -{}(%rbp)\n",off,off-48,off-56));
    }
}
// Program-wide fail-closed proof: skipping line stores is allowed only when
// every checked AST node is known not to invoke stack introspection. A future
// expression/statement kind lands in the conservative `true` arm. Unknown
// builtins, function references, Eval/macros and externs keep metadata enabled.
fn proc_metadata_needed(funcs: &[Func], externs: bool) -> bool {
    fn expr(e: &Expr, funcs: &[Func]) -> bool {
        match e {
            Expr::Int(_) | Expr::Float(..) | Expr::Str(_) | Expr::Log(_) | Expr::Nil | Expr::Var(_) => false,
            Expr::Bin(_,a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => expr(a,funcs)||expr(b,funcs),
            Expr::LNot(a) | Expr::Set(_,a) => expr(a,funcs),
            Expr::Call(id,args) => {
                if ["procname", "procline", "eval"].iter().any(|n|is_builtin(id,n)) { return true; }
                let direct = funcs.iter().any(|f| f.name == *id);
                let safe_builtin = ["str", "len", "hb_ntos", "chr", "asc", "replicate", "space", "strtran", "substr", "upper", "lower", "left", "right", "at", "trim", "ltrim", "rtrim", "alltrim", "int", "abs", "padr", "valtype", "hb_eol", "empty", "round", "min", "max", "qout", "qqout", "outstd", "outerr", "padc", "rat", "stuff", "isdigit", "isalpha", "isupper", "islower", "strzero"].iter().any(|n|is_builtin(id,n));
                (!direct && !safe_builtin) || args.iter().any(|a|expr(a,funcs))
            }
            _ => true,
        }
    }
    fn stmts(ss:&[Stmt],funcs:&[Func])->bool {
        ss.iter().any(|s|match s {
            Stmt::Local(_,_,e)|Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::CallStmt(_,e) => expr(e,funcs),
            Stmt::Print(_,es,_) => es.iter().any(|e|expr(e,funcs)),
            Stmt::Ret(_,e) => e.as_ref().map_or(false,|e|expr(e,funcs)),
            Stmt::If(_,e,a,b) => expr(e,funcs)||stmts(a,funcs)||stmts(b,funcs),
            Stmt::While(_,e,b) => expr(e,funcs)||stmts(b,funcs),
            Stmt::For(_,_,a,b,c,ss) => expr(a,funcs)||expr(b,funcs)||expr(c,funcs)||stmts(ss,funcs),
            Stmt::Try(_,b,c,f) => stmts(b,funcs)||c.as_ref().map_or(false,|(_,cb)|stmts(cb,funcs))||f.as_ref().map_or(false,|fb|stmts(fb,funcs)),
            Stmt::CatchBind(..) => false,
            Stmt::Break(_,e) => expr(e,funcs),
            Stmt::Exit(_)|Stmt::Loop(_) => false,
            _ => true,
        })
    }
    externs || funcs.iter().any(|f| stmts(&f.stmts,funcs))
}

fn trace_unlink(off: usize, out: &mut String) {
    if MACRO_CONTEXT.with(|c|c.get()) {
        out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movsd %xmm0, 16(%rsp)\n    mov %rdi, 24(%rsp)\n    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    call hrmacro_leave\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    movsd 16(%rsp), %xmm0\n    mov 24(%rsp), %rdi\n    add $32, %rsp\n",off-48,off-56));
    }
    out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov %r11, hbc_trace_top(%rip)\n", off));
}

// Unique-label counter for inline branches emitted by codegen: every
// emission of the same construct gets a fresh id, so two comparisons in
// one function (or one construct emitted twice) can never collide.
// Fixed numeric labels caused two silent miscompares (iteration 33b).
static LBL_ID: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);
fn fresh_lbl() -> usize { LBL_ID.fetch_add(1, std::sync::atomic::Ordering::SeqCst) }


#[derive(Debug, Clone)]
enum Expr {
    FloatV(u64, u8), // compiler-folded float constant (Harbour compile-time division fold): IEEE-754 bits, decimal metadata
    Float(String, u8), // float literal: normalized text, written decimal count
    Int(String),
    Str(String),
    Var(String),
    Seq(Vec<Expr>), // parenthesized scalar list, value is the last expression
    Inc(String, i8, bool), // variable lvalue, delta +1/-1, prefix flag
    Call(String, Vec<Expr>),
    ByRef(String),             // `@x` call argument: exclusive borrow of the caller's slot (hk216 family; alias rejection diverges from hk219, registered)
    RefEval(String),           // `(@x)`: parenthesized by-reference expression - a borrow read of the slot that never moves it (S7; oracle re1-re5)
    FuncRef(String),           // `@f()` call argument: function reference for hb_threadStart (threads increment)
    Bin(char, Box<Expr>, Box<Expr>),
    Cmp(CmpOp, Box<Expr>, Box<Expr>), // i64 operands only (checked in analysis)
    ArrLit(Vec<Expr>),             // {e1, ..., eN}; i64 elements, fixed size
    Index(String, Box<Expr>),      // a[i]; Harbour base 1 (probe a1)
    Index2(String, Box<Expr>, Box<Expr>),
    Index3(String, Box<Expr>, Box<Expr>, Box<Expr>), // a[i][j] / a[i,j] on a DArr2 (probe m1/m2)
    Index4(String, Box<Expr>, Box<Expr>, Box<Expr>, Box<Expr>), // a[i,j,k,l] / a[i][j][k][l] on a DArr4 (hk103-hk107)
    IdxCompound(String, Box<Expr>, char, Box<Expr>), // a[i] op= e as a value (op +,-,*; tests/arrayidx.prg): the index runs once and first, the right side once and second, the expression yields the NEW cell
    Set(String, Box<Expr>),          // `name := e` as an expression (original parexpr.prg; probe px2: Harbour accepts it in any expression position): the value is the NEW variable content
    BlockLit(usize, Vec<String>, Vec<Expr>), // {|p1, p2| e1, e2} -> last (probes c1-c5)
    DArrNew,                     // {} : empty DYNAMIC array (probes d1, e4)
    SelfObj,                     // Self (oracle cl2: return Self chains)
    SelfGet(String),             // ::name inside a method (class parser landed; codegen pending)
    Send(Box<Expr>, String, Vec<Expr>), // obj:name(args) / obj:name - Harbour message send (cl1/cl10)
    Nil,                         // NIL: tagged i64 sentinel (probes n1: prints NIL, NIL==NIL .T., NIL==0 .F.)
    // Hash literal: string keys, i64 values (v1). {=>} is the empty
    // hash; {} stays the empty dynamic array.
    HashLit(Vec<(Expr, Expr)>),
    Log(bool),                   // .T./.F. (hk197)
    LNot(Box<Expr>),             // .NOT. x (hk197)
    LAnd(Box<Expr>, Box<Expr>),  // x .AND. y, short-circuit (hk203)
    LOr(Box<Expr>, Box<Expr>),   // x .OR. y, short-circuit (hk203)
}

#[derive(Clone, Debug, PartialEq)]
enum CaseLit { Int(String), Str(String) }

// These typed families never match against each other in Harbour SWITCH.
// Their bodies may still run by fall-through from an earlier label.
fn switch_cross_family(st: Ty, label: &CaseLit) -> bool {
    matches!((st, label), (Ty::I64, CaseLit::Str(_)) | (Ty::Str | Ty::StrOwn, CaseLit::Int(_)))
}

fn switch_early_default_limit(case: usize) -> String {
    format!("line {}: `case` after `otherwise` is a named rejection in this PoC (Harbour accepts `otherwise` first, oracle sw-oth-first; registered divergence)", case)
}

// Labels carry internal source lines, in order even for statements separated
// by semicolons. The default is not a compare; this is its body position.
fn switch_default_index(arms: &[(usize, CaseLit, Vec<Stmt>)], default_line: usize) -> usize {
    arms.partition_point(|(line, _, _)| *line < default_line)
}

#[derive(Debug)]
enum Stmt {
    Local(usize, String, Expr),
    Static(usize, String, Expr), // process-owned integer slot, never activation-owned
    Print(usize, Vec<Expr>, bool), // bool: true = `??` (no leading newline)
    Ret(usize, Option<Expr>),
    If(usize, Expr, Vec<Stmt>, Vec<Stmt>), // line, condition, then, else (possibly empty)
    While(usize, Expr, Vec<Stmt>), // line, condition, body
    Assign(usize, String, Expr),   // x := expr on an already-declared local
    MemvarSet(usize, bool, String, Expr), // real scoped declaration followed by put
    MemvarDecl(usize, bool, String), // declaration only, preserve prior/default value
    MemvarUse(usize, String), // bare MEMVAR: register the runtime memvar slot (Dyn, off==0) but CREATE nothing (oracle mm6: a never-created name is BASE/1003 at runtime)
    HDel(usize, String, Expr), // hb_HDel(h, key) statement: remove the key's entry (hk155/hk156)
    HDelAt(usize, String, Expr), // hb_HDelAt(h, n) statement: remove the entry at the 1-based position (hk187/hk190)
    HClear(usize, String), // hb_HClear(h) statement: empty the hash, resetting the CaseMatch flag (hk191/hk193)
    HFill(usize, String, Expr), // hb_HFill(h, value) statement: overwrite every value, keys/order kept (hk192)
    HMerge(usize, String, String), // hb_HMerge(dst, src) statement: upsert every src entry into dst (hk164/hk165)
    HCopy(usize, String, String, Option<Expr>, Option<Expr>), // hb_HCopy(src, dst [, start [, count]]) statement: upsert the src range into dst (hk195 family)
    HSet(usize, String, Expr, Expr), // hb_HSet(h, key, value) statement: functional hash write (hk159/hk161); the hash it returns is out of the statement surface (registered)
    HSetCaseMatch(usize, String, Expr), // hb_HSetCaseMatch(h, flag) statement: set the hash's key-matching mode (hk169/hk170); the hash it returns is out of the statement surface (registered, like hb_HSet's)
    ArrSet(usize, String, Expr, Expr), // a[i] := expr (index is 1-based)
    ArrSet2(usize, String, Expr, Expr, Expr), // a[i][j] := expr / a[i,j] := expr
    ArrSet3(usize, String, Expr, Expr, Expr, Expr), // a[i][j][k] := expr
    ArrSet4(usize, String, Expr, Expr, Expr, Expr, Expr), // a[i][j][k][l] := expr / comma form (hk104/hk107)
    SelfSet(usize, String, Expr),       // ::name := expr
    SendSet(usize, Expr, String, Expr), // obj:name := expr (simple receiver)
    SendStmt(usize, Expr),              // obj:name(args) used as a statement
    CallStmt(usize, Expr),              // bare f(args) statement (oracle hk216): runs for effect, return discarded
    AIns(usize, String, Expr),          // AIns(x, i) as a STATEMENT on a Dyn-held scalar array (ains P2 stage 2; statement-only contract, reviewer contrast 31Oct)
    ADel(usize, String, Expr),          // ADel(x, i) as a STATEMENT (same contract)
    AFill(usize, String, Expr, Option<Expr>, Option<Expr>), // AFill(x, v [, start [, count]]) as a STATEMENT (same contract)
    AAdd(usize, String, Expr),  // AAdd(a, x): grow dynamic array in place (probe d1)
    AAddSub(usize, String, Expr, Expr), // AAdd(a[i], x): grow the subarray (probe m5)
    ASizeSub(usize, String, Expr, Expr), // ASize(a[i], n): resize the subarray
    AAddSub2(usize, String, Expr, Expr, Expr), // AAdd(a[i][j], x): grow the innermost subarray (oracle pr8)
    ASizeSub2(usize, String, Expr, Expr, Expr), // ASize(a[i][j], n): resize the innermost subarray
    AAddSub3(usize, String, Expr, Expr, Expr, Expr), // AAdd(a[i][j][k], x) on a DArr4 (hk105/hk108)
    ASizeSub3(usize, String, Expr, Expr, Expr, Expr), // ASize(a[i][j][k], n) on a DArr4 (hk105)
    ASize(usize, String, Expr), // ASize(a, n): resize in place (probe d3)
    Exit(usize),                 // exit: leave the innermost loop
    Loop(usize),                 // loop: jump to the next iteration of the innermost loop
    For(usize, String, Expr, Expr, Expr, Vec<Stmt>), // line, var, start, end, step expression, body
    ForEach(usize, String, Expr, Vec<Stmt>, bool), // line, var, collection (borrowed), body
    ForEachMulti(usize, Vec<String>, Vec<Expr>, Vec<Stmt>, bool), // line, vars, collections (borrowed), body: Harbour lockstep multi-enumeration (own probes m_*)
    Switch(usize, Expr, Vec<(usize, CaseLit, Vec<Stmt>)>, Option<(usize, Vec<Stmt>)>), // line, selector, case arms, otherwise
    // The first field is the source line; PLAIN_SEQ (bit 40) marks a plain `BEGIN SEQUENCE` (no WITH): it catches Break() only.
    Try(usize, Vec<Stmt>, Option<(Option<String>, Vec<Stmt>)>, Option<Vec<Stmt>>), // TRY body, CATCH (var, body), FINALLY body (Harbour BEGIN SEQUENCE semantics)
    CatchBind(usize, String), // first statement of a CATCH body: bind the pending exception value into the catch variable (a Dyn slot)
    Break(usize, Expr),       // Break( value ): unwind to the nearest active TRY handler (Harbour Break())
}

struct Func {
    init: bool, // single-module startup hook, not a callable user symbol
    name: String,
    params: Vec<String>,
    ret: Option<Ty>,
    stmts: Vec<Stmt>,
    // Locals widened to Dyn by prescan (a later assignment can deliver a
    // NIL-capable value, probe n2). Filled in the infer loop, used by cg.
    dyn_names: std::collections::HashSet<String>,
}

struct P {
    toks: Vec<Tok>,
    pos: usize,
    n: usize,
}

impl P {
    fn peek(&self) -> Option<&Tok> { self.toks.get(self.pos) }
    fn bump(&mut self) -> Option<Tok> {
        let t = self.toks.get(self.pos).cloned();
        if t.is_some() { self.pos += 1; }
        t
    }
    fn factor_primary(&mut self) -> Result<Expr, String> {
        match self.bump() {
            Some(Tok::Macro) => self.factor_primary_macro(),
            Some(Tok::KwIf) if self.peek() == Some(&Tok::LParen) => {
                // IF(...) is Harbour's inline IIF alias, not a block IF.
                self.pos -= 1;
                self.toks[self.pos] = Tok::Ident("iif".to_string());
                self.factor_primary()
            }
            Some(Tok::IncTok) => self.factor_primary_incdec(1),
            Some(Tok::DecTok) => self.factor_primary_incdec(-1),
            // Harbour discards unary plus without coercion (observed in the unary-plus probes of the 63zz increment).
            // Keep lexical ++ distinct, so spaced + +x is not a mutation.
            Some(Tok::Plus) => self.factor(),
            // Harbour unary minus (probe q1: `? -7`): sugar for 0 - e, so
            // the i64 typing/codegen path applies unchanged.
            Some(Tok::Minus) => self.factor_primary_unary_minus(),
            Some(Tok::Int(v)) => self.factor_primary_int(v),
            Some(Tok::Float(txt, dec)) => self.factor_primary_float(txt, dec),
            Some(Tok::Date(s)) => self.factor_primary_date(s),
            Some(Tok::Str(s)) => self.factor_primary_str(s),
            Some(Tok::KwNil) => self.factor_primary_nil(),
            Some(Tok::KwSelfTok) => Ok(Expr::SelfObj),
            Some(Tok::ColonColon) => self.factor_primary_selfget(),
            Some(Tok::Ident(id)) => self.factor_primary_ident(id),
            Some(Tok::LParen) => self.factor_primary_paren(),
            Some(Tok::LBrace) => self.factor_primary_brace(),
            Some(Tok::LogT) => self.factor_primary_log(true),
            Some(Tok::LogF) => self.factor_primary_log(false),
            Some(Tok::LogNot) => self.factor_primary_lognot(),
            None => Err(format!("line {}: incomplete expression (operand or ) missing)", self.n)),
            Some(t) => Err(format!("line {}: unexpected token {:?} in expression", self.n, t)),
        }
    }
}

fn dbf_result(id: &str) -> Option<Ty> {
    if is_builtin(id,"indexkey") && !EXTERNS.with(|names| names.borrow().contains(id)) {
        return Some(Ty::StrOwn);
    }
    if hb_rdd() {
        match id {
            "dbappend" | "dbcommit" | "dbdelete" | "dbrecall" | "dbgoto" | "fieldput" | "ordcreate" | "ordsetfocus" | "dbsetorder" | "dbffieldput" => return Some(Ty::Dyn),
            _ => {}
        }
    }
    match id { "dbselect" | "dbselectalias" | "dbaliasfn" | "dbcloseall" | "dbaliasexpr" | "dbsetfound" => Some(Ty::Dyn), "dbselectfn" => Some(Ty::I64), "dbusedfn" => Some(Ty::Bool),
        "fieldget" | "dbclosearea" | "dbgotop" | "dbgobottom" | "ordlistclear" | "dbskip" | "dbffieldref" | "dbappend" | "fieldput" | "dbffieldput" | "dbcommit" | "dbdelete" | "dbrecall" | "dbgoto" | "ordcreate" | "ordsetfocus" | "dbsetorder" => Some(Ty::Dyn),
        "recno" | "lastrec" | "reccount" | "fcount" => Some(Ty::I64), "bof" | "eof" | "deleted" | "dbusearea" | "ordlistadd" | "dbseek" | "found" | "dbfindexon" | "dbfcreatememo" | "dbfindextag" => Some(Ty::Bool), _ => None }
}

// Issue #1 (3.1): a fixed-size local array (Ty::Arr) crosses a call as a
// boundary COPY, while Harbour passes arrays by reference. When the callee
// can change that parameter's elements, the caller would silently keep the
// old values, so such a call is a named compile-time rejection instead.
// (callee, parameter index) pairs whose parameter the callee may modify:
// element stores, in-place array statements, mutating builtins, aliasing
// into another variable, and passing it on to a parameter that is itself
// modified (fixed point over the call graph). Conservative by design.
thread_local! {
    static PARAM_MUT: std::cell::RefCell<std::collections::HashSet<(String, usize)>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn compute_param_mut(funcs: &[Func]) {
    let mut set: std::collections::HashSet<(String, usize)> = std::collections::HashSet::new();
    let user: std::collections::HashSet<String> = funcs.iter().map(|f| f.name.clone()).collect();
    const MUT_BUILTINS: [&str; 8] = ["asort", "afill", "ains", "adel", "asize", "aadd", "aeval", "acopy"];
    loop {
        let before = set.len();
        for f in funcs {
            for (i, p) in f.params.iter().enumerate() {
                if set.contains(&(f.name.clone(), i)) { continue; }
                let hit = std::cell::Cell::new(false);
                let is_p = |e: &Expr| matches!(e, Expr::Var(v) | Expr::ByRef(v) if v.eq_ignore_ascii_case(p));
                visit_stmts_ref(&f.stmts, &mut |st: &Stmt| {
                    let name = match st {
                        Stmt::ArrSet(_, n, ..) | Stmt::ArrSet2(_, n, ..) | Stmt::ArrSet3(_, n, ..) | Stmt::ArrSet4(_, n, ..)
                        | Stmt::AIns(_, n, _) | Stmt::ADel(_, n, _) | Stmt::AFill(_, n, ..) | Stmt::AAdd(_, n, _) | Stmt::ASize(_, n, _)
                        | Stmt::AAddSub(_, n, ..) | Stmt::ASizeSub(_, n, ..) | Stmt::AAddSub2(_, n, ..) | Stmt::ASizeSub2(_, n, ..)
                        | Stmt::AAddSub3(_, n, ..) | Stmt::ASizeSub3(_, n, ..) => Some(n),
                        Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) if is_p(e) => { hit.set(true); None }
                        _ => None,
                    };
                    if name.map(|n| n.eq_ignore_ascii_case(p)).unwrap_or(false) { hit.set(true); }
                }, &mut |e: &Expr| match e {
                    Expr::IdxCompound(n, ..) if n.eq_ignore_ascii_case(p) => hit.set(true),
                    Expr::Set(_, v) if is_p(v) => hit.set(true),
                    Expr::Send(_, _, args) if args.iter().any(|a| is_p(a)) => hit.set(true),
                    Expr::Call(id, args) => {
                        for (j, a) in args.iter().enumerate() {
                            if !is_p(a) { continue; }
                            let lid = id.to_ascii_lowercase();
                            if MUT_BUILTINS.contains(&lid.as_str()) { hit.set(true); }
                            if user.contains(&lid) && set.contains(&(lid.clone(), j)) { hit.set(true); }
                            if lid == "hb_threadstart" || lid == "eval" { hit.set(true); }
                        }
                    }
                    Expr::BlockLit(_, _, body) => {
                        let mut names = Vec::new();
                        for x in body { expr_names(x, &mut names); }
                        if names.iter().any(|n| n.eq_ignore_ascii_case(p)) { hit.set(true); }
                    }
                    _ => {}
                });
                if hit.get() { set.insert((f.name.clone(), i)); }
            }
        }
        if set.len() == before { break; }
    }
    PARAM_MUT.with(|m| *m.borrow_mut() = set);
}
fn param_mutated(callee: &str, i: usize) -> bool {
    PARAM_MUT.with(|m| m.borrow().contains(&(callee.to_ascii_lowercase(), i)))
}

// Every variable name an expression touches (reads, writes, array roots,
// by-reference), or None when it needs an enclosing context it cannot
// carry to another function (Self, nested codeblocks).
fn expr_names(e: &Expr, out: &mut Vec<String>) -> bool {
    let push = |n: &String, out: &mut Vec<String>| if !out.contains(n) { out.push(n.clone()); };
    match e {
        Expr::Var(n) | Expr::Inc(n, _, _) | Expr::ByRef(n) => { push(n, out); true }
        Expr::Set(n, a) | Expr::Index(n, a) => { push(n, out); expr_names(a, out) }
        Expr::Index2(n, a, b) | Expr::IdxCompound(n, a, _, b) => { push(n, out); expr_names(a, out) && expr_names(b, out) }
        Expr::Index3(n, a, b, c) => { push(n, out); expr_names(a, out) && expr_names(b, out) && expr_names(c, out) }
        Expr::Index4(n, a, b, c, d) => { push(n, out); expr_names(a, out) && expr_names(b, out) && expr_names(c, out) && expr_names(d, out) }
        Expr::Seq(v) | Expr::ArrLit(v) | Expr::Call(_, v) => v.iter().all(|x| expr_names(x, out)),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_names(a, out) && expr_names(b, out),
        Expr::LNot(a) => expr_names(a, out),
        Expr::Send(r, _, args) => expr_names(r, out) && args.iter().all(|x| expr_names(x, out)),
        Expr::HashLit(kv) => kv.iter().all(|(k, v)| expr_names(k, out) && expr_names(v, out)),
        Expr::BlockLit(..) | Expr::SelfObj | Expr::SelfGet(_) => false,
        _ => true,
    }
}
// hb_threadStart( {|p1..pn| e1, .., ek}, args ) and hb_threadStart( "name", args ):
// a codeblock that captures nothing but its own parameters is the same as
// a function of those parameters, so it is lifted into one and started as
// `@f()`; a name string of a function of this program becomes `@name()`.
// Blocks that read or write enclosing locals stay a named rejection
// (sharing an activation's locals across threads needs its own design).
fn lift_thread_blocks(funcs: &mut Vec<Func>) {
    let names: Vec<String> = funcs.iter().map(|f| f.name.clone()).collect();
    let mut lifted: Vec<Func> = Vec::new();
    for f in funcs.iter_mut() {
        let mut visit = |e: &mut Expr, ln: usize| {
            let Expr::Call(id, args) = e else { return };
            if !id.eq_ignore_ascii_case("hb_threadstart") || args.is_empty() { return; }
            match &args[0] {
                Expr::Str(n) => {
                    let n = n.to_ascii_lowercase();
                    if names.contains(&n) { args[0] = Expr::FuncRef(n); }
                }
                Expr::BlockLit(_, params, body) => {
                    let line = &ln;
                    let mut used = Vec::new();
                    if body.is_empty() || !body.iter().all(|x| expr_names(x, &mut used)) { return; }
                    if used.iter().any(|u| !params.iter().any(|p| p.eq_ignore_ascii_case(u))) { return; }
                    if !body[..body.len() - 1].iter().all(|x| matches!(x, Expr::Call(..))) { return; }
                    let name = format!("hbthreadblock__{}", names.len() + lifted.len());
                    let mut stmts: Vec<Stmt> = body[..body.len() - 1].iter().map(|x| Stmt::CallStmt(*line, x.clone())).collect();
                    stmts.push(Stmt::Ret(*line, Some(body[body.len() - 1].clone())));
                    lifted.push(Func { init: false, name: name.clone(), params: params.clone(), ret: None, stmts, dyn_names: std::collections::HashSet::new() });
                    args[0] = Expr::FuncRef(name);
                }
                _ => {}
            }
        };
        visit_stmts_mut(&mut f.stmts, &mut visit);
    }
    funcs.extend(lifted);
}

// Output calls share NIL result and existing value/ownership checks.

// ains piece 1b step (c)-next (bounded; main 31Oct): iif(cond, ownedStr,
// rawCell) consumed IMMEDIATELY by an output verb (?/??/QOut/QQOut/
// OutStd/OutErr). One arm produces an OWNED string (e.g. hb_ntos(cell));
// the other is a raw borrowed Dyn cell READ (index of an array view or a
// DArrDyn). The print dispatches per tag at runtime: the owned arm
// (marker tag 7) is freed after printing; the borrowed cell is NEVER
// freed - DArrDyn string cells are tag 4 owned by the array itself.
// A tag-6 (array) cell is the registered type error; tag 5 stays
// reserved. Store/return/argument positions keep the generic iif
// rejection.
fn check_iif_out_rawdyn(a: &Expr, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, n: usize) -> Result<bool, String> {
    let Expr::Call(id, args) = a else { return Ok(false) };
    if !is_builtin(id, "iif") || args.len() != 3 { return Ok(false); }
    let cell_arm = |e: &Expr| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::AView | Ty::DArrDyn)));
    let (owned, cell) = if cell_arm(&args[2]) && !cell_arm(&args[1]) { (&args[1], &args[2]) }
        else if cell_arm(&args[1]) && !cell_arm(&args[2]) { (&args[2], &args[1]) }
        else { return Ok(false) };
    if matches!(owned, Expr::Var(_)) { return Ok(false); }
    let tc = type_expr(cell, env, sigs, n)?;
    if tc != Ty::Dyn { return Ok(false); }
    let to = type_expr(owned, env, sigs, n)?;
    if to != Ty::StrOwn { return Ok(false); }
    if type_expr(&args[0], env, sigs, n)? != Ty::Bool {
        return Err(format!("line {}: `iif` condition must be logical", n));
    }
    Ok(true)
}
// `return (nil)` is the same NIL return as bare `return nil` (original
// parexpr.prg's `Return( NIL )`): a parenthesized literal NIL carries no
// value, so it normalizes to the value-free return.
fn parse_ret_expr(toks: Vec<Tok>, n: usize) -> Result<Stmt, String> {
    match parse_expr_tokens(toks, n)? {
        Expr::Nil => Ok(Stmt::Ret(n, None)),
        e => Ok(Stmt::Ret(n, Some(e))),
    }
}

fn parse_expr_tokens(toks: Vec<Tok>, n: usize) -> Result<Expr, String> {
    if toks.contains(&Tok::Ellipsis) {return Err(format!("line {}: ellipsis forwarding and array/codeblock splicing are outside this increment",n));}
    if toks.is_empty() {
        return Err(format!("line {}: missing expression", n));
    }
    let mut p = P { toks, pos: 0, n };
    let e = p.assign_expr()?;
    p.done()?;
    Ok(e)
}

// Use the normal precedence and checked integer folding, but only on a
// bounded token sequence that cannot invoke calls, macros or other parsing
// side effects. An intermediate overflow folds to a float and does not
// become an integer again in this grammar.
fn fold_case_integer(tokens: &[Tok], line: usize) -> Option<String> {
    if tokens.len() > 128 || !tokens.iter().all(|t| matches!(t,
        Tok::Int(_) | Tok::Plus | Tok::Minus | Tok::Star | Tok::LParen | Tok::RParen)) {
        return None;
    }
    match parse_expr_tokens(tokens.to_vec(), line).ok()? {
        Expr::Int(value) => value.parse::<i64>().ok().map(|n| n.to_string()),
        _ => None,
    }
}

// Only a flat list of integer literals followed by a single integer
// subscript. In particular, never discard unselected expressions with
// calls, macros, or other constructs outside the measured constant form.
fn fold_case_array(tokens: &[Tok], line: usize) -> Result<Option<String>, String> {
    let [Tok::LBrace, cells @ .., Tok::RBrace, Tok::LBracket, Tok::Int(pos), Tok::RBracket] = tokens else {
        return Ok(None);
    };
    let mut values = Vec::new();
    for cell in cells.split(|t| matches!(t, Tok::Comma)) {
        let [Tok::Int(text)] = cell else { return Ok(None) };
        let Ok(value) = text.parse::<i64>() else { return Ok(None) };
        values.push(value);
    }
    let Ok(pos) = pos.parse::<i64>() else { return Ok(None) };
    let Some(value) = usize::try_from(pos).ok().and_then(|n| n.checked_sub(1)).and_then(|n| values.get(n)) else {
        return Err(format!("line {}: literal `case` array index out of bounds (Harbour Error E0041)", line));
    };
    Ok(Some(value.to_string()))
}

// Use ASCII bytes only: this subset fits the existing UTF-8 string
// label representation byte-for-byte, including embedded NUL.
fn fold_case_chr(tokens: &[Tok]) -> Option<String> {
    let mut text = String::new();
    let mut saw_chr = false;
    let mut rest = tokens;
    loop {
        rest = match rest {
            [Tok::Str(s), tail @ ..] if !s.contains('&') => {
                text.push_str(s);
                tail
            }
            [Tok::Ident(id), Tok::LParen, Tok::Int(value), Tok::RParen, tail @ ..]
                if id.eq_ignore_ascii_case("chr") => {
                let byte = value.parse::<u8>().ok()?;
                if !byte.is_ascii() || byte == b'&' { return None; }
                saw_chr = true;
                text.push(char::from(byte));
                tail
            }
            _ => return None,
        };
        match rest {
            [] => return saw_chr.then_some(text),
            [Tok::Plus, tail @ ..] => rest = tail,
            _ => return None,
        }
    }
}

const MAX_DEPTH: usize = 64;

// Parses statements until a line starting with else / endif / return /
// function (left unconsumed) or the end of input. Branch bodies recurse;
// locals declared inside a branch are scoped to that branch.

fn parse_stmts(lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize) -> Result<(), String> {
    parse_stmts_dispatch::parse_stmts_dispatch(lines, i, out, depth)
}

// Class surface (parser landed; runtime representation pending the user's
// decision): CREATE CLASS / DATA / METHOD / INHERIT declarations, METHOD
// ... CLASS definitions. Semantics probed in historical-probe:classes (cl1-cl21).
struct ClassDecl {
    name: String,
    parent: Option<String>,
    datas: Vec<(String, Option<Expr>)>,           // DATA name [INIT expr]
    methods: Vec<(String, Vec<String>, bool)>,    // name, params, is_constructor
    // SETGET: ACCESS/ASSIGN virtual members (oracle sg_* grid): lowercase
    // member name, getter route, setter route; a route is (lowercase method
    // name, named via the METHOD clause) - an INLINE body routes to the
    // method it generates (member name / "_"+name), not via the clause.
    virtuals: Vec<(String, Option<(String, bool)>, Option<(String, bool)>, u8)>,
    inline_methods: Vec<String>,                  // lowercase, generated by INLINE bodies
}
struct MethodDef {
    class_name: String,
    f: Func,
}
struct Prog {
    funcs: Vec<Func>,
    classes: Vec<ClassDecl>,
    methods: Vec<MethodDef>,
    // File-scope `EXTERNAL name` declarations (Extend-System C bridge,
    // docs/EXTEND-BRIDGE.md): (line, lowercase symbol).
    externs: Vec<(usize, String)>,
}

impl Prog {
    fn resolve_literal_builtin_shadowing(&mut self) {
        let Prog { funcs, classes, methods, externs } = self;
        let is_declared = |symbol: &str| {
            funcs.iter().any(|f| f.name.eq_ignore_ascii_case(symbol))
                || externs.iter().any(|(_, name)| name.eq_ignore_ascii_case(symbol))
        };
        let gtinfo = is_declared("hb_gtinfo");
        let cdpselect = is_declared("hb_cdpselect");
        let settermcp = is_declared("hb_settermcp");
        if !gtinfo && !cdpselect && !settermcp { return; }

        let mut restore = |e: &mut Expr, _: usize| {
            if let Expr::Call(id, _) = e {
                if id == INTERNAL_GTINFO && gtinfo { *id = "hb_gtinfo".to_string(); }
                if id == INTERNAL_CDPSELECT && cdpselect { *id = "hb_cdpselect".to_string(); }
                if id == INTERNAL_SETTERMCP && settermcp { *id = "hb_settermcp".to_string(); }
            }
        };
        fn body(f: &mut Func, restore: &mut dyn FnMut(&mut Expr, usize)) {
            let Func { init: _, name: _, params: _, ret: _, stmts, dyn_names: _ } = f;
            visit_stmts_mut(stmts, restore);
        }
        for f in funcs { body(f, &mut restore); }
        for MethodDef { class_name: _, f } in methods { body(f, &mut restore); }
        for ClassDecl { name: _, parent: _, datas, methods: _, virtuals: _, inline_methods: _ } in classes {
            for (_, init) in datas {
                if let Some(expr) = init { visit_expr_mut(expr, 0, &mut restore); }
            }
        }
    }
}

thread_local! {
    // FD1: DATA names whose every visible store and INIT is an integer by syntax (see compute_int_only).
    static INT_ONLY_DATA: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static FD2_DEPS: std::cell::RefCell<Vec<(String, Vec<String>)>> = std::cell::RefCell::new(Vec::new());
    static FD2_CUR_DEPS: std::cell::RefCell<Option<Vec<String>>> = std::cell::RefCell::new(None);
    static FD1_PENDING: std::cell::RefCell<Vec<(usize, char, String)>> = std::cell::RefCell::new(Vec::new());
    static FD1_FLOATY: std::cell::Cell<bool> = std::cell::Cell::new(true);
    static FD2_FLOAT_VARS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static FD2_FOR_VARS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static FD1_OPEN: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn fd1_int_expr(e: &Expr, ok: &std::collections::HashSet<String>) -> bool {
    match e {
        Expr::Int(_) | Expr::Nil | Expr::Log(_) => true,
        Expr::Bin('+' | '-' | '*', a, b) => fd1_int_expr(a, ok) && fd1_int_expr(b, ok),
        Expr::SelfGet(n) => ok.contains(&n.to_lowercase()),
        // `o:n` with no arguments reads DATA `n` (member names that are also method names are never in `ok`)
        Expr::Send(_, n, a) if a.is_empty() && !n.starts_with('@') => ok.contains(&n.to_lowercase()),
        _ => false,
    }
}
fn fd1_collect_stores(ss: &[Stmt], out: &mut Vec<(String, *const Expr)>) {
    for st in ss {
        match st {
            Stmt::SelfSet(_, n, e) | Stmt::SendSet(_, _, n, e) => out.push((n.to_lowercase(), e as *const Expr)),
            Stmt::If(_, _, a, b) => { fd1_collect_stores(a, out); fd1_collect_stores(b, out); }
            Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => fd1_collect_stores(b, out),
            Stmt::Switch(_, _, arms, other) => { for (_, _, b) in arms { fd1_collect_stores(b, out); } if let Some((_, b)) = other { fd1_collect_stores(b, out); } }
            Stmt::Try(_, a, c, f) => { fd1_collect_stores(a, out); if let Some((_, b)) = c { fd1_collect_stores(b, out); } if let Some(b) = f { fd1_collect_stores(b, out); } }
            _ => {}
        }
    }
}
// FD1: a DATA name is "provably integer-only" when every INIT of that name and every
// store to that name anywhere in the program is an integer by syntax (literal, NIL,
// logical, + - * of those, or a read of another such member). Anything else (a
// parameter, a call, a division, a float) leaves the name open: it may hold a float.
fn compute_int_only(classes: &[ClassDecl], funcs: &[Func], methods: &[MethodDef]) {
    let mut ok: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut bad: std::collections::HashSet<String> = std::collections::HashSet::new();
    for c in classes { for (n, init) in &c.datas {
        let l = n.to_lowercase();
        ok.insert(l.clone());
        if let Some(e) = init { if !matches!(e, Expr::Int(_) | Expr::Nil | Expr::Log(_)) { bad.insert(l); } }
    } }
    // a name that is also a method name anywhere is never provably DATA-only
    for c in classes { for (mn, _, _) in &c.methods { let l = mn.to_lowercase(); ok.remove(&l); bad.insert(l); } }
    for m in methods { let l = m.f.name.to_lowercase(); ok.remove(&l); bad.insert(l); }
    for b in &bad { ok.remove(b); }
    FD1_OPEN.with(|v| *v.borrow_mut() = bad.clone());
    FD1_PENDING.with(|v| v.borrow_mut().clear());
    FD2_DEPS.with(|v| v.borrow_mut().clear());
    let mut stores: Vec<(String, *const Expr)> = Vec::new();
    for f in funcs { fd1_collect_stores(&f.stmts, &mut stores); }
    for m in methods { fd1_collect_stores(&m.f.stmts, &mut stores); }
    loop {
        let mut changed = false;
        for (n, e) in &stores {
            if ok.contains(n) && !fd1_int_expr(unsafe { &**e }, &ok) { ok.remove(n); changed = true; }
        }
        if !changed { break; }
    }
    INT_ONLY_DATA.with(|v| *v.borrow_mut() = ok);
}
// FD1: every typed store to a DATA name (`::n :=` and `o:n :=`) that is not integer/logical/NIL opens the name.
// FD2a: leaves of a `+ - *` store expression that are integer by syntax or by type, or reads of other
// DATA members. Some(members read) when every leaf is one of those; None otherwise.
fn fd2_store_deps(e: &Expr, env: &[Local], out: &mut Vec<String>) -> bool {
    match e {
        Expr::Int(_) | Expr::Nil | Expr::Log(_) => true,
        Expr::Var(id) => env.iter().rev().find(|v| v.name == *id).map_or(false, |v| matches!(v.ty, Ty::I64 | Ty::Bool)),
        Expr::Bin('+' | '-' | '*', a, b) => fd2_store_deps(a, env, out) && fd2_store_deps(b, env, out),
        Expr::SelfGet(n) => { out.push(n.to_lowercase()); true }
        Expr::Send(_, n, a) if a.is_empty() && !n.starts_with('@') => { out.push(n.to_lowercase()); true }
        _ => false,
    }
}
// FD2b: a RETURN with a float literal keeps its old route (pinned negative tests/t1366: omitted parameter pinned to float).
fn fd2b_has_float_lit(e: &Expr) -> bool {
    let mut hit = false;
    visit_expr_ref(e, &mut |x| { if matches!(x, Expr::Float(..) | Expr::FloatV(..)) { hit = true; } });
    hit
}
// FD2c: a Dyn value used as an array position / index: Harbour truncates a float position, the Dyn extraction here
// fails at run time with a type error (measured, pre-existing). Named rejection in programs with a float source.
fn fd2c_ix<N: std::fmt::Display>(t: Ty, e: &Expr, n: N) -> Result<Ty, String> {
    // FOR counters are exempt (they are Dyn in nested routines; a float counter is not a real shape). Any other variable is covered.
    if t == Ty::Dyn && !matches!(e, Expr::Var(v) if FD2_FOR_VARS.with(|f| f.borrow().contains(&v.to_lowercase()))) && FD1_FLOATY.with(|v| v.get()) {
        return Err(format!("line {}: a dynamic value as an array position or index is a covered LIMIT (FD2c): in a program with a float source it can be a float at run time and the integer extraction would fail with a type error; assign it to a typed integer first", n));
    }
    Ok(t)
}
fn literal_val_index(e: &Expr, source_names: &std::collections::HashSet<String>) -> Option<Expr> {
    let Expr::Call(id, args) = e else { return None };
    if !is_builtin(id, "val") || source_names.contains(id) { return None; }
    let [Expr::Str(s)] = args.as_slice() else { return None };
    let t = s.trim_matches(' ');
    let digits = t.strip_prefix('+').or_else(|| t.strip_prefix('-')).unwrap_or(t);
    if digits.is_empty() || !digits.bytes().all(|b| b.is_ascii_digit()) { return None; }
    t.parse::<i64>().ok().map(|v| Expr::Int(v.to_string()))
}
fn fd2_set_deps(e: &Expr, env: &[Local]) {
    let mut d = Vec::new();
    let r = matches!(e, Expr::Bin(..)) && fd2_store_deps(e, env, &mut d);
    FD2_CUR_DEPS.with(|v| *v.borrow_mut() = if r { Some(d) } else { None });
}
fn fd1_note_store(lname: &str, t: Ty, e: &Expr) {
    let deps = FD2_CUR_DEPS.with(|v| v.borrow_mut().take());
    if INT_ONLY_DATA.with(|v| v.borrow().contains(lname)) { return; }
    if t == Ty::Dyn {
        if let Some(d) = deps {
            // arithmetic over integers and other DATA reads: the member is open only if one of those is (fd1_final_check)
            FD2_DEPS.with(|v| v.borrow_mut().push((lname.to_string(), d)));
            return;
        }
    }
    if !matches!(t, Ty::I64 | Ty::Bool) && !matches!(e, Expr::Nil) { FD1_OPEN.with(|v| { v.borrow_mut().insert(lname.to_string()); }); }
}
fn fd1_final_check() -> Result<(), String> {
    let deps = FD2_DEPS.with(|v| v.borrow().clone());
    FD1_OPEN.with(|o| { let mut o = o.borrow_mut(); loop { let mut ch = false; for (nm, d) in &deps { if !o.contains(nm) && d.iter().any(|x| o.contains(x)) { o.insert(nm.clone()); ch = true; } } if !ch { break; } } });
    let open = FD1_OPEN.with(|v| v.borrow().clone());
    let mut pend = FD1_PENDING.with(|v| v.borrow().clone());
    pend.sort();
    for (n, op, nm) in pend {
        if open.contains(&nm) {
            return Err(format!("line {}: `{}` on the DATA member `{}` outside a Dyn-aware consumer is a covered LIMIT (FD1): the member can hold a float at run time (a non-integer value is stored into it), Harbour computes it by kind and this increment would fail with a type error; assign the result to a LOCAL declared without a value first, or print it directly", n, op, nm));
        }
    }
    Ok(())
}
fn fd1_data_read(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Option<String> {
    match e {
        Expr::SelfGet(nm) => Some(nm.to_lowercase()),
        Expr::Send(r, nm, args) if args.is_empty() && !nm.starts_with('@') => {
            let lname = nm.to_lowercase();
            match type_expr(r, env, sigs, n) {
                Ok(Ty::Obj(ci)) if data_lookup(ci, &lname).is_some() && method_lookup(ci, &lname).is_none() => Some(lname),
                _ => None,
            }
        }
        _ => None,
    }
}

thread_local! {static VARIADIC_HEADERS: std::cell::RefCell<std::collections::HashMap<String,usize>>=std::cell::RefCell::new(std::collections::HashMap::new());}
// FD1: a program with no float source cannot hold a float in a Dyn. Float sources, by syntax: `/`, `^`, `**`,
// a decimal literal (digit '.' digit), and ANY call to a name that is not (a) defined in the program or
// (b) in FD1_NONFLOAT_CALLS. That list holds only builtins measured against the oracle (tests/fd1/builtins):
// they return a non-numeric value, an integer, or forward a value whose float-ness already has a source in
// the text. Float producers (round with positive digits, mod, exp, log, sqrt, val, seconds, hb_random,
// hb_secondscpu, ...) and every builtin not measured are therefore NOT in the list: they switch the rule on.
const FD1_NONFLOAT_CALLS: &[&str] = &["qout", "qqout", "outstd", "outerr", "str", "len", "hb_ntos", "valtype", "empty", "chr", "asc",
    "substr", "left", "right", "upper", "lower", "trim", "ltrim", "rtrim", "alltrim", "space", "replicate", "asize", "array", "aclone",
    "atail", "ascan", "hb_ascan", "at", "hb_bitand", "hb_bitor", "hb_bitxor", "hb_bitnot", "hb_bittest",
    "hb_bitshift", "hb_bchar", "hb_bcode", "hb_hhaskey", "hb_hset", "hb_hash", "dtos", "stod", "date", "time", "year", "month", "day",
    "dow", "cmonth", "padl", "padr", "padc", "strtran", "type", "hb_valtostr", "hb_tstostr", "hb_randomint", "hb_milliseconds", "hb_threadstart", "hb_threadjoin",
    "abs", "int", "max", "min", "iif", "eval", "aadd", "hb_hget", "aeval", "adel", "ains", "if", "while", "elseif", "case", "return",
    "switch", "for", "until", "do", "with", "each", "to", "in", "and", "or", "not", "begin", "recover", "catch", "try", "using", "step"];
// FD2d-5: names assigned from a visible float: `name := <float expr>`, `name += / -= *= %= <float expr>`, and `name /= x`.
// The lhs is the identifier right before the operator (so `LOCAL d := .5` and `LOCAL a, d := .5` give `d`); the rhs ends
// at `;`, `,` or the next assignment operator. A float expression has a decimal literal (`0.5`, `.5`) or `/`.
fn fd2_scan_float_assigns(t: &str, out: &mut std::collections::HashSet<String>) {
    let b = t.as_bytes();
    let mut i = 0;
    while i + 1 < b.len() {
        let (oplen, divassign) = if b[i] == b':' && b[i + 1] == b'=' { (2, false) }
            else if matches!(b[i], b'+' | b'-' | b'*' | b'%' | b'^') && b[i + 1] == b'=' { (2, false) }
            else if b[i] == b'/' && b[i + 1] == b'=' { (2, true) }
            else { i += 1; continue; };
        // lhs identifier
        let mut e = i;
        while e > 0 && (b[e - 1] == b' ' || b[e - 1] == b'\t') { e -= 1; }
        let mut st = e;
        while st > 0 && (b[st - 1].is_ascii_alphanumeric() || b[st - 1] == b'_') { st -= 1; }
        let lhs = &t[st..e];
        // rhs
        let mut r = i + oplen;
        let rs = r;
        let mut depth = 0i32;
        while r < b.len() {
            if b[r] == b'(' || b[r] == b'{' || b[r] == b'[' { depth += 1; }
            if (b[r] == b')' || b[r] == b'}' || b[r] == b']') && depth > 0 { depth -= 1; }
            if b[r] == b';' || (b[r] == b',' && depth == 0) { break; }
            if r + 1 < b.len() && b[r + 1] == b'=' && matches!(b[r], b':' | b'+' | b'-' | b'*' | b'/' | b'%' | b'^') { break; }
            r += 1;
        }
        let rhs = &t[rs..r];
        let rb = rhs.as_bytes();
        let mut fl = divassign || rhs.contains('/');
        for k in 0..rb.len().saturating_sub(1) { if rb[k] == b'.' && rb[k + 1].is_ascii_digit() && (k == 0 || !(rb[k - 1].is_ascii_alphabetic() || rb[k - 1] == b'_')) { fl = true; } }
        if fl && !lhs.is_empty() && !lhs.as_bytes()[0].is_ascii_digit() { out.insert(lhs.to_string()); }
        i = r.max(i + oplen);
    }
}
fn fd1_floaty(src: &str) -> bool {
    let l = src.to_lowercase();
    if l.contains('/') || l.contains('^') || l.contains("**") { return true; }
    // FD2d: a float can enter through a macro (`&("2"+"."+"5")`, measured silent) or a field/alias read (`->`, DBF): no float token is visible.
    if l.contains('&') || l.contains("->") { return true; }
    let b = l.as_bytes();
    for i in 1..b.len().saturating_sub(1) { if b[i] == b'.' && b[i - 1].is_ascii_digit() && b[i + 1].is_ascii_digit() { return true; } }
    // FD2d-3: `.5` (no digit before the dot) is a float literal too (measured: d := .5 gave a typed-integer path and a run-time Type error).
    for i in 0..b.len().saturating_sub(1) { if b[i] == b'.' && b[i + 1].is_ascii_digit() && (i == 0 || !(b[i - 1].is_ascii_alphanumeric() || b[i - 1] == b'_')) { return true; } }
    // identifier tokens
    let mut toks: Vec<(usize, usize)> = Vec::new();
    let mut i = 0;
    while i < b.len() {
        if b[i].is_ascii_alphabetic() || b[i] == b'_' {
            let st = i;
            while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') { i += 1; }
            toks.push((st, i));
        } else { i += 1; }
    }
    let mut defined: std::collections::HashSet<&str> = std::collections::HashSet::new();
    for w in 1..toks.len() {
        let prev = &l[toks[w - 1].0..toks[w - 1].1];
        if matches!(prev, "function" | "procedure" | "class") { defined.insert(&l[toks[w].0..toks[w].1]); }
    }
    for &(st, en) in &toks {
        let mut k = en;
        while k < b.len() && (b[k] == b' ' || b[k] == b'\t') { k += 1; }
        if k >= b.len() || b[k] != b'(' { continue; }
        if st > 0 && b[st - 1] == b':' { continue; }
        let w = &l[st..en];
        // FD1e: `METHOD name(` is a declaration, not a call, and it does not define a function that shadows a builtin.
        { let pre = l[..st].trim_end(); let pb = pre.as_bytes();
          if pre.ends_with("method") && (pb.len() == 6 || !(pb[pb.len() - 7].is_ascii_alphanumeric() || pb[pb.len() - 7] == b'_')) { continue; } }
        if defined.contains(w) || FD1_NONFLOAT_CALLS.contains(&w) { continue; }
        return true;
    }
    false
}

// A bare `LOCAL cb` whose first mention is a top-level `cb := <block>` is a
// block variable from its declaration (a Dyn slot cannot hold a code
// pointer). A literal block is pure, so its store moves up into the
// declaration; a call to a user function whose last statement returns a
// block literal types the declaration through hbc_blocknil(call), which
// emits no code and no call.
// STRARR-3: a top-level `LOCAL a := Array( n )` whose function stores a
// syntactically-string value into `a[i]` is typed as an array of strings
// (all slots start NIL, as in Harbour). Such stores were rejected before,
// so no previously accepted program changes.
fn str_array_locals(funcs: &mut Vec<Func>) {
    fn stringish(e: &Expr) -> bool {
        match e {
            Expr::Str(_) => true,
            Expr::Bin('+', a, b) => stringish(a) || stringish(b),
            Expr::Call(id, _) => ["replicate", "hb_ntos", "space", "chr", "upper", "lower", "left", "right", "substr", "padl", "padr", "padc", "alltrim", "trim", "ltrim", "rtrim", "str"].iter().any(|n| is_builtin(id, n)),
            _ => false,
        }
    }
    for f in funcs.iter_mut() {
        let mut names: std::collections::HashSet<String> = std::collections::HashSet::new();
        visit_stmts_ref(&f.stmts, &mut |st| { if let Stmt::ArrSet(_, id, _, v) = st { if stringish(v) { names.insert(id.clone()); } } }, &mut |_| {});
        if names.is_empty() { continue; }
        for st in f.stmts.iter_mut() {
            if let Stmt::Local(_, v, Expr::Call(cn, args)) = st {
                if names.contains(v.as_str()) && args.len() == 1 && is_builtin(cn, "array") && cn != INTERNAL_DECL_ARRAY { *cn = INTERNAL_STR_ARRAY.to_string(); }
            }
        }
    }
}
fn bare_block_locals(funcs: &mut Vec<Func>) {
    let returns_block: std::collections::HashSet<String> = funcs.iter().filter(|f| matches!(f.stmts.last(), Some(Stmt::Ret(_, Some(Expr::BlockLit(..)))))).map(|f| f.name.to_ascii_lowercase()).collect();
    for f in funcs.iter_mut() {
        let mut k = 0;
        while k < f.stmts.len() {
            if let Stmt::Local(n, v, Expr::Nil) = &f.stmts[k] {
                let (n, v) = (*n, v.clone());
                let mut j = k + 1;
                while j < f.stmts.len() && !stmt_mentions(&f.stmts[j], &v) { j += 1; }
                if j < f.stmts.len() {
                    if let Stmt::Assign(_, av, rhs) = &f.stmts[j] {
                        if *av == v && !expr_mentions(rhs, &v) {
                            match rhs {
                                Expr::BlockLit(..) => {
                                    let rhs = rhs.clone();
                                    f.stmts[k] = Stmt::Local(n, v.clone(), rhs);
                                    f.stmts.remove(j);
                                }
                                Expr::Call(cn, _) if returns_block.contains(&cn.to_ascii_lowercase()) && !is_builtin(cn, "eval") => {
                                    let proto = rhs.clone();
                                    f.stmts[k] = Stmt::Local(n, v.clone(), Expr::Call("hbc_blocknil".to_string(), vec![proto]));
                                }
                                _ => {}
                            }
                        }
                    }
                }
            }
            k += 1;
        }
    }
}
#[cfg(test)]
fn parse(src: &str) -> Result<Prog, String> {
    parse_units(src, true)
}

fn parse_units(src: &str, single_unit: bool) -> Result<Prog, String> {
    parse_units_dispatch::parse_units_dispatch(src, single_unit)
}

// Own black-box specification: a trailing header ellipsis admits extra
// arguments. This bounded direct-call route materializes the finite maximum
// arity as inaccessible frame slots. Calls still pass their original count
// through the existing PCount ABI; omitted slots keep the ordinary NIL pad.
fn prepare_variadic_headers(prog:&mut Prog, ordinary_linux:bool)->Result<(),String> {
    let mut arities=VARIADIC_HEADERS.with(|v|v.borrow().clone());
    if arities.is_empty(){return Ok(());}
    if !ordinary_linux || !prog.classes.is_empty() || !prog.methods.is_empty() || !prog.externs.is_empty() {
        return Err("variadic headers require ordinary Linux without macros, classes or external functions in this increment".into());
    }
    let mut bad=false;
    for f in &prog.funcs {visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {
        match e {
            Expr::FuncRef(_) | Expr::BlockLit(..)=>bad=true,
            Expr::Call(id,args)=>{
                if id.starts_with("hb_thread") || id=="eval" {bad=true;}
                if let Some(n)=arities.get_mut(id){*n=(*n).max(args.len());}
            }, _=>{}
        }
    });}
    if bad {return Err("variadic headers require direct calls without threads, function references or codeblocks in this increment".into());}
    let user_aparams=prog.funcs.iter().any(|f|f.name=="hb_aparams");
    if !user_aparams && prog.funcs.iter().any(|f|matches!(f.name.as_str(),"pcount"|"hb_pvalue")) {
        let mut snapshot=false;
        for f in &prog.funcs {if arities.contains_key(&f.name) {visit_stmts_ref(&f.stmts,&mut |st| {if matches!(st,Stmt::Local(_,_,Expr::Call(id,args))if id=="hb_aparams"&&args.is_empty()){snapshot=true;}},&mut |_|{});}}
        if snapshot {return Err("hb_AParams snapshot lowering cannot use overridden PCount or hb_PValue in this increment".into());}
    }
    fn snapshots(ss:&mut Vec<Stmt>,next:&mut usize) {
        let mut out=Vec::new();
        let mut declarations=true;
        for st in std::mem::take(ss) {
            if !matches!(st,Stmt::Local(..)|Stmt::Static(..)) {declarations=false;}
            if let Stmt::Local(n,id,Expr::Call(name,args))=&st {
                if declarations && name=="hb_aparams" && args.is_empty() {
                    let(n,id)=(*n,id.clone());let counter=format!("$aparams{}",next);*next+=1;
                    out.push(Stmt::Local(n,id.clone(),Expr::DArrNew));
                    out.push(Stmt::Local(n,counter.clone(),Expr::Int("0".into())));
                    out.push(Stmt::For(n,counter.clone(),Expr::Int("1".into()),Expr::Call("pcount".into(),vec![]),Expr::Int("1".into()),vec![Stmt::AAdd(n,id,Expr::Call("hb_pvalue".into(),vec![Expr::Var(counter)]))]));
                    continue;
                }
            }
            out.push(st);
        }
        *ss=out;
    }
    for f in &mut prog.funcs {
        if !user_aparams && arities.contains_key(&f.name) {snapshots(&mut f.stmts,&mut 0);}
        if let Some(max)=arities.get(&f.name) {
            if *max>64 {return Err("variadic direct-call limit is 64 scalar arguments in this increment".into());}
            for i in f.params.len()..*max {f.params.push(format!("$ellipsis{}",i));}
        }
    }
    Ok(())
}

// ---------------------------------------------------------------------------
// Function signature: name, parameter types (i64 only in this increment),
// return type. Passing an integer argument COPIES it (Rust i64 is Copy);
// passing a string is a type error at the call site in this increment.
#[derive(Clone)]
struct Sig {
    name: String,
    params: Vec<Ty>,
    // Every return of the function is bare `return` / `return nil`
    // (parexpr's Something): its value is always a payload-free NIL
    // casilla, so a call in a DISCARDED position owns nothing - unlike
    // a generic Dyn return, which can carry an owned payload.
    nil_ret_only: bool,
    // None when the function ends in `return nil` (void): its result cannot
    // be used in an expression in this PoC.
    ret: Option<Ty>,
    // Per-parameter calling-convention flags for array parameters.
    // borrowed[i]: some call site passes a[i] (a MIDDLE cell of an array of
    // arrays) - the callee receives the cell's ADDRESS and borrows it for
    // the call (oracles hk73/hk78/hk86/hk87). arr_moved[i]: some call site
    // moves an owned array variable in (the established contract). The two
    // modes exclude each other for the same parameter.
    borrowed: Vec<bool>,
    arr_moved: Vec<bool>,
    // aview[i]: parameter i receives an ArrayViewReadOnly (ains piece 1b,
    // spec v3): a pointer to a caller-frame header {kind, ptr, len};
    // read-only, non-owning; escapes and mutation are named rejections.
    // Excludes borrowed and arr_moved on the same parameter.
    aview: Vec<bool>,
    // inferred[i]: parameter i's type genuinely comes from the callee's
    // own body evidence (pin). FALSE only for placeholder entries of the
    // order-independent fixpoint (seed, or still-unpinned after a round);
    // call sites skip their per-argument checks against an uninferred
    // parameter - the callee's pin error is the honest diagnostic, and a
    // check against a placeholder would be a placeholder artifact.
    inferred: Vec<bool>,
    // Narrow observer procedures get an owned string COPY at ordinary
    // value-call boundaries. Their syntactic proof admits only NIL locals,
    // observation-only string iteration and bare/NIL returns.
    string_iter_copy: Vec<bool>,
    // arg_ev[i]: at least one call site passes a FLOAT argument for
    // parameter i (63zd). Recorded by the checker's call-argument walk
    // even while the parameter is a placeholder; pin_params merges it
    // with the body's own evidence (I64 + float argument -> F64, since
    // Harbour's integer argument converts at the boundary - oracles
    // hk302/hk303/hk306). Reset at the start of every inference round so
    // a stale mid-convergence reading cannot stick.
    arg_ev: Vec<Option<Ty>>,
    // nil_ev[i]: at least one call site OMITS parameter i (multiarg).
    // Harbour fills omitted trailing arguments with NIL, so the parameter
    // must carry NIL: the fixpoint forces it to the tagged union (Dyn).
    // Sticky and monotone like arg_ev.
    nil_ev: Vec<bool>,
}

thread_local! {
    // Set only by a checked runtime-string target, not by ordinary calls.
    static THREAD_RUNTIME_NAMES: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}
// F5 runtime-name table admits only the already supported thread ABI.
fn thread_sig_supported(s: &Sig) -> bool {
    s.name != "main" && !METHOD_CLASS.with(|m| m.borrow().contains_key(&s.name))
        && s.params.iter().all(|t| matches!(t, Ty::I64 | Ty::Dyn | Ty::Obj(_)))
        && (s.nil_ret_only || matches!(s.ret, None | Some(Ty::I64) | Some(Ty::Bool) | Some(Ty::Dyn) | Some(Ty::Str) | Some(Ty::StrOwn) | Some(Ty::Obj(_))))
}

// Semantic analysis: types + ownership/move tracking. This pass is OURS:
// nothing here is delegated to another compiler.
//
// Locals: (name, type, moved). Strings move on assignment / return (like a
// Rust String); integers are Copy (like a Rust i64). Printing borrows.
// ---------------------------------------------------------------------------


// Numeric-local contract: a 16-byte inline scalar. The second word is 0
// for computed I64, 1 for literal/folded I64 provenance; F64 metadata is
// always >= 655360 (width >= 10, decimals in low 16 bits). No heap,
// cleanup, general Dyn tag, parameter ABI or borrowed storage is involved.
thread_local! {
    static STATIC_DYN: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // Extend-System C bridge (docs/EXTEND-BRIDGE.md): lowercase names
    // declared `EXTERNAL` at file scope. Such a name has NO signature
    // entry; its calls marshal Dyn casillas to a linked C function
    // (HB_FUNC) through the HBHBR_FN_<NAME> bridge thunk instead of the internal
    // calling convention.
    static EXTERNS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    static LLVM_DYNAMIC_STEP_PROFILE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static CHECKED_I64: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    // One entry per statement being generated, innermost last: Some((name,
    // line, stub label)) when the statement skipped its trace write. An
    // overflow jump inside such a statement goes to a stub of its own that
    // writes the location first (OVF_STUBS, emitted after the function).
    static OVF_SITES: std::cell::RefCell<Vec<Option<(String, usize, Option<String>)>>> = const { std::cell::RefCell::new(Vec::new()) };
    static OVF_STUBS: std::cell::RefCell<String> = const { std::cell::RefCell::new(String::new()) };
    static OVF_SEQ: std::cell::Cell<usize> = const { std::cell::Cell::new(0) };
    static NUM_LOCALS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn mixed_local(id: &str) -> bool { NUM_LOCALS.with(|s| s.borrow().contains(id)) }
fn prescan_numeric(f: &Func) -> std::collections::HashSet<String> {
    use std::collections::{HashMap,HashSet};
    fn collect<'a>(ss: &'a [Stmt], out: &mut Vec<(&'a String,&'a Expr)>, decl: &mut HashSet<String>) {
        for s in ss { match s {
            Stmt::Local(_,id,e) => {decl.insert(id.clone());out.push((id,e));},
            Stmt::Assign(_,id,e) => out.push((id,e)),
            Stmt::If(_,_,a,b) => {collect(a,out,decl);collect(b,out,decl);},
            Stmt::While(_,_,b) | Stmt::For(_,_,_,_,_,b) => collect(b,out,decl),
            _ => {}
        }}
    }
    fn bits(e: &Expr,m: &HashMap<String,u8>) -> u8 {match e {
        Expr::Int(_) => 1, Expr::Float(..)|Expr::FloatV(..) => 2,
        Expr::Var(v) => *m.get(v).unwrap_or(&0),
        Expr::Bin(op,a,b) => {let a=bits(a,m);let b=bits(b,m);if a==0||b==0{0}else if (a|b)&4!=0{4}else if matches!(op,'/'|'%'|'^'){2}else{a|b}},
        Expr::Call(id,_) if is_builtin(id,"round") => 2,
        _ => 4,
    }}
    let mut stores=Vec::new();let mut declared=HashSet::new();collect(&f.stmts,&mut stores,&mut declared);
    let counters:HashSet<String>=f.stmts.iter().enumerate().filter_map(|(si,s)|match s {Stmt::Local(_,id,Expr::Nil) if bare_local_is_for_counter(&f.stmts,si,id)=>Some(id.clone()),_=>None}).collect();
    let mut m=HashMap::<String,u8>::new();
    loop {let old=m.clone();for (id,e) in &stores {let b=if counters.contains(*id)&&matches!(e,Expr::Nil){1}else{bits(e,&m)};*m.entry((*id).clone()).or_default()|=b;}if old==m{break}}
    let mut mixed:HashSet<String>=m.iter().filter(|(id,b)|**b==3 && declared.contains(*id)).map(|(id,_)|id.clone()).collect();
    loop {let old=mixed.clone();for (id,e) in &stores {if mixed.contains(*id){if let Expr::Var(v)=e {if declared.contains(v)&&!counters.contains(v)&&matches!(m.get(v),Some(1|2|3)){mixed.insert(v.clone());}}}}if old==mixed{break}}
    mixed
}
thread_local! {
    static ROOT_PARAMS: std::cell::RefCell<std::collections::HashMap<String,std::collections::HashSet<String>>> = std::cell::RefCell::new(std::collections::HashMap::new());
}
fn root_param(f:&str,p:&str)->bool { ROOT_PARAMS.with(|m|m.borrow().get(f).map_or(false,|ps|ps.contains(p))) }
fn root_position(f:&str,i:usize)->bool {
    ROOT_POSITION.with(|m|m.borrow().get(f).map_or(false,|ps|ps.contains(&i)))
}
thread_local! {
    static ROOT_VARIANTS: std::cell::RefCell<std::collections::BTreeSet<(String,Vec<bool>)>> = std::cell::RefCell::new(std::collections::BTreeSet::new());
    static ROOT_POSITION: std::cell::RefCell<std::collections::HashMap<String,std::collections::HashSet<usize>>> = std::cell::RefCell::new(std::collections::HashMap::new());
}
fn static_dyn(id: &str) -> bool { STATIC_DYN.with(|s|s.borrow().contains(id)) }
// S4: is `id` in the current function a module dynamic array (shared
// heap object, Dyn casilla {tag 16, object pointer})?
thread_local! {static SHARED_CALLBACK_IDS: std::cell::RefCell<std::collections::HashSet<usize>> = std::cell::RefCell::new(std::collections::HashSet::new());}
thread_local! {static SHARED_BLOCK_PARAMS: std::cell::RefCell<Vec<String>> = std::cell::RefCell::new(Vec::new());}

fn is_sarr(id: &str) -> bool { module_static::current(id) == Some(Ty::Dyn) || shared_local::current(id) || SHARED_BLOCK_PARAMS.with(|v|v.borrow().iter().any(|p|p==id)) }

// S4 shared module array multi-level STORE. Harbour order (probes
// p14/m7): the RHS evaluates FIRST (tagged; strings cloned to owned
// tag-4, a borrowed Dyn boundary-cloned), then the indices left to
// right (each once, with its effects), THEN the root is loaded (so a
// RHS that grows or replaces the array is seen by the store - p16).
// The tag-16 guard runs at every level, each level's child cell must
// hold a shared array, the final cell's old payload is released
// (float, then owned string; a tag-16 payload is registry-owned, never
// freed) and the new pair lands.
fn cg_sarr_store(id: &str, var_off: usize, ies: &[&Expr], e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let kw = fresh_lbl();
    cg_data_value(e,env,sigs,strs,out,target);
    shared_local::screen_value(out);
    // Frame: value pair at (%rsp)/8(%rsp), a 16-byte scratch pair at
    // 16(%rsp)/24(%rsp) for saving the cell address across calls; the
    // n-1 leading indices push below the value (16 bytes each), so at
    // walk time index k sits at 16*(n-2-k)(%rsp), the value pair at
    // 16*(n-1)(%rsp) and the scratch pair at 16*(n-1)+16(%rsp).
    out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    if shared_local::active(){out.push_str("    movq $0, 32(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je 87f\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_aux_push\n    movq $1, 32(%rsp)\n87:\n");}
    let n = ies.len();
    for x in &ies[..n-1] {
        if expr_ty::expr_ty(x, env, sigs) == Ty::Dyn {
            cg_expr(x, env, sigs, strs, out, target);
            out.push_str("    call hbc_dyn_to_i64\n");
        } else {
            cg_expr(x, env, sigs, strs, out, target);
        }
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
    }
    let last = ies[n-1];
    if expr_ty::expr_ty(last, env, sigs) == Ty::Dyn {
        cg_expr(last, env, sigs, strs, out, target);
        out.push_str("    call hbc_dyn_to_i64\n");
    } else {
        cg_expr(last, env, sigs, strs, out, target);
    }
    let regs = ["%rcx", "%rdx", "%rsi"];
    for (k, r) in regs.iter().enumerate().take(n-1) {
        out.push_str(&format!("    mov {}(%rsp), {}\n", 16*(n-2-k), r));
    }
    cg_sarr_root(id, var_off, "%r11", out);
    for r in regs.iter().take(n-1) {
        out.push_str(&format!("    cmp $1, {}\n    jl .Lsb{}\n    cmp (%r11), {}\n    jg .Lsb{}\n", r, kw, r, kw));
        out.push_str(&format!("    mov 24(%r11), %r11\n    dec {}\n    shl $4, {}\n    add %r11, {}\n", r, r, r));
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, ({})@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8({}), %r11\n", r, r));
    }
    out.push_str(&format!("    cmp $1, %rax\n    jl .Lsb{}\n    cmp (%r11), %rax\n    jg .Lsb{}\n", kw, kw));
    out.push_str("    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %rax, %r11\n");
    let v = 16*(n-1);
    let sc = v + 16;
    out.push_str(&format!("    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    mov %r11, {}(%rsp)\n    call hbc_float_release\n    mov {}(%rsp), %r11\n    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne .Lsnf{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    jz .Lsnf{}\n    call hbc_freestr\n.Lsnf{}:\n", sc, sc, kw, kw, kw));
    if shared_local::active(){out.push_str(&format!("    cmpq $0, {}(%rsp)\n    je 88f\n    call hbc_aux_pop\n88:\n",v+32));}
    out.push_str(&format!("    mov {}(%rsp), %r11\n    mov {}(%rsp), %rax\n    mov %rax, (%r11)\n    mov {}(%rsp), %rax\n    mov %rax, 8(%r11)\n    add ${}, %rsp\n    jmp .Lsd{}\n.Lsb{}:\n    call hbc_bound_error\n.Lsd{}:\n", sc, v, v+8, 48+16*(n-1), kw, kw, kw));
}

// S4 root load with the tag-16 guard. A module static's canonical
// casilla is its shared .data label - a callee's rebuild must be
// visible in every later load here (probe p17) - while a local alias
// holds its own copy of the reference (Harbour rebind semantics:
// `b := a` then `a := {..}` keeps b on the old array).
fn cg_sarr_root(id: &str, off: usize, reg: &str, out: &mut String) {
    if module_static::is_module_binding(id) {
        let owner = CUR_FN.with(|c| c.borrow().clone());
        let label = module_static::storage(&owner, id);
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, {}(%rip)@HBC_TAG_END@
    jne hbc_type_error
    mov {}+8(%rip), {}
", label, label, reg));
    } else {
        out.push_str(&format!("    mov -{}(%rbp), {}
    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@
    jne hbc_type_error
", off - 8, reg, off));
    }
}

// S4 shared module array multi-level read: evaluate the indices left to
// right (each once, with its effects), guard tag 16 at every level,
// bounds-check each level against its object length (O+0) BEFORE moving
// down, then leave the final cell's BORROWED pair in rax/rdx. Numeric
// labels 81/82 follow the sibling-arm pattern (each user emits its own).
fn cg_sarr_index(id: &str, var_off: usize, ies: &[&Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let n = ies.len();
    for x in &ies[..n-1] {
        if expr_ty::expr_ty(x, env, sigs) == Ty::Dyn {
            cg_expr(x, env, sigs, strs, out, target);
            out.push_str("    call hbc_dyn_to_i64\n");
        } else {
            cg_expr(x, env, sigs, strs, out, target);
        }
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
    }
    let last = ies[n-1];
    if expr_ty::expr_ty(last, env, sigs) == Ty::Dyn {
        cg_expr(last, env, sigs, strs, out, target);
        out.push_str("    call hbc_dyn_to_i64\n");
    } else {
        cg_expr(last, env, sigs, strs, out, target);
    }
    // pop indices 1..n-1 into rcx, rdx, rsi (in order); rax = last index
    let regs = ["%rcx", "%rdx", "%rsi"];
    for (k, r) in regs.iter().enumerate().take(n-1) {
        out.push_str(&format!("    mov {}(%rsp), {}\n", 16*(n-2-k), r));
    }
    if n > 1 { out.push_str(&format!("    add ${}, %rsp\n", 16*(n-1))); }
    // root: guard tag 16, then walk
    cg_sarr_root(id, var_off, "%r11", out);
    for r in regs.iter().take(n-1) {
        out.push_str(&format!("    cmp $1, {}\n    jl 81f\n    cmp (%r11), {}\n    jg 81f\n", r, r));
        out.push_str(&format!("    mov 24(%r11), %r11\n    dec {}\n    shl $4, {}\n    add %r11, {}\n", r, r, r));
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, ({})@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8({}), %r11\n", r, r));
    }
    out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp (%r11), %rax\n    jg 81f\n");
    out.push_str("    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
    out.push_str("81:\n    call hbc_bound_error\n82:\n");
}
thread_local! {static FOR_LOCAL_NAMES: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());}
thread_local! {static SCALAR_DYN_EMPTY_LOCALS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());}
fn set_numeric(f: &Func) {
    let mut scalar=std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts,&mut |st|if let Stmt::Local(_,v,e)=st {if matches!(e,Expr::Nil)||matches!(e,Expr::Call(id,_)if id=="hbc_main_arg"){scalar.insert(v.clone());}},&mut |_|{});
    // Syntactic scalar producer proof only, never a speculative type check.
    // String concatenation of measured string leaves/producers cannot install
    // an array/object into an ordinary Dyn local. Variables/user calls remain
    // excluded; arity and argument typing still run in the normal checker.
    fn scalar_string(e:&Expr)->bool {match e {
        Expr::Str(_)=>true,
        Expr::Bin('+',a,b)=>scalar_string(a)&&scalar_string(b),
        Expr::Call(id,args) if ["hb_ps","hb_dirbase"].iter().any(|n|is_builtin(id,n))=>args.is_empty(),
        Expr::Call(id,args) if builtin_names::is_nwuid_fallback(id) => matches!(args.as_slice(), [] | [Expr::Nil | Expr::Int(_) | Expr::Var(_)]),
        Expr::Call(id,args) if ["upper","lower"].iter().any(|n|is_builtin(id,n))=>args.len()==1&&scalar_string(&args[0]),
        Expr::Call(id,args) if ["chr","space"].iter().any(|n|is_builtin(id,n))=>matches!(args.as_slice(),[Expr::Int(_)]),
        _=>false
    }}
    let scalar_literal=|e:&Expr|matches!(e,Expr::Nil|Expr::Int(_)|Expr::Float(..)|Expr::FloatV(..)|Expr::Str(_)|Expr::Log(_))||matches!(e,Expr::Call(id,_)if id=="hbc_main_arg")||scalar_string(e);
    visit_stmts_ref(&f.stmts,&mut |st|match st {
        Stmt::Assign(_,v,e)|Stmt::Local(_,v,e) if !scalar_literal(e)=>{scalar.remove(v);},
        Stmt::For(_,v,..)|Stmt::ForEach(_,v,..)=>{scalar.remove(v);},
        Stmt::ForEachMulti(_,vs,..)=>{for v in vs {scalar.remove(v);}},
        _=>{}
    },&mut |_|{});
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|match e {
        Expr::ByRef(v)|Expr::Inc(v,..)|Expr::Set(v,_)=>{scalar.remove(v);},
        Expr::BlockLit(..)=>scalar.retain(|v|!expr_mentions(e,v)),
        _=>{}
    });
    SCALAR_DYN_EMPTY_LOCALS.with(|v|*v.borrow_mut()=scalar);
    let mut locals=std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts,&mut |s|if let Stmt::Local(_,v,_)=s{locals.insert(v.clone());},&mut |_|{});
    // Captures anywhere in the function are excluded, including a block
    // created before the FOR and called indirectly from its body.
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|if let Expr::BlockLit(..)=e{locals.retain(|v|!expr_mentions(e,v));});
    FOR_LOCAL_NAMES.with(|m|*m.borrow_mut()=locals);
    OBJ_DYN_SLOTS.with(|s| *s.borrow_mut()=object_dyn_slots(&f.stmts));
    NUM_LOCALS.with(|s| *s.borrow_mut()=prescan_numeric(f));
    STATIC_DYN.with(|s|{
        let mut roots:std::collections::HashSet<String>=f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s {if !matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_))){Some(id.clone())}else{None}}else{None}).collect();
        for p in &f.params {if root_param(&f.name,p){roots.insert(p.clone());}}
        *s.borrow_mut()=roots;
    });
}

#[derive(Clone)]
struct Local {
    name: String,
    ty: Ty,
    moved: bool,
    ro: bool, // read-only: the `for` loop variable cannot be assigned
    byref: bool, // a parameter some caller passes as `@p`: borrowed from its owner, never moved out
    kd: bool, // front (b): this binding was pre-scanned as holding objects of unrelated classes; it keeps the tagged (Dyn) slot
}

// ---------------------------------------------------------------------------
// Classes (spike-validated flat model; objects are Dyn tag 13). Compile-time
// class table: parent's DATA casillas first, own DATA appended; method slots
// are hierarchy-wide constants (the parent's slot table is cloned and
// overrides patched in place) so a send is 2 loads + an indirect call.
thread_local! { static SEND_SITES: std::cell::RefCell<std::collections::BTreeSet<(String, u32, bool)>> = std::cell::RefCell::new(std::collections::BTreeSet::new()); static STMT_SEND: std::cell::Cell<bool> = std::cell::Cell::new(false); }
// SETGET: set around the synthetic setter send of a virtual-member write;
// consumed at the leading receiver argument of the inner method call, the
// same borrow every method call makes (SYNTH_NEW/METHOD_CLASS precedent).
thread_local! { static SETGET_SEND: std::cell::Cell<bool> = std::cell::Cell::new(false); }
// Compile-time model of Harbour's runtime scope checks (oracle: tests/scopes).
// A legal access compiles unchanged. An access Harbour would reject at run
// time (error BASE/41) is a named compile error, never a silent success.
fn scope_check(recv: u32, member: &str, write: bool, n: usize) -> Result<(), String> {
    // `::Super:name()` dispatches from the lexical owner's parent (oracle: a HIDDEN parent method is BASE/41 there too)
    let (recv, member) = if let Some(rest) = member.strip_prefix("@super/") {
        let m = CUR_METHOD_CLASS.with(|c| c.get());
        if m < 0 { return Ok(()); }
        match CLASSES.with(|v| v.borrow()[m as usize].parent) { Some(p) => (p, rest), None => return Ok(()) }
    } else if let Some(rest) = member.strip_prefix("@cls/") { (recv, rest.split_once('/').map(|x| x.1).unwrap_or(rest)) } else { (recv, member) };
    let (owner, code) = {
        let mut c = Some(recv);
        let mut found = None;
        while let Some(ci) = c {
            let (nm, par) = CLASSES.with(|v| { let v = v.borrow(); (v[ci as usize].name.to_lowercase(), v[ci as usize].parent) });
            if let Some(code) = SCOPES.with(|m| m.borrow().get(&(nm, member.to_string())).copied()) { found = Some((ci, code)); break; }
            c = par;
        }
        match found { Some(x) => x, None => return Ok(()) }
    };
    let m = CUR_METHOD_CLASS.with(|c| c.get());
    let is_desc = |mut c: i64| -> bool { while c >= 0 { if c as u32 == owner { return true; } c = CLASSES.with(|v| v.borrow()[c as usize].parent.map(|p| p as i64).unwrap_or(-1)); } false };
    let scope = code & 3;
    let bad = if scope == 2 { m != owner as i64 } else if scope == 1 { !is_desc(m) } else { false };
    if bad {
        return Err(format!("line {}: access to {} member `{}` of class `{}` from here raises a Harbour scope violation at run time (BASE/41, oracle tests/scopes); not compiled", n, if scope == 2 { "HIDDEN" } else { "PROTECTED" }, member, class_name(owner)));
    }
    if write && code & 4 != 0 && !is_desc(m) {
        return Err(format!("line {}: assignment to READONLY member `{}` of class `{}` from here raises a Harbour scope violation at run time (BASE/41, oracle tests/scopes); not compiled", n, member, class_name(owner)));
    }
    Ok(())
}
#[derive(Clone)]
struct ClassInfo {
    name: String,                    // original case, for diagnostics
    parent: Option<u32>,
    own_start: u32,                  // flat offset of this class's first own DATA
    ndatas: u32,                     // total flat DATA count, inherited included
    datas: Vec<(String, u32)>,       // own DATA: lowercase name -> flat offset
    slots: Vec<(String, String)>,    // (lowercase method name, mangled fn) - slot = index
    // SETGET: flat virtual members (member name, getter route, setter
    // route), hierarchy-wide like slots; a child redeclare patches in place.
    virtuals: Vec<(String, Option<String>, Option<String>)>,
    inline_methods: std::collections::HashSet<String>, // flat, lowercase
    ctor: Option<String>,            // mangled constructor fn (explicit New only)
    inits: Vec<(u32, Expr)>,         // own DATA INIT: (flat offset, scalar expr)
}
thread_local! {
    static FIELD_MAP: std::cell::RefCell<std::collections::HashMap<String, String>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static CLASSES: std::cell::RefCell<Vec<ClassInfo>> = std::cell::RefCell::new(Vec::new());
    static THREADS: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static INDEXKEY_INTRINSIC: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static MUTEX: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static THUNK_TEXT: std::cell::RefCell<Vec<(String, String)>> = std::cell::RefCell::new(Vec::new());
    static METHOD_CLASS: std::cell::RefCell<std::collections::HashMap<String, u32>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static CUR_METHOD_CLASS: std::cell::Cell<i64> = std::cell::Cell::new(-1);
    // (class lowercase, member lowercase) -> 0 exported, 1 protected, 2 hidden, +4 READONLY
    static SCOPES: std::cell::RefCell<std::collections::HashMap<(String,String),u8>> = std::cell::RefCell::new(std::collections::HashMap::new());
    // Checker -> codegen handoff: (function, local) pairs the checker
    // NARROWED from Dyn to an object slot (`local o; o := TClass()`).
    // Both layout passes consult it so the slot is 8-byte kind-9 from
    // declaration, in lockstep with the checker's final types.
    static OBJ_NARROW: std::cell::RefCell<std::collections::HashMap<(String, String), u32>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static OBJ_DYN_SLOTS: std::cell::RefCell<std::collections::HashSet<(String, usize)>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // Virtual dispatch: while a Send arm emits its synthetic leading-Self
    // call, this holds the hierarchy-wide mtable slot; the internal-call
    // emission then loads the target from the RECEIVER's descriptor
    // instead of calling the statically resolved name (p13: overrides
    // run, Harbour-virtual).
    static DISPATCH_SLOT: std::cell::Cell<i64> = std::cell::Cell::new(-1);
}
fn class_find(name: &str) -> Option<u32> {
    let key = name.to_lowercase();
    CLASSES.with(|c| c.borrow().iter().position(|x| x.name.to_lowercase() == key).map(|i| i as u32))
}
fn class_name(ci: u32) -> String {
    CLASSES.with(|c| c.borrow()[ci as usize].name.clone())
}
fn method_lookup(ci: u32, lname: &str) -> Option<(u32, String)> {
    CLASSES.with(|c| {
        let table = c.borrow();
        // The parser-only prefix cannot be spelled as a source member name.
        // Super starts at the lexical owner's parent, not the instance class.
        let (owner, name) = if let Some(name) = lname.strip_prefix("@super/") {
            (table[ci as usize].parent?, name)
        } else if let Some(rest) = lname.strip_prefix("@cls/") {
            // `::Base:Method()`: start the lookup at the named ancestor.
            let (cn, name) = rest.split_once('/')?;
            let key = cn.to_lowercase();
            let o = table.iter().position(|x| x.name.to_lowercase() == key)? as u32;
            let mut cur = table[ci as usize].parent;
            let mut ok = false;
            while let Some(k) = cur { if k == o { ok = true; break; } cur = table[k as usize].parent; }
            if !ok { return None; }
            (o, name)
        } else { (ci, lname) };
        table[owner as usize].slots.iter().enumerate().find(|(_, (n, _))| n == name).map(|(i, (_, f))| (i as u32, f.clone()))
    })
}
// SETGET: flat lookup of a virtual member (ACCESS/ASSIGN); the routes are
// lowercase method names resolved through the ordinary slot dispatch.
fn virtual_lookup(ci: u32, lname: &str) -> Option<(Option<String>, Option<String>)> {
    CLASSES.with(|c| {
        let t = c.borrow();
        t[ci as usize].virtuals.iter().find(|(n, _, _)| n == lname).map(|(_, g, s)| (g.clone(), s.clone()))
    })
}
fn data_lookup(ci: u32, lname: &str) -> Option<u32> {
    CLASSES.with(|c| {
        let t = c.borrow();
        let mut cur = Some(ci);
        while let Some(k) = cur {
            if let Some((_, off)) = t[k as usize].datas.iter().find(|(n, _)| n == lname) {
                return Some(*off);
            }
            cur = t[k as usize].parent;
        }
        None
    })
}
// A class METHOD named __enumStart/__enumSkip (mangled `class____enumstart`),
// not any free function whose name merely ends the same way.
fn enum_protocol_method(name: &str) -> bool {
    let l = name.to_lowercase();
    (l.ends_with("____enumstart") || l.ends_with("____enumskip")) && METHOD_CLASS.with(|m| m.borrow().contains_key(name))
}

fn class_is_a(d: u32, b: u32) -> bool {
    CLASSES.with(|c| {
        let t = c.borrow();
        let mut cur = Some(d);
        while let Some(k) = cur {
            if k == b { return true; }
            cur = t[k as usize].parent;
        }
        false
    })
}
// Object-valued DATA (package 1): one static class per DATA slot, inferred from
// every `::name := X():New(...)` style store (a store typed Obj). Key: the
// declaring class and the flat offset. NIL stays allowed (nullable slot).
thread_local! {
    static DATA_OBJ: std::cell::RefCell<std::collections::BTreeMap<(u32, u32), u32>> = std::cell::RefCell::new(std::collections::BTreeMap::new());
}
fn data_obj_key(ci: u32, lname: &str) -> Option<(u32, u32)> {
    CLASSES.with(|c| {
        let t = c.borrow();
        let mut cur = Some(ci);
        while let Some(k) = cur {
            if let Some((_, off)) = t[k as usize].datas.iter().find(|(n, _)| n == lname) { return Some((k, *off)); }
            cur = t[k as usize].parent;
        }
        None
    })
}
fn data_obj_get(ci: u32, lname: &str) -> Option<u32> {
    let k = data_obj_key(ci, lname)?;
    DATA_OBJ.with(|m| m.borrow().get(&k).copied())
}
fn nullable_objs() -> bool { module_static::has_objects() || DATA_OBJ.with(|m| !m.borrow().is_empty()) }
// A store into DATA `name` of class `ci`: an object value fixes (or widens to a
// common ancestor is NOT done: a subclass of the slot class is accepted, an
// unrelated class is a named rejection); a scalar into an object slot is
// rejected; literal NIL is always fine.
fn data_store_check(n: usize, ci: u32, name: &str, t: Ty, e: &Expr) -> Result<(), String> {
    let lname = name.to_lowercase();
    let key = data_obj_key(ci, &lname);
    if let (Ty::Obj(cj), Some(k)) = (t, key) {
        if method_results::active() || timestamp::object_lifetimes() { return Err(format!("line {}: object DATA `{}` is not supported in the method-results / object-lifetime runtime profile", n, name)); }
        return DATA_OBJ.with(|m| {
            let mut m = m.borrow_mut();
            match m.get(&k).copied() {
                None => { m.insert(k, cj); Ok(()) }
                Some(cur) if class_is_a(cj, cur) => Ok(()),
                Some(cur) if class_is_a(cur, cj) => { m.insert(k, cj); Ok(()) }
                Some(cur) => Err(format!("line {}: DATA `{}` is assigned objects of unrelated classes `{}` and `{}`; an object DATA holds one static class (or its subclasses) in this increment", n, name, class_name(cur), class_name(cj))),
            }
        });
    }
    if let Some(k) = key {
        if DATA_OBJ.with(|m| m.borrow().contains_key(&k)) {
            if matches!(e, Expr::Nil) { return Ok(()); }
            return Err(format!("line {}: DATA `{}` holds objects elsewhere in the program; storing a value that is not provably an object of that class (or NIL) is not in this increment", n, name));
        }
    }
    check_data_value(n, name, t)?;
    fd1_note_store(&lname, t, e);
    Ok(())
}
fn cg_obj_slot_read(out: &mut String, off: u32) {
    let k = fresh_lbl();
    out.push_str(&format!("    mov {}(%rax), %rcx\n    mov {}(%rax), %rax\n    cmp $13, %rcx\n    je .Lodr{k}\n    xor %eax, %eax\n    jmp .Lodd{k}\n.Lodr{k}:\n    test %rax, %rax\n    je .Lodd{k}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n.Lodd{k}:\n", 16 + off * 16, 16 + off * 16 + 8));
}
// DATA INIT expressions: scalar shapes only in this increment (literals,
// arithmetic on them, plain function calls like nextid()). No arrays,
// hashes, codeblocks, object/message expressions or inline assignment.
fn class_init_scalar_ok(e: &Expr) -> bool {
    match e {
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Log(_) | Expr::Nil => true,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => class_init_scalar_ok(a) && class_init_scalar_ok(b),
        Expr::LNot(a) => class_init_scalar_ok(a),
        Expr::Seq(es) => es.iter().all(class_init_scalar_ok),
        Expr::Call(_, args) => args.iter().all(class_init_scalar_ok),
        _ => false,
    }
}
// A DATA value must be a Dyn-representable scalar in this increment (DATA
// casillas are tagged Dyn slots). Objects/arrays/hashes/codeblocks are
// named rejections (reference-cycle management pending).
fn check_data_value(n: usize, name: &str, t: Ty) -> Result<(), String> {
    if method_results::active() && !method_arrays::active() && t==Ty::Dyn{return Err(format!("line {}: B1 cannot store a Dyn result into DATA `{}` (object/container roots are not supported)",n,name));}
    match t {
        Ty::I64 | Ty::F64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::Date | Ty::Dyn => Ok(()),
        Ty::Obj(_) => Err(format!("line {}: DATA `{}` holding an object is not in this increment (reference-cycle management pending)", n, name)),
        _ => Err(format!("line {}: DATA `{}` holding {} is not in this increment (scalars only)", n, name, ty_name(t))),
    }
}
// Build the flat class table. Named, fatal errors: duplicate class/DATA,
// unknown parent or cyclic inheritance, declared-but-undefined
// method, defined-but-undeclared method, non-scalar INIT.
fn build_class_table(decls: &[ClassDecl], methods: &[MethodDef]) -> Result<Vec<ClassInfo>, String> {
    build_class_table_dispatch::build_class_table_dispatch(decls, methods)
}

// Receiver-class pinning (bounded subset, p12): a message send on a
// parameter pins it to the ROOT of the single class hierarchy owning the
// member. Harbour resolves the member at runtime; this PoC bounds it at
// compile time - flat DATA offsets and method slots are hierarchy-wide,
// so every instance of the hierarchy fits the pin. A member owned by
// classes of two different hierarchies is ambiguous: named error.
fn receiver_pin_class(member: &str) -> Result<Option<u32>, String> {
    let lm = member.to_lowercase();
    CLASSES.with(|c| {
        let table = c.borrow();
        let mut root: Option<u32> = None;
        for ci in 0..table.len() as u32 {
            if method_lookup(ci, &lm).is_none() && data_lookup(ci, &lm).is_none() && virtual_lookup(ci, &lm).is_none() { continue; }
            let mut r = ci;
            while let Some(p) = table[r as usize].parent { r = p; }
            match root {
                None => root = Some(r),
                Some(x) if x == r => {}
                Some(x) => {
                    return Err(format!(
                        "`:{}` is ambiguous in this increment: the hierarchies rooted at `{}` and `{}` both own it (Harbour resolves the member at runtime; pin the receiver to one hierarchy first)",
                        member, table[x as usize].name, table[r as usize].name
                    ));
                }
            }
        }
        Ok(root)
    })
}

// ---------------------------------------------------------------------------
// Parameter type pinning (pre-pass, syntactic). Harbour parameters are
// untyped; this PoC is statically typed, so a parameter's type is pinned by
// how the body uses it: under arithmetic it is an integer, compared against
// a string literal (or a literal-initialized local) it is a string, passed
// to another function it takes that parameter's type. A parameter the body
// only prints pins to the tagged union (oracles hk257/hk259: Harbour routes
// any scalar through a print-only parameter); printing is weak evidence,
// so any arithmetic/concat/known-type compare still wins. A parameter the
// body only returns or copies is NOT pinnable: report it honestly instead
// of guessing.
// ---------------------------------------------------------------------------
thread_local! {
    // Parameters some caller passes with @: the slot belongs to the caller.
    static BYREF_PARAMS: std::cell::RefCell<std::collections::HashMap<String, Vec<usize>>> = std::cell::RefCell::new(std::collections::HashMap::new());
    // Parameters that already received the tagged slot for lack of evidence.
    static DEFAULT_DYN: std::cell::RefCell<std::collections::HashSet<(String,usize)>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // C11: synthesized default-New functions (they forward Self to Init; the receiver is not an escaping object argument).
    static SYNTH_NEW: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
    // Late phase: enabled only after the ordinary fixpoint converged with the
    // no-evidence parameter error. A program that compiles today is unchanged.
    static DEFAULT_ENABLED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    // New decimal-copy LOCAL admission is proven before semantic fixpoints:
    // THREADS is discovered during typing and can otherwise arrive too late.
    static DECIMAL_LOCAL_PROFILE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    // Ordinary Linux or Windows native code without threads: the targets
    // whose direct calls load the argument count for PCount.
    static PCOUNT_PROFILE: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}
// Same pre-fixpoint ordinary-Linux/no-thread proof as the decimal LOCAL
// increment. Only mixed static numeric Min/Max admission uses this predicate.
fn minmax_mixed_tys(a:Ty,b:Ty)->bool {
    DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && a!=b && matches!(a,Ty::I64|Ty::F64) && matches!(b,Ty::I64|Ty::F64)
}
fn byref_param(function: &str, index: usize) -> bool {
    BYREF_PARAMS.with(|m|m.borrow().get(function).map_or(false,|v|v.contains(&index)))
}
// Bounded package A: explicit self-VAL reassignment opts a parameter into
// tagged scalar storage. Other parameter inference remains unchanged.
thread_local! {static RETYPED_VAL_FUNCTIONS: std::cell::RefCell<std::collections::HashSet<String>>=std::cell::RefCell::new(std::collections::HashSet::new());}
thread_local! {
    static PCOUNT_FUNCTIONS: std::cell::RefCell<std::collections::HashSet<String>>=std::cell::RefCell::new(std::collections::HashSet::new());
    static PCOUNT_FRAME_OFF: std::cell::Cell<usize>=std::cell::Cell::new(0);
}
fn init_pcount_functions(funcs: &[Func]) {
    let mut names=std::collections::HashSet::new();
    for f in funcs {let mut hit=false;visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{if matches!(e,Expr::Call(id,_) if is_builtin(id,"pcount")){hit=true;}});if hit{names.insert(f.name.clone());}}
    PCOUNT_FUNCTIONS.with(|v|*v.borrow_mut()=names);
}
fn init_retyped_val_functions(funcs: &[Func]) {
    // Dispatch must know all source definitions BEFORE testing self-VAL.
    // The later signature pass refreshes names after synthetic functions.
    USER_FUNC_NAMES.with(|u| *u.borrow_mut()=funcs.iter().map(|f|f.name.to_ascii_lowercase()).collect());
    RETYPED_VAL_FUNCTIONS.with(|v| *v.borrow_mut()=funcs.iter().filter(|f|f.params.iter().any(|p|retyped_val_param(f,p))).map(|f|f.name.clone()).collect());
}
fn retyped_val_param(f: &Func, p: &str) -> bool {
    let mut hit=false;
    visit_stmts_ref(&f.stmts,&mut |st| {
        if let Stmt::Assign(_,dst,Expr::Call(id,args))=st {
            if dst==p && is_builtin(id,"val") && args.len()==1 && matches!(&args[0],Expr::Var(v) if v==p) {hit=true;}
        }
    },&mut |_|{});
    hit
}

// Does expression `e` mention variable `name` anywhere (including index
// positions)? Used by the borrowed-argument aliasing check.
fn expr_has_call(e: &Expr) -> bool {
    // Any function call in the expression. The move-LHS grow guard excludes
    // these wholesale: a callee's effects on the destination through shapes
    // we have not probed (nested @ pass-on chains, future globals) are not
    // reconciled, so only call-free RHS forms are justified for in-place
    // growth (main's rule: reject or exclude unjustified forms).
    match e {
        Expr::Seq(_) => true, // effectful form excluded from in-place growth
        Expr::Set(..) => true, // effectful form excluded from in-place growth (like Seq)
        Expr::Call(_, _) => true,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => expr_has_call(a) || expr_has_call(b),
        Expr::Var(_) | Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => false,
        Expr::LNot(a) | Expr::Index(_, a) => expr_has_call(a),
        Expr::IdxCompound(_, a, _, b) => expr_has_call(a) || expr_has_call(b),
        Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_has_call(a) || expr_has_call(b),
        _ => true, // any other shape: not justified - exclude
    }
}

// Nullable method string boundary: arguments must not abandon previously
// marshalled owners before the receiver's explicit NIL cleanup point. This
// whitelist intentionally excludes user calls (including fresh()), sends,
// indexing, division, inline effects and unknown future expression shapes.
// A new Dyn/string producer must not enter an unmeasured owner boundary.
// Locals can still materialize the result before an existing boundary.
fn has_dyn_string_concat(e:&Expr,env:&[Local],sigs:&[Sig])->bool {
    let cg:Vec<CgLocal>=env.iter().map(|v|CgLocal{name:v.name.clone(),ty:v.ty,off:0}).collect();
    let mut hit=false;
    visit_expr_ref(e,&mut |x|if let Expr::Bin('+',a,b)=x {
        let ta=expr_ty::expr_ty(a,&cg,sigs);let tb=expr_ty::expr_ty(b,&cg,sigs);
        if (ta==Ty::Dyn && matches!(tb,Ty::Str|Ty::StrOwn)) || (tb==Ty::Dyn && matches!(ta,Ty::Str|Ty::StrOwn)){hit=true;}
    });
    hit
}

fn nil_method_arg_nothrow(e: &Expr, env: &[Local]) -> bool {
    match e {
        Expr::Var(name) => env.iter().rev().find(|v|v.name==*name).map_or(false,|v|matches!(v.ty,Ty::I64|Ty::Bool|Ty::Date|Ty::Str|Ty::StrOwn)),
        Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => true,
        Expr::Bin(op,a,b) if matches!(op, '+' | '-' | '*') => nil_method_arg_nothrow(a,env) && nil_method_arg_nothrow(b,env),
        Expr::Call(id,args) if ["space","upper","lower","left"].iter().any(|n|is_builtin(id,n)) => args.iter().all(|e|nil_method_arg_nothrow(e,env)),
        _ => false,
    }
}

// Arena eligibility guard: hbc_strcat FREES its owned operands, so a
// routed slot may never be a direct concat operand (t648: `s = s + s`
// munmapped the arena block). collect_concat_operands finds every `+`
// node (any nesting, including inside call arguments) and gathers the
// variables of its two operand subtrees; a Call node inside an operand
// contributes nothing - its result is a fresh temporary, and its
// arguments are the callee's business (scanned on their own `+` nodes).
fn concat_operand_vars(e: &Expr, out: &mut Vec<String>) {
    match e {
        Expr::Var(v) => out.push(v.clone()),
        Expr::Call(_, _) => {}
        Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => {}
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
        Expr::LNot(a) | Expr::Index(_, a) => concat_operand_vars(a, out),
        Expr::IdxCompound(_, a, _, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
        Expr::LAnd(a, b) | Expr::LOr(a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
        Expr::Seq(es) => for x in es { concat_operand_vars(x, out); }
        _ => { let mut fv = Vec::new(); free_vars(e, &mut fv); out.extend(fv); }
    }
}
fn collect_concat_operands(e: &Expr, out: &mut Vec<String>) {
    match e {
        Expr::Bin('+', a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
        Expr::Var(_) | Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => {}
        Expr::LNot(a) | Expr::Index(_, a) => collect_concat_operands(a, out),
        Expr::IdxCompound(_, a, _, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
        Expr::LAnd(a, b) | Expr::LOr(a, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
        Expr::Call(_, args) => for x in args { collect_concat_operands(x, out); }
        Expr::Seq(es) => for x in es { collect_concat_operands(x, out); }
        _ => {}
    }
}

// ains P2 stage 1 closure (independent-review blocker): collect the
// Dyn roots whose cells an expression reads (a borrowed {tag, payload}
// pair is pushed for the render), and find a direct assignment to any
// of them inside the same expression. An output statement evaluates its
// items before rendering, so a Set frees the owner under the borrowed
// pair regardless of item order - static rejection, both ends visible.
fn collect_dyn_index_roots(e: &Expr, env: &[Local], out: &mut Vec<String>) {
    match e {
        Expr::Index(id, ie) => {
            if env.iter().any(|v| v.name == *id && v.ty == Ty::Dyn) && !out.contains(id) {
                out.push(id.clone());
            }
            collect_dyn_index_roots(ie, env, out);
        }
        Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { collect_dyn_index_roots(x, env, out); } }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => {
            collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out);
        }
        Expr::LNot(a) => collect_dyn_index_roots(a, env, out),
        Expr::Call(_, args) => { for a in args { collect_dyn_index_roots(a, env, out); } }
        Expr::IdxCompound(_, i, _, r) => { collect_dyn_index_roots(i, env, out); collect_dyn_index_roots(r, env, out); }
        Expr::Set(_, r) => collect_dyn_index_roots(r, env, out),
        Expr::Index2(_, a, b) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); }
        Expr::Index3(_, a, b, c) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); collect_dyn_index_roots(c, env, out); }
        Expr::Index4(_, a, b, c, d) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); collect_dyn_index_roots(c, env, out); collect_dyn_index_roots(d, env, out); }
        _ => {}
    }
}
fn find_set_into(e: &Expr, roots: &[String]) -> Option<String> {
    match e {
        Expr::Set(v, r) => {
            if roots.iter().any(|x| x == v) { return Some(v.clone()); }
            find_set_into(r, roots)
        }
        Expr::Inc(v, ..) => {
            if roots.iter().any(|x| x == v) { return Some(v.clone()); }
            None
        }
        Expr::Seq(es) | Expr::ArrLit(es) => es.iter().find_map(|x| find_set_into(x, roots)),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => {
            find_set_into(a, roots).or_else(|| find_set_into(b, roots))
        }
        Expr::LNot(a) => find_set_into(a, roots),
        Expr::Call(_, args) => args.iter().find_map(|a| find_set_into(a, roots)),
        Expr::Index(_, i) => find_set_into(i, roots),
        Expr::IdxCompound(_, i, _, r) => find_set_into(i, roots).or_else(|| find_set_into(r, roots)),
        Expr::Index2(_, a, b) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)),
        Expr::Index3(_, a, b, c) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)).or_else(|| find_set_into(c, roots)),
        Expr::Index4(_, a, b, c, d) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)).or_else(|| find_set_into(c, roots)).or_else(|| find_set_into(d, roots)),
        _ => None,
    }
}

// Literal integer hash keys carry a separate kind bit, never user string
// spelling. Only the measured ordinary-Linux profile can admit this route.
thread_local! { static HASH_I64_LITERAL: std::cell::Cell<bool> = const {std::cell::Cell::new(false)}; }
// HCASE1: the logical CaseMatch contract is the only one. hb_HCaseMatch(h)
// is a logical, a logical flag acts, every other flag value is accepted and
// ignored, hb_HClear keeps the mode. Kept as a function so every site that
// used to ask for the opt-in profile reads the same answer.
fn hash_case_logical_profile()->bool { true }
// HKEYS2: hb_HKeys returns keys of both kinds when the program uses literal
// integer hash keys. The result is then a Dyn-cell array (DArrDyn: owned
// string cells tag 4, integer cells tag 9), otherwise the typed string array.
fn hkeys_result_ty()->Ty { if HASH_I64_LITERAL.with(|v|v.get()) {Ty::DArrDyn} else {Ty::DArrS} }
fn hash_i64_literal(e:&Expr)->bool {
    let yes=matches!(e,Expr::Int(v) if v.parse::<i64>().is_ok()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get());
    if yes { HASH_I64_LITERAL.with(|v|v.set(true)); }
    yes
}
fn cg_hash_key(e:&Expr, env:&[CgLocal], sigs:&[Sig], strs:&mut Vec<String>, out:&mut String, target:Target) {
    if let Expr::Int(i)=e {
        // Immutable rodata needs no scratch buffer that a nested RHS could
        // overwrite. All 64 integer bits survive, including values >2^53.
        let k=strs.len();strs.push(format!("{:016X}",i.parse::<i64>().expect("checked literal hash key") as u64));
        out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    movabs $0x8000000000000010, %rdx\n",k));
    } else { cg_value::cg_value(e,env,sigs,strs,out,target); }
}

fn expr_mentions(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Seq(es) => es.iter().any(|e| expr_mentions(e, name)),
        Expr::Var(v) | Expr::Inc(v, _, _) => v == name,
        Expr::ByRef(v) | Expr::RefEval(v) => v == name,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_mentions(a, name) || expr_mentions(b, name),
        Expr::LNot(a) => expr_mentions(a, name),
        Expr::Call(_, args) => args.iter().any(|a| expr_mentions(a, name)),
        Expr::Index(id, i) => id == name || expr_mentions(i, name),
        Expr::IdxCompound(id, i, _, r) => id == name || expr_mentions(i, name) || expr_mentions(r, name),
        Expr::Set(v, r) => *v == name || expr_mentions(r, name),
        Expr::Index2(id, i, j) => id == name || expr_mentions(i, name) || expr_mentions(j, name),
        Expr::Index3(id, i, j, k) => id == name || expr_mentions(i, name) || expr_mentions(j, name) || expr_mentions(k, name),
        Expr::Index4(id, i, j, k, l) => id == name || expr_mentions(i, name) || expr_mentions(j, name) || expr_mentions(k, name) || expr_mentions(l, name),
        Expr::ArrLit(es) => es.iter().any(|e| expr_mentions(e, name)),
        // Hash literals, code blocks and message sends also carry expressions
        // (and Dyn values). Block parameter shadowing is deliberately ignored:
        // a spurious mention is conservative, a missed one is unsound.
        Expr::HashLit(ps) => ps.iter().any(|(k, v)| expr_mentions(k, name) || expr_mentions(v, name)),
        Expr::BlockLit(_, _, es) => es.iter().any(|e| expr_mentions(e, name)),
        Expr::Send(o, _, args) => expr_mentions(o, name) || args.iter().any(|a| expr_mentions(a, name)),
        // Leaf forms: no sub-expression and no variable name.
        Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::DArrNew
        | Expr::SelfObj | Expr::SelfGet(_) | Expr::Nil | Expr::Log(_) | Expr::FuncRef(_) => false,
    }
}


// ---------------------------------------------------------------------------
// DBF field-name access (D1b). In a program that calls the DBF adapter, an
// identifier the function never declares follows Harbour's dynamic field
// resolution: it rewrites here to an internal dbffieldref("name") call,
// typed Dyn and resolved against the open workarea at runtime
// (hrdbf_app_get_name). Declared names (parameters, LOCAL/STATIC/MEMVAR,
// FOR/FOR EACH counters, CATCH variables) keep the static model and win
// over fields; code-block parameters shadow fields inside the block body.
// A name that is neither declared nor a field fails explicitly at runtime
// (Harbour raises BASE/1003; this compiler fails fast naming the field).
fn expr_uses_dbf(e: &Expr) -> bool {
    match e {
        Expr::Call(id, args) => dbf_result(id).is_some() || args.iter().any(expr_uses_dbf),
        Expr::Seq(es) | Expr::ArrLit(es) => es.iter().any(expr_uses_dbf),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
        Expr::LNot(a) => expr_uses_dbf(a),
        Expr::Index(_, a) => expr_uses_dbf(a),
        Expr::Index2(_, a, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
        Expr::Index3(_, a, b, c) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c),
        Expr::Index4(_, a, b, c, d) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(d),
        Expr::IdxCompound(_, a, _, r) => expr_uses_dbf(a) || expr_uses_dbf(r),
        Expr::Set(_, r) => expr_uses_dbf(r),
        Expr::HashLit(ps) => ps.iter().any(|(k, v)| expr_uses_dbf(k) || expr_uses_dbf(v)),
        Expr::BlockLit(_, _, es) => es.iter().any(expr_uses_dbf),
        Expr::Send(o, _, args) => expr_uses_dbf(o) || args.iter().any(expr_uses_dbf),
        Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::Var(_) | Expr::Inc(..)
        | Expr::ByRef(_) | Expr::RefEval(_) | Expr::FuncRef(_) | Expr::DArrNew | Expr::SelfObj | Expr::SelfGet(_)
        | Expr::Nil | Expr::Log(_) => false,
    }
}
fn stmts_use_dbf(stmts: &[Stmt]) -> bool {
    stmts.iter().any(|s| match s {
        Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
        | Stmt::CallStmt(_, e) | Stmt::SendStmt(_, e) | Stmt::Break(_, e) | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e)
        | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e) | Stmt::SelfSet(_, _, e) | Stmt::AIns(_, _, e)
        | Stmt::ADel(_, _, e) | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => expr_uses_dbf(e),
        Stmt::Ret(_, e) => e.as_ref().is_some_and(expr_uses_dbf),
        Stmt::Print(_, es, _) => es.iter().any(expr_uses_dbf),
        Stmt::HCopy(_, _, _, a, b) | Stmt::AFill(_, _, _, a, b) => [a, b].into_iter().flatten().any(expr_uses_dbf),
        Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b)
        | Stmt::SendSet(_, a, _, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
        Stmt::ArrSet2(_, _, a, b, e) | Stmt::AAddSub2(_, _, a, b, e) | Stmt::ASizeSub2(_, _, a, b, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(e),
        Stmt::ArrSet3(_, _, a, b, c, e) | Stmt::AAddSub3(_, _, a, b, c, e) | Stmt::ASizeSub3(_, _, a, b, c, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(e),
        Stmt::ArrSet4(_, _, a, b, c, d, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(d) || expr_uses_dbf(e),
        Stmt::If(_, c, t, el) => expr_uses_dbf(c) || stmts_use_dbf(t) || stmts_use_dbf(el),
        Stmt::While(_, c, b) => expr_uses_dbf(c) || stmts_use_dbf(b),
        Stmt::For(_, _, a, b, c, body) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || stmts_use_dbf(body),
        Stmt::ForEach(_, _, c, body, _) => expr_uses_dbf(c) || stmts_use_dbf(body),
        Stmt::ForEachMulti(_, _, cs, body, _) => cs.iter().any(|c| expr_uses_dbf(c)) || stmts_use_dbf(body),
        Stmt::Switch(_, sel, arms, otherwise) => expr_uses_dbf(sel) || arms.iter().any(|(_, _, b)| stmts_use_dbf(b)) || otherwise.as_ref().is_some_and(|(_, b)| stmts_use_dbf(b)),
        Stmt::Try(_, body, catch, finally) => stmts_use_dbf(body) || catch.as_ref().is_some_and(|(_, b)| stmts_use_dbf(b)) || finally.as_ref().is_some_and(|b| stmts_use_dbf(b)),
        Stmt::HMerge(..) | Stmt::HClear(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..) | Stmt::Exit(_) | Stmt::Loop(_) | Stmt::CatchBind(..) => false,
    })
}
fn collect_declared(stmts: &[Stmt], out: &mut std::collections::HashSet<String>) {
    for s in stmts {
        match s {
            Stmt::Local(_, id, _) | Stmt::Static(_, id, _) | Stmt::MemvarSet(_, _, id, _) | Stmt::MemvarDecl(_, _, id) | Stmt::MemvarUse(_, id)
            | Stmt::For(_, id, ..) | Stmt::ForEach(_, id, _, _, _) | Stmt::CatchBind(_, id) => { out.insert(id.clone()); }
            Stmt::ForEachMulti(_, vs, _, _, _) => { for id in vs { out.insert(id.clone()); } }
            _ => {}
        }
        match s {
            Stmt::If(_, _, t, el) => { collect_declared(t, out); collect_declared(el, out); }
            Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => collect_declared(b, out),
            Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { collect_declared(b, out); } if let Some((_, b)) = otherwise { collect_declared(b, out); } }
            Stmt::Try(_, body, catch, finally) => {
                collect_declared(body, out);
                if let Some((var, b)) = catch { if let Some(id) = var { out.insert(id.clone()); } collect_declared(b, out); }
                if let Some(b) = finally { collect_declared(b, out); }
            }
            _ => {}
        }
    }
}
fn rewrite_field_expr(e: &mut Expr, declared: &std::collections::HashSet<String>, shadows: &mut Vec<String>) {
    match e {
        Expr::Var(id) => {
            if !declared.contains(id) && !shadows.iter().any(|x| x == id) {
                let al = FIELD_MAP.with(|m| m.borrow().get(&id.to_ascii_lowercase()).cloned()).unwrap_or_default();
                let mut a = vec![Expr::Str(id.clone())];
                if !al.is_empty() { a.push(Expr::Str(al)); }
                *e = Expr::Call("dbffieldref".to_string(), a);
            }
        }
        // `(@x)` names stay as-is: declared variables read as borrows;
        // undeclared ones fail at type_expr with the undefined-variable
        // message (field-by-ref is outside S7).
        Expr::RefEval(_) => {}
        Expr::BlockLit(_, ps, es) => {
            let base = shadows.len();
            shadows.extend(ps.iter().cloned());
            for x in es { rewrite_field_expr(x, declared, shadows); }
            shadows.truncate(base);
        }
        Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { rewrite_field_expr(x, declared, shadows); } }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
        Expr::LNot(a) => rewrite_field_expr(a, declared, shadows),
        Expr::Call(_, args) => { for a in args { rewrite_field_expr(a, declared, shadows); } }
        Expr::Index(_, a) => rewrite_field_expr(a, declared, shadows),
        Expr::Index2(_, a, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
        Expr::Index3(_, a, b, c) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); }
        Expr::Index4(_, a, b, c, d) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(d, declared, shadows); }
        Expr::IdxCompound(_, a, _, r) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(r, declared, shadows); }
        Expr::Set(_, r) => rewrite_field_expr(r, declared, shadows),
        Expr::HashLit(ps) => { for (k, v) in ps { rewrite_field_expr(k, declared, shadows); rewrite_field_expr(v, declared, shadows); } }
        Expr::Send(o, _, args) => { rewrite_field_expr(o, declared, shadows); for a in args { rewrite_field_expr(a, declared, shadows); } }
        Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::Inc(..)
        | Expr::ByRef(_) | Expr::FuncRef(_) | Expr::DArrNew | Expr::SelfObj | Expr::SelfGet(_)
        | Expr::Nil | Expr::Log(_) => {}
    }
}
fn rewrite_field_stmts(stmts: &mut [Stmt], declared: &std::collections::HashSet<String>, shadows: &mut Vec<String>) {
    for s in stmts {
        // --harbour-rdd: an assignment to a name the function never declares
        // is NOT a field store in Harbour 3.2 (it assigns a memvar; measured
        // by tests/dbf/harbour-rdd). Mark it so the checker can say so
        // instead of the generic undefined-variable error.
        if let Stmt::Assign(n, id, e) = s {
            let fm = FIELD_MAP.with(|m| m.borrow().get(&id.to_ascii_lowercase()).cloned());
            if let Some(al) = fm {
                if !declared.contains(id.as_str()) && !shadows.iter().any(|x| x == id) {
                    let mut e = std::mem::replace(e, Expr::Nil);
                    rewrite_field_expr(&mut e, declared, shadows);
                    *s = Stmt::CallStmt(*n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(id.clone()), Expr::Str(al), e]));
                    continue;
                }
            }
        }
        if hb_rdd() {
            if let Stmt::Assign(n, id, e) = s {
                if !declared.contains(id.as_str()) && !shadows.iter().any(|x| x == id) {
                    let mut e = std::mem::replace(e, Expr::Nil);
                    rewrite_field_expr(&mut e, declared, shadows);
                    *s = Stmt::CallStmt(*n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(id.clone()), Expr::Str("\u{1}bare".to_string()), e]));
                    continue;
                }
            }
        }
        match s {
            Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
            | Stmt::CallStmt(_, e) | Stmt::SendStmt(_, e) | Stmt::Break(_, e) | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e)
            | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e) | Stmt::SelfSet(_, _, e) | Stmt::AIns(_, _, e)
            | Stmt::ADel(_, _, e) | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => rewrite_field_expr(e, declared, shadows),
            Stmt::Ret(_, e) => { if let Some(e) = e { rewrite_field_expr(e, declared, shadows); } }
            Stmt::Print(_, es, _) => { for e in es { rewrite_field_expr(e, declared, shadows); } }
            Stmt::HCopy(_, _, _, a, b) | Stmt::AFill(_, _, _, a, b) => { for e in [a, b].into_iter().flatten() { rewrite_field_expr(e, declared, shadows); } }
            Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b)
            | Stmt::SendSet(_, a, _, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
            Stmt::ArrSet2(_, _, a, b, e) | Stmt::AAddSub2(_, _, a, b, e) | Stmt::ASizeSub2(_, _, a, b, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(e, declared, shadows); }
            Stmt::ArrSet3(_, _, a, b, c, e) | Stmt::AAddSub3(_, _, a, b, c, e) | Stmt::ASizeSub3(_, _, a, b, c, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(e, declared, shadows); }
            Stmt::ArrSet4(_, _, a, b, c, d, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(d, declared, shadows); rewrite_field_expr(e, declared, shadows); }
            Stmt::If(_, c, t, el) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(t, declared, shadows); rewrite_field_stmts(el, declared, shadows); }
            Stmt::While(_, c, b) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(b, declared, shadows); }
            Stmt::For(_, _, a, b, c, body) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(body, declared, shadows); }
            Stmt::ForEach(_, _, c, body, _) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(body, declared, shadows); }
            Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { rewrite_field_expr(c, declared, shadows); } rewrite_field_stmts(body, declared, shadows); }
            Stmt::Switch(_, sel, arms, otherwise) => { rewrite_field_expr(sel, declared, shadows); for (_, _, b) in arms { rewrite_field_stmts(b, declared, shadows); } if let Some((_, b)) = otherwise { rewrite_field_stmts(b, declared, shadows); } }
            Stmt::Try(_, body, catch, finally) => { rewrite_field_stmts(body, declared, shadows); if let Some((_, b)) = catch { rewrite_field_stmts(b, declared, shadows); } if let Some(b) = finally { rewrite_field_stmts(b, declared, shadows); } }
            Stmt::HMerge(..) | Stmt::HClear(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..) | Stmt::Exit(_) | Stmt::Loop(_) | Stmt::CatchBind(..) => {}
        }
    }
}

// Borrowed-parameter escape post-pass (iteration 33i). A parameter that
// some call site feeds as `a[i]` is BORROWED: the callee holds the child
// cell's address only for the duration of the call. It may be read
// (len(p), p[i], printing), written (p[i] := v) and resized (AAdd/ASize)
// in place - everything Harbour shows through its sharing (oracles
// hk73/hk78/hk86/hk87) - but it must NOT escape or be aliased: returning
// it, reassigning it, declaring over it, iterating it with FOR EACH
// (deferred) or passing it on to another function would outlive or
// duplicate the borrow. The body already type-checked under the owned
// shape (same allowed operations); this pass rejects the rest by
// whitelist.
fn borrow_expr_ok(e: &Expr, pname: &str) -> bool {
    match e {
        Expr::Seq(es) => es.iter().all(|e| borrow_expr_ok(e, pname)),
        // a[i] op= e on a local fixed array: no borrow escapes through an
        // i64 cell; the index and right side must still be borrow-clean.
        Expr::IdxCompound(_, ie, _, re) => borrow_expr_ok(ie, pname) && borrow_expr_ok(re, pname),
        // Writing the borrowed parameter itself through an inline
        // assignment would reseat the borrow: not borrow-clean.
        Expr::Set(v, r) => *v != pname && borrow_expr_ok(r, pname),
        Expr::Var(v) => v != pname,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname),
        Expr::Call(id, args) => {
            if is_builtin(id, "len") && args.len() == 1 && matches!(&args[0], Expr::Var(v) if v == pname) {
                return true; // len(p) borrows for the length only
            }
            if is_builtin(id, "valtype") && args.len() == 1 && matches!(&args[0], Expr::Var(v) if v == pname) {
                return true; // ValType(p) reads the tag only (hk88)
            }
            args.iter().all(|a| borrow_expr_ok(a, pname))
        }
        Expr::Index(_, ie) => borrow_expr_ok(ie, pname), // p[i] read: the base is the borrow itself
        Expr::Index2(_, a, b) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname),
        Expr::Index3(_, a, b, c) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname) && borrow_expr_ok(c, pname),
        Expr::Index4(_, a, b, c, d) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname) && borrow_expr_ok(c, pname) && borrow_expr_ok(d, pname),
        Expr::ArrLit(es) => es.iter().all(|e| borrow_expr_ok(e, pname)),
        _ => true,
    }
}

fn borrow_stmts_ok(stmts: &[Stmt], pname: &str) -> Option<usize> {
    borrow_stmts_ok_dispatch::borrow_stmts_ok_dispatch(stmts, pname)
}

// Read-only view safety is checked structurally, before emission. The table
// is complete and dependency elimination is iterated to a fixed point, so
// forward calls and recursive SCCs never depend on definition order.
fn aview_expr_safe(e: &Expr, p: &str, sigs: &[Sig], strict: bool, whole: bool, cell: bool) -> bool {
    match e {
        Expr::Var(v) if v == p => whole,
        Expr::ByRef(v) | Expr::Inc(v, ..) if v == p => false,
        Expr::Index(v, i) if v == p => cell && !expr_mentions(i, p),
        Expr::Index2(v, ..) | Expr::Index3(v, ..) | Expr::Index4(v, ..) | Expr::IdxCompound(v, ..) if v == p => false,
        Expr::Set(v, r) => v != p && aview_expr_safe(r, p, sigs, strict, false, false),
        Expr::Call(id, args) => {
            if !args.iter().any(|a| aview_mentions(a, p)) { return true; }
            if is_builtin(id, "len") {
                // Len(view) is implemented in this increment.
                return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, true, false);
            }
            if ["valtype", "hb_isarray", "hb_isnumeric"].iter().any(|b| is_builtin(id, b)) {
                // Cell classification ONLY in strict mode: whole-view
                // ValType/HB_IS* is not implemented, so a body that reads
                // the whole param keeps its old measured contract
                // (borrow/owned) instead of pinning a view (t412
                // regression; t271/t273 rule: positive measured contracts
                // take precedence - the old path's own checks then guard
                // escape/mutation, this never becomes an unsafe fallback).
                // Intent mode (strict=false) still admits the whole read
                // so it is not confused with an escape/mutation intent.
                return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, !strict, true);
            }
            if is_builtin(id, "hb_ntos") {
                return args.len() == 1 && aview_expr_safe(&args[0], p, sigs, strict, false, true);
            }
            if is_builtin(id, "iif") {
                return cell && args.len() == 3 && args.iter().all(|a| aview_expr_safe(a, p, sigs, strict, false, true));
            }
            if is_output_call(id) {
                // The immediate-output union consumer now HAS its own
                // cleanup rule (ains 1b step (c)-next: owned arm freed
                // after print, raw borrowed cell never freed, tag 6 the
                // registered error - see check_iif_out_rawdyn), so the
                // bounded iif shape is admitted in cell context. Any
                // other arg keeps the old cell=false rule.
                return args.iter().all(|a| {
                    let bounded_iif = matches!(a, Expr::Call(iid, ia) if is_builtin(iid, "iif") && ia.len() == 3
                        && ia.iter().any(|x| matches!(x, Expr::Index(v, _) if v == p)));
                    aview_expr_safe(a, p, sigs, strict, false, bounded_iif)
                });
            }
            match sigs.iter().find(|s| s.name == *id) {
                Some(s) => args.iter().enumerate().all(|(i,a)| {
                    if !aview_mentions(a,p) { return true; }
                    let value_is_view=matches!(a,Expr::Var(v)|Expr::Index(v,_) if v==p);
                    if value_is_view { s.aview.get(i).copied().unwrap_or(false) && aview_expr_safe(a,p,sigs,strict,true,true) }
                    else { aview_expr_safe(a,p,sigs,strict,false,false) }
                }),
                None => false, // unknown routes cannot consume a view
            }
        }
        Expr::Bin(_, a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) =>
            aview_expr_safe(a,p,sigs,strict,false,false) && aview_expr_safe(b,p,sigs,strict,false,false),
        Expr::LNot(a) => aview_expr_safe(a,p,sigs,strict,false,false),
        Expr::Seq(es) => es.iter().all(|a| aview_expr_safe(a,p,sigs,strict,false,false)),
        Expr::ArrLit(es) => !es.iter().any(|a| aview_mentions(a,p)),
        Expr::HashLit(es) => !es.iter().any(|(a,b)| aview_mentions(a,p) || aview_mentions(b,p)),
        Expr::BlockLit(_,_,es) => !es.iter().any(|a| aview_mentions(a,p)),
        Expr::Send(a,_,es) => !aview_mentions(a,p) && !es.iter().any(|a| aview_mentions(a,p)),
        _ => !aview_mentions(e,p),
    }
}
fn aview_mentions(e: &Expr, p: &str) -> bool {
    match e {
        Expr::BlockLit(_,_,es) | Expr::ArrLit(es) | Expr::Seq(es) => es.iter().any(|a| aview_mentions(a,p)),
        Expr::HashLit(es) => es.iter().any(|(a,b)| aview_mentions(a,p) || aview_mentions(b,p)),
        Expr::Send(a,_,es) => aview_mentions(a,p) || es.iter().any(|a| aview_mentions(a,p)),
        Expr::Call(_,es) => es.iter().any(|a|aview_mentions(a,p)),
        Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b) => aview_mentions(a,p)||aview_mentions(b,p),
        Expr::LNot(a)|Expr::Set(_,a) => expr_mentions(e,p)||aview_mentions(a,p),
        _ => expr_mentions(e,p),
    }
}
fn aview_stmts_safe(ss: &[Stmt], p: &str, sigs: &[Sig], strict: bool) -> bool {
    ss.iter().all(|s| match s {
        Stmt::Local(_,v,e) | Stmt::Static(_,v,e) | Stmt::Assign(_,v,e) => v != p && aview_expr_safe(e,p,sigs,strict,false,false),
        Stmt::Print(_,es,_) => es.iter().all(|e| aview_expr_safe(e,p,sigs,strict,false,true)),
        Stmt::Ret(_,Some(e)) => aview_expr_safe(e,p,sigs,strict,false,false),
        Stmt::Ret(_,None) | Stmt::Exit(_) | Stmt::Loop(_) => true,
        Stmt::CallStmt(_,e) => aview_expr_safe(e,p,sigs,strict,false,false),
        Stmt::If(_,c,a,b) => aview_expr_safe(c,p,sigs,strict,false,false) && aview_stmts_safe(a,p,sigs,strict) && aview_stmts_safe(b,p,sigs,strict),
        Stmt::While(_,c,b) => aview_expr_safe(c,p,sigs,strict,false,false) && aview_stmts_safe(b,p,sigs,strict),
        Stmt::For(_,v,a,b,c,ss) => v != p && aview_expr_safe(c,p,sigs,strict,false,false) && aview_expr_safe(a,p,sigs,strict,false,false) && aview_expr_safe(b,p,sigs,strict,false,false) && aview_stmts_safe(ss,p,sigs,strict),
        // Unhandled operations reject the candidate conservatively. This
        // whitelist does not modify the existing mutable-borrow contract.
        _ => false,
    })
}
fn aview_array_evidence(ss: &[Stmt], p: &str) -> bool {
    fn ex(e: &Expr,p: &str) -> bool { match e {
        Expr::Index(_,i) => ex(i,p),
        Expr::Call(id,aa) => cell_len::evidence(id,aa,p) || (["valtype","hb_isnumeric","hb_isarray","hb_ntos"].iter().any(|b|is_builtin(id,b)) && matches!(aa.first(),Some(Expr::Index(v,_)) if v == p)) || aa.iter().any(|a|ex(a,p)),
        Expr::Seq(aa) | Expr::ArrLit(aa) => aa.iter().any(|a|ex(a,p)),
        Expr::Bin(_,a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => ex(a,p)||ex(b,p),
        Expr::LNot(a) | Expr::Set(_,a) => ex(a,p),
        _ => false,
    }}
    ss.iter().any(|st| match st {
        Stmt::Local(_,_,e) | Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::CallStmt(_,e)|Stmt::Ret(_,Some(e)) => ex(e,p),
        Stmt::Print(_,es,_) => es.iter().any(|a|ex(a,p)),
        Stmt::If(_,c,a,b) => ex(c,p)||aview_array_evidence(a,p)||aview_array_evidence(b,p),
        Stmt::While(_,c,b) => ex(c,p)||aview_array_evidence(b,p),
        Stmt::For(_,_,a,b,c,ss) => ex(a,p)||ex(b,p)||ex(c,p)||aview_array_evidence(ss,p),
        _ => false,
    })
}
fn aview_candidates(funcs: &[Func], base: &[Sig], strict: bool) -> Vec<Vec<bool>> {
    let mut tab = base.to_vec();
    // Greatest fixed point for safety of read-only forwarding, including
    // mutually recursive SCCs. Only body array evidence activates a view
    // below; these provisional bits are not execution flags.
    for s in &mut tab { s.aview.fill(true); }
    loop {
        let old: Vec<Vec<bool>> = tab.iter().map(|s| s.aview.clone()).collect();
        for (fi,f) in funcs.iter().enumerate() {
            for (pi,p) in f.params.iter().enumerate() {
                if cell_len::parameter(&f.name,pi){continue;}
                if old[fi][pi] && !aview_stmts_safe(&f.stmts,p,&tab,strict) { tab[fi].aview[pi] = false; }
            }
        }
        if tab.iter().zip(&old).all(|(s,b)| s.aview == *b) { break; }
    }
    tab.into_iter().map(|s| s.aview).collect()
}

fn dbf_windows_literal_path(s: &str) -> bool {
    let b=s.as_bytes();
    if b.is_empty() || b.len()>259 || b.iter().any(|c| !c.is_ascii() || *c<32 || b"*?\"<>|".contains(c)) {return false;}
    let p=s.replace('/',"\\");
    if p.starts_with('\\') {return false;}
    for (i,c) in b.iter().enumerate() {if *c==b':' && (i!=1 || !b[0].is_ascii_alphabetic() || b.get(2).map_or(true,|x| !b"/\\".contains(x))) {return false;}}
    for part in p.split('\\') {
        if part=="." || part==".." || part.is_empty() {continue;}
        if part.ends_with('.') || part.ends_with(' ') {return false;}
        let base=part.split('.').next().unwrap().trim_end_matches(' ').to_ascii_uppercase();
        if ["CON","PRN","AUX","NUL","CONIN$","CONOUT$","CLOCK$"].contains(&base.as_str()) || (base.len()==4 && (base.starts_with("COM")||base.starts_with("LPT")) && base.as_bytes()[3].is_ascii_digit()) {return false;}
    }
    true
}

// "Has expression-position lowering" - the SINGLE classifier for Round
// argument admission, shared by the type checker (which rejects) and the
// codegen arm (which asserts the same predicate), so the two can never
// drift into bypasses. It mirrors cg_expr_inner: every Expr form that
// reaches Round codegen must have a real lowering arm there, at every
// depth, including Expr::Seq wrappers and nested call argument lists.
// Returns Some(description) when the expression has NO lowering.
// `call_arg` marks a position inside another call's argument list, where
// the by-reference forms @x / @f() DO have lowering (the call emits them).
fn round_lowering_gap(e: &Expr, is_static_arr: &dyn Fn(&str) -> bool, call_arg: bool) -> Option<&'static str> {
    if call_arg {
        match e {
            Expr::ByRef(_) | Expr::FuncRef(_) => return None,
            _ => {}
        }
    }
    match e {
        Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_)
        | Expr::Nil | Expr::Log(_) | Expr::DArrNew | Expr::SelfObj => None,
        Expr::Var(name) => {
            if is_static_arr(name) { Some("a whole static-array argument") } else { None }
        }
        Expr::RefEval(name) => {
            if is_static_arr(name) { Some("a whole static-array argument") } else { None }
        }
        Expr::Inc(name, ..) => {
            if is_static_arr(name) { Some("a ++/-- step over a whole static array") } else { None }
        }
        Expr::Seq(es) => es.iter().find_map(|x| round_lowering_gap(x, is_static_arr, false)),
        Expr::Bin(_, l, r) | Expr::Cmp(_, l, r) | Expr::LAnd(l, r) | Expr::LOr(l, r) => {
            round_lowering_gap(l, is_static_arr, false).or_else(|| round_lowering_gap(r, is_static_arr, false))
        }
        Expr::LNot(x) => round_lowering_gap(x, is_static_arr, false),
        Expr::Set(name, x) => {
            if is_static_arr(name) { Some("an inline assign to a whole static array") }
            else { round_lowering_gap(x, is_static_arr, false) }
        }
        Expr::Index(_, i) => round_lowering_gap(i, is_static_arr, false),
        Expr::Index2(_, a, b) => {
            round_lowering_gap(a, is_static_arr, false).or_else(|| round_lowering_gap(b, is_static_arr, false))
        }
        Expr::Index3(_, a, b, c) => {
            round_lowering_gap(a, is_static_arr, false)
                .or_else(|| round_lowering_gap(b, is_static_arr, false))
                .or_else(|| round_lowering_gap(c, is_static_arr, false))
        }
        Expr::Index4(_, a, b, c, d) => {
            round_lowering_gap(a, is_static_arr, false)
                .or_else(|| round_lowering_gap(b, is_static_arr, false))
                .or_else(|| round_lowering_gap(c, is_static_arr, false))
                .or_else(|| round_lowering_gap(d, is_static_arr, false))
        }
        Expr::IdxCompound(_, i, _, x) => {
            round_lowering_gap(i, is_static_arr, false).or_else(|| round_lowering_gap(x, is_static_arr, false))
        }
        Expr::Call(_, cargs) => cargs.iter().find_map(|a| round_lowering_gap(a, is_static_arr, true)),
        Expr::Send(obj, _, margs) => {
            round_lowering_gap(obj, is_static_arr, false)
                .or_else(|| margs.iter().find_map(|a| round_lowering_gap(a, is_static_arr, true)))
        }
        Expr::BlockLit(_, _, body) => body.iter().find_map(|x| round_lowering_gap(x, is_static_arr, false)),
        Expr::ArrLit(_) => Some("a non-empty array literal argument"),
        Expr::HashLit(_) => Some("a hash literal argument"),
        Expr::SelfGet(_) => Some("a `::name` field read argument"),
        Expr::ByRef(_) | Expr::FuncRef(_) => Some("a by-reference argument form"),
    }
}

// val_quiet_arg: an argument form that can neither raise nor free
// anything when evaluated and DISCARDED - literals (NIL included:
// discarding a bare NIL never raises), bare variable reads of
// concrete static type, and aggregates of those. Anything else
// (calls, sends, arithmetic, assignments, index compound forms, ...)
// may raise, which matters while an owned string temporary of an
// earlier argument is still live (no unwind cleanup in this
// increment).
fn val_quiet_arg(e: &Expr, env: &[Local]) -> bool {
    match e {
        Expr::Str(_) | Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Log(_) | Expr::Nil => true,
        // A variable read cannot raise, but a DYNAMIC variable is not
        // quiet: the checker already rejects non-NIL Dyn/NumLocal
        // arguments, and a Dyn slot can hold a value whose discard
        // path (or later coercion) raises.
        Expr::Var(_) => val_operand_concrete(e, env),
        // Aggregate DISCARD evaluates each element without coercing
        // it, so elements need only be quiet - but an element that is
        // itself a coercion (e.g. {"x" + NIL}) must pass the operand
        // rule, which is what the recursive quiet check enforces.
        Expr::ArrLit(es) => es.iter().all(|x| val_quiet_arg(x, env)),
        Expr::HashLit(kvs) => kvs.iter().all(|(k, v)| val_quiet_arg(k, env) && val_quiet_arg(v, env)),
        // chr() is total ONCE ITS ARGUMENT IS AN INTEGER: every
        // integer maps to a one-byte string and the helper has no
        // error path. Its operands are coercions, so they must be
        // coercion-safe: chr(NIL + 1) is statically I64 yet the
        // NIL -> i64 conversion raises before chr runs.
        Expr::Call(id, xs) if is_builtin(id, "chr") => xs.iter().all(|x| val_operand_concrete(x, env)),
        // `+` is total over string and numeric operands (type errors
        // are static), so its evaluation cannot raise PROVIDED both
        // operands coerce without raising.
        Expr::Bin('+', a, b) => val_operand_concrete(a, env) && val_operand_concrete(b, env),
        _ => false,
    }
}

// val_operand_concrete: a value whose coercion (as a `+` or chr()
// operand) cannot raise at runtime - a string or numeric literal, or
// a variable/expression of concrete static type built only from such
// operands. NIL is Dyn-typed: excluded even where the static result
// type is concrete ("x" + NIL throws the string-argument error;
// NIL + 1 is I64 yet its NIL -> i64 conversion raises). Logical
// literals are excluded as coercion operands (their use with `+` is a
// static type error anyway), and aggregates are never coercion
// operands.
fn val_operand_concrete(e: &Expr, env: &[Local]) -> bool {
    match e {
        Expr::Str(_) | Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) => true,
        Expr::Var(v) => env.iter().any(|l| l.name == *v && !matches!(l.ty, Ty::Dyn | Ty::NumLocal)),
        Expr::Bin('+', a, b) => val_operand_concrete(a, env) && val_operand_concrete(b, env),
        Expr::Call(id, xs) if is_builtin(id, "chr") => xs.iter().all(|x| val_operand_concrete(x, env)),
        _ => false,
    }
}

// arg_consumes_var: does evaluating `e` move, free or rebind the string
// variable `nm`? True when `nm` is passed by value to a call (the callee
// consumes the caller's slot), assigned, ++/--'d, or borrowed by
// reference. Block bodies are NOT scanned: a block is created, not run,
// at argument evaluation time.
fn arg_consumes_var(nm: &str, e: &Expr) -> bool {
    match e {
        Expr::Set(v, x) => v == nm || arg_consumes_var(nm, x),
        Expr::Inc(v, _, _) => v == nm,
        Expr::ByRef(v) => v == nm,
        Expr::Call(_, xs) => xs.iter().any(|a| matches!(a, Expr::Var(v) if v == nm) || arg_consumes_var(nm, a)),
        Expr::Send(o, _, xs) => arg_consumes_var(nm, o) || xs.iter().any(|a| matches!(a, Expr::Var(v) if v == nm) || arg_consumes_var(nm, a)),
        Expr::Seq(es) | Expr::ArrLit(es) => es.iter().any(|x| arg_consumes_var(nm, x)),
        Expr::HashLit(kvs) => kvs.iter().any(|(k, v)| arg_consumes_var(nm, k) || arg_consumes_var(nm, v)),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => arg_consumes_var(nm, a) || arg_consumes_var(nm, b),
        Expr::LNot(a) => arg_consumes_var(nm, a),
        Expr::Index(v, i) => v == nm || arg_consumes_var(nm, i),
        Expr::Index2(v, a, b) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b),
        Expr::Index3(v, a, b, c) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b) || arg_consumes_var(nm, c),
        Expr::Index4(v, a, b, c, d) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b) || arg_consumes_var(nm, c) || arg_consumes_var(nm, d),
        Expr::IdxCompound(v, i, _, x) => v == nm || arg_consumes_var(nm, i) || arg_consumes_var(nm, x),
        _ => false,
    }
}

// val_lowering_gap: the shared lowering classifier with one difference -
// array and hash literals are admitted ELEMENT-WISE: Val({}) and Val({1})
// are the oracle's catchable runtime "Argument error" (C_0310/C_0311), so
// the literal itself needs no expression lowering, but every element does.
fn val_lowering_gap(e: &Expr, is_static_arr: &dyn Fn(&str) -> bool) -> Option<&'static str> {
    match e {
        Expr::ArrLit(es) => es.iter().find_map(|x| val_lowering_gap(x, is_static_arr)),
        Expr::HashLit(kvs) => kvs.iter().find_map(|(k, v)| val_lowering_gap(k, is_static_arr).or_else(|| val_lowering_gap(v, is_static_arr))),
        _ => round_lowering_gap(e, is_static_arr, false),
    }
}

// Root receiver of a send chain: `(@x)` in `(@x):a` and in `(@x):a:b`
// (S8; Harbour fails the whole chain at the first send, oracle f5).
fn refeval_root(e: &Expr) -> Option<String> {
    let mut c = e;
    loop {
        match c {
            Expr::RefEval(id) => return Some(id.clone()),
            Expr::Send(r, _, _) => c = r.as_ref(),
            _ => return None,
        }
    }
}

// `o:&name(args)` for a receiver of a declared class: a chain of the class's methods (own and inherited)
// whose parameter count equals the argument count, each guarded by a case-insensitive name compare and
// calling the ordinary static send. No candidate matches (unknown name, other arity, DATA, hidden member):
// a loud runtime stop (Harbour raises a catchable error 1004 there: declared false stop).
fn dyn_name_pure(e: &Expr) -> bool {
    match e {
        Expr::Var(_) | Expr::Str(_) => true,
        Expr::Bin('+', a, b) => dyn_name_pure(a) && dyn_name_pure(b),
        _ => false,
    }
}
fn lower_dyn_send(recv: &Expr, name: &str, args: &[Expr], ci: u32, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Expr, String> {
    let (nm, rest) = match args.split_first() { Some(x) => x, None => return Err(format!("line {}: malformed dynamic send", n)) };
    let _ = name;
    if !DYN_SEND_LINUX.with(|v| v.get()) {
        return Err(format!("line {}: `obj:&name(...)` dynamic send is only supported on the Linux target in this increment (its not-found stop is a Linux runtime stop); Windows, Mach-O and LLVM reject it at compile time", n));
    }
    if !dyn_name_pure(nm) {
        return Err(format!("line {}: the message name of `obj:&(expr)` must be a variable, a string literal or a concatenation of those in this increment (the name is compared once per candidate method)", n));
    }
    if type_expr(nm, env, sigs, n)? != Ty::Str && !matches!(type_expr(nm, env, sigs, n)?, Ty::StrOwn) {
        return Err(format!("line {}: the message name of `obj:&name` must be a string (Harbour: runtime error on a non-string name)", n));
    }
    let slots: Vec<(String, String)> = CLASSES.with(|c| c.borrow()[ci as usize].slots.clone());
    let mut cands: Vec<(String, Expr)> = Vec::new();
    let mut first_err: Option<String> = None;
    for (lname, fname) in slots {
        if lname.starts_with('@') || lname.starts_with('_') || cands.iter().any(|(l, _)| *l == lname) { continue; }
        let np = match sigs.iter().find(|s| s.name == fname) { Some(s) => s.params.len(), None => continue };
        if np != rest.len() + 1 { continue; }
        if scope_check(ci, &lname, false, n).is_err() { continue; }
        if CLASSES.with(|c| c.borrow()[ci as usize].ctor.as_deref() == Some(fname.as_str())) { continue; } // constructor: returns the instance, outside this increment
        let call = Expr::Send(Box::new(recv.clone()), lname.clone(), rest.to_vec());
        // A method whose static parameter types do not accept these arguments is left out of the chain: reaching it
        // at run time is the loud "not resolved" stop (Harbour would run it: declared false stop).
        match type_expr(&call, env, sigs, n) { Ok(_) => cands.push((lname, call)), Err(e) => { if first_err.is_none() { first_err = Some(e); } } }
    }
    if cands.is_empty() && first_err.is_some() { return Err(first_err.unwrap()); }
    if cands.is_empty() {
        return Err(format!("line {}: class `{}` has no method taking {} argument(s) for `obj:&name(...)` (Harbour: runtime error 1004 Message not found; loud rejection here)", n, class_name(ci), rest.len()));
    }
    // A name known at compile time (string literal or concatenation of literals) selects its method statically
    // (one branch: the expression takes that method's type; an unknown name or arity stays a loud stop).
    fn const_name(e: &Expr) -> Option<String> {
        match e { Expr::Str(s) => Some(s.to_lowercase()), Expr::Bin('+', a, b) => Some(const_name(a)? + &const_name(b)?), _ => None }
    }
    if let Some(cn) = const_name(nm) { cands.retain(|(l, _)| *l == cn); }
    if cands.is_empty() {
        return Err(format!("line {}: class `{}` has no method `{}` taking {} argument(s) for `obj:&name(...)` (Harbour: runtime error 1004 Message not found; loud rejection here)", n, class_name(ci), const_name(nm).unwrap_or_default(), rest.len()));
    }
    let mut parts = vec![nm.clone()];
    for (lname, call) in cands { parts.push(Expr::Str(lname)); parts.push(call); }
    Ok(Expr::Call("@dynchain".to_string(), parts))
}
fn type_expr(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    type_expr_dispatch::type_expr_dispatch(e, env, sigs, n)
}

// Free VARIABLE names used inside an expression (callees are not variables).
// The codeblock body check (Expr::BlockLit arm), extracted so the IN_BLOCK
// guard restores on every path. A direct codeblock in AScan resolves its
// remaining free names as captures in the enclosing scope (read-only:
// assignment through a capture is a named rejection); everywhere else the
// no-capture rule stays.
fn check_block_body(id: usize, params: &[String], body: &[Expr], env: &[Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    let r = check_block_body_inner(id, params, body, env, sigs, n);
    if r.is_err() && CAPTURE_MODE.get().is_none() && EVAL_HINT.with(|m| m.borrow().0.contains_key(&id)) {
        // A string parameter whose body does not type keeps the historical
        // integer-argument rejection (manifest t163).
        return Err(format!("line {}: codeblock arguments must be integers in this increment (the block body does not accept a string parameter here: {})", n, r.unwrap_err().trim_start_matches("error: ")));
    }
    r
}
fn check_block_body_inner(id: usize, params: &[String], body: &[Expr], env: &[Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    check_block_body_inner_dispatch::check_block_body_inner_dispatch(id, params, body, env, sigs, n)
}

fn ty_name(t: Ty) -> &'static str {
    match t {
        Ty::NumLocal => "a runtime I64/F64 LOCAL",
        Ty::F64 => "a float",
        Ty::I64 => "an integer",
        Ty::RefI64 => "a by-reference integer",
        Ty::RefDyn => "a persistent tagged slot",
        Ty::AView => "an array view",
        Ty::RefStrOwn => "a by-reference string",
        Ty::Str => "a string",
        Ty::Bool => "a boolean",
        Ty::Date => "a date",
        Ty::DArr3 => "an array of arrays of arrays",
        Ty::DArr4 => "an array of arrays of arrays of arrays",
        Ty::DArrS => "an array of strings",
        Ty::StrOwn => "a string",
        Ty::DArrU => "a dynamic array",
        Ty::DArr2 => "an array of arrays",
        Ty::Arr(_) => "an array",
        Ty::Block(..) => "a codeblock",
        Ty::DArr => "a dynamic array",
        Ty::DArrDyn => "a dynamic array",
        Ty::DArrRef => "a borrowed array",
        Ty::DArrRef2 => "a borrowed array",
        Ty::Dyn => "a dynamic value",
        Ty::Hash => "a hash",
        Ty::Obj(_) => "an object",
    }
}

fn free_vars(e: &Expr, out: &mut Vec<String>) {
    match e {
        Expr::Seq(es) => { for e in es { free_vars(e, out); } }
        Expr::Var(id) | Expr::Inc(id, _, _) => { if !out.iter().any(|x| x == id) { out.push(id.clone()); } }
        Expr::Set(id, r) => { if !out.iter().any(|x| x == id) { out.push(id.clone()); } free_vars(r, out); }
        Expr::SelfObj | Expr::SelfGet(_) => {}
        Expr::Send(o, _, args) => { free_vars(o, out); for a in args { free_vars(a, out); } }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { free_vars(a, out); free_vars(b, out); }
        Expr::LNot(a) => free_vars(a, out),
        Expr::Call(_, args) => { for a in args { free_vars(a, out); } }
        Expr::ArrLit(es) => { for e in es { free_vars(e, out); } }
        Expr::Index(_, ie) => free_vars(ie, out),
        Expr::IdxCompound(_, ie, _, re) => { free_vars(ie, out); free_vars(re, out); }
        Expr::Index2(_, ie, ie2) => { free_vars(ie, out); free_vars(ie2, out); }
        Expr::Index3(_, ie, ie2, ie3) => { free_vars(ie, out); free_vars(ie2, out); free_vars(ie3, out); }
        Expr::Index4(_, ie, ie2, ie3, ie4) => { free_vars(ie, out); free_vars(ie2, out); free_vars(ie3, out); free_vars(ie4, out); }
        Expr::HashLit(ps) => { for (k, v) in ps { free_vars(k, out); free_vars(v, out); } }
        Expr::BlockLit(_, _, _) => {} // nested blocks: rejected by the integer-body rule
        _ => {}
    }
}

// Recursive statement checker: types + ownership/move tracking, including
// branch joining for `if`. Rust-like rule: a value moved on ANY reachable
// path counts as moved at the join (union of moved flags); a local declared
// inside a branch is scoped to that branch (sibling branches may reuse a
// name). This pass is OURS; nothing is delegated to another compiler.
// Returns whether the block can fall through to its end (false when every
// path exits via return / exit / loop). `loop_pre` is Some(moved flags of
// the outer env captured before the innermost `while`) inside a loop body;
// `exits` collects the outer-env moved flags at each `exit` of that loop.
// Does this statement list contain a `return <expr>` anywhere (nested
// blocks included)? Used to keep main value-free: main's own `return nil`
// returns NIL like any function (probe n1c) but must not yield a value.
fn has_value_return(stmts: &[Stmt]) -> bool {
    stmts.iter().any(|s| match s {
        Stmt::Ret(_, Some(_)) => true,
        Stmt::If(_, _, t, e) => has_value_return(t) || has_value_return(e),
        Stmt::While(_, _, b) => has_value_return(b),
        Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => has_value_return(b),
        _ => false,
    })
}

// Pre-scan: which locals can ever hold a Dyn (NIL-capable) value? Seeds:
// a NIL literal, a dynamic-array element read, or a call to a Dyn-returning
// function on the RHS of any local/assign; propagation through plain Var
// copies to a fixpoint (probe n2: a variable is re-tagged live, so the
// width must be known before the frame is laid out). Params pinned Dyn by
// the pin pass seed the set too. Only I64 declarations widen; strings,
// arrays and codeblocks never change type.
fn prescan_dyn(f: &Func, sigs: &[Sig], ptys: &[Ty]) -> std::collections::HashSet<String> {
    prescan_dyn_dispatch::prescan_dyn_dispatch(f, sigs, ptys)
}

// Does this arithmetic operand contain a DBF field read (directly or
// nested inside further arithmetic)?
fn has_dbf_read(e: &Expr) -> bool {
    match e {
        Expr::Call(id, _) => matches!(id.as_str(), "dbffieldref" | "fieldget"),
        Expr::Bin(_, a, b) => has_dbf_read(a) || has_dbf_read(b),
        _ => false,
    }
}

// Return-type unification: numeric/NIL returns share Dyn ({tag,payload}).
// Ordinary Linux also supports mixed string/logical with Dyn; other
// profiles retain an explicit limit until their caller ABI is verified.
// Only a newly admitted mixed return is limited. Existing numeric CATCH
// returns keep their recorded behavior; repairing their FINALLY unwind is separate.
fn catch_finally_return(stmts: &[Stmt]) -> Option<usize> {
    let mut found=None;
    visit_stmts_ref(stmts,&mut |st| {
        if let Stmt::Try(_,_,Some((_,body)),Some(_))=st {
            visit_stmts_ref(body,&mut |s| {if let Stmt::Ret(n,_)=s {if found.is_none(){found=Some(*n);}}},&mut |_|{});
        }
    },&mut |_|{});
    found
}

fn unify_ret(ret: Option<Ty>, t: Ty, n: usize, mixed_finally_line: Option<usize>) -> Result<Ty, String> {
    if method_results::active() && CUR_METHOD_CLASS.with(|v|v.get()>=0) {
        let scalar=|t|matches!(t,Ty::I64|Ty::Bool|Ty::Date|Ty::Str|Ty::StrOwn|Ty::F64|Ty::Dyn|Ty::Obj(_));
        if let Some(p)=ret {if p!=t&&scalar(p)&&scalar(t){if let Some(line)=mixed_finally_line{return Err(format!("line {}: B1 mixed return in CATCH with FINALLY is outside scope",line));}return Ok(Ty::Dyn);}}
    }
    match (ret, t) {
        (None, t) => Ok(t),
        (Some(p), t) if p == t => Ok(t),
        (Some(Ty::I64|Ty::F64), Ty::Dyn) | (Some(Ty::Dyn), Ty::I64|Ty::F64) => Ok(Ty::Dyn),
        (Some(Ty::Str|Ty::StrOwn|Ty::Bool),Ty::Dyn) | (Some(Ty::Dyn),Ty::Str|Ty::StrOwn|Ty::Bool) => {
            if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: mixed string/logical Dyn returns require ordinary Linux without threads or PRIVATE/PUBLIC/macro context",n));}
            if let Some(line)=mixed_finally_line {return Err(format!("line {}: mixed string/logical Dyn return from CATCH with FINALLY is not in this increment (pending FINALLY return unwind)",line));}
            Ok(Ty::Dyn)
        },
        // A rodata string and an owned string unify to owned (the caller
        // always owns the result; a rodata return point emits a copy).
        (Some(Ty::Str), Ty::StrOwn) | (Some(Ty::StrOwn), Ty::Str) => Ok(Ty::StrOwn),
        (Some(p), _) => Err(format!("line {}: return type mismatch (this function already returns {:?} elsewhere; all returns must agree)", n, p)),
    }
}

// The FOR EACH collection is BORROWED for the whole loop: any body
// statement that reassigns it, sets its elements, moves it (checked via
// the moved flag) or grows it through the mutating builtins would
// invalidate the borrowed (pointer, count) pair - a reallocation leaves
// it dangling. This increment rejects all of them (registered
// limitation; Harbour's own docs advise against mutating while
// iterating).
fn foreach_coll_untouched(stmts: &[Stmt], name: &str) -> bool {
    fn expr_ok(e: &Expr, name: &str) -> bool {
        match e {
            Expr::Seq(es) => es.iter().all(|e| expr_ok(e, name)),
            Expr::Set(v, r) => *v != name && expr_ok(r, name),
            Expr::Call(id, args) => {
                if (["aadd","asize","hb_hsetdef","hb_hset","hb_hdel","hb_hclear","hb_hfill","hb_hmerge","hb_hcopy","hb_hsetcasematch","hb_hdelat"].iter().any(|b|is_builtin(id,b)))
                    && matches!(args.first(), Some(Expr::Var(v)) if v == name)
                {
                    return false;
                }
                // Passing a[i] of the loop's root to a user function hands
                // the callee a borrow it may grow through: the current
                // element's Dyn view could dangle. Rejected like the
                // direct mutations above (safe named rejection).
                if !is_builtin(id, "len") && !is_builtin(id, "valtype")
                    && args.iter().any(|a| matches!(a, Expr::Index(r, _) | Expr::Index2(r, _, _) | Expr::Index3(r, _, _, _) | Expr::Index4(r, ..) if r == name))
                {
                    return false;
                }
                args.iter().all(|a| expr_ok(a, name))
            }
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => expr_ok(a, name) && expr_ok(b, name),
            Expr::LNot(e)=>expr_ok(e,name),
            Expr::ByRef(v)=>v!=name,
            Expr::BlockLit(..) if expr_mentions(e,name)=>false,
            Expr::Send(r,_,args)=>expr_ok(r,name)&&args.iter().all(|a|expr_ok(a,name)),
            Expr::IdxCompound(id, ie, _, re) => id != name && expr_ok(ie, name) && expr_ok(re, name),
            _ => true,
        }
    }
    stmts.iter().all(|s| match s {
        Stmt::Assign(_, id, e) => id != name && expr_ok(e, name),
        Stmt::ArrSet(_, id, ie, e) | Stmt::ArrSet2(_, id, ie, e, _) | Stmt::ArrSet3(_, id, ie, e, _, _) | Stmt::ArrSet4(_, id, ie, e, ..) => id != name && expr_ok(ie, name) && expr_ok(e, name),
        Stmt::AAdd(_, id, _) | Stmt::ASize(_, id, _) | Stmt::AAddSub(_, id, _, _) | Stmt::ASizeSub(_, id, _, _) | Stmt::AAddSub2(_, id, _, _, _) | Stmt::ASizeSub2(_, id, _, _, _) | Stmt::AAddSub3(_, id, ..) | Stmt::ASizeSub3(_, id, ..) => id != name,
        Stmt::AIns(_, id, _) | Stmt::ADel(_, id, _) | Stmt::AFill(_, id, ..) => id != name,
        Stmt::HClear(_,id)|Stmt::HDel(_,id,_)|Stmt::HDelAt(_,id,_)|Stmt::HFill(_,id,_)|Stmt::HSet(_,id,_,_)|Stmt::HSetCaseMatch(_,id,_)=>id!=name,
        Stmt::HMerge(_,a,b)|Stmt::HCopy(_,a,b,_,_)=>a!=name&&b!=name,
        Stmt::SendStmt(_, e) => expr_ok(e, name),
        Stmt::If(_, c, a, b) => expr_ok(c, name) && foreach_coll_untouched(a, name) && foreach_coll_untouched(b, name),
        Stmt::While(_, c, b) => expr_ok(c, name) && foreach_coll_untouched(b, name),
        Stmt::For(_, _, a, b, c, body) => expr_ok(a, name) && expr_ok(b, name) && expr_ok(c,name) && foreach_coll_untouched(body, name),
        Stmt::ForEach(_, _, c, body, _) => expr_ok(c, name) && foreach_coll_untouched(body, name),
        Stmt::ForEachMulti(_, _, cs, body, _) => cs.iter().all(|c| expr_ok(c, name)) && foreach_coll_untouched(body, name),
        Stmt::Print(_, items, _) => items.iter().all(|i| expr_ok(i, name)),
        Stmt::Ret(_, Some(e)) => expr_ok(e, name),
        Stmt::CallStmt(_, e) => expr_ok(e, name),
        Stmt::Switch(_, sel, arms, otherwise) => {
            expr_ok(sel, name)
                && arms.iter().all(|(_, _, b)| foreach_coll_untouched(b, name))
                && otherwise.as_ref().map_or(true, |(_, b)| foreach_coll_untouched(b, name))
        }
        _ => true,
    })
}

// The FOR EACH loop variable is a Dyn view of the CURRENT ELEMENT: a
// tag-2 payload is a pointer INTO the borrowed collection, owned by it.
// That pointer must not escape the body: returning it (the collection is
// freed at the epilogue), copying it to another local (survives the
// iteration), passing it to a function or storing it into a collection
// would all leave a dangling or doubly-owned pointer. Dyn owns nothing
// anywhere in this PoC, so nobody ever copies or frees such a payload -
// this increment allows the variable only in reads that consume it
// immediately: print items, comparisons, arithmetic. Everything else is
// a named compile error (registered limitation).
// Validator for the borrowed-ARRAY `for each` loop variable
// (hk118/hk119): x may be indexed and read (x[j]), written through
// (x[j] := v), and measured (len(x), ValType(x)); it may not be
// assigned, returned, passed to a function, grown or shrunk.
fn foreach_barr_lv_ok(stmts: &[Stmt], name: &str) -> bool {
    fn mentions(e: &Expr, name: &str) -> bool {
        match e {
            Expr::Seq(es) => es.iter().any(|e| mentions(e, name)),
            Expr::Set(v, r) => *v == name || mentions(r, name),
            Expr::Var(v) => v == name,
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => mentions(a, name) || mentions(b, name),
            Expr::Call(_, args) => args.iter().any(|a| mentions(a, name)),
            Expr::Index(id, i) | Expr::Index2(id, i, _) | Expr::Index3(id, i, _, _) | Expr::Index4(id, i, ..) => id == name || mentions(i, name),
            Expr::IdxCompound(id, i, _, r) => id == name || mentions(i, name) || mentions(r, name),
            _ => false,
        }
    }
    // A print item may READ the borrowed array: an element read x[j],
    // len(x) or ValType(x) - never the whole array and never x as a
    // call argument.
    fn print_ok(e: &Expr, name: &str) -> bool {
        match e {
            Expr::Index(id, ie) if id == name => !mentions(ie, name),
            Expr::Call(f, args)
                if (is_builtin(f, "valtype") || is_builtin(f, "len"))
                    && args.len() == 1
                    && matches!(&args[0], Expr::Var(v) if v == name) =>
            {
                true
            }
            _ => !mentions(e, name),
        }
    }
    stmts.iter().all(|s| match s {
        Stmt::Print(_, items, _) => items.iter().all(|i| print_ok(i, name)),
        Stmt::Assign(_, _, e) | Stmt::Ret(_, Some(e)) => !mentions(e, name),
        Stmt::CallStmt(_, e) => !mentions(e, name),
        Stmt::ArrSet(_, _, ie, e) => !mentions(ie, name) && !mentions(e, name),
        Stmt::ArrSet2(_, _, i1, i2, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(e, name),
        Stmt::ArrSet3(_, _, i1, i2, i3, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(e, name),
        Stmt::ArrSet4(_, _, i1, i2, i3, i4, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(i4, name) && !mentions(e, name),
        Stmt::AAdd(_, id, e) | Stmt::ASize(_, id, e) | Stmt::AIns(_, id, e) | Stmt::ADel(_, id, e) => id != name && !mentions(e, name),
        Stmt::AFill(_, id, e, se, ce) => id != name && !mentions(e, name) && se.as_ref().map_or(true, |x| !mentions(x, name)) && ce.as_ref().map_or(true, |x| !mentions(x, name)),
        Stmt::AAddSub(_, id, i, e) | Stmt::ASizeSub(_, id, i, e) => id != name && !mentions(i, name) && !mentions(e, name),
        Stmt::AAddSub2(_, id, i, j, e) | Stmt::ASizeSub2(_, id, i, j, e) => id != name && !mentions(i, name) && !mentions(j, name) && !mentions(e, name),
        Stmt::AAddSub3(_, id, i, j, k, e) | Stmt::ASizeSub3(_, id, i, j, k, e) => id != name && !mentions(i, name) && !mentions(j, name) && !mentions(k, name) && !mentions(e, name),
        Stmt::Local(_, _, e) | Stmt::Static(_, _, e) => !mentions(e, name),
        Stmt::If(_, _, a, b) => foreach_barr_lv_ok(a, name) && foreach_barr_lv_ok(b, name),
        Stmt::While(_, _, b) => foreach_barr_lv_ok(b, name),
        Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => foreach_barr_lv_ok(b, name),
        _ => true,
    })
}

// A string iterator borrows one BYTE at a time. This first route accepts
// only immediate observations, never a stored/returned/captured character,
// user calls, mutation or nested iteration. Unknown forms fail closed even
// when dead. The collection is a variable, so no new temporary owner exists.
fn string_iterator_observer(f: &Func, p: &str) -> bool {
    let mut seen = false;
    f.params.len() == 1 && f.stmts.iter().all(|s| match s {
        Stmt::Local(_, id, Expr::Nil) => id != p,
        Stmt::ForEach(_, lv, Expr::Var(c), body, _) if c == p && lv != p => {
            seen = true;
            foreach_string_asc_evidence(body, lv) && foreach_string_body_safe(body, lv)
        },
        Stmt::Ret(_, None) | Stmt::Ret(_, Some(Expr::Nil)) => true,
        _ => false,
    }) && seen
}

fn foreach_string_asc_evidence(stmts: &[Stmt], lv: &str) -> bool {
    fn ex(e: &Expr, lv: &str) -> bool {
        match e {
            Expr::Call(id, args) => (is_builtin(id, "asc")
                && matches!(args.as_slice(), [Expr::Var(v)] if v == lv))
                || args.iter().any(|e| ex(e, lv)),
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b)
                | Expr::LAnd(a, b) | Expr::LOr(a, b) => ex(a, lv) || ex(b, lv),
            Expr::LNot(e) => ex(e, lv),
            _ => false,
        }
    }
    stmts.iter().any(|s| match s {
        Stmt::Print(_, es, _) => es.iter().any(|e| ex(e, lv)),
        Stmt::If(_, c, a, b) => ex(c, lv) || foreach_string_asc_evidence(a, lv)
            || foreach_string_asc_evidence(b, lv),
        _ => false,
    })
}

// STRARR-2 only takes over bodies the old rule rejected: those with at
// least one assignment statement (every other safe body keeps the Dyn path).
fn foreach_strarr_has_assign(stmts: &[Stmt]) -> bool {
    stmts.iter().any(|s| match s {
        Stmt::Assign(..) => true,
        Stmt::If(_, _, a, b) => foreach_strarr_has_assign(a) || foreach_strarr_has_assign(b),
        _ => false,
    })
}
fn foreach_string_body_safe(stmts: &[Stmt], lv: &str) -> bool { foreach_string_body_safe_m(stmts, lv, false) }
// STRARR-3: `asg` also admits `x := <scalar expression>` where the loop
// variable appears only as the direct argument of Len/Asc/ValType/Empty.
fn foreach_string_body_safe_m(stmts: &[Stmt], lv: &str, asg: bool) -> bool {
    fn int_only(e: &Expr, lv: &str) -> bool {
        match e {
            Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Nil | Expr::Log(_) => true,
            Expr::Var(v) => v != lv,
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => int_only(a, lv) && int_only(b, lv),
            Expr::LNot(e) => int_only(e, lv),
            // h[ c ]: the borrowed string as a hash key (the checker types
            // the lookup; a non-hash root is rejected there).
            Expr::Index(_, ix) => matches!(ix.as_ref(), Expr::Var(v) if v == lv) || int_only(ix, lv),
            Expr::Call(id, args) if ["len", "asc", "valtype", "empty"].iter().any(|n| is_builtin(id, n)) =>
                args.iter().all(|a| matches!(a, Expr::Var(v) if v == lv) || int_only(a, lv)),
            _ => false,
        }
    }
    fn read(e: &Expr, lv: &str) -> bool {
        match e {
            Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_)
                | Expr::Var(_) | Expr::Nil | Expr::Log(_) => true,
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b)
                | Expr::LAnd(a, b) | Expr::LOr(a, b) => read(a, lv) && read(b, lv),
            Expr::LNot(e) => read(e, lv),
            Expr::Index(_, ix) => read(ix, lv),
            // Getter spelling alone never proves a user method is pure.
            Expr::Send(recv,name,args) if args.is_empty()
                && matches!(recv.as_ref(),Expr::Var(id) if id==lv || ENUM_INDEX_CHECK.with(|v|v.borrow().contains(id)))
                && ["__enumindex","__enumisfirst","__enumislast"].iter().any(|n|name.eq_ignore_ascii_case(n)) => true,
            Expr::Call(id, args) if ["asc", "len", "valtype", "empty", "chr",
                "hb_ntos", "str", "trim", "ltrim", "rtrim", "alltrim", "iif"]
                .iter().any(|n| is_builtin(id, n)) => args.iter().all(|e|read(e, lv)),
            _ => false,
        }
    }
    stmts.iter().all(|s| match s {
        Stmt::Print(_, es, _) => es.iter().all(|e|read(e, lv)),
        Stmt::If(_, c, a, b) => read(c, lv) && foreach_string_body_safe_m(a, lv, asg)
            && foreach_string_body_safe_m(b, lv, asg),
        Stmt::Assign(_, id, e) if asg => id != lv && int_only(e, lv),
        Stmt::Exit(_) | Stmt::Loop(_) | Stmt::Ret(_, None) => true,
        _ => false,
    })
}

// A STATIC-ARRAY `for each` variable materializes a plain i64 copy
// (tag-0 pair) every iteration: reads are ordinary values. The only
// forbidden forms are stores THROUGH the variable name (assignment
// targets; reads anywhere are fine - a copy cannot alias the collection).
fn foreach_lv_int_ok(stmts: &[Stmt], name: &str) -> bool {
    fn targets(e: &Expr, name: &str) -> bool {
        match e {
            Expr::Set(v, _) => v == name,
            Expr::Inc(v, _, _) => v == name,
            Expr::IdxCompound(v, _, _, _) => v == name,
            Expr::Seq(es) => es.iter().any(|e| targets(e, name)),
            _ => false,
        }
    }
    stmts.iter().all(|s| match s {
        Stmt::Assign(_, id, _) | Stmt::Local(_, id, _) | Stmt::Static(_, id, _) => id != name,
        Stmt::ArrSet(_, id, _, _) | Stmt::AAdd(_, id, _) | Stmt::ASize(_, id, _) => id != name,
        Stmt::AIns(_, id, _) | Stmt::ADel(_, id, _) => id != name,
        Stmt::AAddSub(_, id, _, _) | Stmt::ASizeSub(_, id, _, _) => id != name,
        Stmt::AAddSub2(_, id, _, _, _) | Stmt::ASizeSub2(_, id, _, _, _) => id != name,
        Stmt::AAddSub3(_, id, _, _, _, _) | Stmt::ASizeSub3(_, id, _, _, _, _) => id != name,
        Stmt::If(_, c, a, b) => !targets(c, name) && foreach_lv_int_ok(a, name) && foreach_lv_int_ok(b, name),
        Stmt::While(_, c, b) => !targets(c, name) && foreach_lv_int_ok(b, name),
        Stmt::For(_, lv, a, bnd, c, b) => lv != name && !targets(a, name) && !targets(bnd, name) && !targets(c,name) && foreach_lv_int_ok(b, name),
        Stmt::ForEach(_, lv, _, b, _) => lv != name && foreach_lv_int_ok(b, name),
        Stmt::ForEachMulti(_, vs, _, b, _) => vs.iter().all(|lv| lv != name) && foreach_lv_int_ok(b, name),
        Stmt::Print(_, es, _) => es.iter().all(|e| !targets(e, name)),
        Stmt::Ret(_, Some(e)) => !targets(e, name),
        Stmt::CallStmt(_, e) => !targets(e, name),
        _ => true,
    })
}

// Lexically active Dyn iterators only. Never infer an enum proxy from ro:
// captured block values can also be readonly and have no hidden loop slot.
thread_local! {
    static ENUM_KEY_CHECK: std::cell::RefCell<Vec<(String,bool)>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_VALUE_CHECK: std::cell::RefCell<Vec<(String,bool,bool,u8)>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_KEY_EMIT: std::cell::RefCell<Vec<(String,usize,usize,bool)>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_INDEX_CHECK: std::cell::RefCell<Vec<String>> = const { std::cell::RefCell::new(Vec::new()) };
    // Iterator index plus static length or dynamic saved-length slot.
    static ENUM_END_EMIT: std::cell::RefCell<Vec<(String,usize,bool,usize)>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_INDEX_EMIT: std::cell::RefCell<Vec<(String,usize)>> = const { std::cell::RefCell::new(Vec::new()) };
    // Object FOR EACH (S12a; own probes fe1-fe5): the loop variable of an
    // object enumeration. CHECK gates the pseudo-method checker arms,
    // EMIT carries the hidden 0-based index slot for codegen.
    static ENUM_OBJ_CHECK: std::cell::RefCell<Vec<String>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_OBJ_DEF: std::cell::RefCell<Vec<String>> = const { std::cell::RefCell::new(Vec::new()) };
    // Names of the CURRENT function's `@`-received Dyn parameters whose
    // pointee is an ordinary frame slot (the object FOR EACH protocol's
    // loop variable; own probes fe1-fe5) - writes go through the pointer
    // with frame-slot free/store semantics, not cg_persistent_store.
    static ENUM_OBJ_TRY: std::cell::Cell<usize> = const { std::cell::Cell::new(0) };
    static ENUM_SYNTH_SEND: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static FE_FRAME_REFDYN: std::cell::RefCell<Vec<String>> = const { std::cell::RefCell::new(Vec::new()) };
    static ENUM_OBJ_EMIT: std::cell::RefCell<Vec<(String,usize,usize,bool,String,i64,bool)>> = const { std::cell::RefCell::new(Vec::new()) };
    static FEDATAWB_USED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    // S13: a value-enumerator `__enumbase()` passed checking somewhere in
    // this compile. Set in the checker (all checking precedes codegen), so
    // every cg arm and the runtime print blob emit their tag-18/19 dispatch
    // conditionally: programs that never use the feature keep
    // byte-identical asm.
    // S13 NOTE: tags 18/19 only ever reach ValType/Len(x:__enumbase()) now
    // (holders are rejected). The gated index-read/ArrSet/Len-Dyn/print arms
    // keyed on this flag are UNREACHABLE today; they are kept, still gated,
    // as groundwork for the slot-based holder slice (asm gate: 0 diffs).
    static ENUM_ARRBASE_USED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    static ENUM_VALUE_EMIT: std::cell::RefCell<Vec<(String,usize,usize,u8)>> = const { std::cell::RefCell::new(Vec::new()) };
}
fn arith_operand(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Bin('+' | '-' | '*', a, b) => {
            let side = |x: &Expr| matches!(x, Expr::Var(v) if v == name) || arith_operand(x, name) || !expr_mentions(x, name);
            side(a) && side(b) && (expr_mentions(a, name) || expr_mentions(b, name))
        }
        _ => false,
    }
}
fn foreach_lv_readonly(stmts: &[Stmt], name: &str) -> bool {
    foreach_lv_readonly_dispatch::foreach_lv_readonly_dispatch(stmts, name)
}



// Harbour discards the value main returns: the process exit code comes
// only from ErrorLevel() (measured against Harbour 3.2, tests/main-return).
// `return <value>` in main therefore runs as a bare `return`: a literal or
// variable is dropped, a call still runs for its effect first, and a
// parenthesized list does both in order. Any other value form (operators,
// indexing) keeps the "main must end with return" rejection.
fn discard_main_return_values(funcs:&mut [Func]) {
    fn pure(e:&Expr)->bool {
        matches!(e, Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Var(_) | Expr::Log(_) | Expr::Nil)
    }
    // The value's parts in evaluation order; None when one part is neither
    // a plain value nor a call.
    fn parts(e:Expr,out:&mut Vec<Expr>)->bool {
        match e {
            Expr::Seq(es) => es.into_iter().all(|x|parts(x,out)),
            // ALTD() stays a statement only (tests/altd-stmt).
            Expr::Call(id,_) if is_builtin(&id,"altd")||is_builtin(&id,"ctinit")||is_builtin(&id,"ctexit") => false,
            Expr::Call(..) => {out.push(e);true}
            e => pure(&e),
        }
    }
    fn walk(stmts:&mut Vec<Stmt>) {
        let mut i=0;
        while i<stmts.len() {
            match &mut stmts[i] {
                Stmt::If(_,_,t,e) => {walk(t);walk(e);}
                // FOR EACH bodies are left alone: returning the loop
                // variable keeps its borrow diagnostics (t346, t1556).
                Stmt::While(_,_,b) | Stmt::For(_,_,_,_,_,b) => walk(b),
                Stmt::Ret(n,Some(e)) => {
                    let n=*n;
                    let mut calls=Vec::new();
                    if parts(e.clone(),&mut calls) {
                        stmts[i]=Stmt::Ret(n,None);
                        for c in calls {
                            stmts.insert(i,Stmt::CallStmt(n,c));
                            i+=1;
                        }
                    }
                }
                _ => {}
            }
            i+=1;
        }
    }
    for f in funcs.iter_mut().filter(|f|f.name=="main") { walk(&mut f.stmts); }
}

// Only the real entry's original argv bindings may use the Dyn date reader.
// Permit one initial NIL-to-owned-date-text default. Other writes, borrows
// and captures stay on the typed path; arbitrary Dyn is not admitted.
fn mark_stod_argv(prog: &mut Prog) {
    if prog.funcs.iter().any(|f| f.name == "hb_stod")
        || prog.externs.iter().any(|(_, name)| name == "hb_stod") { return; }
    let mut main_called = false;
    for f in prog.funcs.iter().chain(prog.methods.iter().map(|m| &m.f)) {
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            if matches!(e, Expr::Call(id, _) | Expr::FuncRef(id) if id == "main") { main_called = true; }
        });
    }
    if main_called { return; }
    let default_builtins = !prog.funcs.iter().any(|f| matches!(f.name.as_str(), "iif" | "dtos" | "date" | "set"))
        && !prog.externs.iter().any(|(_, name)| matches!(name.as_str(), "iif" | "dtos" | "date" | "set"));
    let Some(f) = prog.funcs.iter_mut().find(|f| f.name == "main") else { return; };
    let mut argv: std::collections::HashSet<_> = f.params.iter().cloned().collect();
    let date_default = f.stmts.iter().find(|st| !matches!(st,
        Stmt::CallStmt(_, Expr::Call(id, args)) if id == "set"
        && matches!(args.as_slice(), [Expr::Int(setting), mask]
            if setting == "4" && expr_shape::standard_date_mask(mask).is_some())))
        .filter(|st| default_builtins && matches!(st,
        Stmt::Assign(_, name, Expr::Call(id, args)) if id == "iif" && argv.contains(name)
        && matches!(args.as_slice(), [Expr::Cmp(CmpOp::EqEq, left, right), Expr::Call(render, dt), Expr::Var(else_name)]
            if matches!(left.as_ref(), Expr::Var(v) if v == name) && matches!(right.as_ref(), Expr::Nil)
            && else_name == name && render == "dtos"
            && matches!(dt.as_slice(), [Expr::Call(now, empty)] if now == "date" && empty.is_empty()))));
    retain_readonly_argv(f, &mut argv, date_default);
    visit_stmts_mut(&mut f.stmts, &mut |e, _| {
        if let Expr::Call(id, args) = e {
            if id == "hb_stod" && matches!(args.as_slice(), [Expr::Var(name)] if argv.contains(name)) {
                *id = builtin_names::INTERNAL_STOD_ARGV.to_string();
            }
        }
    });
}

fn retain_readonly_argv(f: &Func, argv: &mut std::collections::HashSet<String>, initial_default: Option<&Stmt>) {
    let blocked = std::cell::RefCell::new(std::collections::HashSet::<String>::new());
    visit_stmts_ref(&f.stmts, &mut |st| {
        if !initial_default.is_some_and(|first| std::ptr::eq(first, st)) {
            blocked.borrow_mut().extend(stmt_write_targets(st).into_iter().map(str::to_string));
        }
    }, &mut |e| match e {
        Expr::Set(name, _) | Expr::Inc(name, ..) | Expr::ByRef(name) => {
            blocked.borrow_mut().insert(name.clone());
        }
        Expr::BlockLit(..) | Expr::Send(..) | Expr::Call(..) => {
            let dynamic_address = matches!(e, Expr::BlockLit(..) | Expr::Send(..))
                || matches!(e, Expr::Call(id, _) if id.starts_with("@byref"));
            if dynamic_address {
                blocked.borrow_mut().extend(argv.iter().filter(|name| expr_mentions(e, name)).cloned());
            }
        }
        _ => {}
    });
    let blocked = blocked.into_inner();
    argv.retain(|name| !blocked.contains(name));
}

// Prove the entry text without granting arbitrary Dyn arguments to ft_SetTime.
fn mark_settime_argv(prog: &mut Prog) {
    const NAMES: &[&str] = &["ft_settime", "iif", "time"];
    if prog.funcs.iter().any(|f| NAMES.contains(&f.name.as_str()))
        || prog.externs.iter().any(|(_, n)| NAMES.contains(&n.as_str())) { return; }
    let mut calls_main = false;
    for f in prog.funcs.iter().chain(prog.methods.iter().map(|m| &m.f)) {
        visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
            calls_main |= matches!(e, Expr::Call(id, _) | Expr::FuncRef(id) if id == "main");
        });
    }
    if calls_main { return; }
    let Some(f) = prog.funcs.iter_mut().find(|f| f.name == "main" && !f.init) else { return; };
    let Some(default) = f.stmts.first() else { return; };
    let Stmt::Assign(_, name, Expr::Call(id, args)) = default else { return; };
    if id != "iif" || !f.params.contains(name) || !matches!(args.as_slice(),
        [Expr::Cmp(CmpOp::EqEq, left, right), Expr::Call(clock, empty), Expr::Var(other)]
            if matches!(left.as_ref(), Expr::Var(v) if v == name) && matches!(right.as_ref(), Expr::Nil)
            && other == name && clock == "time" && empty.is_empty()) { return; }
    let mut argv = std::collections::HashSet::from([name.clone()]);
    retain_readonly_argv(f, &mut argv, Some(default));
    visit_stmts_mut(&mut f.stmts, &mut |e, _| {
        if let Expr::Call(id, args) = e {
            if id == "ft_settime" && matches!(args.as_slice(), [Expr::Var(name)] if argv.contains(name)) {
                *id = builtin_names::INTERNAL_SETTIME_ARGV.into();
            }
        }
    });
}

// main's parameters receive the command-line arguments in Harbour 3.2
// (measured: strings, NIL when not supplied; tests/main-params and
// tests/main-args). Each parameter becomes a local initialized by
// hbc_main_arg(i): an owned copy of argument i, or NIL past the last one.
// Mach-O and LLVM targets do not deliver arguments yet: there the local
// starts NIL, the value of a run without arguments. Kept as real
// parameters when the program itself calls main.
fn main_params_as_nil_locals(funcs:&mut [Func], deliver:bool) {
    let mut called=false;
    for f in funcs.iter() {
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {if let Expr::Call(id,_)=e {if id.eq_ignore_ascii_case("main") {called=true;}}});
    }
    if called { return; }
    MAIN_DELIVERS.with(|v|v.set(deliver));
    for f in funcs.iter_mut().filter(|f|f.name=="main" && !f.params.is_empty()) {
        let n=f.stmts.first().map_or(1,stmt_line);
        let params=std::mem::take(&mut f.params);
        for (i,p) in params.into_iter().enumerate() {
            let init=if deliver {
                MAIN_ARGS_USED.with(|v|v.set(true));
                Expr::Call("hbc_main_arg".to_string(),vec![Expr::Int((i+1).to_string())])
            } else { Expr::Nil };
            f.stmts.insert(i,Stmt::Local(n,p,init));
        }
    }
}

// A bare LOCAL whose first mention is an unconditional Date store never
// exposes its initial NIL. Narrow only this dominated, non-byref shape.
// Unknown/control-flow forms fail closed; the existing Date checker still
// rejects all later non-Date stores. No inference invokes type_expr here.
fn narrow_bare_date_locals(funcs:&mut [Func]) {
    if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) { return; }
    fn date_producer(e:&Expr,name:&str,known:&std::collections::HashSet<String>)->bool {
        if expr_mentions(e,name){return false;}
        match e {
            Expr::Call(id,_) => ["date","stod","hb_stod","ctod"].iter().any(|b|is_builtin(id,b)),
            Expr::Var(v) => known.contains(v),
            Expr::Bin('+'|'-',a,b) => date_producer(a,name,known) && matches!(b.as_ref(),Expr::Int(v) if v.parse::<i64>().is_ok()),
            _=>false,
        }
    }
    fn first_store(s:&Stmt,name:&str,known:&std::collections::HashSet<String>)->bool {
        match s {
            Stmt::Assign(_,id,e) if id==name => date_producer(e,name,known),
            Stmt::Print(_,es,_) => {
                for e in es {
                    if !expr_mentions(e,name) { continue; }
                    return matches!(e,Expr::Set(id,r) if id==name && date_producer(r,name,known));
                }
                false
            }
            _ => false,
        }
    }
    for f in funcs {
        let mut known=std::collections::HashSet::new();
        let mut byrefs=std::collections::HashSet::new();
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {if let Expr::ByRef(id)=e {byrefs.insert(id.clone());}});
        for i in 0..f.stmts.len() {
            let name=match &f.stmts[i] {Stmt::Local(_,id,Expr::Nil) if !byrefs.contains(id)=>id.clone(),_=>continue};
            let first=f.stmts[i+1..].iter().find(|s|stmt_mentions(s,&name));
            // Date-input strings: only a dominated literal first store and
            // a direct date consumer justify replacing the invisible NIL.
            // Subsequent non-string assignments remain a checker error.
            let mut date_input=false;
            visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{
                if let Expr::Call(id,args)=e {
                    let value=if is_builtin(id,"set")&&expr_shape::set_date_mask_call(args){args.get(1)}else if is_builtin(id,"ctod"){args.first()}else{None};
                    if matches!(value,Some(Expr::Var(v))if v==&name){date_input=true;}
                }
            });
            if date_input&&matches!(first,Some(Stmt::Assign(_,id,Expr::Str(_)))if id==&name) {
                if let Stmt::Local(_,_,e)=&mut f.stmts[i]{*e=Expr::Str(String::new());}
                continue;
            }
            if first.map_or(false,|s|first_store(s,&name,&known)) {
                if let Stmt::Local(_,_,e)=&mut f.stmts[i] {
                    *e=Expr::Call("stod".to_string(),vec![Expr::Str(String::new())]);
                    known.insert(name.clone());
                }
            }
        }
    }
}

// Bare `local i` (or `local i := NIL`) whose FIRST mention in the same
// block is the counter of a top-level `for i := start to end`: Harbour
// reuses the visible variable (oracle hk336; natural exit leaves the
// counter one step past the bound), and the NIL it holds between the
// LOCAL and the FOR is unobservable because nothing reads it there. This
// PoC types such a slot i64 from declaration. Any read, write, call
// argument, nested use, or a start/end expression mentioning the name
// before the FOR keeps the Dyn slot and the named `for` rejection: a
// covered limit of this increment, not a Harbour rule. Checker, layout
// and codegen must agree, so all three call this one pure predicate.
// Own MIT delayed fresh-array initialization. NIL is not observable:
// only leaf stores or effect-free constant constructors precede the first
// unconditional store. Keep reads, capture, calls and control flow closed.
// Store index from a borrowed flat scalar cell. Both address expressions
// are leaves, so no call/store can invalidate either owner while pending.
fn scalar_cell_store_index(e:&Expr,env:&[Local])->bool {
    matches!(e,Expr::Index(root,i) if env.iter().any(|v|v.name==*root&&v.ty==Ty::DArr&&!v.moved)
        && matches!(i.as_ref(),Expr::Int(_)|Expr::Var(_)))
}
fn constant_afill(e:&Expr)->bool {
    matches!(e,Expr::Call(id,aa) if is_builtin(id,"afill") && matches!(aa.as_slice(),[Expr::Call(ar,dims),Expr::Int(_)|Expr::Log(_)|Expr::Nil] if is_builtin(ar,"array") && matches!(dims.as_slice(),[Expr::Int(n)] if n.parse::<i64>().map_or(false,|n|n>=0))))
}
// Initial NIL is unobservable only when a top-level constant nested store
// dominates every mention. No calls/control flow before that store.
fn bare_local_is_nested_i64_array(stmts:&[Stmt],idx:usize,name:&str)->bool {
    if !CURDIR_LINUX_NATIVE.with(|v|v.get())||!DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get())||shared_local::active(){return false;}
    for st in &stmts[idx+1..] {match st {
        Stmt::Assign(_,id,Expr::ArrLit(rows)) if id==name=>return !rows.is_empty()&&rows.iter().all(|r|matches!(r,Expr::ArrLit(es)if !es.is_empty()&&es.iter().all(|e|matches!(e,Expr::Int(v)if v.parse::<i64>().is_ok())))),
        Stmt::Local(_,id,e)|Stmt::Assign(_,id,e) if id!=name&&!expr_mentions(e,name)&&counter_prefix_pure(e)=>{},
        Stmt::Print(_,es,_) if es.iter().all(|e|!expr_mentions(e,name)&&counter_prefix_pure(e))=>{},
        _=>return false,
    }}false
}
fn bare_local_is_fresh_array(stmts:&[Stmt],idx:usize,name:&str)->bool {
    if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || shared_local::active(){return false;}
    for s in &stmts[idx+1..] {
        match s {
            Stmt::Assign(_,id,e) if id==name=>return constant_afill(e),
            Stmt::Local(_,id,e)|Stmt::Assign(_,id,e) if id!=name && !expr_mentions(e,name)
                && (counter_prefix_pure(e)||constant_afill(e))=>{},
            _=>return false,
        }
    }
    false
}
// A typed string-array slot can replace an invisible initial NIL only
// when every reachable read is dominated by an exact ATokens store.
// A loop can run zero times, so its stores never initialize the suffix.
fn bare_local_is_tokens(stmts:&[Stmt],idx:usize,name:&str)->bool {
    bare_local_stores_only(stmts,idx,name,"hb_atokens")
}
// HASH1/HKEYS1: a bare LOCAL whose every store is hb_HKeys(h) takes the
// same typed string-array slot as the ATokens shape, under the same
// definite-initialization proof.
fn bare_local_is_hkeys(stmts:&[Stmt],idx:usize,name:&str)->bool {
    bare_local_stores_only(stmts,idx,name,"hb_hkeys")
}
// ... and every store hb_HValues(h) takes the typed flat-array slot.
fn bare_local_is_hvalues(stmts:&[Stmt],idx:usize,name:&str)->bool {
    bare_local_stores_only(stmts,idx,name,"hb_hvalues")
}
fn bare_local_stores_only(stmts:&[Stmt],idx:usize,name:&str,builtin:&str)->bool {
    if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || shared_local::active(){return false;}
    let mut escaped=false;
    visit_stmts_ref(stmts,&mut |_|{},&mut |e| {match e {
        Expr::ByRef(n)|Expr::Set(n,_)|Expr::Inc(n,_,_) if n==name=>escaped=true,
        Expr::BlockLit(_,_,_) if expr_mentions(e,name)=>escaped=true,
        _=>{}
    }});
    if escaped{return false;}
    fn walk(ss:&[Stmt],name:&str,builtin:&str,mut ready:bool,saw:&mut bool)->Option<bool> {
        for st in ss {match st {
            Stmt::Assign(_,id,e) if id==name=> {
                let shape_ok=if builtin=="hb_atokens" {matches!(e,Expr::Call(f,aa) if is_builtin(f,"hb_atokens") && matches!(aa.as_slice(),[Expr::Var(v),Expr::Str(_)] if v!=name))} else {matches!(e,Expr::Call(f,aa) if is_builtin(f,builtin) && matches!(aa.as_slice(),[Expr::Var(v)] if v!=name))};
                if !shape_ok {return None;}
                ready=true;*saw=true;
            },
            Stmt::Local(_,id,_)|Stmt::Static(_,id,_) if id==name=>return None,
            Stmt::If(_,c,a,b)=> {
                if !ready&&expr_mentions(c,name){return None;}
                let ra=walk(a,name,builtin,ready,saw)?;let rb=walk(b,name,builtin,ready,saw)?;ready=ra&&rb;
            },
            Stmt::While(_,c,b)=> {if !ready&&expr_mentions(c,name){return None;}walk(b,name,builtin,ready,saw)?;},
            Stmt::For(_,id,a,b,c,body)=> {
                if id==name || (!ready&&(expr_mentions(a,name)||expr_mentions(b,name)||expr_mentions(c,name))){return None;}
                walk(body,name,builtin,ready,saw)?;
            },
            Stmt::ForEach(_,id,c,body, _)=> {
                if id==name || (!ready&&expr_mentions(c,name)){return None;}
                walk(body,name,builtin,ready,saw)?;
            },
            Stmt::ForEachMulti(_,vs,cs,body, _)=> {
                if vs.iter().any(|id| id==name) || (!ready&&cs.iter().any(|c| expr_mentions(c,name))){return None;}
                walk(body,name,builtin,ready,saw)?;
            },
            // Exception paths, switch flow and dynamic storage are not
            // a definite-initialization proof in this bounded analysis.
            Stmt::Try(..)|Stmt::Switch(..)|Stmt::MemvarDecl(..)|Stmt::MemvarSet(..)|Stmt::CatchBind(..) if stmt_mentions(st,name)=>return None,
            _ if !ready&&stmt_mentions(st,name)=>return None,
            _=>{}
        }}Some(ready)
    }
    let mut saw=false;walk(&stmts[idx+1..],name,builtin,false,&mut saw).is_some()&&saw
}
// Preserve a reused Dyn slot, including the observable NIL before FOR.
// Only the loop itself may reseat it. Unknown statement forms fail closed.
fn dyn_for_reads_only(body:&[Stmt],end:&Expr,name:&str)->bool {
    let mut ok=true;
    let mut expr=|e:&Expr| {match e {
        Expr::Set(v,_)|Expr::Inc(v,_,_)|Expr::ByRef(v) if v==name=>ok=false,
        Expr::BlockLit(..) if expr_mentions(e,name)=>ok=false,
        _=>{}
    }};
    visit_expr_ref(end,&mut expr);
    visit_stmts_ref(body,&mut |_|{},&mut expr);
    let mut targets=true;
    visit_stmts_ref(body,&mut |st| {match st {
        Stmt::Assign(_,v,_)|Stmt::Local(_,v,_)|Stmt::Static(_,v,_)=>if v==name{targets=false;},
        Stmt::For(_,v,_,_,_,_)|Stmt::ForEach(_,v,_,_, _)=>if v==name{targets=false;},
        Stmt::ForEachMulti(_,vs,_,_, _)=>if vs.iter().any(|v| v==name){targets=false;},
        Stmt::Print(..)|Stmt::Ret(..)|Stmt::If(..)|Stmt::While(..)|Stmt::Exit(..)|Stmt::Loop(..)|Stmt::CallStmt(..)=>{},
        Stmt::ArrSet(_,v,_,_)=>if v==name{targets=false;},
        _=>if stmt_mentions(st,name){targets=false;},
    }},&mut |_|{});
    ok&&targets
}
fn bare_local_is_for_counter(stmts: &[Stmt], idx: usize, name: &str) -> bool {
    for s in &stmts[idx + 1..] {
        match s {
            Stmt::For(_, lv, start, end, _, _) if lv == name => {
                return !expr_mentions(start, name) && !expr_mentions(end, name);
            }
            Stmt::For(_,outer,Expr::Int(start),Expr::Int(end),step,body)
                if matches!(step,Expr::Int(_))&&shared_local::active()&&outer!=name&&start.parse::<i64>().ok().zip(end.parse::<i64>().ok()).map_or(false,|(a,b)|if matches!(step,Expr::Int(v)if v.parse::<i64>().map_or(false,|s|s>0)){a<=b}else{a>=b}) => {
                if stmts_mention(body,name){return first_nested_counter(body,name);}
            }
            _ => {
                if stmt_mentions(s, name) {
                    return false;
                }
            }
        }
    }
    false
}
fn first_nested_counter(ss:&[Stmt],name:&str)->bool{
 for s in ss {if let Stmt::For(_,v,a,b,c,_)=s{if v==name{return !expr_mentions(a,name)&&!expr_mentions(b,name)&&!expr_mentions(c,name);}}
 // Before the nested FOR, admit only initialized LOCAL/assignment
 // statements with leaf expressions or a fresh empty-array constructor.
 // The constructor cannot transfer control or invoke user code.
 // Any control-flow or transfer statement keeps the local tagged/NIL.
 match s {
  Stmt::Local(_,_,e)|Stmt::Assign(_,_,e) if !stmt_mentions(s,name)&&counter_prefix_pure(e)=>{},
  _=>return false,
 }
 }
 false
}
fn counter_prefix_pure(e:&Expr)->bool{match e{
 Expr::Int(_)|Expr::Str(_)|Expr::Log(_)|Expr::Nil|Expr::Var(_)|Expr::DArrNew=>true,
 _=>false,
}}

// An unused block in a straight-line scalar body never evaluates its
// deferred expression. Keep the declaration (and its name checks), but
// avoid emitting a capture for an arithmetic reference declared later.
fn discard_unobserved_forward_blocks(body: &mut [Stmt]) {
    fn arithmetic(e: &Expr) -> bool {
        match e {
            Expr::Var(_) => true,
            Expr::Int(n) => n.parse::<i64>().is_ok(),
            Expr::Bin('+' | '-' | '*', x, y) => arithmetic(x) && arithmetic(y),
            _ => false,
        }
    }
    for i in 0..body.len() {
        let (before, rest) = body.split_at_mut(i);
        let Some((Stmt::Local(_, name, value), after)) = rest.split_first_mut() else { continue };
        let Expr::BlockLit(_, params, expressions) = value else { continue };
        let [expression @ Expr::Bin(..)] = expressions.as_slice() else { continue };
        if !arithmetic(expression) { continue; }
        let scalar_statement = |s: &Stmt| match s {
            Stmt::Local(_, id, Expr::Int(_) | Expr::Nil) => id != name,
            Stmt::Print(_, items, _) => items.iter().all(|e| matches!(e, Expr::Int(_)) || matches!(e, Expr::Var(v) if v != name)),
            Stmt::Ret(_, None) => true,
            _ => false,
        };
        if !before.iter().chain(after.iter()).all(scalar_statement) { continue; }
        let mut reads = Vec::new();
        free_vars(expression, &mut reads);
        reads.retain(|v| !params.contains(v));
        if !reads.is_empty() && reads.iter().all(|v| after.iter().any(|s| matches!(s, Stmt::Local(_, id, Expr::Int(_)) if id == v))) {
            *value = Expr::Nil;
        }
    }
}

fn propagate_switch_local(body: &mut Vec<Stmt>) {
    fn scalar(e: &Expr, name: &str) -> bool {
        match e {
            Expr::Int(_) | Expr::Str(_) | Expr::Nil => true,
            Expr::Var(v) => v == name,
            Expr::Bin('+', a, b) => scalar(a, name) && scalar(b, name),
            _ => false,
        }
    }
    fn read_only(body: &[Stmt], name: &str) -> bool {
        body.iter().all(|s| match s {
            Stmt::Print(_, items, _) => items.iter().all(|e| scalar(e, name)),
            Stmt::Switch(_, e, arms, other) => scalar(e, name)
                && arms.iter().all(|(_, _, b)| read_only(b, name))
                && other.as_ref().map_or(true, |(_, b)| read_only(b, name)),
            Stmt::Exit(_) | Stmt::Ret(_, None) => true,
            _ => false,
        })
    }
    for i in 0..body.len() {
        let (before, after) = body.split_at_mut(i);
        let [Stmt::Assign(_, name, Expr::Str(text)), Stmt::Switch(_, Expr::Var(sel), ..), ..] = after else { continue };
        let [Stmt::Local(_, first, Expr::Int(_)), prefix @ ..] = before else { continue };
        if name != sel || name != first || text.contains('&') { continue; }
        let (name, mut value) = (name.clone(), text.clone());
        // The prefix is likewise restricted: no reference, mutation or
        // call can observe the slot. Independent literal PRIVATE setup is
        // allowed, but no macro source or binding with the local's name.
        if !prefix.iter().all(|st| match st {
            Stmt::MemvarUse(_, v) => v != &name,
            Stmt::MemvarSet(_, true, v, Expr::Str(s)) => v != &name && !s.contains('&'),
            _ => read_only(std::slice::from_ref(st), &name),
        }) || !after.iter().all(|st| match st {
            Stmt::Assign(_, v, Expr::Str(text)) => v == &name && !text.contains('&'),
            _ => read_only(std::slice::from_ref(st), &name),
        }) { continue; }
        let mut stores = Vec::new();
        for (offset, st) in after.iter_mut().enumerate() {
            if let Stmt::Assign(_, _, Expr::Str(text)) = st {
                value = text.clone();
                stores.push(i + offset);
            } else {
                visit_stmts_mut(std::slice::from_mut(st), &mut |e, _| {
                    if matches!(e, Expr::Var(v) if v == &name) { *e = Expr::Str(value.clone()); }
                });
            }
        }
        for j in stores.into_iter().rev() { body.remove(j); }
        break;
    }
}

fn stmts_mention(stmts: &[Stmt], name: &str) -> bool {
    stmts.iter().any(|s| stmt_mentions(s, name))
}

fn stmt_mentions(s: &Stmt, name: &str) -> bool {
    stmt_mentions_dispatch::stmt_mentions_dispatch(s, name)
}

// One enclosing breakable construct for the moved-value checker: a loop
// (EXIT/LOOP bind it) or a switch (EXIT binds it, LOOP passes through to
// the innermost loop - oracle sw-loop-in-for).
struct ChkCtx { is_loop: bool, is_try: bool, is_fin: bool, pre: Vec<bool>, exits: Vec<Vec<bool>> }

// ALIASCOPY1: Harbour shares an array between `b := a` and `a`; this compiler copies a
// fixed-size array. The copy is only faithful while neither side is element-written afterwards,
// so such a copy is a named rejection. Name based, per function: the element writes (statement
// forms and `a[i] op= v`), the loop line spans and the whole-variable copies, taken before the check.
#[derive(Default)]
struct AliasInfo { writes: Vec<(usize, String)>, loops: Vec<(usize, usize)>, copies: Vec<(String, String)> }
thread_local! { static ALIAS_INFO: std::cell::RefCell<Option<AliasInfo>> = std::cell::RefCell::new(None); }
fn alias_prepare(stmts: &[Stmt]) {
    let mut info = AliasInfo::default();
    visit_stmts_ref(stmts, &mut |st| {
        let ln = stmt_line(st);
        match st {
            Stmt::ArrSet(_, n, ..) | Stmt::ArrSet2(_, n, ..) | Stmt::ArrSet3(_, n, ..) | Stmt::ArrSet4(_, n, ..)
            | Stmt::AAdd(_, n, ..) | Stmt::AAddSub(_, n, ..) | Stmt::ASizeSub(_, n, ..) | Stmt::AAddSub2(_, n, ..) | Stmt::ASizeSub2(_, n, ..)
            | Stmt::AAddSub3(_, n, ..) | Stmt::ASizeSub3(_, n, ..) | Stmt::ASize(_, n, ..) | Stmt::AIns(_, n, ..) | Stmt::ADel(_, n, ..) | Stmt::AFill(_, n, ..) => {
                info.writes.push((ln, n.to_ascii_lowercase()));
            }
            Stmt::Local(_, d, Expr::Var(r)) | Stmt::Assign(_, d, Expr::Var(r)) => info.copies.push((d.to_ascii_lowercase(), r.to_ascii_lowercase())),
            Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => {
                let (mut lo, mut hi) = (usize::MAX, 0usize);
                visit_stmts_ref(b, &mut |x| { let l = stmt_line(x); lo = lo.min(l); hi = hi.max(l); }, &mut |_| {});
                if lo <= hi { info.loops.push((lo, hi)); }
            }
            _ => {}
        }
    }, &mut |_| {});
    let mut ew: Vec<(usize, String)> = Vec::new();
    visit_stmts_ref(stmts, &mut |_| {}, &mut |e| { if let Expr::IdxCompound(n, ..) = e { ew.push((0, n.to_ascii_lowercase())); } });
    // An expression-level write has no own line here: it counts for the whole function (conservative).
    for (_, n) in ew { info.writes.push((usize::MAX, n)); }
    ALIAS_INFO.with(|a| *a.borrow_mut() = Some(info));
}
fn alias_clear() { ALIAS_INFO.with(|a| *a.borrow_mut() = None); }
// Some(message) when the whole-array copy `dst := src` at `line` is followed by an element write to
// either name or to anything copied from or to them.
fn alias_hazard(line: usize, dst: &str, src: &str) -> Option<String> {
    ALIAS_INFO.with(|a| {
        let a = a.borrow();
        let info = a.as_ref()?;
        let mut names: Vec<String> = vec![dst.to_ascii_lowercase(), src.to_ascii_lowercase()];
        loop {
            let before = names.len();
            for (d, r) in &info.copies {
                if names.contains(d) && !names.contains(r) { names.push(r.clone()); }
                if names.contains(r) && !names.contains(d) { names.push(d.clone()); }
            }
            if names.len() == before { break; }
        }
        let spans: Vec<&(usize, usize)> = info.loops.iter().filter(|(lo, hi)| *lo <= line && line <= *hi).collect();
        for (wl, wn) in &info.writes {
            if !names.contains(wn) { continue; }
            let after = *wl > line || spans.iter().any(|(lo, hi)| *lo <= *wl && *wl <= *hi);
            if after {
                return Some(format!("line {}: `{} := {}` copies a fixed-size array, but Harbour shares the array and a later element write to `{}` is visible through the other name; this increment copies, so the result would differ (arrays that are copied and then written are not in this increment; read-only use of the copy compiles)", line, dst, src, wn));
            }
        }
        None
    })
}

// A guard whose truth is fixed by a STATICALLY date-typed variable:
// HB_ISNUMERIC/HB_ISARRAY of a date are constantly .F. (HBISDATE-2) and a
// date compared to NIL is never equal (DATEPIN-2). The other branch is
// Harbour's dynamic fallback for other runtime types; it is never taken
// here, so the checker skips it (codegen still emits it, keeping the
// evaluate-then-fold contract). Only pure, variable-anchored forms fold.
// A condition folds only when it mentions a date-typed variable: a bare
// literal guard (manifest t1436/t1641) keeps the two-branch check.
fn cond_mentions_date(e: &Expr, env: &[Local]) -> bool {
    let kids: Vec<&Expr> = match e {
        Expr::Var(v) => return env.iter().any(|l| l.name == *v && l.ty == Ty::Date),
        Expr::LNot(x) => vec![x],
        Expr::Cmp(_, a, b) | Expr::Bin(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => vec![a, b],
        Expr::Call(_, args) => args.iter().collect(),
        _ => vec![],
    };
    kids.into_iter().any(|k| cond_mentions_date(k, env))
}
fn date_static_cond(e: &Expr, env: &[Local]) -> Option<bool> {
    let date_var = |x: &Expr| matches!(x, Expr::Var(v) if env.iter().any(|l| l.name == *v && l.ty == Ty::Date));
    match e {
        Expr::Log(b) => Some(*b),
        Expr::LNot(x) => date_static_cond(x, env).map(|b| !b),
        Expr::Call(id, args) if (is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray"))
            && matches!(args.as_slice(), [a] if date_var(a)) => Some(false),

        Expr::Cmp(op, a, b) => {
            // A typed date slot never holds NIL (DATEPIN-2).
            if (matches!(a.as_ref(), Expr::Nil) && date_var(b)) || (matches!(b.as_ref(), Expr::Nil) && date_var(a)) {
                return match op {
                    CmpOp::Eq | CmpOp::EqEq => Some(false),
                    CmpOp::Ne => Some(true),
                    _ => None,
                };
            }
            // HB_ISDATE/HB_ISNIL and friends desugar at parse time to
            // `ValType(x) == letter`; over a date slot ValType is "D".
            let vt_letter = |x: &Expr, y: &Expr| -> Option<bool> {
                if let (Expr::Call(c, args), Expr::Str(l)) = (x, y) {
                    if is_builtin(c, "valtype") && matches!(args.as_slice(), [u] if date_var(u)) {
                        return Some(l == "D");
                    }
                }
                None
            };
            if let Some(k) = vt_letter(a, b).or_else(|| vt_letter(b, a)) {
                return match op {
                    CmpOp::Eq | CmpOp::EqEq => Some(k),
                    CmpOp::Ne => Some(!k),
                    _ => None,
                };
            }
            match (date_static_cond(a, env), date_static_cond(b, env)) {
                (Some(x), Some(y)) => match op {
                    CmpOp::Eq | CmpOp::EqEq => Some(x == y),
                    CmpOp::Ne => Some(x != y),
                    _ => None,
                },
                _ => None,
            }
        }
        _ => None,
    }
}
fn check_stmts(stmts: &[Stmt], env: &mut Vec<Local>, sigs: &mut Vec<Sig>, ret: &mut Option<Ty>, ctxs: &mut Vec<ChkCtx>, dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>, mixed_finally_line: Option<usize>) -> Result<bool, String> {
    let mut falls = true;
    for (si, s) in stmts.iter().enumerate() {
        match s {
            Stmt::SendStmt(n, e) => {
                // Method call for effect (or an inert DATA read).
                if matches!(e, Expr::Send(..)) { STMT_SEND.with(|f| f.set(true)); }
                type_expr(e, env, sigs, *n)?;
                STMT_SEND.with(|f| f.set(false));
            }
            Stmt::SelfSet(n, name, e) => {
                let ci = match CUR_METHOD_CLASS.with(|c| c.get()) {
                    ci if ci >= 0 => ci as u32,
                    _ => return Err(format!("line {}: `Self:{} :=` outside a method", n, name)),
                };
                let lname = name.to_lowercase();
                scope_check(ci, &lname, true, *n)?;
                if let Some((_, s)) = virtual_lookup(ci, &lname) {
                    // SETGET: the write routes to the setter message (oracle sg_*).
                    match s {
                        Some(s) => {
                            let send = Expr::Send(Box::new(Expr::SelfObj), s, vec![e.clone()]);
                            STMT_SEND.with(|f| f.set(true));
                            SETGET_SEND.with(|c| c.set(true));
                            let t = type_expr(&send, env, sigs, *n);
                            STMT_SEND.with(|f| f.set(false));
                            SETGET_SEND.with(|c| c.set(false));
                            t?;
                        }
                        None => return Err(format!("line {}: virtual member `{}` of class `{}` has only an ACCESS route; writing it raises BASE/1005 in Harbour (oracle sg_ro) - not compiled", n, name, class_name(ci))),
                    }
                    vas::observe(env);
                    continue;
                }
                if method_lookup(ci, &lname).is_some() {
                    return Err(format!("line {}: cannot assign to METHOD `{}` of class `{}` (methods are not assignable)", n, name, class_name(ci)));
                }
                if data_lookup(ci, &lname).is_none() {
                    return Err(format!("line {}: class `{}` has no DATA `{}`", n, class_name(ci), name));
                }
                // FD2a: a store into a DATA member (a Dyn cell) takes its arithmetic by kind, like a store into a Dyn local.
                if !INT_ONLY_DATA.with(|v| v.borrow().contains(&lname)) { mark_dynplus(e, env, sigs, *n); }
                let ty_e = type_expr(e, env, sigs, *n)?; fd2_set_deps(e, env);
                let dsc = data_store_check(*n, ci, name, ty_e, e);
                FD2_CUR_DEPS.with(|v| *v.borrow_mut() = None); // never leaves a dependency behind (early returns of data_store_check)
                dsc?;
                apply_moves(e, env, sigs, true);
            }
            Stmt::SendSet(n, recv, name, e) => {
                if let Expr::RefEval(id) = recv {
                    // `(@o):name := e` (S8): compiles, raises at runtime
                    // (oracle f4: BASE/1005). Same receiver rule as sends.
                    type_expr(e, env, sigs, *n)?;
                    // Only the bad cases return; the admitted case falls
                    // out of the match and the arm ends, so the enclosing
                    // check_stmts loop continues with the NEXT statement
                    // (a `return Ok(..)` here skipped the rest of the block).
                    match env.iter().find(|v| v.name == *id) {
                        None => return Err(format!("line {}: undefined variable `{}`", n, id)),
                        Some(v) if v.moved => return Err(format!(
                            "line {}: use of moved value `{}` (heap values - strings and dynamic arrays - move on assignment, call or return; they do not copy)", n, id)),
                        Some(v) if matches!(v.ty, Ty::Obj(_)) => {}
                        _ => return Err(format!("line {}: `(@x)` message receivers cover object variables in this increment", n)),
                    }
                } else {
                if method_arrays::active() && !matches!(recv,Expr::Var(_)|Expr::SelfObj){return Err(format!("line {}: B2 DATA write receiver must be a variable or Self",n));}
                let rt = type_expr(recv, env, sigs, *n)?;
                let ci = match rt {
                    Ty::Obj(ci) => ci,
                    Ty::Dyn => return Err(format!("line {}: `:{} :=` on a Dyn value (its class is not known at compile time) is not in this increment", n, name)),
                    _ => {
                        // A member two hierarchies own names the real
                        // problem; the pin pass could not pick a class.
                        if let Expr::Var(_) = recv {
                            if let Err(m) = receiver_pin_class(name) {
                                return Err(format!("line {}: {}", n, m));
                            }
                        }
                        return Err(format!("line {}: `:{} :=` on a non-object value ({})", n, name, ty_name(rt)));
                    }
                };
                let lname = name.to_lowercase();
                scope_check(ci, &lname, true, *n)?;
                if let Some((_, s)) = virtual_lookup(ci, &lname) {
                    // SETGET: the write routes to the setter message (oracle sg_*).
                    match s {
                        Some(s) => {
                            let send = Expr::Send(Box::new(recv.clone()), s, vec![e.clone()]);
                            STMT_SEND.with(|f| f.set(true));
                            SETGET_SEND.with(|c| c.set(true));
                            let t = type_expr(&send, env, sigs, *n);
                            STMT_SEND.with(|f| f.set(false));
                            SETGET_SEND.with(|c| c.set(false));
                            t?;
                        }
                        None => return Err(format!("line {}: virtual member `{}` of class `{}` has only an ACCESS route; writing it raises BASE/1005 in Harbour (oracle sg_ro) - not compiled", n, name, class_name(ci))),
                    }
                    vas::observe(env);
                    continue;
                }
                if method_lookup(ci, &lname).is_some() {
                    return Err(format!("line {}: cannot assign to METHOD `{}` of class `{}` (methods are not assignable)", n, name, class_name(ci)));
                }
                if data_lookup(ci, &lname).is_none() {
                    return Err(format!("line {}: class `{}` has no DATA `{}`", n, class_name(ci), name));
                }
                if data_obj_get(ci, &lname).is_some() { return Err(format!("line {}: object DATA `{}` cannot be assigned through a send (`o:{} := v`) in this increment; assign it with `::{} := v` inside a method", n, name, name, name)); }
                if !INT_ONLY_DATA.with(|v| v.borrow().contains(&lname)) { mark_dynplus(e, env, sigs, *n); } // FD2a
                let tv = type_expr(e, env, sigs, *n)?;
                fd2_set_deps(e, env);
                if let Err(m) = check_data_value(*n, name, tv) { FD2_CUR_DEPS.with(|v| *v.borrow_mut() = None); return Err(m); }
                fd1_note_store(&lname, tv, e);
                apply_moves(e, env, sigs, true);
                }
            }
            Stmt::CallStmt(n, e) => {
                if let Expr::Call(id, args) = e {
                    if id == builtin_names::INTERNAL_MEMVAR_WRITE {
                        let [Expr::Str(_), rhs] = args.as_slice() else { unreachable!("parser-only MEMVAR write") };
                        let ty = type_expr(rhs, env, sigs, *n)?;
                        // Admit only a value leaf. Even a numeric call can
                        // strand an owned argument if a later operand Breaks.
                        let direct_leaf = matches!(rhs, Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..)
                            | Expr::Log(_) | Expr::Str(_) | Expr::Var(_));
                        if !(direct_leaf && matches!(ty, Ty::I64 | Ty::F64 | Ty::Bool | Ty::Str | Ty::StrOwn)
                            || matches!(rhs, Expr::Nil) && ty == Ty::Dyn) {
                            return Err(format!("line {}: explicit MEMVAR write needs a direct scalar RHS (literal or typed variable)", n));
                        }
                        apply_moves(rhs, env, sigs, false);
                        continue;
                    }
                }
                if matches!(e, Expr::Call(id, args) if (is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit")) && args.is_empty()) {
                    continue; // ALTD() statement: the only accepted form of the no-op builtin
                }
                if matches!(e, Expr::Var(_)) {
                    type_expr(e, env, sigs, *n)?;
                    continue; // parenthesized variable: borrow for a read
                }
                // Bare call (hk216): runs for effect; the return is
                // DISCARDED. Discarding is defined only for returns the
                // established discipline can release: no value, scalars
                // (Copy), a Dyn (owns nothing anywhere in this PoC), one
                // owned string, or an owned array of up to two levels
                // (all freed right after the call with the same helpers
                // the epilogue uses; oracle hk256). Hashes, deeper arrays
                // and codeblocks stay a named rejection here.
                CALL_STMT_CTX.with(|c| c.set(true));
                let t = type_expr(e, env, sigs, *n);
                CALL_STMT_CTX.with(|c| c.set(false));
                match t? {
                    // A date is an 8-byte scalar: it owns nothing, so
                    // discarding it drops the register like an integer.
                    Ty::I64 | Ty::Str | Ty::Bool | Ty::StrOwn | Ty::Dyn | Ty::DArr | Ty::DArrS | Ty::DArr2 | Ty::F64 | Ty::Date => {}
                    other => return Err(format!("line {}: discarding {} return is not in this increment", n, ty_name(other))),
                }
                apply_moves(e, env, sigs, true);
            }
            Stmt::Local(n, id, e) | Stmt::Static(n, id, e) => {
                // S4: a Dyn copy of a shared module array aliases the
                // same object; register the local as a shared-array name.
                if matches!(s, Stmt::Local(..)) {
                    if let Expr::Var(src) = e {
                        if is_sarr(src) { module_static::note_alias(id); }
                    }
                }
                if matches!(s, Stmt::Static(..)) {
                    if let Some(t @ (Ty::F64 | Ty::Bool | Ty::StrOwn | Ty::Obj(_))) = module_static::current(id) {
                        if env.iter().any(|v| v.name == *id) { return Err(format!("line {}: duplicate local `{}`", n, id)); }
                        env.push(Local { name:id.clone(), ty:t, moved:false, ro:false, byref:t == Ty::StrOwn, kd: false });
                        continue;
                    }
                    // S4: a module dynamic array binds as a genuine Dyn
                    // local (16-byte casilla {tag 16, object pointer}).
                    if is_sarr(id) {
                        if env.iter().any(|v| v.name == *id) { return Err(format!("line {}: duplicate local `{}`", n, id)); }
                        env.push(Local { name:id.clone(), ty:Ty::Dyn, moved:false, ro:false, byref:false, kd: false });
                        continue;
                    }
                }
                if matches!(s, Stmt::Static(..)) && !static_dyn(id) && (dyn_names.contains(id) || mixed_local(id)) {
                    return Err(format!("line {}: local STATIC cannot widen from integer storage in this increment", n));
                }
                if env.iter().any(|v| v.name == *id) {
                    return Err(format!("line {}: duplicate local `{}`", n, id));
                }
                if matches!(s, Stmt::Local(..)) { allow_mixed_iif(e); }
                // ains piece 1a: a Dyn-cell read borrowed from a DArrDyn
                // cannot be STORED into a variable - the cell owns its
                // payload and a Dyn local would free it again at scope
                // exit (double free). Consuming positions only:
                // printing, ValType, HB_ISNUMERIC/HB_ISARRAY.
                if let Expr::Index(v, _) = e {
                    // S4: a shared module array cell CAN be stored: the
                    // init boundary-clones scalars/strings and a tag-16
                    // cell passes as a shared reference (Harbour alias).
                    if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArrDyn | Ty::Dyn) && !is_sarr(v)) {
                        return Err(format!("line {}: storing a cell of the mixed array `{}` into a variable is not in this increment (the cell owns its payload; use it in place: printing, ValType, HB_ISNUMERIC/HB_ISARRAY)", n, v));
                    }
                }
                let t = type_expr(e, env, sigs, *n)?;
                if let (Expr::Var(src), Ty::Arr(_)) = (e, t) {
                    if let Some(m) = alias_hazard(*n, id, src) { return Err(m); }
                }
                if t == Ty::Bool && dyn_names.contains(id) {
                    return Err(format!("line {}: dynamic logical cells are not in this increment (tag-L Dyn cells land separately)", n));
                }
                if let Expr::Var(v) = e {
                    if let Some(_) = env.iter().find(|x| x.name == *v && x.byref && matches!(x.ty, Ty::Str | Ty::StrOwn) && module_static::current(&x.name) != Some(Ty::StrOwn)) {
                        return Err(format!("line {}: initializing from borrowed parameter `{}` moves it out of its owner - not Harbour semantics; derive a value instead (for example a concatenation)", n, v));
                    }
                }
                apply_moves(e, env, sigs, true);
                let t = if mixed_local(id) && matches!(t,Ty::I64|Ty::F64|Ty::NumLocal) {
                    if byref_names.contains(id) { return Err(format!("line {}: mixed numeric LOCAL cannot cross by-reference storage",n)); }
                    Ty::NumLocal
                } else if t == Ty::I64 && dyn_names.contains(id) { Ty::Dyn } else { t };
                // A local passed as `@s` anywhere in this function needs an
                // owned-capable slot from the start: the callee frees and
                // re-stores through the pointer (hk218).
                let t = if t == Ty::Str && byref_names.contains(id) { Ty::StrOwn } else { t };
                // The empty-literal accumulator (`local c := ""` followed
                // by owned concatenations) is the string-accumulator
                // idiom real Harbour code lives on (FiveTechSoft/
                // HarbourRust#1 blocker: `d := c + "x"` against a
                // borrowed-empty slot). The slot initializes owned with a
                // fresh copy of the empty buffer - the same shape the
                // `"" + "abc"` init (t648) already produces - so owned
                // and literal reassignments both land. Non-empty literal
                // initializers keep the borrowed slot and its
                // byte-identical assembly.
                let t = if t == Ty::Str && matches!(e, Expr::Str(s) if s.is_empty() || concat_assigned_in::concat_assigned_in(stmts).contains(id)) { Ty::StrOwn } else { t };
                let t = if t==Ty::Dyn && matches!(s, Stmt::Local(_,_,Expr::Nil)) && !byref_names.contains(id)
                    && LLVM_STRING_COPY.with(|v|v.get()) && CUR_FN.with(|f|LLVM_NIL_STRING_LOCALS.with(|m|
                        m.borrow().get(&*f.borrow()).is_some_and(|names|names.contains(id)))) { Ty::StrOwn } else { t };
                // Bare-local FOR counter (oracle hk336): the slot types
                // i64 from declaration via the one shared predicate;
                // every other shape keeps Dyn and the named `for`
                // rejection.
                let t = if t == Ty::Dyn
                    && matches!(e, Expr::Nil)
                    && !byref_names.contains(id)
                    && bare_local_is_for_counter(stmts, si, id)
                {
                    Ty::I64
                } else {
                    t
                };
                let t = if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id)
                    && bare_local_is_fresh_array(stmts,si,id) {Ty::DArr} else {t};
                let t=if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_tokens(stmts,si,id){Ty::DArrS}else{t};
                let t=if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_hkeys(stmts,si,id){hkeys_result_ty()}else{t};
                let t=if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_hvalues(stmts,si,id) {Ty::DArr} else {t};
                let t=if t==Ty::Dyn&&matches!(e,Expr::Nil)&&!byref_names.contains(id)&&bare_local_is_nested_i64_array(stmts,si,id){Ty::DArr2}else{t};
                // Front (b): a local pre-scanned as holding objects of
                // unrelated classes keeps the tagged slot from the start
                // (never by-ref); all its sends use Dyn dispatch.
                let kd = matches!(s, Stmt::Local(..)) && !byref_names.contains(id) && OBJ_DYN_SLOTS.with(|s| s.borrow().contains(&(id.clone(), *n)));
                let t = if matches!(t, Ty::Obj(_)) && kd { Ty::Dyn } else { t };
                env.push(Local { name: id.clone(), ty: t, moved: false, ro: false, byref: false, kd });
                // Object narrowing handoff, recorded AT the narrowing
                // (a declaration inside a loop body leaves the final env
                // before codegen layout consults OBJ_NARROW).
                if let Ty::Obj(ci) = t {
                    OBJ_NARROW.with(|m| { m.borrow_mut().insert((CUR_FN.with(|c| c.borrow().clone()), id.clone()), ci); });
                }
            }
            Stmt::Print(n, es, _) => {
                // Only the LAST item: earlier items are evaluated before the
                // render, and a Break in a later item unwinds past the pending
                // owned cell (measured leak, N=1/500).
                if let Some(e) = es.last() { allow_mixed_iif(e); }
                for e in es { mark_dynplus(e, env, sigs, *n); }
                // ains P2 stage 1 closure (independent-review blocker):
                // an output statement that borrows a Dyn root's cells
                // freezes the root to the last render.
                {
                    let mut roots: Vec<String> = Vec::new();
                    for e in es { collect_dyn_index_roots(e, env, &mut roots); }
                    if !roots.is_empty() {
                        for e in es {
                            if let Some(t) = find_set_into(e, &roots) {
                                return Err(format!("line {}: `{}` is borrowed by a cell read in this output statement - assigning it here frees the array under the borrowed cell; assign it before or after the print (ains P2 stage 1)", n, t));
                            }
                        }
                    }
                }
                if es.iter().any(|e| matches!(e,Expr::Index(v,_) if env.iter().any(|x|x.name==*v && x.ty==Ty::AView))) {
                    return Err(format!("line {}: direct print of an array-view cell may expose an array (tag 6); classify and consume a scalar in place (ains piece 1b)",n));
                }
                // Printing borrows the value; it never moves it.
                for e in es {
                    // `? a[i]` on an array of arrays is allowed: a
                    // NIL-grown casilla prints NIL (oracle n1) and a live
                    // child prints nothing (oracle n5) - the dispatch is
                    // at runtime, so the static type stays opaque here.
                    if let Expr::Index(v, ie) = e {
                        if let Some(var) = env.iter().find(|x| x.name == *v && x.ty == Ty::DArr2) {
                            let _ = var;
                            if type_expr(ie, env, sigs, *n)? != Ty::I64 && !matches!(fd2c_ix(type_expr(ie, env, sigs, *n)?, ie, n)?, Ty::Dyn) {
                                return Err(format!("line {}: array index must be an integer", n));
                            }
                            continue;
                        }
                    }
                    // ains 1b step (c)-next: bounded raw-cell iif arm in
                    // immediate output consumption (see check_iif_out_rawdyn).
                    if check_iif_out_rawdyn(e, env, sigs, *n)? {
                        apply_moves(e, env, sigs, false);
                        continue;
                    }
                    let t = type_expr(e, env, sigs, *n)?;
                    if method_results::active() && matches!(t,Ty::Obj(_)) && matches!(e,Expr::Call(..)|Expr::Send(..)){return Err(format!("line {}: B1 typed object output temporaries must first be stored in a local",n));}
                    if let Ty::Block(..) = t {
                        return Err(format!("line {}: cannot print a codeblock in this increment", n));
                    }
                    if matches!(t, Ty::Arr(_) | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash) {
                        // Whole dynamic arrays and hashes print EMPTY in
                        // Harbour (oracles hk16/hk20/hk21/hk24: QOut
                        // renders an array or hash value as nothing) and
                        // the variable stays alive afterwards (hk23), so
                        // the item is a plain borrow. This increment
                        // accepts only a variable in this position:
                        // printing a temporary (literal, call result) is
                        // a registered PoC limitation.
                        if !matches!(e, Expr::Var(_)) {
                            return Err(format!("line {}: cannot print a temporary array or hash directly in this increment (assign it to a variable and print the variable)", n));
                        }
                    }
                    // Printing the RESULT borrows it (moving=false at the
                    // root), but a call INSIDE the item moves the arguments
                    // the callee owns - this arm must apply moves like any
                    // other statement, or `? consume(a)` would leave `a`
                    // usable after the callee took it (hole caught by the
                    // pr9 mirror: 2-level arrays had it too).
                    apply_moves(e, env, sigs, false);
                }
            }
            Stmt::Ret(..) | Stmt::If(..) | Stmt::While(..) | Stmt::For(..) => {
                falls = check_stmt_ret_for::check_stmt_ret_for(s, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line, falls)?;
            }
            Stmt::ForEach(n, var, coll, body, _) => {
                // FOR EACH (oracles hk17-hk32): the collection is a
                // VARIABLE, borrowed for the loop and alive afterwards
                // (hk26). The loop variable must already exist - Harbour
                // errors BASE/1003 on an undeclared one - and inside the
                // body it is the CURRENT ELEMENT as a Dyn: i64/NIL for
                // flat arrays (hk26/hk30), string-or-NIL for key arrays
                // (hk17/hk27), value-or-NIL for hashes (hk18/hk31). The
                // outer value is RESTORED after the loop, naturally or
                // via `exit` (hk28/hk29): the outer slot is never
                // touched. Assigning to it is rejected (ro): Harbour
                // writes THROUGH to the element (hk32), a borrow of a
                // mutable cell this increment does not implement -
                // registered limitation.
                // A nested collection a[i] whose root is an array of
                // arrays is BORROWED from the root owner for the loop
                // (hk53/hk54): the index expression is evaluated once,
                // bounds-checked, and a NIL casilla (a null child)
                // raises Harbour's BASE/1068 condition (hk58) - a clean
                // named exit 1, registered failure mode. The root
                // cannot be mutated, moved or grown inside the body
                // (that covers reseating a[i] and growing the borrowed
                // child, which could reallocate the borrowed cells).
                let sub = matches!(coll, Expr::Index(id, _) if matches!(env.iter().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr2)));
                // Depth 3 (hk60-hk64): a[i][j] on an array of arrays of
                // arrays borrows the innermost child the same way; both
                // index expressions evaluate once, each level is
                // bounds-checked, and a NIL casilla at either level is
                // the BASE/1068 failure mode.
                let sub2 = matches!(coll, Expr::Index2(id, _, _) if matches!(env.iter().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr3)));
                // Depth 4 (hk109/hk110): a[i][j][k] on an array of four
                // levels borrows the level-3 child the same way; the
                // three index expressions evaluate once, left to right,
                // each level is bounds-checked, and a NIL casilla at any
                // level is the BASE/1068 failure mode.
                let sub3 = matches!(coll, Expr::Index3(id, _, _, _) if matches!(env.iter().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr4)));
                // Four-level root, MIDDLE collection (hk118/hk119):
                // a[i][j] borrows the level-2 child; its elements are
                // live flat child arrays, so the loop variable is a
                // BORROWED FLAT ARRAY - typed DArr for checking and
                // DArrRef (the param-borrow layout: slot = current
                // casilla address) in codegen. x[j] reads and
                // x[j] := v writes THROUGH the shared casilla (hk119);
                // ValType(x) is "A" (hk118). Both indices evaluate
                // once, each level is bounds-checked, and a NIL
                // casilla at either level is the BASE/1068 failure
                // mode.
                let sub_mid = matches!(coll, Expr::Index2(id, _, _) if matches!(env.iter().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr4)));
                let ct = if sub {
                    if let Expr::Index(id, ie) = coll {
                        if env.iter().find(|v| v.name == *id).map(|v| v.moved).unwrap_or(false) {
                            return Err(format!("line {}: use of moved value `{}`", n, id));
                        }
                        let it = type_expr(ie, env, sigs, *n)?;
                        if !matches!(fd2c_ix(it, ie, n)?, Ty::I64 | Ty::Dyn) {
                            return Err(format!("line {}: array index must be an integer", n));
                        }
                    }
                    Ty::DArr
                } else if sub2 {
                    if let Expr::Index2(id, ie, ie2) = coll {
                        if env.iter().find(|v| v.name == *id).map(|v| v.moved).unwrap_or(false) {
                            return Err(format!("line {}: use of moved value `{}`", n, id));
                        }
                        for ix in [ie, ie2] {
                            let it = type_expr(ix, env, sigs, *n)?;
                            if !matches!(fd2c_ix(it, ix, n)?, Ty::I64 | Ty::Dyn) {
                                return Err(format!("line {}: array index must be an integer", n));
                            }
                        }
                    }
                    Ty::DArr
                } else if sub_mid {
                    if let Expr::Index2(id, ie, ie2) = coll {
                        if env.iter().find(|v| v.name == *id).map(|v| v.moved).unwrap_or(false) {
                            return Err(format!("line {}: use of moved value `{}`", n, id));
                        }
                        for ix in [ie, ie2] {
                            let it = type_expr(ix, env, sigs, *n)?;
                            if !matches!(fd2c_ix(it, ix, n)?, Ty::I64 | Ty::Dyn) {
                                return Err(format!("line {}: array index must be an integer", n));
                            }
                        }
                    }
                    Ty::DArr
                } else if sub3 {
                    if let Expr::Index3(id, ie, ie2, ie3) = coll {
                        if env.iter().find(|v| v.name == *id).map(|v| v.moved).unwrap_or(false) {
                            return Err(format!("line {}: use of moved value `{}`", n, id));
                        }
                        for ix in [ie, ie2, ie3] {
                            let it = type_expr(ix, env, sigs, *n)?;
                            if !matches!(fd2c_ix(it, ix, n)?, Ty::I64 | Ty::Dyn) {
                                return Err(format!("line {}: array index must be an integer", n));
                            }
                        }
                    }
                    Ty::DArr
                } else {
                    type_expr(coll, env, sigs, *n)?
                };
                // Validate the collection before ownership walking. Unknown
                // callees must produce a diagnostic, never a checker panic.
                apply_moves(coll, env, sigs, false);
                // A temporary collection (a call result: hb_HKeys(h),
                // Array(n) or a user function returning an array or a
                // hash; oracles hk52/hk55/hk56) is OWNED by the loop:
                // it gets a registered slot, zeroed by the prologue,
                // freed-if-nonnull on (re)entry and freed by the
                // epilogue on every exit path (natural, `exit`,
                // `return`). A variable collection is borrowed.
                // An Index3 collection that is not a DArr4 level-3
                    // borrow falls through to type_expr: on a shallower
                    // root it types as an element read (Dyn) and the
                    // collection-type check below names the real problem.
                    if !matches!(coll, Expr::Var(_) | Expr::Call(..) | Expr::Index3(..)) && !sub && !sub2 && !sub3 && !sub_mid {
                    return Err(format!("line {}: `for each` iterates a variable or a function result in this increment (assign the expression to a variable first)", n));
                }
                // A fixed-size stack array of integers iterates too: the
                // element rebuilds as a tag-0 pair each iteration (the
                // codegen's static-i64-array path; an all-strings literal
                // types DArrS, so Arr(k) cells are always i64).
                if matches!(ct, Ty::Arr(_)) && !matches!(coll, Expr::Var(_)) {
                    return Err(format!("line {}: `for each` over a fixed-size stack array needs a variable collection in this increment (assign the expression to a variable first)", n));
                }
                let string_iter = matches!(ct, Ty::Str | Ty::StrOwn);
                if string_iter && (!matches!(coll, Expr::Var(_)) || !foreach_string_body_safe(body, var)) {
                    return Err(format!("line {}: string `for each` requires a variable collection and an observation-only body (print, pure string/scalar observations, if, exit, loop or bare return); storage, mutation, user calls and nested iteration are not in this increment", n));
                }
                // Object collection (S12a; own probes fe1-fe5): Harbour's
                // enumeration protocol - o:__enumStart(@x, lDescend) and
                // o:__enumSkip(@x, lDescend) return whether the just-set
                // value runs the body; o:__enumStop() runs on EVERY exit
                // (natural, `exit`, .F.-start); the pre-loop value of x is
                // restored; x:__enumindex() is 0-based.
                let obj_ci = if let Ty::Obj(ci) = ct { Some(ci) } else { None };
                let mut obj_default_mode = false;
                if let Some(ci) = obj_ci {
                    if !matches!(coll, Expr::Var(_)) {
                        return Err(format!("line {}: object `for each` iterates a variable in this increment (assign the expression to a variable first)", n));
                    }
                    // S12c (own probes d10-d18 vs the pinned oracle): the
                    // protocol methods are OPTIONAL - Harbour classes have
                    // defaults that enumerate the DATA casillas in
                    // declaration order (inherited first), 1-based
                    // __enumindex, DESCEND reversed. A custom
                    // __enumStart gates the loop but its value is replaced
                    // by the DATA load; a custom __enumStop runs on every
                    // exit except BREAK. Both custom __enumStart and
                    // __enumSkip present: the S12a fully-custom path
                    // (0-based hidden index). __enumSkip without
                    // __enumStart runs in-range on the oracle but its
                    // counter semantics past the DATA range are murky
                    // (probe d12d: BASE/1132) - a named rejection here.
                    let has_start = method_lookup(ci, "__enumstart").is_some();
                    let has_skip = method_lookup(ci, "__enumskip").is_some();
                    obj_default_mode = !has_skip;
                    if has_skip && !has_start {
                        return Err(format!("line {}: object `for each` with a custom __enumSkip but no custom __enumStart is not in this increment (the oracle runs it in range; past the DATA range it raises BASE/1132 - own probes d12c/d12d)", n));
                    }
                    for m in ["__enumstart", "__enumskip"] {
                        if let Some((_, fname)) = method_lookup(ci, m) {
                            let np = sigs.iter().find(|sg| sg.name == fname).map(|sg| sg.params.len());
                            if np != Some(3) {
                                return Err(format!("line {}: object `for each` needs `{}` to declare exactly (x, lDescend) in this increment (Harbour also accepts other arities; the by-ref protocol call is only built for the two-parameter form)", n, m));
                            }
                        }
                    }
                    for d in 0..CLASSES.with(|c| c.borrow().len()) as u32 {
                        if d == ci || !class_is_a(d, ci) { continue; }
                        if has_skip {
                            for m in ["__enumstart", "__enumskip", "__enumstop"] {
                                if method_lookup(d, m).map(|(_, f)| f) != method_lookup(ci, m).map(|(_, f)| f) {
                                    return Err(format!("line {}: object `for each` over a variable of class `{}` whose subclass `{}` overrides `{}` is not in this increment (the by-ref protocol call binds to the declared class; virtual dispatch through the method table is pending)", n, class_name(ci), class_name(d), m));
                                }
                            }
                        } else {
                            let differs = CLASSES.with(|c| c.borrow()[d as usize].ndatas != c.borrow()[ci as usize].ndatas)
                                || ["__enumstart", "__enumskip", "__enumstop"].iter().any(|m| method_lookup(d, m).map(|(_, f)| f) != method_lookup(ci, m).map(|(_, f)| f));
                            if differs {
                                return Err(format!("line {}: object `for each` over a variable of class `{}` whose subclass `{}` adds DATA or overrides a protocol method is not in this increment (the default enumerator binds to the declared class)", n, class_name(ci), class_name(d)));
                            }
                        }
                    }
                    if ENUM_OBJ_CHECK.with(|v| !v.borrow().is_empty()) {
                        return Err(format!("line {}: nested object `for each` is not in this increment", n));
                    }
                    if let Some(v) = env.iter().find(|v| v.name == *var) {
                        if v.ty != Ty::Dyn {
                            return Err(format!("line {}: object `for each` needs a Dyn loop variable (declare `{}` with a bare `local` first)", n, var));
                        }
                    }
                    fn foreach_has_ret(ss: &[Stmt]) -> bool {
                        for st in ss {
                            match st {
                                Stmt::Ret(..) => return true,
                                Stmt::If(_, _, a, b) => { if foreach_has_ret(a) || foreach_has_ret(b) { return true; } }
                                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => { if foreach_has_ret(b) { return true; } }
                                Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { if foreach_has_ret(b) { return true; } } if let Some((_, ob)) = otherwise { if foreach_has_ret(ob) { return true; } } }
                                Stmt::Try(_, b, c, f) => { if foreach_has_ret(b) { return true; } if let Some((_, cb)) = c { if foreach_has_ret(cb) { return true; } } if let Some(fb) = f { if foreach_has_ret(fb) { return true; } } }
                                _ => {}
                            }
                        }
                        false
                    }
                    if foreach_has_ret(body) {
                        return Err(format!("line {}: `return` inside an object `for each` body is not in this increment (the __enumStop unwind on return is pending; own probe fe3: Harbour runs __enumStop)", n));
                    }
                }
                if !matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash | Ty::Str | Ty::StrOwn | Ty::Arr(_)) && obj_ci.is_none() {
                    return Err(format!("line {}: `for each` needs a flat or string array or a hash in this increment", n));
                }
                let kp = match env.iter().position(|v| v.name == *var) {
                    Some(k) => k,
                    None => return Err(format!("line {}: `for each` loop variable `{}` must be declared first (Harbour errors BASE/1003 on an undeclared one)", n, var)),
                };
                let cname = match coll {
                    Expr::Var(cn) => Some(cn.clone()),
                    Expr::Index(cn, _) if sub => Some(cn.clone()),
                    Expr::Index2(cn, _, _) if sub2 || sub_mid => Some(cn.clone()),
                    Expr::Index3(cn, _, _, _) if sub3 => Some(cn.clone()),
                    _ => None,
                };
                if let Some(cn) = &cname {
                    if cn == var {
                        return Err(format!("line {}: `for each` loop variable cannot be the collection itself", n));
                    }
                }
                let saved = (env[kp].ty, env[kp].ro);
                // The borrowed-array loop variable (sub_mid) checks as a
                // flat DArr so indexed reads/writes type naturally; it
                // stays read-only for PLAIN assignment (reseat), while
                // element writes go through (hk119).
                let strarr_iter = ct == Ty::DArrS && matches!(coll, Expr::Var(_)) && foreach_strarr_has_assign(body) && foreach_string_body_safe_m(body, var, true);
                env[kp].ty = if sub_mid { Ty::DArr } else if string_iter || strarr_iter { Ty::Str } else { Ty::Dyn };
                env[kp].ro = true;
                let outer = env.len();
                let pre: Vec<bool> = env.iter().map(|v| v.moved).collect();
                let mut env_body = env.clone();
                ctxs.push(ChkCtx { is_loop: true, is_try: false, is_fin: false, pre, exits: Vec::new() });
                let hash_key_iter=ct==Ty::Hash;
                if obj_ci.is_some() {
                    ENUM_OBJ_CHECK.with(|v|v.borrow_mut().push(var.clone()));
                    if obj_default_mode { ENUM_OBJ_DEF.with(|v|v.borrow_mut().push(var.clone())); }
                } else {
                    ENUM_KEY_CHECK.with(|v|v.borrow_mut().push((var.clone(),hash_key_iter)));
                    ENUM_INDEX_CHECK.with(|v|v.borrow_mut().push(var.clone()));
                    ENUM_VALUE_CHECK.with(|v|v.borrow_mut().push((var.clone(),matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && !sub_mid, matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && !sub_mid, if ct == Ty::Hash { 1 } else if matches!(ct, Ty::DArrS | Ty::DArrU) { 2 } else { 0 })));
                }
                let checked = check_stmts(body, &mut env_body, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line);
                if obj_ci.is_some() {
                    ENUM_OBJ_CHECK.with(|v|{v.borrow_mut().pop();});
                    if obj_default_mode { ENUM_OBJ_DEF.with(|v|{v.borrow_mut().pop();}); }
                } else {
                    ENUM_INDEX_CHECK.with(|v|{v.borrow_mut().pop();});
                    ENUM_KEY_CHECK.with(|v|{v.borrow_mut().pop();});
                    ENUM_VALUE_CHECK.with(|v|{v.borrow_mut().pop();});
                }
                let fb = checked?;
                let fctx = ctxs.pop().expect("frame pushed above");
                let pre = fctx.pre;
                let fexits = fctx.exits;
                if let Some(cn) = &cname {
                    let kc = env.iter().position(|v| v.name == *cn).expect("collection exists");
                    if env_body[kc].moved || !foreach_coll_untouched(body, cn) {
                        return Err(format!("line {}: the `for each` collection `{}` cannot be modified, moved or grown inside its own loop in this increment (the loop borrows it)", n, cn));
                    }
                }
                let lv_ok = if strarr_iter {
                    true // STRARR-3: observation-only body proven above.
                } else if string_iter {
                    true // The stricter observation-only proof above covers every body form.
                } else if obj_ci.is_some() {
                    // The class COPIES each value into the variable through
                    // the by-ref protocol (own probe fe1): it is an
                    // ordinary Dyn local for the body, not a borrow.
                    true
                } else if matches!(ct, Ty::Arr(_)) {
                    foreach_lv_int_ok(body, var)
                } else if sub_mid {
                    foreach_barr_lv_ok(body, var)
                } else {
                    foreach_lv_readonly(body, var) || (timestamp::flat_mixed() && ct==Ty::DArr && timestamp::foreach_calls(body,var,cname.as_deref(),sigs))
                };
                if !lv_ok {
                    if sub_mid {
                        return Err(format!("line {}: the `for each` variable `{}` borrows an element array from the collection: it can be indexed, read, written through and measured with len/ValType, but not assigned, returned, passed to a function or grown (registered limitation)", n, var));
                    }
                    return Err(format!("line {}: the `for each` variable `{}` can only be printed, compared or used in arithmetic in this increment - its value borrows from the collection, so it cannot be returned, assigned, passed to a function or stored (registered limitation)", n, var));
                }

                if fb {
                    for k in 0..outer {
                        if !pre[k] && env_body[k].moved {
                            return Err(format!("line {}: `{}` is moved inside the `for each` body and not reassigned before `next` (the next iteration would use a moved value)", n, env[k].name));
                        }
                    }
                }
                for k in 0..outer {
                    env[k].moved = pre[k] || (fb && env_body[k].moved) || fexits.iter().any(|xs| xs[k]);
                    if env[k].ty == Ty::DArrU && matches!(env_body[k].ty, Ty::DArr | Ty::DArr2 | Ty::DArrDyn | Ty::DArrS) {
                        env[k].ty = env_body[k].ty;
                    }
                }
                env[kp].ty = saved.0;
                env[kp].ro = saved.1;
            }
            Stmt::ForEachMulti(..) | Stmt::Switch(..) | Stmt::Try(..) | Stmt::CatchBind(..) | Stmt::Break(..) | Stmt::Exit(..) | Stmt::Loop(..) => {
                falls = check_stmt_foreach_multi_loop::check_stmt_foreach_multi_loop(s, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line, falls)?;
            }
            Stmt::AAdd(n, id, e) => {
                // AAdd(a, x): borrows `a` MUTABLY (grows in place, may
                // realloc); does NOT move or null it. The FIRST AAdd pins
                // the element type of an unpinned `{}`: an integer pins a
                // flat array, a dynamic array pins an array of arrays and
                // MOVES the element in (the parent owns it; probe m5's
                // shared-reference behaviour is a registered MODEL
                // divergence).
                let kp = match env.iter().position(|v| v.name == *id) {
                    Some(k) => k,
                    None => return Err(format!("line {}: undeclared variable `{}`", n, id)),
                };
                if env[kp].moved {
                    return Err(format!("line {}: use of moved value `{}`", n, id));
                }
                if env[kp].ty==Ty::AView && optional_empty::mutable_current(){
                    if !matches!(e,Expr::Int(_)|Expr::Log(_)|Expr::Nil){return Err(format!("line {}: mutable optional array append takes literal scalar values in this increment",n));}
                    type_expr(e,env,sigs,*n)?;continue;
                }
                if env[kp].ty == Ty::Dyn && is_sarr(id) {
                    if method_arrays::active(){allow_mixed_iif(e);}
                    // S4: `AAdd` on a shared module array (or a local
                    // alias of one) grows the object by one cell at
                    // runtime (tag-16 guard). Value: integer, logical,
                    // string (cloned at the boundary), NIL or Dyn - a
                    // Dyn array value stores the REFERENCE, never a copy
                    // (`AAdd(a, a)` builds a cycle: probe p22). Literal
                    // array values stay a named rejection in this slice.
                    let t = type_expr(e, env, sigs, *n)?;
                    if !matches!(t, Ty::I64 | Ty::Bool | Ty::Str | Ty::Dyn) && !(shared_local::active() && matches!(t,Ty::StrOwn|Ty::F64|Ty::Date)) {
                        return Err(format!("line {}: `AAdd` on the shared module array `{}` takes an integer, logical, string, NIL or dynamic value in this increment", n, id));
                    }
                    if matches!(e, Expr::ArrLit(..) | Expr::DArrNew) && !(shared_local::active()&&shared_local::literal(e)) {
                        return Err(format!("line {}: `AAdd` with a literal array value is not in this increment (materialize it in a variable first)", n));
                    }
                    apply_moves(e, env, sigs, false);
                } else {
                if env[kp].ty == Ty::DArr4 {
                    return Err(format!("line {}: `AAdd` on the root of a four-level array is not in this increment", n));
                }
                if !matches!(env[kp].ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArrS) {
                    return Err(format!("line {}: `AAdd` applies to dynamic arrays (`{{}}`); `{}` is not one", n, id));
                }
                let t = type_expr(e, env, sigs, *n)?;
                let moves = match env[kp].ty {
                    Ty::DArrU => {
                        match t {
                            Ty::I64 | Ty::Bool | Ty::Date | Ty::Dyn => { env[kp].ty = Ty::DArr; false }
                            Ty::DArr | Ty::DArrU => { env[kp].ty = Ty::DArr2; true }
                            // A string pins an array of strings; an owned
                            // string moves in, a rodata one is copied.
                            Ty::Str | Ty::StrOwn => { env[kp].ty = Ty::DArrS; t == Ty::StrOwn }
                            _ => return Err(format!("line {}: `AAdd` grows with integer, string or dynamic-array elements in this increment", n)),
                        }
                    }
                    Ty::DArrS => {
                        if !matches!(t, Ty::Str | Ty::StrOwn) {
                            return Err(format!("line {}: the elements of `{}` are strings", n, id));
                        }
                        t == Ty::StrOwn
                    }
                    Ty::DArr => {
                        // Elements are tagged values: an i64 or a Dyn (NIL
                        // included) both store with their tag.
                        if !matches!(t, Ty::I64 | Ty::Bool | Ty::Date | Ty::Dyn) && !(timestamp::flat_mixed() && matches!(t,Ty::Str|Ty::StrOwn)) {
                            return Err(format!("line {}: the elements of `{}` are tagged scalars (integer, logical, date or NIL)", n, id));
                        }
                        false
                    }
                    Ty::DArr2 => {
                        // A dynamic value MOVES in; a static literal
                        // materializes as a dynamic child (the borrowed
                        // middle of a three-level array grows this way -
                        // oracle hk94).
                        if !matches!(t, Ty::DArr | Ty::Arr(_)) {
                            return Err(format!("line {}: the elements of `{}` are dynamic arrays", n, id));
                        }
                        true
                    }
                    _ => unreachable!(),
                };
                if moves {
                    if let Expr::Var(v) = e {
                        if v == id {
                            return Err(format!("line {}: cannot insert `{}` into itself", n, id));
                        }
                    }
                    apply_moves(e, env, sigs, true);
                    if env[kp].moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                } else {
                    apply_moves(e, env, sigs, false);
                    if env[kp].moved {
                        return Err(format!("line {}: use of moved value `{}`", n, id));
                    }
                }
                }
            }
            Stmt::AAddSub(..) | Stmt::ASize(..) | Stmt::AIns(..) | Stmt::ADel(..) | Stmt::AFill(..) | Stmt::ASizeSub(..) | Stmt::AAddSub2(..) | Stmt::ASizeSub2(..) | Stmt::AAddSub3(..) | Stmt::ASizeSub3(..) => {
                check_stmt_aaddsub_asizesub3::check_stmt_aaddsub_asizesub3(s, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            }
            Stmt::HDel(..) | Stmt::HDelAt(..) | Stmt::HClear(..) | Stmt::HFill(..) | Stmt::HSetCaseMatch(..) | Stmt::HSet(..) | Stmt::HCopy(..) | Stmt::HMerge(..) => {
                check_stmt_hdel_hmerge::check_stmt_hdel_hmerge(s, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            }
            Stmt::ArrSet(..) | Stmt::ArrSet2(..) | Stmt::ArrSet3(..) | Stmt::ArrSet4(..) | Stmt::MemvarUse(..) | Stmt::MemvarDecl(..) | Stmt::MemvarSet(..) => {
                check_stmt_arrset_memvarset::check_stmt_arrset_memvarset(s, env, sigs, ret, ctxs, dyn_names, byref_names, mixed_finally_line)?;
            }
            Stmt::Assign(n, id, e) => {
                if let Expr::Var(src) = e {
                    let arr = |nm: &String| env.iter().rev().find(|v| v.name == *nm).map_or(false, |v| matches!(v.ty, Ty::Arr(_)));
                    if arr(id) && arr(src) {
                        if let Some(m) = alias_hazard(*n, id, src) { return Err(m); }
                    }
                }
                if env.iter().rev().find(|v| v.name == *id).map_or(false, |v| v.ty == Ty::Dyn) { allow_mixed_iif(e); }
                if env.iter().rev().find(|v| v.name == *id).map_or(false, |v| v.ty == Ty::Dyn) { mark_dynplus(e, env, sigs, *n); }
                // S4: a Dyn copy of a shared module array aliases the
                // same object; register the target as a shared-array name.
                if let Expr::Var(src) = e {
                    if is_sarr(src) { module_static::note_alias(id); }
                }
                // S4: whole-array reassignment of a shared module array
                // replaces the canonical object (probe p8). Until the
                // rebuild arm (fresh descriptor + old reference becomes
                // registry garbage) lands, a literal rebuild is a NAMED
                // rejection - never a silent tag-8 store (measured:
                // `a := {9,9,9}` miscompiled before this guard).
                if is_sarr(id) && matches!(e, Expr::ArrLit(_) | Expr::DArrNew) {
                    // S4 rebuild: the literal materializes a FRESH object
                    // and the slot's reference is replaced (the old object
                    // is registry garbage; aliases keep it - probe p8).
                    // Constants only, same shape as the STATIC initializer.
                    let const_lit = matches!(e, Expr::DArrNew) || const_array_init::const_array_init(e) || (shared_local::active()&&shared_local::literal(e));
                    if !const_lit {
                        return Err(format!("line {}: rebuilding the shared module array `{}` takes a literal of constants (integers, logicals, strings, NIL or nested constant literals) in this increment", n, id));
                    }
                }
                if static_dyn(id) {
                    if module_static::has_string_slots()
                        && !module_static::closed_store(module_static::current(id) == Some(Ty::RefDyn), e) {
                        return Err(format!("line {}: {}", n, module_static::CLOSED_STORE));
                    }
                    if module_static::current(id)==Some(Ty::RefDyn) && matches!(e,Expr::ArrLit(_)|Expr::DArrNew){return Err(format!("line {}: module STATIC NIL scalar cannot store an array in this increment",n));}
                    let vals:Vec<&Expr>=if let Expr::ArrLit(es)=e {es.iter().collect()}else{vec![e]};
                    for v in vals {
                        let t=type_expr(v,env,sigs,*n)?;
                        let string_literal = module_static::current(id) == Some(Ty::RefDyn)
                            && matches!(v, Expr::Str(_)) && t == Ty::Str;
                        if !string_literal && !matches!(t,Ty::I64|Ty::Bool|Ty::Dyn) {
                            return Err(format!("line {}: persistent tagged STATIC currently stores integer/logical/NIL scalar values or arrays of these expressions only",n));
                        }
                        apply_moves(v,env,sigs,false);
                    }
                    continue;
                }

                // ains piece 1a: same guard as `local` - a DArrDyn cell
                // read cannot be stored (the cell owns its payload).
                if let Expr::Index(v, _) = e {
                    // S4: a shared module array cell CAN be stored: the
                    // init boundary-clones scalars/strings and a tag-16
                    // cell passes as a shared reference (Harbour alias).
                    if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArrDyn | Ty::Dyn) && !is_sarr(v)) {
                        return Err(format!("line {}: storing a cell of the mixed array `{}` into a variable is not in this increment (the cell owns its payload; use it in place: printing, ValType, HB_ISNUMERIC/HB_ISARRAY)", n, v));
                    }
                }
                // RHS is evaluated first. Only the AOT copy route below
                // borrows a source local in a direct string assignment.
                let t = type_expr(e, env, sigs, *n)?;
                let llvm_str_copy = LLVM_STRING_COPY.with(|v| v.get())
                    && matches!(e, Expr::Var(src) if src != id
                        && env.iter().any(|x| x.name == *src && matches!(x.ty, Ty::Str | Ty::StrOwn) && !x.byref)
                        && !CUR_PARAMS.with(|p| p.borrow().iter().any(|x| x == src || x == id)))
                    && env.iter().any(|x| x.name == *id && matches!(x.ty, Ty::Str | Ty::StrOwn) && !x.byref);
                if let Expr::Var(v) = e {
                    if *v != *id {
                        if let Some(_) = env.iter().find(|x| x.name == *v && x.byref && matches!(x.ty, Ty::Str | Ty::StrOwn) && module_static::current(&x.name) != Some(Ty::StrOwn)) {
                            return Err(format!("line {}: copying borrowed parameter `{}` by move is not Harbour semantics; derive a value instead (for example a concatenation)", n, v));
                        }
                    }
                }
                apply_moves(e, env, sigs, !llvm_str_copy);
                let idx = match env.iter().position(|v| v.name == *id) {
                    Some(k) => k,
                    None => return Err(format!("line {}: assignment to undeclared variable `{}` (declare it with `local` first)", n, id)),
                };
                if env[idx].ro {
                    return Err(format!("line {}: cannot assign to the `for` loop variable `{}` (it advances only via the loop itself)", n, id));
                }
                if env[idx].ty == Ty::NumLocal && matches!(t,Ty::I64|Ty::F64|Ty::NumLocal) {
                    // Executed stores, not the prescan, select the runtime kind.
                } else if env[idx].ty == Ty::DArrU && matches!(t, Ty::DArr | Ty::DArr2 | Ty::DArrDyn) {
                    // Assigning a pinned dynamic array pins the empty `{}`.
                    env[idx].ty = t;
                } else if timestamp::flat_mixed() && env[idx].ty==Ty::DArr && t==Ty::DArrU && matches!(e,Expr::DArrNew) {
                    // Empty reinitialization keeps the established tagged element family.
                } else if env[idx].ty == Ty::Dyn && matches!(t, Ty::I64 | Ty::Bool | Ty::Dyn | Ty::Str | Ty::StrOwn | Ty::F64) {
                    // Dyn slot: an i64 is tagged in, a Dyn is copied (probe
                    // n2: reassignment re-tags a live variable), a string
                    // becomes an OWNED tag-4 casilla (hk242): a literal is
                    // cloned at the boundary, an owned value moves in.
                } else if env[idx].ty == Ty::Dyn && matches!(e, Expr::ArrLit(es) if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_)))) {
                    // ains P2 stage 1 (contract 31Oct): a bare LOCAL (Dyn
                    // slot) receives an all-scalar-LITERAL array literal.
                    // Dedicated shape-based acceptance - type_expr must not
                    // widen it into a generic family; the slot keeps
                    // Ty::Dyn and the value installs as an OWNED tag-8
                    // Dyn-cell array (8-byte count header, DATA pointer).
                } else if env[idx].ty == Ty::Dyn && is_sarr(id) && matches!(e, Expr::ArrLit(_) | Expr::DArrNew) {
                    // S4 rebuild of a shared module array from a (possibly
                    // NESTED) constant literal: the sarr arm above already
                    // validated constness. The slot stays Dyn; codegen
                    // emits the fresh descriptor and replaces the canonical
                    // reference - never the tag-8 bare-local install.
                } else if env[idx].ty == Ty::Dyn && matches!(e, Expr::ArrLit(_)) {
                    return Err(format!("line {}: an array assigned to a bare local holds scalar literals only in this stage (no nested arrays, computed items or calls)", n));
                } else if env[idx].ty == Ty::I64 && t == Ty::Dyn {
                    // i64 slot receiving a Dyn: the tag is checked at
                    // runtime (NIL payload -> clean type error).
                } else if env[idx].ty == Ty::StrOwn && t == Ty::Dyn && has_dbf_read(e) {
                    // String slot receiving a DBF field read (issue #1 x3,
                    // `c := T->CCOD`): a character field is an owned tag-4
                    // cell that moves in; any other field type is a clean
                    // runtime type error.
                } else if env[idx].ty == Ty::StrOwn && t == Ty::Str {
                    // rodata literal into an owned slot (hk225): the
                    // assignment boundary hands over an owned copy, same
                    // contract as a rodata argument to an owned parameter.
                } else if let (Ty::Block(oa, ok), Ty::Block(na, nk)) = (env[idx].ty, t) {
                    // This arm matches EVERY block-to-block assignment,
                    // equal types included: same arity AND same return kind
                    // is a plain reassignment (verifier 13:32: b := {||11};
                    // b := {||22} is Harbour-valid; QOutA -> QOutB inside a
                    // branch is not a mix). Only a real difference errors:
                    // same arity with a different kind names the mix, an
                    // arity change is a generic mismatch.
                    if oa == na && ok != nk {
                        return Err(format!("line {}: `{}` would hold both integer- and NIL-returning codeblocks; that mix is not representable in this increment", n, id));
                    }
                    if oa != na {
                        return Err(format!("line {}: type mismatch in assignment to `{}`", n, id));
                    }
                } else if let (Ty::Obj(b), Ty::Obj(d)) = (env[idx].ty, t) {
                    // Object assignment SHARES (registered semantics); the
                    // value's class must be the slot's class or a
                    // descendant (single inheritance).
                    if !class_is_a(d, b) {
                        return Err(format!("line {}: type mismatch in assignment to `{}` (a `{}` is not a `{}`)", n, id, class_name(d), class_name(b)));
                    }
                } else if env[idx].ty == Ty::Dyn && env[idx].byref && matches!(t, Ty::Obj(_)) && CUR_FN.with(|c| enum_protocol_method(&c.borrow())) {
                    return Err(format!("line {}: an object written into the enumerator variable `{}` of an object `for each` protocol method is not in this increment (the by-ref store has no object form; strings, integers, floats and logicals work)", n, id));
                } else if env[idx].ty == Ty::Dyn && matches!(t, Ty::Obj(_)) && !env[idx].byref && env[idx].kd {
                    // Front (b): the slot was pre-scanned as holding
                    // objects of unrelated classes; it STAYS the tagged
                    // union and the store shares the reference (same
                    // shape as an object argument in a Dyn parameter).
                } else if env[idx].ty == Ty::Dyn && matches!(t, Ty::Obj(_)) {
                    // Harbour idiom `local o; o := TClass()`: the Dyn
                    // local NARROWS to an object slot (8-byte casilla).
                    // From here on it takes only that class (or NIL).
                    env[idx].ty = t;
                    // Recorded AT the narrowing: inside a loop body the
                    // final env never sees it (p25).
                    if let Ty::Obj(ci) = t {
                        OBJ_NARROW.with(|m| { m.borrow_mut().insert((CUR_FN.with(|c| c.borrow().clone()), id.clone()), ci); });
                    }
                } else if matches!(env[idx].ty, Ty::Obj(_)) && matches!(e, Expr::Nil) {
                    // `o := NIL` releases the reference; the slot stays
                    // object-typed (codegen stores a null pointer).
                } else if matches!(env[idx].ty, Ty::Obj(_)) {
                    return Err(format!("line {}: `{}` is object-typed; reassigning it to a non-object value is not in this increment (declare a separate local, or `o := NIL` to release)", n, id));
                } else if matches!((env[idx].ty, t), (Ty::Date, Ty::I64))
                    || (matches!((env[idx].ty, t), (Ty::I64, Ty::Date))
                        && (CUR_PARAMS.with(|c| c.borrow().contains(id))
                            || RETAGGED_DATE.with(|c| c.borrow().contains(&(CUR_FN.with(|f| f.borrow().clone()), id.clone()))))) {
                    // A date and an integer share the plain 8-byte scalar
                    // slot: a straight-line reassignment re-tags the slot
                    // (Harbour re-tags the cell dynamically; the difference
                    // of two dates is an integer). The reverse direction is
                    // a parameter privilege (its caller can pass either
                    // kind; hbnf re-tags date parameters); for a local it
                    // stays rejected (t1667). Branches and loops must agree
                    // on the tag - the joins below handle the rest.
                    if matches!((env[idx].ty, t), (Ty::Date, Ty::I64)) {
                        // A date-born slot may take its date tag back later
                        // (a round trip); an integer-born slot may not
                        // (t1667).
                        RETAGGED_DATE.with(|c| c.borrow_mut().push((CUR_FN.with(|f| f.borrow().clone()), id.clone())));
                    }
                    env[idx].ty = t;
                    env[idx].moved = false;
                } else if llvm_str_copy && env[idx].ty == Ty::Str && t == Ty::StrOwn {
                    // LLVM route only: a constant-born string slot receives
                    // an owned string local as a deep copy (rt_strcpy); the
                    // source keeps its value. Other routes keep the mismatch.
                } else if env[idx].ty != t {
                    if module_static::is_module_binding(id) {
                        // Probe pA6b: Harbour re-tags STATIC cells
                        // dynamically - `STATIC o := 0` followed by
                        // `o := T():New()` RUNS there (prints 3). Our
                        // module statics keep the scalar type of the
                        // folded initializer, so this assignment cannot
                        // be a type error: it is a registered limit.
                        return Err(format!("line {}: module STATIC `{}` keeps the scalar type of its folded initializer in this increment (Harbour re-tags STATIC cells dynamically; assigning a value of another kind runs there) - registered limit, no silent re-tag", n, id));
                    }
                    if matches!(e, Expr::Call(f, _) if is_builtin(f, "hb_hkeys") || is_builtin(f, "hb_hvalues")) {
                        return Err(format!("line {}: `{}` can receive hb_HKeys/hb_HValues only as a bare LOCAL whose every store is that one call, with a store before every read (typed array slot); this shape is a named limit in this increment", n, id));
                    }
                    return Err(format!("line {}: type mismatch in assignment to `{}`", n, id));
                }
                // Reassignment makes a moved variable live again (Rust too).
                env[idx].moved = false;
            }
        }
        vas::observe(env);
    }
    Ok(falls)
}

// If `e` is a plain variable of type Str, using it as an initializer or a
// return value MOVES it (ownership transfer). Mark it moved.
// Mark moved-out heap vars (strings, dynamic arrays). `moving` is true where
// the position consumes the value (a local/assign/return root expression, an
// owned argument slot); a bare var in a comparison, arithmetic, index or
// len() only borrows. Call arguments move when the callee's parameter owns
// the value (string or dynamic array), like Rust String/Vec passed by value.
// i64 and codeblocks never move (Copy).
fn apply_moves(e: &Expr, env: &mut [Local], sigs: &[Sig], moving: bool) {
    apply_moves_dispatch::apply_moves_dispatch(e, env, sigs, moving)
}

// ---------------------------------------------------------------------------
// Escape analysis (Goose-hybrid increment I1; design doc
// docs/harbourrust-goose-hybrid-design.md, "Incremento 1 - Analisis de
// escape en el checker"). A PURE post-convergence pass: it classifies
// every parameter and local of each function as ESC (its payload can
// outlive the function frame) or NOESC (it provably dies with the frame),
// plus two annotations the scope-arena increment (I2) will consume:
// crosses_scope (the value's lifetime extends into an OUTER syntactic
// scope, e.g. a loop temp stored into a function-level container: not
// rewindable at the inner scope's exit) and declared_in_loop. Desconocido
// always folds into ESC. The pass emits no code and changes no decision of
// any other pass; the classification map is the artifact. Flags:
// --no-escape-analysis omits the pass; HBC_ESCAPE_DUMP=1 prints the map.
//
// Soundness rule. A payload leaves the frame only when OWNERSHIP leaves
// it, and ownership transfer in this compiler is exactly what apply_moves
// marks. This pass re-runs the checker's own apply_moves on a scratch
// environment carrying the CONVERGED final types (obtained by re-checking
// each function once against a cloned signature table), mirroring the
// per-position `moving` flags check_stmts uses (value-storing positions
// true, reading positions false), so this walk cannot drift from the
// ownership walk. Clone-semantics uses do not move the payload and are not
// escapes: Dyn values are cloned at boundaries (cg_dyn_clone_if_str) and
// the Extend C boundary reads its arguments (apply_moves' EXTERNS arm).
// There is deliberately NO interprocedural retention inference: an owned
// move into ANY call classifies ESC, and the borrow exceptions (aview /
// borrowed cells / string_iter_copy / read-only builtins) are the
// converged Sig flags and the checker's own apply_moves decisions. Call
// cycles therefore need no cutting: recursion, direct or mutual, is ESC by
// the generic rule, as the design doc's conservative cases demand.
// ---------------------------------------------------------------------------

#[derive(Clone, Copy, PartialEq, Debug)]
enum EscClass { Esc, NoEsc }

struct EscEntry {
    root: String,       // union-find class root (I2 groups eligibility per class)
    name: String,
    ty: Option<Ty>,   // None: declared inside a branch/loop body (the checker's branch envs merge moved flags only, not declarations); treated as heap-relevant
    is_param: bool,
    class: EscClass,
    reason: String,        // first ESC reason, in program order
    crosses_scope: bool,   // lifetime reaches an outer syntactic scope (I2: not rewindable at the inner scope exit)
    declared_in_loop: bool,
}

// Where the value of an expression goes. The bool carried alongside at the
// call sites is the checker's `moving` flag for that position.
enum EscCtx {
    Transfer(String),      // assignment root: the value moves INTO local `String` (union, not escape)
    Escape(&'static str),  // the value leaves the frame at this position
    Store(String),         // the value moves INTO container `String` (joins the container's lifetime)
    Observe,               // read-only position; only nested owned-call moves escape
}

struct EscPass<'a> {
    sigs: &'a [Sig],
    scratch: Vec<Local>,  // converged env clone; moved flags reset per expression
    outer_owned: std::collections::HashSet<String>, // params whose storage belongs to an outer frame (borrowed cells, views, @-slots, roots)
    parent: std::collections::HashMap<String, String>, // union-find over variable names
    marks: Vec<(String, String)>,  // (name, first reason) in program order
    crosses: std::collections::HashSet<String>,
    loop_decl: std::collections::HashSet<String>,
    decl: std::collections::HashMap<String, (usize, bool)>, // name -> (syntactic depth, declared in a loop body)
    order: Vec<String>,
    params: std::collections::HashSet<String>,
}

impl<'a> EscPass<'a> {
    fn note(&mut self, n: &str) {
        if !self.parent.contains_key(n) {
            self.parent.insert(n.to_string(), n.to_string());
            self.order.push(n.to_string());
        }
    }
    fn find(&mut self, n: &str) -> String {
        self.note(n);
        let mut r = n.to_string();
        loop {
            let p = self.parent[&r].clone();
            if p == r { break; }
            r = p;
        }
        let mut c = n.to_string();
        while self.parent[&c] != r {
            let next = self.parent[&c].clone();
            self.parent.insert(c.clone(), r.clone());
            c = next;
        }
        r
    }
    fn union(&mut self, a: &str, b: &str) {
        let ra = self.find(a);
        let rb = self.find(b);
        if ra != rb { self.parent.insert(ra, rb); }
    }
    fn esc(&mut self, n: &str, reason: &str) {
        let r = self.find(n);
        if !self.marks.iter().any(|(m, _)| *m == r) {
            self.marks.push((r, reason.to_string()));
        }
    }
    fn ensure_scratch(&mut self, id: &str) {
        // A branch-local the checker's final env never merged (branch envs
        // merge moved flags, not declarations). Without a scratch slot
        // apply_moves cannot register its moves and its stores would
        // classify false-NOESC - the dangerous direction. A synthetic StrOwn
        // slot registers every move the value can make; any over-mark lands
        // on ESC, the safe side.
        if !self.scratch.iter().any(|v| v.name == id) {
            let ci = OBJ_NARROW.with(|m| m.borrow().get(&(CUR_FN.with(|c| c.borrow().clone()), id.to_string())).copied());
            let ty = ci.map(Ty::Obj).unwrap_or(Ty::StrOwn);
            self.scratch.push(Local { name: id.to_string(), ty, moved: false, ro: false, byref: false, kd: false });
        }
    }
    // Variables the checker's apply_moves can move, run on the scratch env
    // with the same `moving` flag the checker used at this position.
    fn moved_diff(&mut self, e: &Expr, moving: bool) -> Vec<String> {
        for v in self.scratch.iter_mut() { v.moved = false; }
        apply_moves(e, &mut self.scratch, self.sigs, moving);
        self.scratch.iter().filter(|v| v.moved).map(|v| v.name.clone()).collect()
    }
    // Variables whose MOVE at the root of `e` is a transfer into `e`'s own
    // value (the assigned target inherits them), not an escape: the
    // top-level variable itself, and the owned-string arms of a top-level
    // iif (apply_moves moves the taken arm; statically either can move).
    fn transfer_vars(e: &Expr) -> Vec<String> {
        match e {
            Expr::Var(x) => vec![x.clone()],
            Expr::Call(id, args) if is_builtin(id, "iif") => {
                args[1..].iter().filter_map(|a| if let Expr::Var(v) = a { Some(v.clone()) } else { None }).collect()
            }
            _ => Vec::new(),
        }
    }
    fn process_expr(&mut self, e: &Expr, ctx: &EscCtx, moving: bool, depth: usize) {
        self.meta_walk(e, depth, matches!(ctx, EscCtx::Escape(_)));
        let moved = self.moved_diff(e, moving);
        match ctx {
            EscCtx::Transfer(t) => {
                let cand = Self::transfer_vars(e);
                for m in moved {
                    if cand.iter().any(|c| *c == m) {
                        if self.decl.get(t).map_or(false, |(d, _)| *d < depth) { self.crosses.insert(m.clone()); }
                        self.union(&m, t);
                    } else {
                        self.esc(&m, "moved into a call argument");
                    }
                }
            }
            EscCtx::Escape(r) => {
                for m in moved { self.esc(&m, r); }
            }
            EscCtx::Store(c) => {
                let cand = if moving { Self::transfer_vars(e) } else { Vec::new() };
                let outer = self.outer_owned.contains(c);
                for m in moved {
                    if cand.iter().any(|x| *x == m) {
                        if outer {
                            self.esc(&m, "stored into a container owned by an outer frame");
                        } else {
                            if self.decl.get(c).map_or(false, |(d, _)| *d < depth) { self.crosses.insert(m.clone()); }
                            self.union(&m, c);
                        }
                    } else {
                        self.esc(&m, "moved into a call argument");
                    }
                }
            }
            EscCtx::Observe => {
                for m in moved { self.esc(&m, "moved into a call argument"); }
            }
        }
    }
    // Nested assignments and by-reference arguments hide from the
    // statement-level move scan (apply_moves has no Set arm and `@` never
    // moves), so they are walked out explicitly. A Set target inside a
    // RETURNED expression is also marked: its new content leaves the frame.
    fn meta_walk(&mut self, e: &Expr, depth: usize, in_leaving: bool) {
        match e {
            Expr::Set(id, rhs) => {
                self.note(id);
                self.decl.entry(id.clone()).or_insert((depth, false));
                self.ensure_scratch(id);
                if in_leaving { self.esc(id, "assigned inside a returned expression"); }
                self.process_expr(rhs, &EscCtx::Transfer(id.clone()), true, depth);
            }
            Expr::ByRef(v) => self.esc(v, "passed by reference (`@`)"),
            Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { self.meta_walk(x, depth, in_leaving); } }
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => {
                self.meta_walk(a, depth, in_leaving);
                self.meta_walk(b, depth, in_leaving);
            }
            Expr::LNot(a) => self.meta_walk(a, depth, in_leaving),
            Expr::Call(_, args) => { for a in args { self.meta_walk(a, depth, in_leaving); } }
            Expr::Index(_, a) => self.meta_walk(a, depth, in_leaving),
            Expr::Index2(_, a, b) => { self.meta_walk(a, depth, in_leaving); self.meta_walk(b, depth, in_leaving); }
            Expr::Index3(_, a, b, c) => { self.meta_walk(a, depth, in_leaving); self.meta_walk(b, depth, in_leaving); self.meta_walk(c, depth, in_leaving); }
            Expr::Index4(_, a, b, c, d) => { self.meta_walk(a, depth, in_leaving); self.meta_walk(b, depth, in_leaving); self.meta_walk(c, depth, in_leaving); self.meta_walk(d, depth, in_leaving); }
            Expr::IdxCompound(_, ie, _, re) => { self.meta_walk(ie, depth, in_leaving); self.meta_walk(re, depth, in_leaving); }
            Expr::HashLit(ps) => { for (k, v) in ps { self.meta_walk(k, depth, in_leaving); self.meta_walk(v, depth, in_leaving); } }
            Expr::BlockLit(_, _, body) => {
                // Captures are a named rejection in this increment, so no
                // local can be referenced here; mark defensively anyway.
                let mut fv = Vec::new();
                for b in body { free_vars(b, &mut fv); }
                for v in fv {
                    if self.decl.contains_key(&v) || self.scratch.iter().any(|x| x.name == v) {
                        self.esc(&v, "captured by a codeblock");
                    }
                }
                for b in body { self.meta_walk(b, depth, in_leaving); }
            }
            Expr::Send(o, name, args) => {
                self.meta_walk(o, depth, in_leaving);
                for a in args { self.meta_walk(a, depth, in_leaving); }
                // apply_moves has no Send arm. Mirror codegen's leading-Self
                // internal call to catch owned moves hidden in method args.
                let recv_ty = type_expr(o, &mut self.scratch.clone(), &mut self.sigs.to_vec(), 0);
                if let Ok(Ty::Obj(ci)) = recv_ty {
                    if let Some((_, fname)) = method_lookup(ci, &name.to_lowercase()) {
                        let mut actual = vec![(**o).clone()];
                        actual.extend(args.iter().cloned());
                        let call = Expr::Call(fname, actual);
                        for n in self.moved_diff(&call, false) {
                            self.esc(&n, "moved into a method argument");
                        }
                    }
                } else {
                    // A receiver that cannot be retyped supplies no proof.
                    for v in self.scratch.clone() { self.esc(&v.name, "unresolved method receiver (conservative)"); }
                }
            }
            _ => {}
        }
    }
    fn walk(&mut self, stmts: &[Stmt], depth: usize, in_loop: bool) {
        for s in stmts {
            match s {
                Stmt::MemvarDecl(_,_,id)|Stmt::MemvarUse(_,id)=>{self.note(id);self.esc(id,"MEMVAR resolver binding");},
                Stmt::Try(_, b, c, f) => {
                    // Bodies are ordinary branches for escape purposes; the
                    // pending exception binds a Dyn the runtime produced.
                    self.walk(b, depth, in_loop);
                    if let Some((v, cb)) = c {
                        if let Some(id) = v {
                            self.note(id);
                            self.decl.entry(id.clone()).or_insert((depth, in_loop));
                        }
                        self.walk(cb, depth, in_loop);
                    }
                    if let Some(fb) = f { self.walk(fb, depth, in_loop); }
                }
                Stmt::CatchBind(..) => {}
                Stmt::Break(_, e) => { self.process_expr(e, &EscCtx::Transfer("break".to_string()), true, depth); }
                Stmt::Local(_, id, e) => {
                    self.note(id);
                    self.decl.insert(id.clone(), (depth, in_loop));
                    if in_loop { self.loop_decl.insert(id.clone()); }
                    self.ensure_scratch(id);
                    if module_static::string_value(e) { self.esc(id, "heap copy of persistent module string"); }
                    self.process_expr(e, &EscCtx::Transfer(id.clone()), true, depth);
                }
                Stmt::Static(_, id, e) => {
                    // Process-owned slot: anything it holds outlives the frame.
                    self.note(id);
                    self.decl.insert(id.clone(), (depth, in_loop));
                    self.esc(id, "process-owned STATIC");
                    self.process_expr(e, &EscCtx::Observe, false, depth);
                }
                Stmt::Assign(_, id, e) | Stmt::MemvarSet(_, _, id, e) => {
                    self.note(id);
                    if module_static::string_value(e) { self.esc(id, "heap copy of persistent module string"); }
                    if static_dyn(id) {
                        // Persistent tagged slot: values are stored per
                        // element without moving (the checker's static_dyn
                        // arm); the CONTENT is process-owned, so the source
                        // variable's value leaves the frame.
                        self.esc(id, "process-owned STATIC");
                        if let Expr::Var(v) = e { if v != id { self.esc(v, "stored into a process-owned STATIC"); } }
                        self.process_expr(e, &EscCtx::Observe, false, depth);
                    } else {
                        if self.decl.get(id).map_or(false, |(d, _)| *d < depth) { self.crosses.insert(id.clone()); }
                        self.process_expr(e, &EscCtx::Transfer(id.clone()), true, depth);
                    }
                }
                Stmt::Print(_, es, _) => { for e in es { self.process_expr(e, &EscCtx::Observe, false, depth); } }
                Stmt::Ret(_, oe) => {
                    if let Some(e) = oe { self.process_expr(e, &EscCtx::Escape("returned"), true, depth); }
                }
                Stmt::If(_, c, t, el) => {
                    self.process_expr(c, &EscCtx::Observe, false, depth);
                    self.walk(t, depth + 1, in_loop);
                    self.walk(el, depth + 1, in_loop);
                }
                Stmt::While(_, c, b) => {
                    self.process_expr(c, &EscCtx::Observe, false, depth);
                    self.walk(b, depth + 1, true);
                }
                Stmt::For(_, v, a, b, c, body) => {
                    self.process_expr(c, &EscCtx::Observe, false, depth);
                    self.process_expr(a, &EscCtx::Observe, false, depth);
                    self.process_expr(b, &EscCtx::Observe, false, depth);
                    self.note(v);
                    // A `for` over an already-declared local reuses that
                    // slot; only an implicit loop variable is loop-local.
                    if !self.decl.contains_key(v) { self.loop_decl.insert(v.clone()); }
                    self.decl.entry(v.clone()).or_insert((depth + 1, true));
                    self.ensure_scratch(v);
                    self.walk(body, depth + 1, true);
                }
                Stmt::ForEach(_, v, coll, body, _) => {
                    self.process_expr(coll, &EscCtx::Observe, false, depth);
                    self.note(v);
                    if !self.decl.contains_key(v) { self.loop_decl.insert(v.clone()); }
                    self.decl.entry(v.clone()).or_insert((depth + 1, true));
                    self.ensure_scratch(v);
                    self.walk(body, depth + 1, true);
                }
                Stmt::ForEachMulti(_, vs, colls, body, _) => {
                    for coll in colls { self.process_expr(coll, &EscCtx::Observe, false, depth); }
                    for v in vs {
                        self.note(v);
                        if !self.decl.contains_key(v) { self.loop_decl.insert(v.clone()); }
                        self.decl.entry(v.clone()).or_insert((depth + 1, true));
                        self.ensure_scratch(v);
                    }
                    self.walk(body, depth + 1, true);
                }
                Stmt::Switch(_, sel, arms, oth) => {
                    self.process_expr(sel, &EscCtx::Observe, false, depth);
                    for (_, _, b) in arms { self.walk(b, depth + 1, in_loop); }
                    if let Some((_, b)) = oth { self.walk(b, depth + 1, in_loop); }
                }
                Stmt::Exit(_) | Stmt::Loop(_) => {}
                Stmt::CallStmt(_, e) => self.process_expr(e, &EscCtx::Escape("moved into a call"), true, depth),
                Stmt::SendStmt(_, e) => self.process_expr(e, &EscCtx::Observe, false, depth),
                Stmt::SelfSet(_, _, e) => self.process_expr(e, &EscCtx::Escape("stored into an object field"), true, depth),
                Stmt::SendSet(_, o, _, e) => {
                    self.process_expr(o, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Escape("stored into an object field"), true, depth);
                }
                Stmt::AAdd(_, id, e) => self.process_expr(e, &EscCtx::Store(id.clone()), true, depth),
                Stmt::AAddSub(_, id, ie, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), true, depth);
                }
                Stmt::AAddSub2(_, id, ie, ie2, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    // The checker's flag is false here (hk105/pr8 family):
                    // the stored scalar clones, nothing moves at the root.
                    self.process_expr(e, &EscCtx::Store(id.clone()), false, depth);
                }
                Stmt::AAddSub3(_, id, ie, ie2, ie3, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(ie3, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), false, depth);
                }
                Stmt::ASize(_, _, e) => self.process_expr(e, &EscCtx::Observe, false, depth),
                Stmt::ASizeSub(_, _, ie, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Observe, false, depth);
                }
                Stmt::ASizeSub2(_, _, ie, ie2, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Observe, false, depth);
                }
                Stmt::ASizeSub3(_, _, ie, ie2, ie3, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(ie3, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Observe, false, depth);
                }
                Stmt::AIns(_, _, ie) | Stmt::ADel(_, _, ie) => self.process_expr(ie, &EscCtx::Observe, false, depth),
                Stmt::AFill(_, _, e, se, ce) => {
                    // The fill value is cloned per cell (checker flag false).
                    self.process_expr(e, &EscCtx::Observe, false, depth);
                    if let Some(x) = se { self.process_expr(x, &EscCtx::Observe, false, depth); }
                    if let Some(x) = ce { self.process_expr(x, &EscCtx::Observe, false, depth); }
                }
                Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e) => self.process_expr(e, &EscCtx::Observe, false, depth),
                Stmt::HClear(..) => {}
                Stmt::HFill(_, _, e) => self.process_expr(e, &EscCtx::Observe, false, depth),
                Stmt::HMerge(_, _, _) => {
                    // Entries are copied during the upsert; nothing moves.
                }
                Stmt::HCopy(_, _, _, se, ce) => {
                    if let Some(x) = se { self.process_expr(x, &EscCtx::Observe, false, depth); }
                    if let Some(x) = ce { self.process_expr(x, &EscCtx::Observe, false, depth); }
                }
                Stmt::HSet(_, id, ke, ve) => {
                    self.process_expr(ke, &EscCtx::Observe, false, depth);
                    self.process_expr(ve, &EscCtx::Store(id.clone()), true, depth);
                }
                Stmt::HSetCaseMatch(_, _, e) => self.process_expr(e, &EscCtx::Escape("moved at hb_HSetCaseMatch"), true, depth),
                Stmt::ArrSet(_, id, ie, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), true, depth);
                }
                Stmt::ArrSet2(_, id, ie, ie2, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), true, depth);
                }
                Stmt::ArrSet3(_, id, ie, ie2, ie3, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(ie3, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), true, depth);
                }
                Stmt::ArrSet4(_, id, ie, ie2, ie3, ie4, e) => {
                    self.process_expr(ie, &EscCtx::Observe, false, depth);
                    self.process_expr(ie2, &EscCtx::Observe, false, depth);
                    self.process_expr(ie3, &EscCtx::Observe, false, depth);
                    self.process_expr(ie4, &EscCtx::Observe, false, depth);
                    self.process_expr(e, &EscCtx::Store(id.clone()), true, depth);
                }
            }
        }
    }
    fn finish(mut self) -> Vec<EscEntry> {
        // Obj values share payloads through retain, not apply_moves. The
        // present map has no alias proof for them: never infer arena safety.
        for v in self.scratch.clone() {
            if matches!(v.ty, Ty::Obj(_)) {
                self.esc(&v.name, "shared object (conservative)");
            }
        }
        // Aggregate marks/annotations to the final union roots: any member's
        // mark escapes the whole class, any member's annotation annotates it
        // (I2 places a merged value at the outermost scope any member needs).
        let mut root_reason: Vec<(String, String)> = Vec::new();
        let marks = std::mem::take(&mut self.marks);
        for (n, r) in marks {
            let root = self.find(&n);
            if !root_reason.iter().any(|(rr, _)| *rr == root) { root_reason.push((root, r)); }
        }
        // Scope annotations stay PER NAME: they describe each variable's own
        // allocation site (I2 keys arena placement on the creating variable:
        // a crossing value is placed in the outer zone it needs), while the
        // ESC mark is a property of the whole merged class above.
        let order = self.order.clone();
        let mut out = Vec::new();
        for n in order {
            let root = self.find(&n);
            let (class, reason) = match root_reason.iter().find(|(rr, _)| *rr == root) {
                Some((_, r)) => (EscClass::Esc, r.clone()),
                None => (EscClass::NoEsc, String::new()),
            };
            let ty = self.scratch.iter().find(|v| v.name == n).map(|v| v.ty);
            let is_param = self.params.contains(&n);
            let crosses_scope = self.crosses.contains(&n);
            let declared_in_loop = self.loop_decl.contains(&n);
            out.push(EscEntry { root, ty, is_param, name: n, class, reason, crosses_scope, declared_in_loop });
        }
        out
    }
}

struct EscReport { fname: String, entries: Vec<EscEntry>, recheck_ok: bool }

impl EscReport {
    fn dump(&self) {
        let esc = self.entries.iter().filter(|e| e.class == EscClass::Esc).count();
        let noesc = self.entries.len() - esc;
        eprintln!("escape {}: {} esc, {} noesc{}", self.fname, esc, noesc, if self.recheck_ok { "" } else { " (checker re-run failed: all-conservative fallback)" });
        for e in &self.entries {
            let ty = match e.ty { Some(t) => format!("{:?}", t), None => "?".to_string() };
            let kind = if e.is_param { "param" } else { "local" };
            match e.class {
                EscClass::Esc => eprintln!("  {} {} {} -> ESC ({})", kind, e.name, ty, e.reason),
                EscClass::NoEsc => eprintln!("  {} {} {} -> NOESC{}{}", kind, e.name, ty,
                    if e.crosses_scope { " [crosses-scope]" } else { "" },
                    if e.declared_in_loop { " [loop-local]" } else { "" }),
            }
        }
    }
}

// The pass entry point. Re-checks each function once against a cloned
// signature table to obtain the checker's OWN converged environment (final
// types per local; zero type replay), then walks the statements. A re-check
// of a converged program cannot fail; on the impossible error the function
// conservatively reports every known variable ESC.
fn escape_analysis(
    funcs: &[Func],
    sigs: &[Sig],
    byref_params: &std::collections::HashMap<String, Vec<usize>>,
    byref_locals: &std::collections::HashMap<String, std::collections::HashSet<String>>,
) -> Vec<EscReport> {
    escape_analysis_dispatch::escape_analysis_dispatch(funcs, sigs, byref_params, byref_locals)
}


// ---------------------------------------------------------------------------
// Arena eligibility (Goose-hybrid increment I2; design doc
// docs/harbourrust-goose-hybrid-design.md, "Incremento 2 - arena por
// ambito"). Consumes the I1 classification map per UNION CLASS: a class is
// eligible only when every member is a NoEsc, non-param, StrOwn,
// non-crossing local and EVERY producer into any member is internal
// (literal/concat/builtin/array-copy roots). Disqualifiers, each verified
// against the codegen path that would break:
//   - a user or Extend call root (`s := f()`): the payload arrives already
//     allocated OUTSIDE the arena, so the slot would mix arena and general
//     payloads under suppressed frees (the review condition);
//   - a Dyn-typed root (cg_dyn_clone_if_str boundary clone): the clone
//     destination is reserved general by design;
//   - the hbc_strgrow self-append shape (`s := s + e`, exact cg_stmts
//     condition): strgrow FREES the old mapping internally on realloc, and
//     an arena pointer there would reach munmap (hbc_os_bad);
//   - a loop-local member used after its loop: per-iteration rewind would
//     dangle it. Loop-local classes route per-iteration (mark/rewind at the
//     loop that declares them); every other eligible class routes to the
//     function zone (enter/leave at the frame edges).
// The map is inert until codegen consumes it.
// ---------------------------------------------------------------------------

#[derive(Default, Clone)]
struct ArenaFn {
    fn_zone: std::collections::HashSet<String>,
    loop_zone: std::collections::HashSet<String>,
    loops: std::collections::HashSet<usize>, // loop-head lines taking per-iteration mark/rewind
    // Loop-head line -> the class members declared in that loop: the
    // per-iteration rewind clears them to NIL, which is exactly Harbour's
    // re-initialization of a body-local on the next iteration.
    loop_members: std::collections::HashMap<usize, Vec<String>>,
}
impl ArenaFn {
    fn any(&self) -> bool { !self.fn_zone.is_empty() || !self.loop_zone.is_empty() }
    fn routed(&self, name: &str) -> bool { self.fn_zone.contains(name) || self.loop_zone.contains(name) }
}
fn arena_routed(name: &str) -> bool {
    ARENA_CUR.with(|c| c.borrow().as_ref().map_or(false, |a| a.routed(name)))
}
// Members of the eligible loop whose head is `line` (None when the loop
// has no arena routing or the arena is off).
fn arena_loop_members(line: usize) -> Option<Vec<String>> {
    ARENA_CUR.with(|c| c.borrow().as_ref().and_then(|a| a.loop_members.get(&line).cloned()))
}

struct EligW<'a> {
    tymap: &'a std::collections::HashMap<String, Option<Ty>>,
    env: Vec<CgLocal>,                 // scratch typing env for expr_ty
    sigs: &'a [Sig],
    bad_producer: std::collections::HashSet<String>,
    // Vars appearing anywhere inside an expression containing a `+`:
    // hbc_strcat frees its owned operands, so a routed slot used inside
    // any concat (t648: `s = s + s`) would be freed out from under the
    // arena. Conservative: numeric `+` trips this too, and numeric slots
    // are never eligible anyway.
    concat_ops: std::collections::HashSet<String>,
    mentions: Vec<(String, usize)>,    // (name, statement line), assignment targets included
    loop_decls: std::collections::HashMap<String, (usize, usize)>, // name -> (loop head line, loop end line)
    loop_vars: std::collections::HashSet<String>, // for/foreach control variables (never eligible v1)
    declared: std::collections::HashSet<String>,
}

impl<'a> EligW<'a> {
    // True when this producer must keep the slot's class OUT of the arena.
    // v1 is a WHITELIST: only the roots codegen routes today qualify -
    //   - a string `+` (the concat arm wraps hbc_strcat), except the exact
    //     strgrow self-append shape (strgrow frees the old mapping
    //     internally on realloc: munmap on arena memory);
    //   - a Var of StrOwn type (a move: no allocation, no boundary);
    //   - a Seq whose last expression qualifies.
    // Everything else stays general: user/Extend call roots (`s := f()`,
    // the payload arrives allocated outside), builtin calls, Dyn-typed
    // roots (boundary clones reserve their destination outside), rodata
    // literals (hbc_strcpy at the statement site, unrouted today), index
    // reads, iif, and every other shape. Each later increment adds its
    // root kind to both lists together (here and the codegen wrap).
    fn producer_bad(&mut self, target: &str, e: &Expr) -> bool {
        match e {
            Expr::Seq(es) => es.last().map_or(true, |x| self.producer_bad(target, x)),
            Expr::Bin('+', a, b) => {
                if matches!(**a, Expr::Var(ref v) if *v == target) && !expr_mentions(b, target) && !expr_has_call(b) { return true; }
                !matches!(expr_ty::expr_ty(e, &self.env, self.sigs), Ty::Str | Ty::StrOwn)
            }
            Expr::Var(v) => !matches!(self.tymap.get(v), Some(Some(Ty::StrOwn))),
            _ => true,
        }
    }
    fn note_expr(&mut self, e: &Expr, line: usize) {
        let mut fv = Vec::new();
        free_vars(e, &mut fv);
        let mut cops = Vec::new();
        collect_concat_operands(e, &mut cops);
        for v in cops { self.concat_ops.insert(v); }
        for v in fv { self.mentions.push((v, line)); }
        // A nested Set is also a producer into its target.
        self.walk_sets(e, line);
    }
    fn walk_sets(&mut self, e: &Expr, line: usize) {
        match e {
            Expr::Set(id, r) => {
                self.mentions.push((id.clone(), line));
                if self.producer_bad(id, r) { self.bad_producer.insert(id.clone()); }
                self.walk_sets(r, line);
            }
            Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { self.walk_sets(x, line); } }
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { self.walk_sets(a, line); self.walk_sets(b, line); }
            Expr::LNot(a) => self.walk_sets(a, line),
            Expr::Call(_, args) => { for a in args { self.walk_sets(a, line); } }
            Expr::Index(_, a) => self.walk_sets(a, line),
            Expr::Index2(_, a, b) | Expr::IdxCompound(_, a, _, b) => { self.walk_sets(a, line); self.walk_sets(b, line); }
            Expr::Index3(_, a, b, c) => { self.walk_sets(a, line); self.walk_sets(b, line); self.walk_sets(c, line); }
            Expr::Index4(_, a, b, c, d) => { self.walk_sets(a, line); self.walk_sets(b, line); self.walk_sets(c, line); self.walk_sets(d, line); }
            Expr::HashLit(ps) => { for (k, v) in ps { self.walk_sets(k, line); self.walk_sets(v, line); } }
            Expr::Send(o, _, args) => { self.walk_sets(o, line); for a in args { self.walk_sets(a, line); } }
            _ => {}
        }
    }
    fn declare(&mut self, id: &str, loop_frame: Option<(usize, usize)>) {
        if self.declared.insert(id.to_string()) {
            if let Some((head, end)) = loop_frame { self.loop_decls.insert(id.to_string(), (head, end)); }
        }
    }
    fn walk(&mut self, stmts: &[Stmt], loop_stack: &mut Vec<(usize, usize)>) {
        for s in stmts {
            let line = stmt_line(s);
            match s {
                Stmt::MemvarDecl(_,_,id)|Stmt::MemvarUse(_,id)=>{self.mentions.push((id.clone(),line));},
                Stmt::Try(_, b, c, f) => {
                    self.walk(b, loop_stack);
                    if let Some((v, cb)) = c {
                        if let Some(id) = v { self.declare(id, loop_stack.last().copied()); }
                        self.walk(cb, loop_stack);
                    }
                    if let Some(fb) = f { self.walk(fb, loop_stack); }
                }
                Stmt::CatchBind(..) => {}
                Stmt::Break(_, e) => { self.note_expr(e, line); }
                Stmt::Local(_, id, e) => {
                    self.declare(id, loop_stack.last().copied());
                    if self.producer_bad(id, e) { self.bad_producer.insert(id.clone()); }
                    self.note_expr(e, line);
                }
                Stmt::Static(_, id, e) => { self.declare(id, None); self.note_expr(e, line); }
                Stmt::Assign(_, id, e) | Stmt::MemvarSet(_, _, id, e) => {
                    self.mentions.push((id.clone(), line));
                    if self.producer_bad(id, e) { self.bad_producer.insert(id.clone()); }
                    self.note_expr(e, line);
                }
                Stmt::Print(_, es, _) => { for e in es { self.note_expr(e, line); } }
                Stmt::Ret(_, oe) => { if let Some(e) = oe { self.note_expr(e, line); } }
                Stmt::If(_, c, t, el) => {
                    self.note_expr(c, line);
                    self.walk(t, loop_stack);
                    self.walk(el, loop_stack);
                }
                Stmt::While(_, c, b) => {
                    self.note_expr(c, line);
                    let end = max_line(b);
                    loop_stack.push((line, end));
                    self.walk(b, loop_stack);
                    loop_stack.pop();
                }
                Stmt::For(_, v, a, b, c, body) => {
                    self.note_expr(c,line);
                    self.note_expr(a, line);
                    self.note_expr(b, line);
                    let end = max_line(body);
                    let frame = (line, end);
                    self.loop_vars.insert(v.clone());
                    self.declare(v, Some(frame));
                    loop_stack.push(frame);
                    self.walk(body, loop_stack);
                    loop_stack.pop();
                }
                Stmt::ForEach(_, v, coll, body, _) => {
                    self.note_expr(coll, line);
                    let end = max_line(body);
                    let frame = (line, end);
                    self.loop_vars.insert(v.clone());
                    self.declare(v, Some(frame));
                    loop_stack.push(frame);
                    self.walk(body, loop_stack);
                    loop_stack.pop();
                }
                Stmt::ForEachMulti(_, vs, colls, body, _) => {
                    for coll in colls { self.note_expr(coll, line); }
                    let end = max_line(body);
                    let frame = (line, end);
                    for v in vs {
                        self.loop_vars.insert(v.clone());
                        self.declare(v, Some(frame));
                    }
                    loop_stack.push(frame);
                    self.walk(body, loop_stack);
                    loop_stack.pop();
                }
                Stmt::Switch(_, sel, arms, oth) => {
                    self.note_expr(sel, line);
                    for (_, _, b) in arms { self.walk(b, loop_stack); }
                    if let Some((_, b)) = oth { self.walk(b, loop_stack); }
                }
                Stmt::Exit(_) | Stmt::Loop(_) | Stmt::HClear(..) | Stmt::HMerge(_, _, _) => {}
                Stmt::CallStmt(_, e) | Stmt::SendStmt(_, e) => self.note_expr(e, line),
                Stmt::SelfSet(_, _, e) => self.note_expr(e, line),
                Stmt::SendSet(_, o, _, e) => { self.note_expr(o, line); self.note_expr(e, line); }
                Stmt::AAdd(_, id, e) | Stmt::HSetCaseMatch(_, id, e) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(e, line);
                }
                Stmt::AAddSub(_, id, ie, e) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(ie, line); self.note_expr(e, line);
                }
                Stmt::AAddSub2(_, id, ie, ie2, e) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(e, line);
                }
                Stmt::AAddSub3(_, id, ie, ie2, ie3, e) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(ie3, line); self.note_expr(e, line);
                }
                Stmt::ASize(_, id, e) | Stmt::HFill(_, id, e) => { self.mentions.push((id.clone(), line)); self.note_expr(e, line); }
                Stmt::ASizeSub(_, id, ie, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(e, line); }
                Stmt::ASizeSub2(_, id, ie, ie2, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(e, line); }
                Stmt::ASizeSub3(_, id, ie, ie2, ie3, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(ie3, line); self.note_expr(e, line); }
                Stmt::AIns(_, id, ie) | Stmt::ADel(_, id, ie) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); }
                Stmt::AFill(_, id, e, se, ce) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(e, line);
                    if let Some(x) = se { self.note_expr(x, line); }
                    if let Some(x) = ce { self.note_expr(x, line); }
                }
                Stmt::HDel(_, id, e) | Stmt::HDelAt(_, id, e) => { self.mentions.push((id.clone(), line)); self.note_expr(e, line); }
                Stmt::HCopy(_, id, id2, se, ce) => {
                    self.mentions.push((id.clone(), line));
                    self.mentions.push((id2.clone(), line));
                    if let Some(x) = se { self.note_expr(x, line); }
                    if let Some(x) = ce { self.note_expr(x, line); }
                }
                Stmt::HSet(_, id, ke, ve) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(ke, line); self.note_expr(ve, line);
                }
                Stmt::ArrSet(_, id, ie, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(e, line); }
                Stmt::ArrSet2(_, id, ie, ie2, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(e, line); }
                Stmt::ArrSet3(_, id, ie, ie2, ie3, e) => { self.mentions.push((id.clone(), line)); self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(ie3, line); self.note_expr(e, line); }
                Stmt::ArrSet4(_, id, ie, ie2, ie3, ie4, e) => {
                    self.mentions.push((id.clone(), line));
                    self.note_expr(ie, line); self.note_expr(ie2, line); self.note_expr(ie3, line); self.note_expr(ie4, line); self.note_expr(e, line);
                }
            }
        }
    }
}

fn max_line(stmts: &[Stmt]) -> usize {
    let mut m = 0;
    for s in stmts {
        m = m.max(stmt_line(s));
        match s {
            Stmt::If(_, _, t, el) => { m = m.max(max_line(t)); m = m.max(max_line(el)); }
            Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => { m = m.max(max_line(b)); }
            Stmt::Switch(_, _, arms, oth) => {
                for (_, _, b) in arms { m = m.max(max_line(b)); }
                if let Some((_, b)) = oth { m = m.max(max_line(b)); }
            }
            _ => {}
        }
    }
    m
}

fn arena_eligibility(
    funcs: &[Func],
    sigs: &[Sig],
    reports: &[EscReport],
    dump: bool,
) -> std::collections::HashMap<String, ArenaFn> {
    let mut out = std::collections::HashMap::new();
    for (f, rep) in funcs.iter().zip(reports.iter()) {
        let tymap: std::collections::HashMap<String, Option<Ty>> =
            rep.entries.iter().map(|e| (e.name.clone(), e.ty)).collect();
        // Group members per union class; the class is eligible only when
        // EVERY member qualifies (the payload moves freely among them).
        let mut classes: std::collections::HashMap<String, Vec<&EscEntry>> = std::collections::HashMap::new();
        for e in &rep.entries { classes.entry(e.root.clone()).or_default().push(e); }
        let env: Vec<CgLocal> = rep.entries.iter()
            .map(|e| CgLocal { name: e.name.clone(), ty: e.ty.unwrap_or(Ty::Dyn), off: 0 }).collect();
        let mut w = EligW {
            tymap: &tymap, env, sigs,
            bad_producer: std::collections::HashSet::new(),
            concat_ops: std::collections::HashSet::new(),
            mentions: Vec::new(),
            loop_decls: std::collections::HashMap::new(),
            loop_vars: std::collections::HashSet::new(),
            declared: f.params.iter().cloned().collect(),
        };
        w.walk(&f.stmts, &mut Vec::new());
        let mut arena = ArenaFn::default();
        for (_root, members) in classes {
            if !members.iter().all(|m| m.class == EscClass::NoEsc && !m.is_param
                && m.ty == Some(Ty::StrOwn) && !m.crosses_scope) { continue; }
            if members.iter().any(|m| w.bad_producer.contains(&m.name)) { continue; }
            if members.iter().any(|m| w.concat_ops.contains(&m.name)) { continue; }
            if members.iter().any(|m| w.loop_vars.contains(&m.name)) { continue; }
            let loop_members: Vec<&&EscEntry> = members.iter().filter(|m| w.loop_decls.contains_key(&m.name)).collect();
            // Per-iteration routing is exact only when EVERY member is
            // declared inside the SAME single loop: Harbour re-initializes
            // a body-local on each iteration, which the rewind's NIL-clear
            // reproduces. A member declared outside the loop would keep
            // its Harbour value across iterations, so a mixed class takes
            // the function zone instead.
            let same_loop = !loop_members.is_empty() && loop_members.len() == members.len()
                && loop_members.iter().map(|m| w.loop_decls[&m.name])
                    .collect::<std::collections::HashSet<_>>().len() == 1;
            if same_loop {
                let (head, end) = w.loop_decls[&loop_members[0].name];
                let used_after = members.iter().any(|m|
                    w.mentions.iter().any(|(n, l)| *n == m.name && *l > end));
                if !used_after {
                    for m in &members { arena.loop_zone.insert(m.name.clone()); }
                    arena.loops.insert(head);
                    arena.loop_members.insert(head, members.iter().map(|m| m.name.clone()).collect());
                    continue;
                }
            }
            for m in members { arena.fn_zone.insert(m.name.clone()); }
        }
        if dump && arena.any() {
            eprintln!("arena {}: fn-zone {:?} loop-zone {:?} loops {:?}", f.name, arena.fn_zone, arena.loop_zone, arena.loops);
        }
        out.insert(f.name.clone(), arena);
    }
    out
}

// ---------------------------------------------------------------------------
// Code generation: x86-64 assembly (AT&T syntax), freestanding.
//   I64 value  -> %rax = value, %rdx = display provenance (0/1)
//   Str value  -> %rax = ptr, %rdx = len
// Scalar I64 and Str locals both take 16 bytes in the stack frame.
// ---------------------------------------------------------------------------

// Constant fold of a pure integer expression (literal +,-,* tree):
// Harbour's compiler folds these (hk326), and the folded value prints
// with literal provenance (digits+1), unlike a runtime-computed value.
fn fold_int(e: &Expr) -> Option<i64> {
    match e {
        Expr::Call(id,args) if is_bitindex(id) && !is_builtin(id,"hb_bittest") => {
            let v = fold_int(&args[0])?;
            let bit = fold_int(&args[1])?;
            if !(0..64).contains(&bit) { return None; }
            let mask = 1i64 << bit;
            Some(if is_builtin(id,"hb_bitset") {v | mask} else {v & !mask})
        }
        Expr::Call(id, args) if is_bitop(id) => {
            let mut v = fold_int(&args[0])?;
            if is_builtin(id,"hb_bitnot") { return Some(!v); }
            for a in &args[1..] {
                let b = fold_int(a)?;
                v = if is_builtin(id,"hb_bitand") {v & b} else if is_builtin(id,"hb_bitor") {v | b} else {v ^ b};
            }
            Some(v)
        }
        Expr::Call(id, args) if (is_builtin(id, "min") || is_builtin(id, "max")) && args.len() == 2 => {
            let a = fold_int(&args[0])?; let b = fold_int(&args[1])?;
            Some(if is_builtin(id, "min") { a.min(b) } else { a.max(b) })
        }
        Expr::Seq(es) => fold_int(es.last().expect("nonempty")), // provenance only; NEVER skip prefix effects
        Expr::Int(t) => t.parse().ok(),
        Expr::Bin('+', a, b) => fold_int(a)?.checked_add(fold_int(b)?),
        Expr::Bin('-', a, b) => fold_int(a)?.checked_sub(fold_int(b)?),
        Expr::Bin('*', a, b) => fold_int(a)?.checked_mul(fold_int(b)?),
        _ => None,
    }
}
fn size_of(t: Ty) -> usize {
    match t { Ty::NumLocal | Ty::F64 | Ty::I64 => 16, Ty::Str | Ty::StrOwn => 16, Ty::Arr(n) => 8 * n, Ty::Block(..) => 8, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Dyn | Ty::Hash | Ty::DArrRef | Ty::DArrRef2 | Ty::DArrDyn => 16, Ty::Bool | Ty::Date => 8, Ty::RefI64 | Ty::RefDyn | Ty::RefStrOwn | Ty::AView | Ty::Obj(_) => 8 }
}

#[derive(Clone)]
struct CgLocal {
    name: String,
    ty: Ty,
    off: usize, // offset below rbp of the FIRST slot (ptr for Str, value for i64)
}

thread_local! {
    // Monotone allocation during emission: each materialized header receives
    // its own 32-byte slot, including nested/lateral evaluations. Slots are
    // intentionally not reused in this first implementation.
    static AVIEW_FRAME_END: std::cell::Cell<usize> = std::cell::Cell::new(0);
}
thread_local! {
    // Unique label ids for the raw-cell iif print emission (cg_print_items
    // has no label counter of its own).
    static PRINT_LBL: std::cell::Cell<usize> = std::cell::Cell::new(0);
}
fn print_lbl() -> usize { PRINT_LBL.with(|c| { let v = c.get(); c.set(v + 1); v }) }

fn aview_scratch() -> usize {
    AVIEW_FRAME_END.with(|c| { let end = (c.get() + 15) & !15; c.set(end+32); end+32 })
}
fn cg_aview_whole(v: &CgLocal, slot: usize, out: &mut String) {
    if v.ty == Ty::AView {
        out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off));
        return;
    }
    let kind = match v.ty { Ty::Arr(_) => 0, Ty::DArr|Ty::DArrDyn|Ty::DArrS|Ty::DArrU=>1,Ty::DArr2=>2,Ty::DArr3=>3,Ty::DArr4=>4,Ty::Dyn=>1,_=>unreachable!("checked view root") };
    if let Ty::Arr(n) = v.ty {
        out.push_str(&format!("    lea -{}(%rbp), %rax\n    mov ${}, %edx\n",v.off,n));
    } else if v.ty == Ty::Dyn {
        // ains P2 stage 1: the ONLY Dyn bridge - tag-8 guard BEFORE the
        // count word at -8(DATA) is read; ptr = DATA, len = count.
        out.push_str(&format!("    mov -{}(%rbp), %rax\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    mov -8(%rax), %rdx\n",v.off-8,v.off));
    } else { out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n",v.off,v.off-8)); }
    out.push_str(&format!("    movq ${}, -{}(%rbp)\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n    lea -{}(%rbp), %rax\n",kind,slot,slot-8,slot-16,slot));
}
fn cg_aview_cell(root: &CgLocal, ie: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Index evaluates before header materialization, so nested calls cannot
    // overwrite any live parent/child header; every scratch allocation is
    // unique even for lateral arguments.
    cg_value::cg_value(ie,env,sigs,strs,out,target);
    if expr_ty::expr_ty(ie,env,sigs)==Ty::Dyn { out.push_str("    call hbc_dyn_to_i64\n"); }
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
    let hdr=aview_scratch();
    cg_aview_whole(root,hdr,out);
    let child=aview_scratch();
    out.push_str(&format!("    mov %rax, %rdi\n    mov (%rsp), %rsi\n    add $16, %rsp\n    lea -{}(%rbp), %rdx\n    call hbc_aview_get\n",child));
}

thread_local! {
    static I64_META_REFS: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
}
fn i64_meta_ref(v: &CgLocal) -> bool {
    v.ty == Ty::RefI64 && I64_META_REFS.with(|s| s.borrow().contains(&v.name))
}

// I64 format is carried in rdx: 1 literal/copy, 0 runtime result.
// This is an output-format step only, not the full I32/I64/F64 cell model.
fn cg_expr(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
        if let Expr::Call(id, args) = e {
            if (is_builtin(id, "min") || is_builtin(id, "max")) && args.len() == 2 {
                cg_expr(&args[0], env, sigs, strs, out, target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                cg_expr(&args[1], env, sigs, strs, out, target);
                let k = fresh_lbl();
                // On equality Harbour returns the first item's metadata.
                out.push_str(&format!("    cmp %rax, (%rsp)\n    {} .Limeta{}\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n.Limeta{}:\n    add $16, %rsp\n", if is_builtin(id, "min") { "jg" } else { "jl" }, k, k));
                return;
            }
        }
    }
    let op_start = out.len();
    cg_expr_inner(e, env, sigs, strs, out, target);
    match e {
        Expr::Bin(op, a, b) if operr_simple(a) && operr_simple(b) => { if let Some(c) = operr_code_for_expr(e) { let _ = op; operr_rewrite(target, out, op_start, c); } }
        Expr::Call(id, args) if args.iter().all(operr_simple) && operr_builtin_code(id, args.len()).is_some() => { operr_rewrite(target, out, op_start, operr_builtin_code(id, args.len()).unwrap()); }
        Expr::Inc(_, d, _) => { operr_rewrite(target, out, op_start, if *d > 0 { 1086 } else { 1087 }); }
        Expr::Cmp(op, a, b) if operr_simple(a) && operr_simple(b) => { if let Some(c) = operr_code_for_cmp(op) { operr_rewrite(target, out, op_start, c); } }
        _ => {}
    }
    if expr_ty::expr_ty(e, env, sigs) != Ty::I64 { return; }
    match e {
        Expr::Var(id) if cg_expr_i64_var::handles_i64_var() => { cg_expr_i64_var::cg_expr_i64_var_builtin(id, env, out); }
        // These routes already return the selected/snapshotted metadata.
        Expr::Inc(..) | Expr::Set(..) | Expr::Seq(_) => {}
        // Integer Int inputs keep display provenance, including tag-9 Dyn.
        // The Dyn truncation adapter returns runtime metadata for floats.
        Expr::Call(id, args) if is_builtin(id, "int") && args.len() == 1
            && matches!(expr_ty::expr_ty(&args[0], env, sigs), Ty::I64 | Ty::Dyn) => {}
        Expr::Call(id, _) if is_builtin(id, "iif") || is_builtin(id, "eval")
            || sigs.iter().any(|s| s.name == *id && s.ret == Some(Ty::I64)) => {}
        _ => out.push_str(if fold_int(e).is_some() {
            "    mov $1, %edx\n"
        } else {
            "    xor %edx, %edx\n"
        }),
    }
}

// Convert an evaluated integer to the existing float ABI while carrying
// its dynamic literal/runtime field provenance. This does not decide
// whether a Harbour value should be converted at this boundary.
fn cg_i64_f64_format(out: &mut String) {
    let k = fresh_lbl();
    out.push_str(&format!("    cvtsi2sd %rax, %xmm0\n    mov %rax, %r8\n    mov $10, %edi\n    test %rdx, %rdx\n    jz .Lifmtmacro{}\n    test %rax, %rax\n    js .Lifmtmacro{}\n    xor %edi, %edi\n    mov $10, %r9\n.Lifmtdigits{}:\n    inc %edi\n    xor %edx, %edx\n    div %r9\n    test %rax, %rax\n    jnz .Lifmtdigits{}\n    inc %edi\n    cmp $10, %edi\n    jge .Lifmtend{}\n    mov $10, %edi\n    jmp .Lifmtend{}\n.Lifmtmacro{}:\n    mov $9999999999, %r9\n    cmp %r9, %r8\n    jg .Lifmtwide{}\n    cmp $-999999999, %r8\n    jge .Lifmtend{}\n.Lifmtwide{}:\n    mov $20, %edi\n.Lifmtend{}:\n    shl $16, %rdi\n    mov %r8, %rax\n",k,k,k,k,k,k,k,k,k,k,k));
}

// rax integer value, rdx scalar format -> rax Dyn tag, rdx payload.
// Format is 0 runtime / 1 literal; clobbers r11 only.
const HROBJ_BLOB: &str = lf_str!("hrobj_blob.s");
const HROBJ_BLOB_MT: &str = lf_str!("hrobj_blob_mt.s");
// Windows (PE/COFF) variants: same instruction stream, ELF-only
// directives stripped. GENERATED by tests/generate_hrobj_windows_blob.py
// (derivation ledger in its header); never edit by hand.
const HROBJ_BLOB_WIN: &str = lf_str!("hrobj_blob_win.s");
const HROBJ_BLOB_MT_WIN: &str = lf_str!("hrobj_blob_mt_win.s");


// Threads on Windows: the Linux clone(2)+futex runtime above is reused
// as text. win_thread_helpers() rewrites each `syscall` into a call to a
// small kernel32 shim that keeps the syscall's register contract (only
// rax, rcx and r11 change; result in rax, negative errno on failure):
//   9 mmap -> VirtualAlloc (zeroed), 11 munmap -> VirtualFree,
//   56 clone -> CreateThread on hbc_wthr_entry (block in rbx),
//   60 exit -> ExitThread, 158 arch_prctl(SET_FS) -> TEB TLS slots,
//   186 gettid -> GetCurrentThreadId, 202 futex -> WaitOnAddress /
//   WakeByAddress* (resolved at run time from the synch API set),
//   1 write -> WriteFile (stdout writes the held console spaces first).
// The per-thread block lives in the TEB's TlsSlots 48..63 (gs:0x1600):
// startup reserves exactly those indices with TlsAlloc, so `%fs:N`
// becomes `%gs:(0x1600+N)` with no register.
const WTHR_TLS_BASE: usize = 0x1600;

// Windows text of the Linux thread/mutex runtime: every `syscall` calls
// the shim named after the syscall number loaded into eax just before it
// (verified: each one has its own `mov $N, %eax` in the same helper),
// allocations are zero-filled, and the worker writes its held console
// spaces before it reports done.
fn win_thread_helpers(linux: &str) -> String {
    let mut out = String::new();
    let mut nr: Option<u32> = None;
    for line in linux.lines() {
        let t = line.trim();
        if t.ends_with(':') && !t.starts_with('.') { nr = None; }
        if let Some(v) = t.strip_prefix("mov $").and_then(|r| r.strip_suffix(", %eax")) {
            nr = v.parse().ok();
        }
        if t == "syscall" {
            let n = nr.expect("win threads: syscall without a number");
            assert!([1, 9, 11, 56, 60, 158, 186, 202].contains(&n), "win threads: syscall {}", n);
            out.push_str(&format!("    call hbc_wsys_{}\n", n));
            continue;
        }
        if t == "call hbc_alloc" { out.push_str("    call hbc_wthr_zalloc\n"); continue; }
        if t == ".section .rodata" { out.push_str("    .section .rdata,\"r\"\n"); continue; }
        out.push_str(line);
        out.push('\n');
    }
    let boot = "    call *32(%rbx)\n    mov %rax, 8(%rbx)\n    mov %rdx, 16(%rbx)\n";
    if out.contains(boot) {
        assert_eq!(out.matches(boot).count(), 1);
        out = out.replace(boot, &format!("{}    call hbc_pflush\n", boot));
    }
    out
}

fn win_thread_emu() -> String {
    let mut copy = String::new();
    for i in 0..16 {
        copy.push_str(&format!("    mov {}(%rsi), %rax\n    mov %rax, %gs:{}\n", 8 * i, WTHR_TLS_BASE + 8 * i));
    }
    WIN_THREAD_EMU.replace("@WTHR_COPY@", &copy)
}



// Evaluate a scalar value for a DATA casilla (write or INIT): leaves the
// tagged Dyn pair in rax (tag) / rdx (payload). Strings become fresh OWNED
// tag-4 copies (the template/slot never aliases rodata or a borrower).
// Objects/arrays/hashes/blocks never reach here (stage-A rejection).
fn cg_memvar_context(out:&mut String){out.push_str("    mov hbc_trace_top(%rip), %rdi\n    mov 48(%rdi), %rdi\n");}
fn cg_memvar_put(id:&str,e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
    if expr_ty::expr_ty(e,env,sigs)==Ty::StrOwn&&!matches!(e,Expr::Var(_)) {
        cg_value::cg_value(e,env,sigs,strs,out,target);out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
    }else{cg_data_value(e,env,sigs,strs,out,target);}
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rcx\n    mov %rdx, %r8\n");
    let ix=strs.len();strs.push(id.to_string());cg_memvar_context(out);
    out.push_str(&format!("    lea .Lstr{}(%rip), %rsi\n    mov ${}, %edx\n    call hrmacro_put\n",ix,id.len()));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str("    add $16, %rsp\n");
}
fn cg_data_value(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match expr_ty::expr_ty(e, env, sigs) {
        Ty::I64 => { cg_value::cg_value(e, env, sigs, strs, out, target); cg_i64_tagged(out); }
        Ty::F64 => {
            cg_f64_load(e, env, sigs, strs, out, target);
            out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n");
        }
        Ty::Str | Ty::StrOwn => {
            cg_value::cg_value(e, env, sigs, strs, out, target);
            let fresh_owned = expr_ty::expr_ty(e,env,sigs)==Ty::StrOwn && !matches!(e,Expr::Var(_));
            // DATA owns its independent copy. A computed owned source has
            // no source slot to clean it up later; dispose of that temporary
            // after copying, preserving the new DATA payload across free.
            if fresh_owned {out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");}
            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            if fresh_owned {out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $32, %rsp\n");}
            out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
        }
        Ty::Bool => { cg_value::cg_value(e, env, sigs, strs, out, target); out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"); }
        Ty::Date => { cg_value::cg_value(e, env, sigs, strs, out, target); out.push_str("    mov %rax, %rdx\n    mov $11, %eax\n"); }
        Ty::Dyn => { cg_expr(e, env, sigs, strs, out, target); if !dyn_expr_owned::dyn_expr_owned(e) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); } if method_arrays::active(){method_arrays::screen_data(out);} }
        Ty::Obj(_) => {
            cg_value::cg_value(e, env, sigs, strs, out, target);
            // An empty object slot reads as payload 0: it stays NIL (tag 1) and is
            // never retained, so `::b := ::a` with `a` empty writes a NIL slot.
            let k = fresh_lbl();
            if !obj_fresh::obj_fresh(e, env, sigs) { out.push_str(&format!("    test %rax, %rax\n    je .Lobjnp{k}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n.Lobjnp{k}:\n")); }
            out.push_str(&format!("    mov %rax, %rdx\n    mov $13, %eax\n    test %rdx, %rdx\n    jne .Lobjnt{k}\n    mov $1, %eax\n.Lobjnt{k}:\n"));
        }
        _ => unreachable!("checked: scalar DATA only"),
    }
}

// Class runtime: per-class INIT-own functions, descriptors (.data),
// method tables and name strings (.rodata), then the spike-validated
// object runtime blob (freelist, lazy child-first INIT template, chunked
// arena). Descriptor layout is pinned by the blob's HRClass offsets:
// 0 name, 8 parent, 16 own_start, 20 ndatas, 24 nslots, 32 mtable,
// 40 init_own, 48 tpl, 56 freelist, 64 chunk_left, 72 chunk.
fn emit_class_runtime(sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let classes = CLASSES.with(|c| c.borrow().clone());
    for (i, c) in classes.iter().enumerate() {
        if c.inits.is_empty() { continue; }
        out.push_str(&format!("hrobj_init_{}:\n    push %rbp\n    mov %rsp, %rbp\n    push %rbx\n    mov %rdi, %rbx\n", i));
        for (off, e) in &c.inits {
            cg_data_value(e, &[], sigs, strs, out, target);
            out.push_str(&format!("    mov %rax, {}(%rbx)\n    mov %rdx, {}(%rbx)\n", 16 * *off, 16 * *off + 8));
        }
        out.push_str("    pop %rbx\n    pop %rbp\n    ret\n");
    }
    for (i, c) in classes.iter().enumerate() {
        out.push_str(&format!("    .section .rodata\n.Lclsname{}: .asciz \"{}\"\n", i, c.name));
        out.push_str(&format!(".Lclsupper{}: .ascii \"{}\"\n", i, c.name.to_ascii_uppercase()));
        if !c.slots.is_empty() {
            out.push_str(&format!("    .align 8\n.Lclsmt{}:\n", i));
            for (_, f) in &c.slots {
                out.push_str(&format!("    .quad hbc_fn_{}\n", f));
            }
        }
        let parent = c.parent.map(|p| format!("hrobj_desc_{}", p)).unwrap_or_else(|| "0".to_string());
        let mt = if c.slots.is_empty() { "0".to_string() } else { format!(".Lclsmt{}", i) };
        let init = if c.inits.is_empty() { "0".to_string() } else { format!("hrobj_init_{}", i) };
        let lock = if THREADS.with(|c| c.get()) { "    .quad 0\n" } else { "" };
        out.push_str(&format!("    .data\n    .align 8\nhrobj_desc_{}:\n    .quad .Lclsname{}\n    .quad {}\n    .long {}, {}\n    .long {}, 0\n    .quad {}\n    .quad {}\n    .quad 0\n    .quad 0\n    .quad 0\n    .quad 0\n{}    .text\n", i, i, parent, c.own_start, c.ndatas, c.slots.len(), mt, init, lock));
    }
    let blob = match (THREADS.with(|c| c.get()), matches!(target, Target::Windows)) {
        (false, false) if method_results::active()||timestamp::object_lifetimes() => {out.push_str(&method_results::runtime()); ""},
        (false, false) => HROBJ_BLOB,
        (true, false) => HROBJ_BLOB_MT,
        (false, true) => HROBJ_BLOB_WIN,
        (true, true) => HROBJ_BLOB_MT_WIN,
    };
    // Object-valued DATA: the release routine also frees tag-13 (object) slots,
    // by recursive release. Only programs with an object DATA get this text;
    // every other program keeps the original blob byte for byte.
    let patched: String;
    let blob = if !blob.is_empty() && DATA_OBJ.with(|m| !m.borrow().is_empty()) { patched = hrobj_blob_object_slots(blob); patched.as_str() } else { blob };
    out.push_str(blob);
    // The Linux blobs end in `.note` marker sections and the Windows
    // ones may end mid-body; re-enter .text for whatever comes next.
    out.push_str("\n    .text\n");
}

fn hrobj_blob_object_slots(blob: &str) -> String {
    // The blobs are include_str! files: a Windows checkout with core.autocrlf turns their LF into CRLF
    // (src/*.s had no eol attribute), and the anchors below end in `\n`. Normalise first so the patch
    // does not depend on the checkout's line endings (R5; root cause of the red Windows CI of e8078658).
    let blob: &str = &blob.replace("\r\n", "\n");
    // Author's reading (not a measured guarantee): hrobj_release starts with `testq %rdi,%rdi; je`,
    // so a null payload is tolerated; the codegen also never retains or releases payload 0.
    let a = "\tje\t.Lhrobj_payload_free\n";
    let b = "\n.Lhrobj_44:\n";
    assert!(blob.matches(a).count() == 1 && blob.matches(b).count() == 1, "object runtime blob anchors changed");
    let blob = blob.replacen(a, &format!("{}\tcmpq\t$13, 16(%rax)\n\tje\t.Lhrobj_objfree\n", a), 1);
    blob.replacen(b, "\n.Lhrobj_objfree:\n\tmovq\t24(%rax), %rdi\n\taddl\t$1, %ebx\n\tcall\throbj_release\n\tmovq\t0(%rbp), %rdx\n\tcmpl\t%ebx, 20(%rdx)\n\tja\t.Lhrobj_41\n\tjmp\t.Lhrobj_39\n.Lhrobj_44:\n", 1)
}

fn cg_i64_tagged(out: &mut String) {
    out.push_str("    mov %rax, %r11\n    imul $9, %rdx, %rax\n    mov %r11, %rdx\n");
}


// Both bounded byte searches evaluate left to right and retain both strings
// before bounds can call user code. Only the range calculation and scan differ;
// each scanner sees a safe clipped slice through its unchanged ABI.
fn cg_hb_at(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target,reverse:bool) {
    let guard=fresh_lbl();
    if reverse {
        out.push_str(&format!("    sub $80, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 56(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lhbat_eval{guard}\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 56(%rsp)\n.Lhbat_eval{guard}:\n"));
    } else {
        // A bare SEQUENCE catches explicit BREAK but must not see RTL faults.
        // Use its existing break-only pad when no error-catching pad is active.
        out.push_str(&format!("    sub $80, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 56(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Lhbat_errorpad{guard}\n    cmpq $0, hbc_seq_depth(%rip)\n    je .Lhbat_eval{guard}\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push_bo\n    jmp .Lhbat_padready{guard}\n.Lhbat_errorpad{guard}:\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push\n.Lhbat_padready{guard}:\n    movq $1, 56(%rsp)\n.Lhbat_eval{guard}:\n"));
    }
    for i in 0..2 {
        cg_value::cg_value(&args[i],env,sigs,strs,out,target);
        if expr_ty::expr_ty(&args[i],env,sigs)==Ty::Dyn {
            let k=fresh_lbl();
            out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Lhbat_string{k}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne hbc_type_error\n.Lhbat_string{k}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n"));
        }
        out.push_str("    mov %rax, 64(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
        if expr_ty::expr_ty(&args[i],env,sigs)==Ty::StrOwn && !matches!(&args[i],Expr::Var(_)) {out.push_str("    mov 64(%rsp), %rdi\n    call hbc_freestr\n");}
    }
    if args.len()>2 && !matches!(&args[2],Expr::Nil) {cg_value::cg_value(&args[2],env,sigs,strs,out,target);}
    else {out.push_str("    mov $1, %eax\n");}
    out.push_str("    mov %rax, 32(%rsp)\n");
    if args.len()>3 && !matches!(&args[3],Expr::Nil) {cg_value::cg_value(&args[3],env,sigs,strs,out,target);}
    else {out.push_str("    mov 24(%rsp), %rax\n");}
    out.push_str(&format!("    mov %rax, 40(%rsp)\n    cmpq $0, 56(%rsp)\n    je .Lhbat_invoke{guard}\n    call hbc_seq_pop\n.Lhbat_invoke{guard}:\n"));
    let k=fresh_lbl();
    if reverse {
        // The oracle clamps starts below 1. It subtracts needle length
        // from end at signed 64-bit width, then caps that last start by
        // the last physically readable byte offset before moving pointers.
        out.push_str(&format!("    mov 32(%rsp), %r8\n    cmp $1, %r8\n    jge .Lhbrat_start{k}\n    mov $1, %r8d\n.Lhbrat_start{k}:\n    dec %r8\n    mov %r8, 32(%rsp)\n    mov 8(%rsp), %rsi\n    test %rsi, %rsi\n    jz .Lhbrat_miss{k}\n    mov 24(%rsp), %rax\n    sub %rsi, %rax\n    js .Lhbrat_miss{k}\n    mov 40(%rsp), %rcx\n    sub %rsi, %rcx\n    cmp %rax, %rcx\n    cmovg %rax, %rcx\n    cmp %r8, %rcx\n    jl .Lhbrat_miss{k}\n    sub %r8, %rcx\n    add %rsi, %rcx\n    mov 16(%rsp), %rdx\n    add %r8, %rdx\n    mov (%rsp), %rdi\n    call hbc_rat\n    test %rax, %rax\n    jz .Lhbrat_done{k}\n    add 32(%rsp), %rax\n    jmp .Lhbrat_done{k}\n.Lhbrat_miss{k}:\n    xor %eax, %eax\n.Lhbrat_done{k}:\n"));
    } else {
        out.push_str(&format!("    mov 32(%rsp), %r8\n    test %r8, %r8\n    js .Lhbat_miss{}\n    jnz .Lhbat_start{}\n    mov $1, %r8d\n.Lhbat_start{}:\n    dec %r8\n    mov %r8, 32(%rsp)\n    cmp 24(%rsp), %r8\n    jae .Lhbat_miss{}\n    mov 40(%rsp), %rcx\n    cmp 24(%rsp), %rcx\n    jbe .Lhbat_end{}\n    mov 24(%rsp), %rcx\n.Lhbat_end{}:\n    cmp %r8, %rcx\n    jbe .Lhbat_miss{}\n    sub %r8, %rcx\n    mov 16(%rsp), %rdx\n    add %r8, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_at\n    test %rax, %rax\n    jz .Lhbat_done{}\n    add 32(%rsp), %rax\n    jmp .Lhbat_done{}\n.Lhbat_miss{}:\n    xor %eax, %eax\n.Lhbat_done{}:\n",k,k,k,k,k,k,k,k,k,k,k));
    }
    out.push_str("    mov %rax, 48(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rdi\n    call hbc_freestr\n    mov 48(%rsp), %rax\n    xor %edx, %edx\n    add $80, %rsp\n");    out.push_str(&format!("    jmp .Lhbat_exit{guard}\n.Lhbat_catch{guard}:\n"));
    for i in 0..2 {out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lhbat_skip{guard}_{i}\n    call hbc_freestr\n.Lhbat_skip{guard}_{i}:\n",i*16));}
    out.push_str(&format!("    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lhbat_exit{guard}:\n"));

}

// Evaluate one Round argument for its effects and discard the value,
// releasing owned temporaries. Shared by the statically-invalid path
// (every argument, then the runtime Argument error) and by the valid
// path (the extras beyond the second argument), so both paths perform
// the same effects with the same release protocol: floats load through
// cg_f64_load; an owned string via hbc_freestr; an OWNED Dyn temporary
// through the standard full-kind protocol (heap float via
// hbc_float_release, tag 4 string via hbc_freestr, tag 8 owned Dyn array
// via hbc_dfree, tag 13 object via hrobj_release when classes are in the
// program); raw owned temporaries of every other admitted type with the
// per-type helpers the CallStmt discard and the epilogue use. Borrowed
// Vars never release.
fn cg_round_discard_arg(a: &Expr, t: Ty, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Literals have no effects; nothing to perform.
    if matches!(a, Expr::Str(_) | Expr::Int(_) | Expr::Log(_) | Expr::Nil
        | Expr::Float(..) | Expr::FloatV(..)) { return; }
    if t == Ty::F64 { cg_f64_load(a, env, sigs, strs, out, target); return; }
    if t == Ty::Dyn && dyn_expr_owned::dyn_expr_owned(a) {
        cg_value::cg_value(a, env, sigs, strs, out, target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_release\n");
        let k = fresh_lbl();
        if CLASSES.with(|c| !c.borrow().is_empty()) {
            out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lrdisca{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hbc_freestr\n    jmp .Lrdiscz{}\n.Lrdisca{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscb{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Lrdiscz{}\n.Lrdiscb{}:\n    @HBC_TAG_KIND@cmpq $13, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hrobj_release\n.Lrdiscz{}:\n", k, k, k, k, k, k, k, k, k, k, k));
        } else {
            out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lrdisca{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hbc_freestr\n    jmp .Lrdiscz{}\n.Lrdisca{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lrdiscz{}:\n", k, k, k, k, k, k, k));
        }
        out.push_str("    add $32, %rsp\n");
        return;
    }
    cg_expr(a, env, sigs, strs, out, target);
    if !matches!(a, Expr::Var(_)) {
        match t {
            Ty::StrOwn => out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"),
            Ty::DArrU => vas::emit_flat(out, "    mov %rax, %rdi\n    mov $16, %esi\n    call hbc_free\n"),
            Ty::DArr => vas::emit_flat(out, "    mov %rax, %rdi\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n"),
            Ty::DArrDyn => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dfree\n"),
            Ty::DArrS => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_sfree\n"),
            Ty::DArr2 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_free2\n"),
            Ty::DArr3 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $2, %edx\n    call hbc_rfree\n"),
            Ty::DArr4 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_rfree\n"),
            Ty::Hash => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_hfree\n"),
            Ty::Obj(_) => {
                if CLASSES.with(|c| !c.borrow().is_empty()) {
                    out.push_str("    mov %rax, %rdi\n    test %rdi, %rdi\n    je 97f\n    call hrobj_release\n97:\n");
                }
            }
            _ => {}
        }
    }
}

// cg_val_discard_arg: evaluate one Val argument for its effects and
// release any owned temporary, exactly like cg_round_discard_arg, except
// that array/hash literals (which have no expression lowering of their
// own) are evaluated ELEMENT-WISE - Val({}) / Val({1}) still raise the
// runtime Argument error after the elements' effects happen. The
// element walk RECURSES: a nested aggregate (Val({{1}}), a hash inside
// an array, ...) is opened element-wise at every depth instead of
// falling into cg_round_discard_arg, whose cg_expr has no array-literal
// lowering.
fn cg_val_discard_arg(a: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match a {
        Expr::ArrLit(es) => {
            for e in es {
                cg_val_discard_arg(e, env, sigs, strs, out, target);
            }
        }
        Expr::HashLit(kvs) => {
            for (k, v) in kvs {
                cg_val_discard_arg(k, env, sigs, strs, out, target);
                cg_val_discard_arg(v, env, sigs, strs, out, target);
            }
        }
        _ => {
            let t = expr_ty::expr_ty(a, env, sigs);
            cg_round_discard_arg(a, t, env, sigs, strs, out, target);
        }
    }
}

fn cg_expr_inner(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr_inner_dispatch::cg_expr_inner_dispatch(e, env, sigs, strs, out, target);
}

// Evaluate any expression whose value might be a Str: string literals need a
// .rodata slot, so they are handled here with a label table.
// String batch (PadC, RAt, Stuff, IsDigit/IsAlpha/IsUpper/IsLower, StrZero):
// fixed positional kinds per accepted arity, 's' = string, 'i' = integer.
// Str/StrZero numeric arguments: n is an integer or a float, width and dec
// are integers.
// Macro M1 runtime: the generated SysV evaluator plus its hbc shims.
// Every shim preserves the SysV callee-saved registers the C code relies
// on before entering hbc's hand-written helpers.
fn macro_helpers(target: Target, dbf_used: bool) -> String {
    let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
    let mut h = String::from(MACRO_SHIMS);
    h.push_str(lf_str!("memvar_shims.s"));
    if dbf_used {
        // Field-first bare-name resolution: embedded only in DBF-used programs.
        // The shim references the DBF runtime symbols, which are only present
        // when the program uses DBF seams.
        h.push_str(lf_str!("memvar_field_shims.s"));
    }
    h.push_str(lf_str!("macro_call_shims.s"));
    h.push_str(match target {
        Target::Windows => MACRO_FAIL_WINDOWS,
        _ => MACRO_FAIL_LINUX,
    });
    h.push_str(&lf_str!("../generated/hrmacro.s").replace("@HRM_RODATA@", rodata));
    h
}

thread_local! {
    static SYNTH_MAIN: std::cell::Cell<bool> = std::cell::Cell::new(false);
    static INCDEC_LINES: std::cell::RefCell<std::collections::HashMap<usize, char>> = std::cell::RefCell::new(std::collections::HashMap::new());
    static CUR_STMT_LINE: std::cell::Cell<usize> = std::cell::Cell::new(0);
}
fn operr_code_for_expr(e: &Expr) -> Option<u32> {
    if let Expr::Bin(op, a, b) = e {
        if matches!(&**a, Expr::Var(_)) && matches!(&**b, Expr::Int(t) if t == "1") {
            let l = CUR_STMT_LINE.with(|c| c.get());
            if INCDEC_LINES.with(|m| m.borrow().get(&l) == Some(op)) { return Some(if *op == '+' { 1086 } else { 1087 }); }
        }
    }
    match e {
        // The parser lowers unary minus to 0 - x.
        Expr::Bin('-', a, _) if matches!(&**a, Expr::Int(t) if t == "0") => Some(1080),
        Expr::Bin(op, _, _) => operr_code_for_bin(*op),
        _ => None,
    }
}
fn operr_code_for_bin(op: char) -> Option<u32> {
    match op { '+'=>Some(1081),'-'=>Some(1082),'*'=>Some(1083),'/'=>Some(1084),'%'=>Some(1085),'^'=>Some(1088),_=>None }
}
fn operr_code_for_cmp(op: &CmpOp) -> Option<u32> {
    match op { CmpOp::Lt=>Some(1073),CmpOp::Le=>Some(1074),CmpOp::Gt=>Some(1075),CmpOp::Ge=>Some(1076),_=>None }
}
// Rewrites the plain error jumps emitted since `start` into stubs that
// record the operator code first. Sites already rewritten no longer match.
// The oracle-format writer is ELF/Linux only: PE64 and both Mach-O targets keep the previous text.
fn operr_enabled(target: Target) -> bool {
    target == Target::Linux && !MACHO_MODE.with(|c| c.get()) && !MACHO_ARM64.with(|c| c.get())
}
fn operr_rewrite(target: Target, out: &mut String, start: usize, code: u32) {
    if !operr_enabled(target) { return; }
    if start > out.len() { return; }
    let tail = out.split_off(start);
    let mut res = String::with_capacity(tail.len() + 64);
    for line in tail.split_inclusive('\n') {
        let t = line.trim_end_matches('\n');
        let tgt = ["hbc_type_error", "hbc_len_error", "hbc_val_arg_error", "hbc_strarg_error"].iter().find(|g| t.ends_with(&format!(" {}", g))).copied();
        let t2 = match tgt { Some(g) => t.replace(g, "hbc_type_error"), None => t.to_string() };
        let t_orig = t;
        let t = if t_orig.trim_start().starts_with("call") { t_orig } else { t2.as_str() };
        let inv = match t {
            "    jne hbc_type_error" => Some("je"),
            "    je hbc_type_error" => Some("jne"),
            "    jnz hbc_type_error" => Some("jz"),
            "    jmp hbc_type_error" => Some(""),
            "    call hbc_divarg_error" | "    call hbc_val_arg_error" => { res.push_str(&format!("    movq ${}, hbc_err_op(%rip)\n", code)); res.push_str(line); continue; }
            _ => None,
        };
        match inv {
            Some("") => res.push_str(&format!("    movq ${}, hbc_err_op(%rip)\n    jmp {}\n", code, tgt.unwrap_or("hbc_type_error"))),
            Some(i) => { let l = fresh_lbl(); res.push_str(&format!("    {} .Lopok{}\n    movq ${}, hbc_err_op(%rip)\n    jmp {}\n.Lopok{}:\n", i, l, code, tgt.unwrap_or("hbc_type_error"), l)); }
            None => res.push_str(line),
        }
    }
    out.push_str(&res);
}
fn operr_builtin_code(id: &str, nargs: usize) -> Option<u32> {
    for (name, code, n) in [("abs",1089u32,1usize),("int",1090,1),("max",1093,2),("round",1094,2),("val",1098,1),("len",1111,1),("upper",1102,1)] {
        if nargs == n && is_builtin(id, name) { return Some(code); }
    }
    None
}
fn operr_simple(e: &Expr) -> bool {
    match e {
        Expr::Var(_) | Expr::Int(_) | Expr::Str(_) => true,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => operr_simple(a) && operr_simple(b),
        _ => false,
    }
}
fn operr_helper(target: Target) -> String {
    let (fail,tail)=match target {
        Target::Windows => (MACRO_FAIL_WINDOWS,"    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n"),
        _ => (MACRO_FAIL_LINUX,"    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n"),
    };
    let a=fail.find("hrm_contract_exit:\n").expect("hrm_contract_exit");
    let b=fail[a..].find("\n\n").expect("exit end")+a+1;
    let body=format!("{}hrm_contract_exit:\n    movq $0, hbc_trace_top(%rip)\n{}{}",&fail[..a],tail,&fail[b..]);
    let body=body.replace("    .globl hrm_fail\n","").replace("hrm_fail","hbc_opf_fail")
        .replace(".Lhrmf_",".Lopf_").replace("hrm_contract_","hbc_opf_")
        .replace("    mov 24(%rax), %rax\n",OPERR_LINE_PARSE)
        .replace(".Lopf_frame:\n    mov 80(%rsp), %rax\n    test %rax, %rax\n    jz hbc_opf_exit\n",".Lopf_frame:\n    mov 80(%rsp), %rax\n    test %rax, %rax\n    jz hbc_opf_exit\n    cmpq $0, (%rax)\n    jne .Lopf_notouter\n    cmpq $0, hbc_synth_main(%rip)\n    jne hbc_opf_exit\n.Lopf_notouter:\n");
    let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
    let mut disp=String::from("\n    .text\nhbc_opf_dispatch:\n");
    let mut data=String::new();
    for (i,(c,t)) in OPERR_TABLE.iter().enumerate() {
        let msg=format!("Error BASE/{}  Argument error: {}",c,t);
        let frame = if t.chars().all(|ch| ch.is_ascii_uppercase()) && !t.is_empty() {
            format!("    and $-16, %rsp\n    sub $64, %rsp\n    mov hbc_trace_top(%rip), %r10\n    mov %r10, (%rsp)\n    movq $0, 8(%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n    lea .Lopfn{}(%rip), %r10\n    mov %r10, 32(%rsp)\n    movq ${}, 40(%rsp)\n    mov %rsp, %r10\n    mov %r10, hbc_trace_top(%rip)\n", i, t.len())
        } else { String::new() };
        if !frame.is_empty() { data.push_str(&format!(".Lopfn{}:\n    .ascii \"{}\"\n", i, t)); }
        disp.push_str(&format!("    cmp ${}, %r11\n    jne .Lopfd{}\n{}    lea .Lopfm{}(%rip), %rdi\n    mov ${}, %esi\n    jmp hbc_opf_fail\n.Lopfd{}:\n",c,i,frame,i,msg.len(),i));
        data.push_str(&format!(".Lopfm{}:\n    .ascii \"{}\"\n",i,msg));
    }
    disp.push_str("    jmp hbc_type_error_plain\n");
    let synth = if SYNTH_MAIN.with(|c| c.get()) { 1 } else { 0 };
    format!("{}{}\n{}\n    .data\n    .align 8\nhbc_synth_main: .quad {}\n    .text\n{}",disp,rodata,data,synth,body)
}
// Str(Dyn) argument error in a threaded program (no macro context):
// Harbour's terminal BASE/1099 text on stderr, "Called from STR(0)" then
// the language frames, exactly like hrmacro_str_check + hrm_fail. The
// writer is a relabelled copy of MACRO_FAIL_*; its exit empties the trace
// and ends through the ordinary panic tail (rewritten per thread).
fn str_dyn_fail_helper(target: Target) -> String {
    let (fail,tail)=match target {
        Target::Windows => (MACRO_FAIL_WINDOWS,"    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n"),
        _ => (MACRO_FAIL_LINUX,"    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n"),
    };
    let a=fail.find("hrm_contract_exit:\n").expect("hrm_contract_exit");
    let b=fail[a..].find("\n\n").expect("exit end")+a+1;
    let body=format!("{}hrm_contract_exit:\n    movq $0, hbc_trace_top(%rip)\n{}{}",&fail[..a],tail,&fail[b..]);
    let body=body.replace("    .globl hrm_fail\n","").replace("hrm_fail","hbc_sdf_fail")
        .replace(".Lhrmf_",".Lsdf_").replace("hrm_contract_","hbc_sdf_");
    let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
    format!("
    .text
hbc_str_dyn_fail:
    and $-16, %rsp
    sub $64, %rsp
    mov hbc_trace_top(%rip), %r11
    mov %r11, (%rsp)
    movq $0, 8(%rsp)
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    lea .Lsdf_msg(%rip), %r11
    add $33, %r11
    mov %r11, 32(%rsp)
    movq $3, 40(%rsp)
    mov %rsp, %r11
    mov %r11, hbc_trace_top(%rip)
    lea .Lsdf_msg(%rip), %rdi
    mov $36, %esi
    jmp hbc_sdf_fail
{rodata}
.Lsdf_msg:
    .ascii \"Error BASE/1099  Argument error: STR\"
    .text
{body}")
}
// hbc_fmt_f64 is hbc_print_f64 with its two writes turned into owned
// copies: the same digits, rounding and stars, returned as rax/rdx.
fn f64_fmt_helper() -> String {
    let s=F64_HELPER;
    let a=s.find("\nhbc_print_f64:\n").expect("print_f64")+1;
    let b=s[a..].find("\n# --- math builtins").expect("math marker")+a;
    let body=&s[a..b];
    assert_eq!(body.matches("    call hbc_print_str\n").count(),3);
    let body=body.replace("hbc_print_f64:","hbc_fmt_f64:").replace(".Lf64_",".Lfmt64_")
        .replace("    call hbc_print_str\n","    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
    format!("\n    .text\n{}\n{}",body,STR_F64_HELPER)
}

// Locals that receive a `+` result by plain assignment anywhere in these
// statements (`c := c + "x"`, `c += "x"`; issue #1 3.3). A local
// initialized from a non-empty string literal starts as a borrowed rodata
// slot; when it is also a concatenation target the slot must be laid out
// owned from the declaration on, exactly like the `local c := ""`
// accumulator. Syntactic, shared by the checker and the layout so both
// pick the same slot kind.
// Front (b) DYNSEND2: a bare local assigned FRESH objects of two
// unrelated classes (direct X():New(...) shapes only) keeps the Dyn
// tagged slot instead of narrowing to the first class; its sends then
// route via the existing Dyn receiver machinery. Aliases, calls and
// field stores do not count: the slot narrows as before and the named
// mismatch rejection stays for them.
// Scope-aware (C2/DYNSEND2b): each Stmt::Local opens a binding in the
// current block, and an assignment charges its class to the INNERMOST
// binding of that name - the same resolution the checker's env does. A
// binding widens only when ITS OWN classes include two classes unrelated
// by class_is_a in either direction; sibling bindings that reuse the name
// in another block keep their own (possibly static object) slot. Bindings
// are keyed by (name, declaration line): two declarations never share a
// source line.
fn object_dyn_slots(stmts: &[Stmt]) -> std::collections::HashSet<(String, usize)> {
    fn fresh_obj_class(e: &Expr) -> Option<u32> {
        match e {
            Expr::Seq(es) => es.last().and_then(fresh_obj_class),
            Expr::Send(recv, name, _) if name.eq_ignore_ascii_case("new") => match &**recv {
                Expr::Call(cls, _) | Expr::Var(cls) => class_find(cls),
                _ => None,
            },
            _ => None,
        }
    }
    fn block(stmts: &[Stmt], scopes: &mut Vec<Vec<(String, usize)>>, seen: &mut std::collections::HashMap<(String, usize), Vec<u32>>, body: &[Stmt]) {
        let _ = stmts; scopes.push(Vec::new()); walk(body, scopes, seen); scopes.pop();
    }
    // DYNSEND2c: bindings are keyed by (name, declaration line). If two
    // declarations of one name ever carry the same line (no known producer:
    // the preprocessor gives each expanded statement its own line; not
    // proven impossible), the key is ambiguous, so both fall back to the
    // published static behaviour (never widened) instead of being merged.
    fn walk(stmts: &[Stmt], scopes: &mut Vec<Vec<(String, usize)>>, seen: &mut std::collections::HashMap<(String, usize), Vec<u32>>) {
        for s in stmts {
            match s {
                Stmt::Local(n, id, e) => {
                    if let Some(ci) = fresh_obj_class(e) { seen.entry((id.clone(), *n)).or_default().push(ci); }
                    scopes.last_mut().expect("function scope").push((id.clone(), *n));
                }
                Stmt::Assign(_, id, e) => {
                    if let Some(ci) = fresh_obj_class(e) {
                        for sc in scopes.iter().rev() {
                            if let Some((_, dl)) = sc.iter().rev().find(|(nm, _)| nm == id) {
                                seen.entry((id.clone(), *dl)).or_default().push(ci);
                                break;
                            }
                        }
                    }
                }
                Stmt::If(_, _, t, el) => { block(stmts, scopes, seen, t); block(stmts, scopes, seen, el); }
                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => block(stmts, scopes, seen, b),
                Stmt::Switch(_, _, arms, otherwise) => {
                    for (_, _, b) in arms { block(stmts, scopes, seen, b); }
                    if let Some((_, ob)) = otherwise { block(stmts, scopes, seen, ob); }
                }
                Stmt::Try(_, b, c, f) => {
                    block(stmts, scopes, seen, b);
                    if let Some((_, cb)) = c { block(stmts, scopes, seen, cb); }
                    if let Some(fb) = f { block(stmts, scopes, seen, fb); }
                }
                _ => {}
            }
        }
    }
    let mut seen = std::collections::HashMap::new();
    walk(stmts, &mut vec![Vec::new()], &mut seen);
    let mut decls: std::collections::HashMap<(String, usize), usize> = std::collections::HashMap::new();
    visit_stmts_ref(stmts, &mut |st| if let Stmt::Local(n, id, _) = st { *decls.entry((id.clone(), *n)).or_default() += 1; }, &mut |_| {});
    seen.into_iter().filter(|(k, _)| decls.get(k).copied().unwrap_or(0) <= 1).filter(|(_, v)| v.iter().any(|&a| v.iter().any(|&b| a != b && !class_is_a(a, b) && !class_is_a(b, a)))).map(|(k, _)| k).collect()
}

// Layout pass: assigns stack slots in declaration order and computes the
// total frame size. Branch locals get their own slots and are scoped: the
// env is truncated at each branch join. The codegen walk below rebuilds
// the exact same env, so offsets match.

fn layout_locals(stmts: &[Stmt], env: &mut Vec<CgLocal>, sigs: &[Sig], frame: &mut usize, darr_slots: &mut Vec<(usize, u8)>, dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>, slot_names: &mut std::collections::HashMap<usize, String>) {
    layout_locals_dispatch::layout_locals_dispatch(stmts, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names)
}

// Innermost-construct flow for codegen: Loop(cond, end) and
// Switch(end). EXIT jumps to the innermost construct's end; LOOP jumps
// to the innermost LOOP's condition, passing through enclosing switches
// (oracle sw-loop-in-for). Selector temps are freed in the dispatch
// stubs before any body runs, so neither EXIT/LOOP nor RETURN inside a
// body touches them.
#[derive(Clone)]
// Loop: (continue label, end label, Some((head line, rewind at continue
// target)) when the loop routes arena slots). A `for`/`foreach` continue
// lands on the step label, which carries the rewind; a `while` continue
// jumps to the head, so the rewind+clear must be inlined at the `loop`
// statement.
enum CgFrame { Loop(String, String, Option<(usize, bool)>), Switch(String) }

fn bigmul_guard(prod: &str, ops: &[&str], trap: &str) -> String { bigmul_guard_f::bigmul_guard_f(prod, ops, ops, trap) }
thread_local! {static LIT_ORIGIN: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());}



fn cg_stmts(stmts: &[Stmt], env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    // The arms below `continue`, so a statement's overflow entry is closed
    // at the top of the next iteration and after the loop.
    let mut open = false;
    for (si, s) in stmts.iter().enumerate() {
        if shared_local::active() {out.push_str("    call hbc_sarr_collect\n");}
        if open { ovf_stmt_end::ovf_stmt_end(strs); }
        let traced = stmt_may_raise_or_call::stmt_may_raise_or_call(s, env, sigs);
        CUR_STMT_LINE.with(|c| c.set(stmt_line(s)));
        let name = fname.split("__br").next().unwrap_or(fname);
        if traced {
            trace_location(name, stmt_line(s), strs, out);
        }
        OVF_SITES.with(|v| v.borrow_mut().push(if traced { None } else { Some((name.to_string(), stmt_line(s), None)) }));
        open = true;
        match s {
            Stmt::SendStmt(..) | Stmt::SelfSet(..) | Stmt::SendSet(..) | Stmt::CallStmt(..) | Stmt::Static(..) | Stmt::Local(..) => { cg_stmt_send_local::cg_stmt_send_local(stmts, si, s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::Print(..) | Stmt::Ret(..) | Stmt::Switch(..) => { cg_stmt_print_ret_switch::cg_stmt_print_ret_switch(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::If(..) | Stmt::While(..) => { cg_stmt_if_while::cg_stmt_if_while(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::For(..) => { cg_stmt_for::cg_stmt_for(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::ForEach(..) => { cg_stmt_foreach::cg_stmt_foreach(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::ForEachMulti(..) => { cg_stmt_foreach_multi::cg_stmt_foreach_multi(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::Try(..) => { cg_stmt_try::cg_stmt_try(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::CatchBind(..) | Stmt::Break(..) => { cg_stmt_catchbind_break::cg_stmt_catchbind_break(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::Exit(..) | Stmt::Loop(..) | Stmt::MemvarUse(..) | Stmt::MemvarDecl(..) | Stmt::MemvarSet(..) => { cg_stmt_exit_loop_memvar::cg_stmt_exit_loop_memvar(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::Assign(..) => { cg_stmt_assign::cg_stmt_assign(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::AAdd(..) => { cg_stmt_aadd::cg_stmt_aadd(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::ASize(_, id, _) if env.iter().any(|v| v.name == *id && v.ty == Ty::Dyn) => { cg_stmt_asize_ains_adel::cg_stmt_asize_ains_adel(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::AIns(..) | Stmt::ADel(..) => { cg_stmt_asize_ains_adel::cg_stmt_asize_ains_adel(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::AFill(..) => { cg_stmt_afill::cg_stmt_afill(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::ASize(..) | Stmt::AAddSub(..) | Stmt::ASizeSub(..) | Stmt::AAddSub2(..) | Stmt::ASizeSub2(..) | Stmt::AAddSub3(..) | Stmt::ASizeSub3(..) => { cg_stmt_asize_sub::cg_stmt_asize_sub(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::HSet(..) | Stmt::HMerge(..) | Stmt::HCopy(..) | Stmt::HSetCaseMatch(..) | Stmt::HDel(..) | Stmt::HClear(..) | Stmt::HFill(..) | Stmt::HDelAt(..) => { cg_stmt_hash::cg_stmt_hash(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
            Stmt::ArrSet(..) | Stmt::ArrSet2(..) | Stmt::ArrSet3(..) | Stmt::ArrSet4(..) => { cg_stmt_arrset::cg_stmt_arrset(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        }
    }
    if open { ovf_stmt_end::ovf_stmt_end(strs); }
}

// Collect every block literal in a statement tree (deterministic order).
fn collect_blocks_expr(e: &Expr, out: &mut Vec<(usize, Vec<String>, Vec<Expr>)>) {
    if let Expr::Send(o, _, args) = e {
        collect_blocks_expr(o, out);
        for a in args { collect_blocks_expr(a, out); }
        return;
    }
    if matches!(e, Expr::SelfObj | Expr::SelfGet(_)) { return; }
    match e {
        Expr::Seq(es) => { for x in es { collect_blocks_expr(x, out); } }
        Expr::BlockLit(id, ps, body) => {
            out.push((*id, ps.clone(), body.clone()));
            for e in body { collect_blocks_expr(e, out); }
        }
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { collect_blocks_expr(a, out); collect_blocks_expr(b, out); }
        Expr::Call(_, args) => { for a in args { collect_blocks_expr(a, out); } }
        Expr::ArrLit(es) => { for e in es { collect_blocks_expr(e, out); } }
        Expr::Index(_, ie) => collect_blocks_expr(ie, out),
        Expr::Index2(_, ie, ie2) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); }
        Expr::Set(_, r) => collect_blocks_expr(r, out),
        _ => {}
    }
}
fn collect_blocks_stmts(stmts: &[Stmt], out: &mut Vec<(usize, Vec<String>, Vec<Expr>)>) {
    for s in stmts {
        match s {
            Stmt::MemvarDecl(..)|Stmt::MemvarUse(..)=>{},
            Stmt::Try(_, b, c, f) => {
                collect_blocks_stmts(b, out);
                if let Some((_, cb)) = c { collect_blocks_stmts(cb, out); }
                if let Some(fb) = f { collect_blocks_stmts(fb, out); }
            }
            Stmt::CatchBind(..) => {}
            Stmt::Break(_, e) => collect_blocks_expr(e, out),
            Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e) => collect_blocks_expr(e, out),
            Stmt::HDel(_, _, e) => { collect_blocks_expr(e, out); }
            Stmt::HDelAt(_, _, e) => { collect_blocks_expr(e, out); }
            Stmt::HClear(_, _) => {}
            Stmt::HFill(_, _, e) => { collect_blocks_expr(e, out); }
            Stmt::HSet(_, _, ke, ve) => { collect_blocks_expr(ke, out); collect_blocks_expr(ve, out); }
            Stmt::HSetCaseMatch(_, _, e) => { collect_blocks_expr(e, out); }
            Stmt::HMerge(_, _, _) => {}
            Stmt::HCopy(_, _, _, se, ce) => { if let Some(e) = se { collect_blocks_expr(e, out); } if let Some(e) = ce { collect_blocks_expr(e, out); } }
            Stmt::ArrSet(_, _, ie, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(e, out); }
            Stmt::Print(_, es, _) => { for e in es { collect_blocks_expr(e, out); } }
            Stmt::Ret(_, Some(e)) => collect_blocks_expr(e, out),
            Stmt::SelfSet(_, _, e) | Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) => collect_blocks_expr(e, out),
            Stmt::SendSet(_, o, _, e) => { collect_blocks_expr(o, out); collect_blocks_expr(e, out); }
            Stmt::Ret(_, None) | Stmt::Exit(_) | Stmt::Loop(_) => {}
            Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => collect_blocks_expr(e, out),
            Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e) => collect_blocks_expr(e, out),
            Stmt::AFill(_, _, e, se, ce) => { collect_blocks_expr(e, out); if let Some(x) = se { collect_blocks_expr(x, out); } if let Some(x) = ce { collect_blocks_expr(x, out); } }
            Stmt::ArrSet2(_, _, ie, ie2, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(e, out); }
            Stmt::ArrSet3(_, _, ie, ie2, ie3, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(e, out); }
            Stmt::ArrSet4(_, _, ie, ie2, ie3, ie4, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(ie4, out); collect_blocks_expr(e, out); }
            Stmt::AAddSub(_, _, ie, e) | Stmt::ASizeSub(_, _, ie, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(e, out); }
            Stmt::AAddSub2(_, _, ie, ie2, e) | Stmt::ASizeSub2(_, _, ie, ie2, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(e, out); }
            Stmt::AAddSub3(_, _, ie, ie2, ie3, e) | Stmt::ASizeSub3(_, _, ie, ie2, ie3, e) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); collect_blocks_expr(ie3, out); collect_blocks_expr(e, out); }
            Stmt::If(_, c, a, b) => { collect_blocks_expr(c, out); collect_blocks_stmts(a, out); collect_blocks_stmts(b, out); }
            Stmt::While(_, c, body) => { collect_blocks_expr(c, out); collect_blocks_stmts(body, out); }
            Stmt::For(_, _, a, b, c, body) => { collect_blocks_expr(a, out); collect_blocks_expr(b, out); collect_blocks_expr(c,out); collect_blocks_stmts(body, out); }
            Stmt::ForEach(_, _, c, body, _) => { collect_blocks_expr(c, out); collect_blocks_stmts(body, out); }
            Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { collect_blocks_expr(c, out); } collect_blocks_stmts(body, out); }
            Stmt::Switch(_, sel, arms, otherwise) => { collect_blocks_expr(sel, out); for (_, _, b) in arms { collect_blocks_stmts(b, out); } if let Some((_, ob)) = otherwise { collect_blocks_stmts(ob, out); } }
        }
    }
}

// Emit one block as a function with the standard convention: parameters
// copied from the caller's argument slots, body expressions evaluated in
// order, the LAST one's value returned in %rax (probe c4). AScan blocks
// additionally receive the OWNER's %rbp in %r10 and copy their captures
// from it in the prologue (read-only borrows; the block runs strictly
// inside the owner's frame lifetime). Parameters keep their analysis
// types (I64 elements or borrowed Str elements).
fn emit_block(owner: &str, id: usize, params: &[String], body: &[Expr], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, caps: &[(String, usize, Ty)]) {
    emit_block_dispatch::emit_block_dispatch(owner, id, params, body, sigs, strs, out, target, caps)
}

fn cg_func(f: &Func, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, byref: Option<&Vec<bool>>) {
    cg_func_dispatch::cg_func_dispatch(f, sigs, strs, out, target, byref)
}




// This new limit uses the existing raw writer and fatal/trace exit. Only
// the native console profile needs its existing early-close boundary.
fn hash_helpers() -> String {
    let mut result=HASH_HELPERS.replace("    # @HASH_FATAL_CLOSE@\n", if CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get()) { "    call hbc_gtstd_before_fatal\n" } else { "" });
    if hash_case_logical_profile() {result.push_str(HASH_CLEAR_KEEPCASE_HELPER);}
    result
}





// Scalar kind reads are explicitly annotated at their codegen source sites.
// Keep non-DBF assembly byte-identical; DBF kind tests read low8 bits only.
// Do not apply this to indices, array-layout kinds, bytes or NumLocal metadata.
fn finalize_tag_kind_accessors(out: String, dbf: bool) -> String {
    let mut result = String::with_capacity(out.len());
    let mut rest = out.as_str();
    while let Some(at) = rest.find("@HBC_TAG_KIND@") {
        result.push_str(&rest[..at]);
        rest = &rest[at + "@HBC_TAG_KIND@".len()..];
        let end = rest.find("@HBC_TAG_END@").expect("closed kind accessor");
        let op = &rest[..end];
        if !dbf { result.push_str(op); }
        else {
            let mut low = op.to_string();
            for (old,new) in [("%rax","%al"),("%rcx","%cl"),("%rdx","%dl"),("%rsi","%sil"),("%rdi","%dil"),("%r8","%r8b"),("%r9","%r9b"),("%r10","%r10b"),("%r11","%r11b")] {
                // Memory address registers stay64-bit. Only standalone operands
                // are renamed, never registers within (...) addressing.
                let parts:Vec<&str> = low.split(", ").collect();
                low = parts.iter().map(|p| if *p==old {new.to_string()} else if p.ends_with(old) && !p.contains('(') {p.replace(old,new)} else {p.to_string()}).collect::<Vec<_>>().join(", ");
            }
            if low.starts_with("cmpq ") {low.replace_range(..5,"cmpb ");}
            else if low.starts_with("cmp ") {low.replace_range(..4,"cmpb ");}
            else if low.starts_with("test ") {low.replace_range(..5,"testb ");}
            else {panic!("unrecognized scalar kind accessor");}
            result.push_str(&low);
        }
        rest = &rest[end + "@HBC_TAG_END@".len()..];
    }
    result.push_str(rest);
    assert!(!result.contains("@HBC_TAG_"));
    result
}

// Emit one descriptor tree per module array literal. String cells point at
// an emitted {length, bytes} pair; child arrays recurse. Returns the
// descriptor label. Private105/106 leaves become owned float/scalar date
// runtime cells during build; neither descriptor tag escapes into cells.
fn emit_sarr_desc(out: &mut String, strs: &mut Vec<String>, expr: &Expr) -> String {
    let id = fresh_lbl();
    let label = format!(".Lsarrd{}", id);
    let es = match expr { Expr::ArrLit(es) => es.clone(), Expr::DArrNew => Vec::new(), _ => unreachable!("checked STATIC") };
    let mut body = String::new();
    for e in &es {
        match e {
            Expr::Int(v) => body.push_str(&format!("    .quad 0, {}\n", v)),
            Expr::Call(_,aa)=>{
                let text=match &aa[0]{Expr::Str(t)=>t,_=>unreachable!("checked date literal")};
                let ix=strs.len();strs.push(text.clone());
                out.push_str(&format!("    .data\n    .align 8\n.Lsarrdate{id}_{ix}: .quad {}, .Lstr{ix}\n    .text\n",text.len()));
                body.push_str(&format!("    .quad 106, .Lsarrdate{id}_{ix}\n"));
            }
            Expr::Float(..)|Expr::FloatV(..)=>{
                let (bits,meta)=match e{
                    Expr::Float(t,d)=>(float_lit::harbour_parse_f64(t).expect("checked float").to_bits(),(10u64<<16)|(*d as u64)),
                    Expr::FloatV(b,d)=>{let v=f64::from_bits(*b);(*b,((if v>9999999999.0||v< -999999999.0{20u64}else{10u64})<<16)|(*d as u64))},
                    _=>unreachable!(),
                };
                out.push_str(&format!("    .data\n    .align 8\n.Lsarrf{id}_{}: .quad {bits}, {meta}\n    .text\n",body.len()));
                body.push_str(&format!("    .quad 105, .Lsarrf{id}_{}\n",body.len()));
            }
            Expr::Log(v) => body.push_str(&format!("    .quad 3, {}\n", if *v {1} else {0})),
            Expr::Nil => body.push_str("    .quad 1, 0\n"),
            Expr::Str(text) => {
                let ix = strs.len(); strs.push(text.clone());
                out.push_str(&format!("    .data\n    .align 8\n.Lsarrs{}_{}: .quad {}, .Lstr{}\n    .text\n", id, ix, text.len(), ix));
                body.push_str(&format!("    .quad 4, .Lsarrs{}_{}\n", id, ix));
            }
            Expr::ArrLit(_) | Expr::DArrNew => {
                let child = emit_sarr_desc(out, strs, e);
                body.push_str(&format!("    .quad 16, {}\n", child));
            }
            _ => unreachable!("checked STATIC"),
        }
    }
    out.push_str(&format!("    .data\n    .align 8\n{}: .quad {}\n{}    .text\n", label, es.len(), body));
    label
}

thread_local! {static EVAL_HINT: std::cell::RefCell<(std::collections::HashMap<usize, Vec<Ty>>, std::collections::HashMap<String, usize>)> = std::cell::RefCell::new((std::collections::HashMap::new(), std::collections::HashMap::new()));}
// CLOSURE-2: parameter types of a block literal called through Eval. A
// literal Str argument (or a Str-literal LOCAL) types its parameter as a
// borrowed Str; every Eval call site of the block must agree, otherwise the
// block keeps integer parameters and the Eval check names the mismatch.
fn eval_hints(funcs: &[Func]) {
    EVAL_HINT.with(|m| { let mut m = m.borrow_mut(); m.0.clear(); m.1.clear(); });
    let mut ambiguous: std::collections::HashSet<String> = std::collections::HashSet::new();
    for f in funcs { eval_hints_fn(f, &mut ambiguous); }
    EVAL_HINT.with(|m| { let mut m = m.borrow_mut(); for v in &ambiguous { m.1.remove(v); } });
    eval_call_scope::analyze(funcs);
}
fn eval_hints_fn(f: &Func, ambiguous: &mut std::collections::HashSet<String>) {
    let mut vars: std::collections::HashMap<String, usize> = std::collections::HashMap::new();
    let mut arity: std::collections::HashMap<usize, usize> = std::collections::HashMap::new();
    let mut lit: std::collections::HashMap<String, Ty> = std::collections::HashMap::new();
    visit_stmts_ref(&f.stmts, &mut |st| match st {
        Stmt::Local(_, v, Expr::BlockLit(id, ps, _)) | Stmt::Assign(_, v, Expr::BlockLit(id, ps, _)) => { vars.insert(v.clone(), *id); arity.insert(*id, ps.len()); }
        Stmt::Local(_, v, Expr::Str(_)) => { lit.insert(v.clone(), Ty::Str); }
        Stmt::Local(_, v, Expr::Int(_)) => { lit.insert(v.clone(), Ty::I64); }
        _ => {}
    }, &mut |_| {});
    let mut hint: std::collections::HashMap<usize, Vec<Option<Ty>>> = std::collections::HashMap::new();
    let mut conflict: std::collections::HashSet<(usize, usize)> = std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
        if let Expr::Call(id, args) = e {
            if is_builtin(id, "eval") && !args.is_empty() {
                let bid = match &args[0] { Expr::BlockLit(i, ps, _) => { arity.insert(*i, ps.len()); Some(*i) }, Expr::Var(v) => vars.get(v).copied(), _ => None };
                if let Some(bid) = bid {
                    let k = arity.get(&bid).copied().unwrap_or(0);
                    let h = hint.entry(bid).or_insert_with(|| vec![None; k]);
                    for (i, a) in args[1..].iter().enumerate().take(k) {
                        let t = match a { Expr::Str(_) => Ty::Str, Expr::Var(v) => lit.get(v).copied().unwrap_or(Ty::I64), _ => Ty::I64 };
                        match h[i] { None => h[i] = Some(t), Some(o) if o != t => { conflict.insert((bid, i)); } _ => {} }
                    }
                }
            }
        }
    });
    EVAL_HINT.with(|m| {
        let mut m = m.borrow_mut();
        for (v, id) in vars { if let Some(o) = m.1.insert(v.clone(), id) { if o != id { ambiguous.insert(v); } } }
        for (bid, h) in hint { let tys: Vec<Ty> = h.iter().enumerate().map(|(i, t)| if conflict.contains(&(bid, i)) { Ty::I64 } else { t.unwrap_or(Ty::I64) }).collect(); if tys.iter().any(|t| *t != Ty::I64) { m.0.insert(bid, tys); } }
    });
}
thread_local! {static ESC_ENV_USED: std::cell::Cell<bool> = std::cell::Cell::new(false);}
// CLOSURE-1: the tagged-environment shim and the block alignment exist only
// in programs that build a heap environment; every other program keeps its
// previous assembly byte for byte.
// Only calls that resolve to intrinsics register here. Name resolution and
// argument validation precede this; the full program decides the macro ABI.
fn record_literal_gt_use(line: usize, requirement: &'static str) {
    LITERAL_GT_USE.with(|state| {
        if state.get().is_none() { state.set(Some((line, requirement))); }
    });
}

fn uses_macro_runtime() -> bool {
    MACRO_CONTEXT.with(|current| current.get())
        || (STR_DYN.with(|tracked| tracked.get()) && !THREADS.with(|enabled| enabled.get()))
}

fn emit_asm(funcs: &[Func], sigs: &[Sig], externs: &[String], target: Target, instrument: bool) -> String {
    let out = emit_asm_inner(funcs, sigs, externs, target, instrument);
    if ESC_ENV_USED.with(|v| v.get()) { return out; }
    out.replace("    test $1, %r11\n    jz 8f\n    dec %r11\n    mov 8(%r11), %r10\n    lea 16(%r11,%r10), %r10\n    mov (%r11), %r11\n8:\n", "").replace("    .align 2\nhbc_blk_", "hbc_blk_")
}
fn emit_asm_inner(funcs: &[Func], sigs: &[Sig], externs: &[String], target: Target, instrument: bool) -> String {
    box_gtstd::reset();
    let mut recoverable=false;
    for f in funcs {visit_stmts_ref(&f.stmts,&mut |s|{if matches!(s,Stmt::Try(..)){recoverable=true;}},&mut |_|{});}
    compute_param_mut(funcs);
    let nclasses = CLASSES.with(|c| c.borrow().len());
    if nclasses > 0 && !matches!(target, Target::Linux | Target::Windows) {
        eprintln!("error: classes support Linux and Windows targets in this increment (Mach-O pending)");
        process::exit(1);
    }
    if THREADS.with(|c| c.get()) && module_static::has_objects() {
        eprintln!("error: module STATIC object storage with threads is outside this increment");process::exit(1);
    }
    if THREADS.with(|c| c.get()) && funcs.iter().any(|f| f.stmts.iter().any(|s| matches!(s, Stmt::Static(_,_,Expr::Str(_) | Expr::Log(_) | Expr::ArrLit(_) | Expr::DArrNew)))) {
        eprintln!("error: module STATIC logical/string/array storage with threads is outside this increment"); process::exit(1);
    }
    if THREADS.with(|c| c.get()) && instrument {
        eprintln!("error: --instrument is not supported with threads in this increment (the allocation registry is process-global)");
        process::exit(1);
    }
    if uses_macro_runtime() { MACRO_CONTEXT.with(|state| state.set(true)); }
    // MEMVAR cleanup is measured on ordinary Linux only. Its owner-frame
    // landing path leaves the context intact for the destination pad.
    let frame_profile = !MACRO_CONTEXT.with(|c|c.get()) || CURDIR_LINUX_NATIVE.with(|c|c.get());
    FRAME_UNWIND.with(|v|v.set(recoverable && matches!(target,Target::Linux|Target::Windows) && !MACHO_MODE.with(|v|v.get()) && !THREADS.with(|c|c.get()) && frame_profile && !(STR_PRELUDE.with(|c|c.get()) && !THREADS.with(|c|c.get()))));
    if MACRO_CONTEXT.with(|c|c.get())&&THREADS.with(|c|c.get()){eprintln!("error: MEMVAR/macro contexts with threads are outside this stage");process::exit(1);}
    if INDEXKEY_INTRINSIC.with(|used|used.get())&&THREADS.with(|c|c.get()){eprintln!("error: IndexKey() does not support programs that start threads: the DBF adapter state is unlocked");process::exit(1);}
    if QUIT_USED.with(|v|v.get()) {
        if THREADS.with(|c|c.get()) {eprintln!("error: QUIT in a program with threads is outside this increment (it would return on the main thread's stack)");process::exit(1);}
        if !EXIT_QUIT_ROUTE.with(|v|v.get()) && funcs.iter().any(|f| f.init && format!("{:?}", f.stmts).contains("\"hbc_quit\"")) {eprintln!("error: QUIT inside an INIT procedure is outside this increment (Main has not been entered)");process::exit(1);}
    }
    let mut out = String::new();
    if ERRORLEVEL_USED.with(|v|v.get()) {out.push_str(".data\n.align 8\nhbc_errorlevel: .quad 0\n.text\n");}
    if FILE_USED.with(|v|v.get()) {
        if FILE_PATH_LINE.with(|v|v.get().is_some()) && (DBF_USED.with(|v|v.get()) || hb_rdd() || THREADS.with(|v|v.get())) {
            eprintln!("error: SET DEFAULT/PATH with DBF or threads is outside this increment (shared path state is not integrated)");process::exit(1);
        }
        out.push_str(match target {Target::Linux=>lf_str!("../generated/hrfile_linux.s"),Target::Windows=>lf_str!("../generated/hrfile_windows.s")});
    }
    out.push_str("# generated by hbc (PoC: Harbour syntax -> x86-64 assembly)\n");
    if QUIT_USED.with(|v|v.get()) {out.push_str("    .data\n    .align 8\nhbc_quit_rsp: .quad 0\n    .text\n");}
    if EXIT_QUIT_ROUTE.with(|v|v.get()) {out.push_str("    .data\n.align 8\nhbc_exit_quit_target: .quad 0\n.text\n");}
    if MAIN_ARGS_USED.with(|v|v.get()) {out.push_str(match target {Target::Linux=>MAIN_ARG_LINUX,Target::Windows=>MAIN_ARG_WINDOWS});}
    let gtstd_native=(CURDIR_LINUX_NATIVE.with(|v|v.get())||LLVM_CONSOLE_SIDECAR.with(|v|v.get()))&&!THREADS.with(|v|v.get());
    if gtstd_native {out.push_str(lf_str!("gtstd_linux.s"));out.push_str(lf_str!("../generated/hrgtstd.s"));}
    else {out.push_str(CONSOLE_NUL_HELPER);}
    if DIRMAKE_USED.with(|v|v.get()) {
        // Original MIT implementation. Compiler strings are counted, not
        // necessarily terminated. Make one owned NUL-terminated OS snapshot.
        if matches!(target, Target::Windows) {
            // Windows PE: one CreateDirectoryW(path, NULL). The counted
            // string is cut at the first NUL, widened with the OEM code page
            // (the page the Harbour oracle measured) into an owned UTF-16
            // snapshot; failure is -GetLastError, success 0.
            // Counted length must fit the int32 cchWideChar/cbMultiByte of the API:
            // longer is ERROR_FILENAME_EXCED_RANGE (-206, defined choice, not oracle-measured).
            // A failed conversion of a non-empty path is -3 (ERROR_PATH_NOT_FOUND), no path created.
            out.push_str("    .text\nhbc_dirmake:\n    push %rbp\n    mov %rsp, %rbp\n    sub $96, %rsp\n    mov $0x7ffffffe, %rax\n    cmp %rax, %rsi\n    jbe .Ldmw_len_ok\n    mov $-206, %rax\n    leave\n    ret\n.Ldmw_len_ok:\n    mov %rdi, -8(%rbp)\n    mov %rsi, -16(%rbp)\n    add $1, %rsi\n    jc hbc_oom\n    add %rsi, %rsi\n    jc hbc_oom\n    call hbc_stralloc\n    mov %rax, -24(%rbp)\n    mov -8(%rbp), %rsi\n    mov -16(%rbp), %rcx\n    xor %edx, %edx\n.Ldmw_nl:\n    cmp %rcx, %rdx\n    jae .Ldmw_nd\n    cmpb $0, (%rsi,%rdx)\n    je .Ldmw_nd\n    add $1, %rdx\n    jmp .Ldmw_nl\n.Ldmw_nd:\n    mov %rdx, -16(%rbp)\n    xor %eax, %eax\n    test %rdx, %rdx\n    jz .Ldmw_term\n    mov $1, %ecx\n    xor %edx, %edx\n    mov -8(%rbp), %r8\n    mov -16(%rbp), %r9\n    mov -24(%rbp), %rax\n    mov %rax, 32(%rsp)\n    mov %r9, 40(%rsp)\n    call MultiByteToWideChar\n    mov %eax, %eax\n    test %eax, %eax\n    jnz .Ldmw_term\n    movq $-3, -16(%rbp)\n    jmp .Ldmw_free\n.Ldmw_term:\n    mov %eax, %eax\n    mov -24(%rbp), %rcx\n    movw $0, (%rcx,%rax,2)\n    xor %edx, %edx\n    call CreateDirectoryW\n    test %eax, %eax\n    jnz .Ldmw_ok\n    call GetLastError\n    mov %eax, %eax\n    neg %rax\n    mov %rax, -16(%rbp)\n    jmp .Ldmw_free\n.Ldmw_ok:\n    movq $0, -16(%rbp)\n.Ldmw_free:\n    mov -24(%rbp), %rdi\n    call hbc_freestr\n    mov -16(%rbp), %rax\n    leave\n    ret\n");
        } else {
            out.push_str("    .text\nhbc_dirmake:\n    push %rbp\n    mov %rsp, %rbp\n    sub $32, %rsp\n    mov %rdi, -8(%rbp)\n    mov %rsi, -16(%rbp)\n    add $1, %rsi\n    jc hbc_oom\n    call hbc_stralloc\n    mov %rax, -24(%rbp)\n    mov -8(%rbp), %rsi\n    mov %rax, %rdi\n    mov -16(%rbp), %rcx\n    rep movsb\n    movb $0, (%rdi)\n    mov %rax, %rdi\n    mov $511, %esi\n    mov $83, %eax\n    syscall\n    mov %rax, -16(%rbp)\n    mov -24(%rbp), %rdi\n    call hbc_freestr\n    mov -16(%rbp), %rax\n    leave\n    ret\n");
        }
    }
    if INKEY_USED.with(|v|v.get()) {
        // Original MIT implementation. rdi = timeout in ms (0 = no wait).
        // A CLOCK_MONOTONIC deadline is fixed on entry; poll/read/nanosleep
        // are retried on EINTR with the REMAINING time. A readable byte is
        // returned; on EOF, closed or hung-up stdin the remaining time to the
        // deadline is slept (never the full timeout again) and the result is 0.
        // No raw mode: tty input stays line-buffered.
        if matches!(target, Target::Windows) {
            // Stack map: locals rbp-8..rbp-56 (ms,handle,type,deadline,count/avail,byte,flag); outgoing area
            // (32-byte shadow + args 5/6) is rsp..rsp+47 = rbp-112..rbp-65, below every local. Do not move locals into it.
            // Windows PE: stdin is classified with GetFileType. Pipe: PeekNamedPipe
            // (ERROR_NOT_SUPPORTED, as Wine answers for anonymous pipes = blocking ReadFile like the oracle; other error = closed pipe = EOF) then Sleep(1) slices until the
            // GetTickCount64 deadline. Disk file / other: ReadFile of one byte,
            // 0 bytes or failure = EOF. EOF with a timeout sleeps the REMAINING
            // time. Result is the byte or 0. Real console stdin is not measured.
            out.push_str("    .text\nhbc_inkey:\n    push %rbp\n    mov %rsp, %rbp\n    sub $112, %rsp\n    mov %rdi, -8(%rbp)\n    mov $-10, %ecx\n    call GetStdHandle\n    mov %rax, -16(%rbp)\n    mov %rax, %rcx\n    call GetFileType\n    mov %eax, -24(%rbp)\n    call GetTickCount64\n    add -8(%rbp), %rax\n    mov %rax, -32(%rbp)\n    movq $0, -56(%rbp)\n.Linkey_loop:\n    cmpl $3, -24(%rbp)\n    jne .Linkey_read\n    movl $0, -40(%rbp)\n    mov -16(%rbp), %rcx\n    xor %edx, %edx\n    xor %r8d, %r8d\n    xor %r9d, %r9d\n    lea -40(%rbp), %rax\n    mov %rax, 32(%rsp)\n    movq $0, 40(%rsp)\n    call PeekNamedPipe\n    test %eax, %eax\n    jz .Linkey_peekfail\n    cmpl $0, -40(%rbp)\n    jne .Linkey_read\n    cmpq $0, -8(%rbp)\n    je .Linkey_none\n    call GetTickCount64\n    cmp -32(%rbp), %rax\n    jae .Linkey_none\n    mov $1, %ecx\n    call Sleep\n    jmp .Linkey_loop\n.Linkey_peekfail:\n    call GetLastError\n    cmp $50, %eax\n    jne .Linkey_eof\n    movq $1, -56(%rbp)\n    jmp .Linkey_read\n    jmp .Linkey_eof\n.Linkey_read:\n    movl $0, -40(%rbp)\n    movb $0, -48(%rbp)\n    mov -16(%rbp), %rcx\n    lea -48(%rbp), %rdx\n    mov $1, %r8d\n    lea -40(%rbp), %r9\n    movq $0, 32(%rsp)\n    call ReadFile\n    test %eax, %eax\n    jz .Linkey_eof\n    cmpl $1, -40(%rbp)\n    jne .Linkey_eof\n    movzbl -48(%rbp), %eax\n    leave\n    ret\n.Linkey_eof:\n    cmpq $0, -8(%rbp)\n    je .Linkey_none\n    cmpq $0, -56(%rbp)\n    je .Linkey_rem\n    call GetTickCount64\n    add -8(%rbp), %rax\n    mov %rax, -32(%rbp)\n.Linkey_rem:\n    call GetTickCount64\n    mov -32(%rbp), %rcx\n    sub %rax, %rcx\n    jbe .Linkey_none\n    call Sleep\n.Linkey_none:\n    xor %eax, %eax\n    leave\n    ret\n");
        } else {
        out.push_str("    .text\nhbc_inkey:\n    push %rbp\n    mov %rsp, %rbp\n    sub $64, %rsp\n    mov %rdi, -8(%rbp)\n    test %rdi, %rdi\n    jz .Linkey_loop\n    mov $1, %edi\n    lea -48(%rbp), %rsi\n    mov $228, %eax\n    syscall\n    mov -48(%rbp), %rax\n    imul $1000000000, %rax, %rax\n    add -40(%rbp), %rax\n    mov -8(%rbp), %rcx\n    imul $1000000, %rcx, %rcx\n    add %rcx, %rax\n    mov %rax, -56(%rbp)\n.Linkey_loop:\n    cmpq $0, -8(%rbp)\n    jz .Linkey_poll0\n    mov $1, %edi\n    lea -48(%rbp), %rsi\n    mov $228, %eax\n    syscall\n    mov -48(%rbp), %rax\n    imul $1000000000, %rax, %rax\n    add -40(%rbp), %rax\n    mov -56(%rbp), %rcx\n    sub %rax, %rcx\n    jle .Linkey_none\n    add $999999, %rcx\n    mov %rcx, %rax\n    xor %edx, %edx\n    mov $1000000, %rcx\n    div %rcx\n    mov %rax, %rdx\n    jmp .Linkey_poll\n.Linkey_poll0:\n    xor %edx, %edx\n.Linkey_poll:\n    movl $0, -16(%rbp)\n    movw $1, -12(%rbp)\n    movw $0, -10(%rbp)\n    lea -16(%rbp), %rdi\n    mov $1, %esi\n    mov $7, %eax\n    syscall\n    cmp $-4, %rax\n    je .Linkey_intr\n    test %rax, %rax\n    jl .Linkey_eof\n    jz .Linkey_none\n    movzwl -10(%rbp), %eax\n    test $1, %eax\n    jz .Linkey_eof\n    xor %eax, %eax\n    xor %edi, %edi\n    lea -24(%rbp), %rsi\n    mov $1, %edx\n    syscall\n    cmp $1, %rax\n    je .Linkey_got\n    cmp $-4, %rax\n    je .Linkey_intr\n    jmp .Linkey_eof\n.Linkey_got:\n    movzbl -24(%rbp), %eax\n    leave\n    ret\n.Linkey_intr:\n    cmpq $0, -8(%rbp)\n    je .Linkey_none\n    jmp .Linkey_loop\n.Linkey_eof:\n    cmpq $0, -8(%rbp)\n    je .Linkey_none\n.Linkey_sleep:\n    mov $1, %edi\n    lea -48(%rbp), %rsi\n    mov $228, %eax\n    syscall\n    mov -48(%rbp), %rax\n    imul $1000000000, %rax, %rax\n    add -40(%rbp), %rax\n    mov -56(%rbp), %rcx\n    sub %rax, %rcx\n    jle .Linkey_none\n    mov %rcx, %rax\n    xor %edx, %edx\n    mov $1000000000, %rcx\n    div %rcx\n    mov %rax, -48(%rbp)\n    mov %rdx, -40(%rbp)\n    lea -48(%rbp), %rdi\n    xor %esi, %esi\n    mov $35, %eax\n    syscall\n    jmp .Linkey_sleep\n.Linkey_none:\n    xor %eax, %eax\n    leave\n    ret\n");
        }
    }
    match target {
        Target::Linux => out.push_str("# target: linux - no libc, I/O via own syscall helpers at the end\n"),
        Target::Windows => out.push_str("# target: windows - no CRT, I/O via own helpers calling kernel32 at the end\n"),
    }
    match target {
        Target::Linux => {
            out.push_str("    .text\n    .globl _start\n_start:\n");
            if MAIN_ARGS_USED.with(|v|v.get()) {out.push_str("    mov (%rsp), %rax\n    mov %rax, hbc_main_argc(%rip)\n    lea 8(%rsp), %rax\n    mov %rax, hbc_main_argv(%rip)\n");}
            if shared_local::active(){out.push_str("    mov %rsp, hbc_sarr_stack_top(%rip)\n");}
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %rbp\n    and $-16, %rsp\n    sub $256, %rsp\n    mov %rsp, %rdi\n    call hrmacro_start\n");
                if DBF_USED.with(|v|v.get()) {out.push_str("    mov %rsp, %rdi\n    lea hrm_field_get(%rip), %rsi\n    call hrmacro_enable_field\n");}
            }
            if funcs.iter().any(|f| f.stmts.iter().any(|st| matches!(st, Stmt::Static(_,_,Expr::Str(_))))) { out.push_str("    call hbc_module_strings_init\n"); }
            if funcs_have_shared_arrays(funcs) { out.push_str("    call hbc_module_arrays_init\n"); }
            // QUIT from INIT skips remaining startup hooks and Main, but
            // Harbour still executes EXIT hooks. Record the pristine entry
            // stack before startup calls can overwrite their return slots.
            if EXIT_QUIT_ROUTE.with(|v|v.get()) {out.push_str("    mov %rsp, hbc_quit_rsp(%rip)\n    movq $0, hbc_exit_quit_target(%rip)\n");}
            // Pinned oracle: INIT hooks run in reverse source order, once
            // before Main. Ordinary symbols cannot spell the '$' suffix.
            for f in funcs.iter().rev().filter(|f| f.init) {
                if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %r10\n");}
                out.push_str(&format!("    call hbc_fn_{}\n", f.name));
            }
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %r10\n");}
            if QUIT_USED.with(|v|v.get()) {out.push_str("    mov %rsp, hbc_quit_rsp(%rip)\n");}
            if EXIT_QUIT_ROUTE.with(|v|v.get()) {out.push_str("    movq $0, hbc_exit_quit_target(%rip)\n");}
            out.push_str("    call hbc_fn_main\n");
            if EXIT_QUIT_ROUTE.with(|v|v.get()) {out.push_str(".Lexit_hooks_begin:\n    movq $1, hbc_exit_quit_target(%rip)\n");}
            // Harbour oracle: EXIT hooks run in source order after Main,
            // before persistent storage is released. INIT uses reverse order.
            for f in funcs.iter().filter(|f|f.name.ends_with("$exit")) {
                out.push_str(&format!("    call hbc_fn_{}\n",f.name));
            }
            if EXIT_QUIT_ROUTE.with(|v|v.get()) {out.push_str(".Lexit_hooks_done:\n");}
            if funcs.iter().any(|f|f.name.ends_with("$exit")) {out.push_str("    movq $1, hbc_exit_hooks_completed(%rip)\n");}
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %rdi\n    call hrmacro_destroy\n");}
            out.push_str("    call hbc_persistent_cleanup\n    call hbc_str_cache_flush\n");
            if gtstd_native {out.push_str("    call hbc_gtstd_close\n");}
            if ERRORLEVEL_USED.with(|v|v.get()) {out.push_str("    mov hbc_errorlevel(%rip), %edi\n    mov $60, %eax\n    syscall\n\n");}
            else {out.push_str("    mov $60, %eax\n    xor %edi, %edi\n    syscall\n\n");}
        }
        Target::Windows => {
            // Process entry: no CRT. rsp % 16 == 8 on entry (loader calls
            // the entry point); push rbp + sub 48 realigns to 16 and leaves
            // 32 bytes of shadow space for the Win64 calls.
            out.push_str("    .text\n    .globl _start\n_start:\n");
            out.push_str("    push %rbp\n    mov %rsp, %rbp\n");
            // The Win64 loader does not guarantee one specific rsp % 16 at
            // the entry point; align explicitly instead of assuming.
            out.push_str("    and $-16, %rsp\n    sub $48, %rsp\n");
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    sub $256, %rsp\n    mov %rsp, %rdi\n    call hrmacro_start\n");
                if DBF_USED.with(|v|v.get()) {out.push_str("    mov %rsp, %rdi\n    lea hrm_field_get(%rip), %rsi\n    call hrmacro_enable_field\n");}
            }
            if funcs.iter().any(|f| f.stmts.iter().any(|st| matches!(st, Stmt::Static(_,_,Expr::Str(_))))) { out.push_str("    call hbc_module_strings_init\n"); }
            if funcs_have_shared_arrays(funcs) { out.push_str("    call hbc_module_arrays_init\n"); }
            // Pinned oracle: INIT hooks run in reverse source order, once
            // before Main. Ordinary symbols cannot spell the '$' suffix.
            for f in funcs.iter().rev().filter(|f| f.init) {
                if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %r10\n");}
                out.push_str(&format!("    call hbc_fn_{}\n", f.name));
            }
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %r10\n");}
            if QUIT_USED.with(|v|v.get()) {out.push_str("    mov %rsp, hbc_quit_rsp(%rip)\n");}
            out.push_str("    call hbc_fn_main\n");
            if MACRO_CONTEXT.with(|c|c.get()){out.push_str("    mov %rsp, %rdi\n    call hrmacro_destroy\n");}
            if nclasses > 0 { out.push_str("    call hbc_obj_drop_pending\n"); }
            out.push_str("    call hbc_pflush\n");
            out.push_str("    call hbc_persistent_cleanup\n    call hbc_str_cache_flush\n");
            out.push_str("    xor %ecx, %ecx\n");
            out.push_str("    call ExitProcess\n\n");
        }
    }

    F64_CONSTS.with(|c| c.borrow_mut().clear());
    let mut strs: Vec<String> = Vec::new();
    for f in funcs {
        cg_func(f, sigs, &mut strs, &mut out, target, None);
    }
    // `@`-variants (hk216 family): one per (callee, mask) actually used;
    // the checker validated every one of these calls.
    let mut byref_emit = collect_byref_variants::collect_byref_variants(funcs);
    // Object FOR EACH (S12a; own probes fe1-fe5): the protocol sends are
    // synthetic (not in the AST), so force the `@x` variants of
    // __enumStart/__enumSkip (call-site index 1, after Self) even when
    // no user call site spells `@`.
    for f in funcs {
        if enum_protocol_method(&f.name) && f.params.len() >= 2 {
            let mut mask = vec![false; f.params.len()];
            mask[1] = true;
            byref_emit.insert((f.name.clone(), mask));
        }
    }
    for (vname, mask) in byref_emit {
        let f = funcs.iter().find(|f| f.name == *vname).expect("checked");
        cg_func(f, sigs, &mut strs, &mut out, target, Some(&mask));
    }

    // Extend-System bridge (docs/EXTEND-BRIDGE.md): one thunk per
    // EXTERNAL symbol. Since the H2.0 binding decision each thunk calls
    // the extension's HBHBR_FN_<NAME> symbol DIRECTLY (a missing C
    // function is a link error naming the symbol, like Harbour/hbmk2);
    // the section-walk dispatcher survives only in objects hbc emitted
    // before this change (they carry their own copy) and keeps working
    // against new hbhbr.o, whose HB_FUNC still registers its section
    // entry. Nothing here is emitted for a program without EXTERNAL.
    if nclasses > 0 {
        emit_class_runtime(sigs, &mut strs, &mut out, target);
    }
    if !externs.is_empty() {
        // The bridge channel (hbc_ext_argc/argv/ret_tag/ret_pay) is process
        // global, so a threaded program serializes EXTERNAL calls with a
        // recursive lock owned by the thread block (%fs:120): a C function
        // that evaluates an hbc codeblock may call EXTERNAL again.
        let ext_lock = THREADS.with(|v| v.get());
        if ext_lock {
            out.push_str("hbc_ext_lock:\n    push %rdx\n    mov %fs:120, %rdx\n    cmp hbc_ext_lk_owner(%rip), %rdx\n    je .Lextlk_mine\n.Lextlk_spin:\n    xor %eax, %eax\n    lock cmpxchg %rdx, hbc_ext_lk_owner(%rip)\n    je .Lextlk_mine\n    pause\n    jmp .Lextlk_spin\n.Lextlk_mine:\n    incq hbc_ext_lk_depth(%rip)\n    pop %rdx\n    ret\n");
            out.push_str("hbc_ext_unlock:\n    decq hbc_ext_lk_depth(%rip)\n    jnz .Lextlk_held\n    movq $0, hbc_ext_lk_owner(%rip)\n.Lextlk_held:\n    ret\n");
            out.push_str("    .data\n    .p2align 3\nhbc_ext_lk_owner: .quad 0\nhbc_ext_lk_depth: .quad 0\n    .text\n");
        }
        for name in externs.iter() {
            out.push_str(&format!("hbc_fn_{}:\n    push %rbp\n    mov %rsp, %rbp\n    sub $80, %rsp\n",name));
            if ext_lock { out.push_str("    call hbc_ext_lock\n"); }
            //32 bytes at rsp remain Win64 shadow space. Slots32..63 save
            //the old channel;64..79 retain this call's return across restore.
            for (i,slot) in ["argc","argv","ret_tag","ret_pay"].iter().enumerate() {
                out.push_str(&format!("    mov hbc_ext_{}(%rip), %rax\n    mov %rax, {}(%rsp)\n",slot,32+i*8));
            }
            out.push_str(&format!("    mov 16(%rbp), %rax\n    mov ${}, %r10\n    or %r10, %rax\n    mov %rax, hbc_ext_argc(%rip)\n    lea 32(%rbp), %rax\n    mov %rax, hbc_ext_argv(%rip)\n    movq $1, hbc_ext_ret_tag(%rip)\n    movq $0, hbc_ext_ret_pay(%rip)\n    call HBHBR_FN_{}\n    call hbc_ext_end\n    mov hbc_ext_ret_tag(%rip), %rax\n    mov %rax, 64(%rsp)\n    mov hbc_ext_ret_pay(%rip), %rax\n    mov %rax, 72(%rsp)\n",dyn_float::BRIDGE_HEAP_CAP,name.to_ascii_uppercase()));
            for (i,slot) in ["argc","argv","ret_tag","ret_pay"].iter().enumerate() {
                out.push_str(&format!("    mov {}(%rsp), %rax\n    mov %rax, hbc_ext_{}(%rip)\n",32+i*8,slot));
            }
            if ext_lock { out.push_str("    call hbc_ext_unlock\n"); }
            out.push_str("    mov 64(%rsp), %rax\n    mov 72(%rsp), %rdx\n    leave\n    ret\n");
        }
        // hbhbr.o calls back into these runtime helpers across the
        // object boundary; without the bridge they stay internal.
        out.push_str("    .globl hbc_strcpy\n    .globl hbc_freestr\n");
    }

    if funcs.iter().any(|f| f.stmts.iter().any(|st| matches!(st, Stmt::Static(_,_,Expr::Str(_))))) {
        out.push_str("hbc_module_strings_init:\n    push %rbp\n    mov %rsp, %rbp\n    sub $32, %rsp\n");
        let mut seen = std::collections::HashSet::new();
        for f in funcs { for st in &f.stmts { if let Stmt::Static(_,id,Expr::Str(text)) = st {
            let label = module_static::storage(&f.name,id);
            if seen.insert(label.clone()) {
                let ix = strs.len(); strs.push(text.clone());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %rsi\n    call hbc_strcpy\n    mov %rax, {}(%rip)\n    mov %rdx, {}+8(%rip)\n", ix,text.len(),label,label));
            }
        }}}
        out.push_str("    leave\n    ret\n");
    }
    if funcs_have_shared_arrays(funcs) {
        out.push_str(SARR_HELPERS);
        if shared_local::active() {
            out.push_str(lf_str!("shared_collect.s"));
            out.push_str(lf_str!("shared_clone.s"));
            out.push_str(lf_str!("shared_compare.s"));
            out.push_str("hbc_sarr_mark_globals:\n    push %rbp\n    mov %rsp, %rbp\n");
            let mut seen=std::collections::HashSet::new();
            for f in funcs {for st in &f.stmts {if let Stmt::Static(_,n,_)=st {if module_static::kind(&f.name,n)==Some(Ty::Dyn) {let l=module_static::storage(&f.name,n);if seen.insert(l.clone()){out.push_str(&format!("    cmpq $16, {l}(%rip)\n    jne 1f\n    mov {l}+8(%rip), %rax\n    movq $1, 32(%rax)\n1:\n"));}}}}}
            method_arrays::roots(&mut out);
            out.push_str("    leave\n    ret\n");
        }
        out.push_str("hbc_module_arrays_init:\n    push %rbp\n    mov %rsp, %rbp\n    sub $32, %rsp\n");
        let mut seen = std::collections::HashSet::new();
        let mut desc_out = String::new();
        for f in funcs { for st in &f.stmts { if let Stmt::Static(_,id,value) = st {
            let dynamic = module_static::kind(&f.name, id) == Some(Ty::Dyn) && matches!(value, Expr::ArrLit(_) | Expr::DArrNew);
            if !dynamic { continue; }
            let label = module_static::storage(&f.name,id);
            if seen.insert(label.clone()) {
                let desc = emit_sarr_desc(&mut desc_out, &mut strs, value);
                out.push_str(&format!("    lea {}(%rip), %rdi\n    call hbc_sarr_build\n    movq $16, {}(%rip)\n    mov %rax, {}+8(%rip)\n", desc, label, label));
            }
        }}}
        out.push_str("    leave\n    ret\n");
        out.push_str(&desc_out);
    }

// ---- module STATIC shared arrays (Dyn tag 16) ----
// Object layout: hbc_free-compatible buffers; data pointer O (O-8 is the
// capacity-in-elements header, element size 1). O+0 length, O+8 capacity
// in cells, O+16 registry link, O+24 cells data pointer C, O+32 collector mark (C-8 capacity
// in cells, element size 16). Cells are 16-byte {tag, payload} pairs:
// 0 i64, 1 NIL, 3 logical, 4 owned string (hbc_strcpy allocation), 16
// shared array reference (payload = child object). The cells buffer is
// separate so growth never moves the object identity that aliases and
// cycles point at. No refcounts: the registry owns every object and the
// exit sweep frees strings then objects; cycles are ordinary memory.
fn funcs_have_shared_arrays(funcs: &[Func]) -> bool {
    shared_local::active() || funcs.iter().any(|f| f.stmts.iter().any(|st| matches!(st, Stmt::Static(_, id, _) if module_static::kind(&f.name, id) == Some(Ty::Dyn))))
}



    let persistent_release = r"
hbc_persistent_release:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
@PERSISTENT_STRING_RELEASE@
    @HBC_TAG_KIND@cmpq $8, (%rdi)@HBC_TAG_END@
    jne 81f
    mov 8(%rdi), %r10
    movq $1, (%rdi)
    movq $0, 8(%rdi)
    mov %r10, %rdi
    test %rdi, %rdi
    jz 81f
    call hbc_persistent_payload_release
81: leave
    ret

# rdi is a retained scalar-array payload, not a root-slot address.
hbc_persistent_payload_release:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    subq $1, -16(%rdi)
    jnz 81f
    # Only scalar cells are admitted. Release the shared block itself.
    # hbc_free sees capacity-in-bytes at payload-24 via data=payload-16.
    sub $16, %rdi
    mov $1, %esi
    call hbc_free
81: leave
    ret
";
    if module_static::has_string_slots() {
        out.push_str(&persistent_release.replace("@PERSISTENT_STRING_RELEASE@\n", r"    @HBC_TAG_KIND@cmpq $4, (%rdi)@HBC_TAG_END@
    jne 82f
    # Owned string payload (statics pair increment): the slot owns the
    # hbc_strcpy copy; reset the cell to NIL before freeing, as below.
    mov 8(%rdi), %r10
    movq $1, (%rdi)
    movq $0, 8(%rdi)
    mov %r10, %rdi
    test %rdi, %rdi
    jz 81f
    call hbc_freestr
    jmp 81f
82:
"));
    } else {
        out.push_str(&persistent_release.replace("@PERSISTENT_STRING_RELEASE@\n", ""));
    }
    out.push_str("hbc_persistent_cleanup:\n    push %rbp\n    mov %rsp, %rbp\n    sub $32, %rsp\n");
    if funcs_have_shared_arrays(funcs) { out.push_str("    call hbc_sarr_sweep\n"); }
    let mut object_cleaned=std::collections::HashSet::new();
    for f in funcs {for st in &f.stmts {if let Stmt::Static(_,id,Expr::Nil)=st {
        if matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_))) {
            let label=module_static::storage(&f.name,id);
            if object_cleaned.insert(label.clone()){out.push_str(&format!("    mov {}(%rip), %rdi\n    movq $0, {}(%rip)\n    call hrobj_release\n",label,label));}
            continue;
        }
        let label=module_static::storage(&f.name,id);
        if object_cleaned.insert(label.clone()){out.push_str(&format!("    lea {}(%rip), %rdi\n    call hbc_persistent_release\n",label));}
    }}}
    let mut module_strings = std::collections::HashSet::new();
    for f in funcs { for st in &f.stmts { if let Stmt::Static(_,id,Expr::Str(_)) = st {
        let label = module_static::storage(&f.name,id);
        if module_strings.insert(label.clone()) {
            out.push_str(&format!("    mov {}(%rip), %rdi\n    movq $0, {}(%rip)\n    movq $0, {}+8(%rip)\n    test %rdi, %rdi\n    je 83f\n    call hbc_freestr\n83:\n",label,label,label));
        }
    }}}
    method_results::cleanup(&mut out);
    out.push_str("    leave\n    ret\n");
    // Thread thunks (one per hb_threadStart target) and the clone+futex
    // runtime. Emitted BEFORE the helper-selection contains-checks below
    // so e.g. the thunk's `call hbc_dyn_to_i64` pulls that helper in.
    THUNK_TEXT.with(|t| for (_, th) in t.borrow().iter() { out.push_str(th); });
    if THREADS.with(|c| c.get()) {
        match target {
            Target::Linux => out.push_str(THREAD_HELPERS_LINUX),
            Target::Windows => {
                out.push_str(&win_thread_helpers(THREAD_HELPERS_LINUX));
                out.push_str(&win_thread_emu());
            }
        }
    }
    if MUTEX.with(|c| c.get()) {
        match target {
            Target::Linux => out.push_str(MUTEX_HELPERS_LINUX),
            Target::Windows => out.push_str(&win_thread_helpers(MUTEX_HELPERS_LINUX)),
        }
    }
    // Runtime helpers (ours, hand-written; syscall-only on linux, three
    // kernel32 calls on windows).
    match target {
        Target::Windows => {
            if CLASSES.with(|c| !c.borrow().is_empty()) {
                // Same conditional tag-13 (object) arm as the Linux print
                // blob: an object prints NOTHING (Harbour oracle: same
                // rule as arrays) and class-free programs keep
                // byte-identical runtime asm.
                let marked = WIN_HELPERS.replace("    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je 9f\n    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je 9f\n    mov %rax, %r10", "    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je 9f\n    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je 9f\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    je 9f\n    mov %rax, %r10");
                assert!(marked.contains("$13"), "print blob tag-13 arm must apply");
                let marked = marked.replace("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    je 9f", "    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne .Lobj_print_not\n    cmpq $0, hbc_console_mode(%rip)\n    je 9f\n    btsq $63, hbc_pending(%rip)\n    jmp 9f\n.Lobj_print_not:");
                assert!(marked.contains(".Lobj_print_not:"), "object hold arm must apply");
                // Visible formatted output preserves held interior spaces,
                // but removes their object-only boundary annotation first.
                assert_eq!(marked.matches("hbc_pflush:\n").count(), 1);
                let marked = marked.replace("hbc_pflush:\n", "hbc_pflush:\n    btrq $63, hbc_pending(%rip)\n");
                out.push_str(&marked);
                assert_eq!(out.matches("    je hbc_write_bytes\n").count(), 1);
                out = out.replace("    je hbc_write_bytes\n", "    je hbc_obj_raw_write\n");
                out.push_str(r#"
hbc_obj_raw_write:
    test %rdx, %rdx
    jz .Lobj_raw_write
    call hbc_obj_drop_pending
.Lobj_raw_write:
    jmp hbc_write_bytes
# Only invisible-object holds use bit 63; string-only Windows output
# retains the existing GTCGI profile. No register clobbers. TLS lowering
# retargets this hbc_pending reference along with the existing counter.
hbc_obj_drop_pending:
    cmpq $0, hbc_pending(%rip)
    jns .Lobj_hold_done
    movq $0, hbc_pending(%rip)
.Lobj_hold_done:
    ret
"#);
            } else {
                out.push_str(WIN_HELPERS);
            }
            out.push_str(F64_HELPER);
            out.push_str(IDLESLEEP_WIN);
            if STR_ORIGIN_USED.with(|v| v.get()) {
                let m = "Limit: Str() width of an integer of unknown origin outside +-999999999\n";
                let bytes: Vec<String> = m.bytes().map(|b| b.to_string()).collect();
                out.push_str(&format!("\nhbc_str_origin_limit:\n    push %rbp\n    mov %rsp, %rbp\n    and $-16, %rsp\n    sub $48, %rsp\n    lea .Lstrorigmsg(%rip), %rax\n    mov ${}, %edx\n    call hbc_print_str\n    mov $1, %ecx\n    call ExitProcess\n.Lstrorigmsg:\n    .byte {}\n", m.len(), bytes.join(",")));
            }
            out.push_str(CTOR_HELPERS);
            out.push_str(ARRAY3_HELPER);
            out.push_str(&hash_helpers());
            out.push_str("\n    .section .rdata,\"r\"\n");
            emit_strings(&mut out, &strs);
    emit_f64_consts(&mut out);
            // Allocation registry only in instrumented builds (--instrument).
            out = out.replace("@REG_CACHE_ALLOC@", if instrument { REG_ALLOC_L } else { "" });
            out = out.replace("@REG_ALLOC_W@", if instrument { REG_ALLOC_W } else { "" });
            out = out.replace("@REG_FREE_W@", if instrument { REG_FREE_W } else { "" });
            out = out.replace("@REG_SFREE_W@", if instrument { REG_SFREE_W } else { "" });
            out = out.replace("@REG_HFREE_W@", if instrument { REG_HFREE_W } else { "" });
            out = out.replace("@REG_BAD_W@", if instrument { REG_BAD_W } else { "" });
            out = out.replace("@REG_DATA@", if instrument { REG_DATA } else { "" });
            out = out.replace("@HEAP_OFF@", if MACHO_MODE.with(|v| v.get()) { "1" } else { "0" });
            return {
        let active=DBF_USED.with(|v|v.get());
            // Scope arena (Goose hybrid I2), Windows leg: same wiring as the
            // Linux block below, which this early return would skip.
            if ARENA_ACTIVE.with(|a| a.get()) {
                out = out.replace("hbc_alloc:\n", "hbc_alloc:\n    cmpb $0, hbc_arena_ok(%rip)\n    je 979f\n    movb $0, hbc_arena_ok(%rip)\n    jmp hbc_aalloc\n979:");
                out = out.replace("    call hbc_str_cache_flush\n", "    call hbc_str_cache_flush\n    call hbc_arena_flush\n");
                out = out.replace("_start:\n    push %rbp\n    mov %rsp, %rbp\n    and $-16, %rsp\n    sub $48, %rsp\n",
                    "_start:\n    push %rbp\n    mov %rsp, %rbp\n    and $-16, %rsp\n    sub $48, %rsp\n    call hbc_arena_env_init\n");
                out.push_str(ARENA_WINDOWS);
                out = out.replace("@REG_ARENA_ALLOC@", "    decq hbc_mem_allocs(%rip)\n");
            }
        let mut result=finalize_trace(out,target);
        if THREADS.with(|c| c.get()) { result = finalize_threads(result, target); }
        if active {
            result=result.replace("    call hbc_fn_main\n", "    call hbc_fn_main\n    call hrdbf_app_close\n");
            result=result.replace("hbc_panic_exit:\n", "hbc_panic_exit:\n    and $-16, %rsp\n    call hrdbf_app_close\n");
            for helper in ["hbc_print_dyn","hbc_print_dyncell"] {
                let label=format!("{}:\n",helper);
                result=result.replace(&label,&format!("{}    cmpb $11, %al\n    je hbc_dbf_print\n    cmpb $12, %al\n    je hbc_dbf_print\n",label));
            }
            result=result.replace("hbc_dyn_to_i64:\n", "hbc_dyn_to_i64:\n    cmpb $12, %al\n    jne .Ldbfi64old\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    sub $8, %rsp\n    call hrdbf_app_integer\n    add $8, %rsp\n    xor %edx, %edx\n    ret\n.Ldbfi64old:\n");
            // D4: kind-5 Dyn float cells (D3 arithmetic results) route to
            // the DBF comparison wrappers exactly like field tags 11/12:
            // numerics widen and compare BY VALUE (hrv_equal/hrv_compare).
            for (helper,wrapper) in [("hbc_dyn_eq","hbc_dbf_equal"),("hbc_dynxeq_dd","hbc_dbf_equal"),("hbc_dynxcmp","hbc_dbf_compare")] {
                let label=format!("{}:\n",helper);
                // TYPES-6: a tag-17 side skips the DBF wrapper; the timestamp
                // patch on the original body resolves 17-17 and 17-11 mixes.
                result=result.replace(&label,&format!("{}    cmpb $17, %al\n    je .Ltswskip{}\n    cmpb $17, %cl\n    je .Ltswskip{}\n    cmpb $5, %al\n    je {}\n    cmpb $5, %cl\n    je {}\n    cmpb $11, %al\n    je {}\n    cmpb $12, %al\n    je {}\n    cmpb $11, %cl\n    je {}\n    cmpb $12, %cl\n    je {}\n.Ltswskip{}:\n",label,helper,helper,wrapper,wrapper,wrapper,wrapper,wrapper,wrapper,helper));
            }
            if result.contains("hbc_eprint_dyn:") {
                for helper in ["hbc_eprint_dyn","hbc_eprint_dyncell"] {let label=format!("{}:\n",helper);result=result.replace(&label,&format!("{}    cmpb $11, %al\n    je hbc_dbf_eprint\n    cmpb $12, %al\n    je hbc_dbf_eprint\n",label));}
            }
            result=result.replace("hbc_hscan:\n", "hbc_hscan:\n    cmpb $2, %sil\n    je hbc_dbf_unsupported\n    cmpb $4, %sil\n    je hbc_dbf_unsupported\n    cmpb $5, %sil\n    je hbc_dbf_unsupported\n    cmpb $11, %sil\n    je hbc_dbf_unsupported\n    cmpb $12, %sil\n    je hbc_dbf_unsupported\n");
            result=result.replace("    mov 16(%rax), %r10\n    @HBC_TAG_KIND@cmp $9, %r10", "    mov 16(%rax), %r10\n    cmpb $5, %r10b\n    je hbc_dbf_unsupported\n    cmpb $11, %r10b\n    je hbc_dbf_unsupported\n    cmpb $12, %r10b\n    je hbc_dbf_unsupported\n    @HBC_TAG_KIND@cmp $9, %r10");
            result.push_str(r#"
    .text
hbc_dbf_unsupported:
    and $-16, %rsp
    call hrdbf_app_unsupported
    ud2
hbc_dbf_equal:
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rcx, %rdx
    mov %r8, %rcx
    sub $8, %rsp
    call hrdbf_app_equal
    add $8, %rsp
    ret
hbc_dbf_compare:
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rcx, %rdx
    mov %r8, %rcx
    sub $8, %rsp
    call hrdbf_app_compare
    add $8, %rsp
    ret
hbc_dbf_print_line:
    cmpb $11, %al
    je .Ldbfprint_date_line
    jmp hbc_print_dyn
.Ldbfprint_date_line:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_pstrt
    leave
    ret
hbc_dbf_print:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, 256(%rsp)
    mov %rdx, 264(%rsp)
    call hbc_pflush
    mov 256(%rsp), %rdi
    mov 264(%rsp), %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_print_str
    leave
    ret
"#);
            if result.contains("hbc_eprint_dyn:") {
                result.push_str(r#"
hbc_dbf_eprint:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_eprint_str
    leave
    ret
"#);
            }
            if hb_rdd() {
                // runtime/hrharbour_rdd.c serves the seam; it reports
                // Harbour's run-time errors through hrm_fail.
                if !MACRO_CONTEXT.with(|c|c.get()) {result.push_str(MACRO_FAIL_WINDOWS);}
            } else {
            result.push_str(lf_str!("../generated/hrdbf_windows.s"));
            if result.contains("call hrm_fail") && !MACRO_CONTEXT.with(|c|c.get()) {
                result.push_str(MACRO_FAIL_WINDOWS);
            }
            }
        }
        if hb_rdd() {
            // Every exit leaves through the VM so the RDD closes and flushes.
            result = result.replace("    call ExitProcess\n", "    call hr_hb_exitprocess\n");
        }
        finalize_tag_kind_accessors(result,active)
    };
        }
        Target::Linux => {}
    }
    {
        // The tag-13 (object) branch exists only when the program has
        // classes: class-free programs keep byte-identical runtime asm.
        let blob = r#"
# hbc_print_str: %rax = ptr, %rdx = len. Writes the raw bytes, no newline:
# Harbour `?` emits the newline BEFORE the items (probes b51-b57).
hbc_write_bytes:
    mov %rax, %rsi
    mov $1, %eax
    mov $1, %edi
    syscall
    ret

# hbc_print_nl / hbc_print_sep: the `?` leading newline / item separator.
hbc_print_nl:
    lea .Lnl(%rip), %rax
    mov $1, %edx
    jmp hbc_print_str
hbc_print_sep:
    lea .Lpad20(%rip), %rax
    mov $1, %edx
    jmp hbc_print_str

# hbc_pstrt: %rax = ptr, %rdx = len. Prints the bytes right-trimmed of
# 0x20 and HOLDS the trimmed count in hbc_pending; hbc_pflush re-emits
# the held spaces. Harbour flushes (and trims) a QOut line at its
# newline, at an OutStd write, or at program exit - never at a `??`
# statement boundary (oracle matrix q1-q17, 31Oct; this REPLACES the
# hk274-hk276 comment claim of a per-statement `??` trim, which had no
# preserved probes and is falsified by q3/q6/q7).
hbc_pstrt:
    # Stack slots: current pointer, remaining bytes, trim count.
    # LF splits formatted console lines; raw writers never enter here.
    sub $56, %rsp
    mov %r8, 40(%rsp)
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
.Lpseg_begin:
    xor %r8d, %r8d
.Lpseg_scan:
    cmp %rdx, %r8
    je .Lpseg_last
    cmpb $10, (%rax,%r8)
    je .Lpseg_lf
    inc %r8
    jmp .Lpseg_scan
.Lpseg_lf:
    lea 1(%rax,%r8), %rcx
    mov %rcx, (%rsp)
    sub %r8, %rdx
    dec %rdx
    mov %rdx, 8(%rsp)
    mov %r8, %rdx
    test %rdx, %rdx
    jz .Lpseg_trim_lf
    cmpb $13, -1(%rax,%rdx)
    jne .Lpseg_trim_lf
    dec %rdx
.Lpseg_trim_lf:
    test %rdx, %rdx
    jz .Lpseg_emit_lf
    cmpb $32, -1(%rax,%rdx)
    jne .Lpseg_emit_lf
    dec %rdx
    jmp .Lpseg_trim_lf
.Lpseg_emit_lf:
    # A visible prefix makes earlier held spaces interior. Otherwise drop.
    test %rdx, %rdx
    jz .Lpseg_newline
    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
    call hbc_pflush
    mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    call hbc_print_str
.Lpseg_newline:
    movq $0, hbc_pending(%rip)
    call hbc_print_nl
    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    jmp .Lpseg_begin
.Lpseg_last:
    mov %rdx, 16(%rsp)
.Lpseg_trim_last:
    test %rdx, %rdx
    jz .Lpseg_last_ready
    cmpb $32, -1(%rax,%rdx)
    jne .Lpseg_last_ready
    dec %rdx
    jmp .Lpseg_trim_last
.Lpseg_last_ready:
    mov 16(%rsp), %rcx
    sub %rdx, %rcx
    mov %rcx, 16(%rsp)
    test %rdx, %rdx
    jz .Lpseg_hold
    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
    call hbc_pflush
    mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    call hbc_print_str
.Lpseg_hold:
    mov 16(%rsp), %rcx
    add %rcx, hbc_pending(%rip)
    mov 40(%rsp), %r8
    add $56, %rsp
    ret

# hbc_pflush: writes the held spaces and clears the hold. Called before
# the first byte a `??` statement prints; `?` (leading newline) and
# OutStd instead DROP the hold (hbc_pending zeroed at their cg sites).
hbc_pflush:
    sub $8, %rsp
97:
    mov hbc_pending(%rip), %rdx
    test %rdx, %rdx
    jz 98f
    cmp $20, %rdx
    jbe 99f
    mov $20, %edx
99:
    sub %rdx, hbc_pending(%rip)
    lea .Lpad20(%rip), %rax
    call hbc_print_str
    jmp 97b
98:
    add $8, %rsp
    ret


# hbc_str_eq: %rax = lhs ptr, %rdx = lhs len, %rcx = rhs ptr, %r8 = rhs len.
# Returns %rax = 1 when equal, 0 otherwise. Harbour default (SET EXACT
# OFF) `=`: compare over the length of the RIGHT operand, left read
# NUL-padded - "abcd" = "abc" is true, "abc" = "abcd" false, anything
# = "" true (probe b23). Harbour's exact `==` is not in this grammar.
# Leaf routine: no calls, only volatile registers.
hbc_str_eq:
    xor %r9, %r9
91:
    cmp %r8, %r9
    jae 92f
    movzbl (%rcx,%r9), %r10d
    cmp %rdx, %r9
    jae 94f
    movzbl (%rax,%r9), %r11d
    jmp 93f
94:
    xor %r11d, %r11d
93:
    cmp %r11b, %r10b
    jne 90f
    inc %r9
    jmp 91b
92:
    mov $1, %eax
    ret
90:
    xor %eax, %eax
    ret

# hbc_str_xeq: same inputs as hbc_str_eq. Returns %rax = 1 only when the
# lengths match AND every byte matches - Harbour's exact `==` (hk124:
# "a"=="a" .T., "a"=="a " .F., "a "=="a" .F.). Leaf routine: no calls,
# only volatile registers.
hbc_str_xeq:
    cmp %r8, %rdx
    jne 90f
    xor %r9, %r9
91:
    cmp %r8, %r9
    jae 92f
    movzbl (%rax,%r9), %r10d
    movzbl (%rcx,%r9), %r11d
    cmp %r11b, %r10b
    jne 90f
    inc %r9
    jmp 91b
92:
    mov $1, %eax
    ret
90:
    xor %eax, %eax
    ret

# hbc_str_cmp: same inputs as hbc_str_eq. Returns %rax = -1, 0 or 1.
# Harbour default (SET EXACT OFF) ordering: compare over the length of
# the RIGHT operand only; the left operand is read NUL-padded past its
# end, so "abc" < "abcd" is true but "abcd" > "abc" is false and
# "abcd" <= "abc" is true (xBase asymmetric prefix rule, probe b22).
# No collation, no Unicode awareness. Leaf: no calls, volatile regs.
hbc_str_cmp:
    xor %r9d, %r9d
95:
    cmp %r8, %r9
    jae 96f
    movzbl (%rcx,%r9), %r10d
    cmp %rdx, %r9
    jae 94f
    movzbl (%rax,%r9), %r11d
    jmp 93f
94:
    xor %r11d, %r11d
93:
    cmp %r11b, %r10b
    jb 98f
    ja 97f
    inc %r9
    jmp 95b
96:
    xor %eax, %eax
    ret
98:
    mov $1, %eax
    ret
97:
    mov $-1, %rax
    ret

# hbc_print_i64: %rax = signed value. Prints decimal + newline.
hbc_print_i64:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %rsi
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%rsi)
    dec %rsi
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%rsi)
    dec %rsi
3:
    lea 1(%rsi), %r9
    lea -1(%rbp), %r10
    sub %r9, %r10
    inc %r10
    # Harbour `?` integer field for literal/folded integers (probes
    # q1/q5/q6): positives right-align in max(10, digits+1); negatives
    # in 10 when they fit, 20 otherwise (negation is a runtime op in
    # Harbour, so negative literals follow the 10/20 macro).
    cmpb $45, (%r9)
    je 5f
    lea 1(%r10), %rcx
    mov $10, %rax
    cmp %rax, %rcx
    cmovae %rcx, %rax
    jmp 6f
5:  mov $10, %rax
    cmp %rax, %r10
    jbe 6f
    mov $20, %rax
6:
    sub %r10, %rax
    jle 7f
    mov %rax, %rdx
    lea .Lpad20(%rip), %rsi
    mov $1, %eax
    mov $1, %edi
    syscall
7:
    mov %r9, %rsi
    mov %r10, %rdx
    mov $1, %eax
    mov $1, %edi
    syscall
    leave
    ret

# hbc_print_i64c: computed (runtime) i64 field (hk327/hk328). Harbour
# stamps runtime integers with the 10/20 width (oracle
# w_var, 31Oct): 10 for -999999999..9999999999, else 20. Literal/folded
# integers use hbc_print_i64 instead (positives max(10, digits+1));
# Dyn integers carry the same provenance explicitly: tag 9 is
# literal/copy, tag 0 runtime-computed.
hbc_print_i64c:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %rsi
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%rsi)
    dec %rsi
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%rsi)
    dec %rsi
3:
    lea 1(%rsi), %r9
    lea -1(%rbp), %r10
    sub %r9, %r10
    inc %r10
    # Runtime-computed integers: Harbour stamps them with the 10/20
    # macro length (w_var oracle, 31Oct): 10 within
    # -999999999..9999999999, else 20.
    mov $10, %rax
    cmp %rax, %r10
    jbe 6f
    mov $20, %rax
6:
    sub %r10, %rax
    jle 7f
    mov %rax, %rdx
    lea .Lpad20(%rip), %rsi
    mov $1, %eax
    mov $1, %edi
    syscall
7:
    mov %r9, %rsi
    mov %r10, %rdx
    mov $1, %eax
    mov $1, %edi
    syscall
    leave
    ret

# hbc_print_i64w: %rax = signed value, %edi = fixed field width. Harbour
# date parts print with their own field (oracle pdate: Year 5, Month/Day/
# DoW 3), not the integer 10/20 macro. Values wider than the field keep
# the digits (Harbour overflows the field).
hbc_print_i64w:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %edi, -48(%rbp)
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %rsi
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%rsi)
    dec %rsi
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%rsi)
    dec %rsi
3:
    lea 1(%rsi), %r9
    lea -1(%rbp), %r10
    sub %r9, %r10
    inc %r10
    mov -48(%rbp), %eax
    cmp %r10, %rax
    jae 4f
    mov %r10, %rax
4:
    sub %r10, %rax
    jle 7f
    mov %rax, %rdx
    lea .Lpad20(%rip), %rsi
    mov $1, %eax
    mov $1, %edi
    syscall
7:
    mov %r9, %rsi
    mov %r10, %rdx
    mov $1, %eax
    mov $1, %edi
    syscall
    leave
    ret

# hbc_print_dyn: %rax = tag, %rdx = payload. Prints NIL (no field width,
# probe n1) for tag 1, the raw string bytes for tag 2 (payload points at
# the bytes, length header at payload-8 - same layout as a hash key
# copy); tag 8 (Dyn-held array) prints NOTHING (Harbour oracle: a whole
# array prints as an empty line). Integer tag 9 uses hbc_print_i64;
# tag 0 uses the runtime width from hbc_print_i64c.
hbc_print_dyn:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 90f
    mov %rdx, %rax
    jmp hbc_print_i64
90:
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jz 8f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 9f
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    je 9f
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    je 11f
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    je 13f
    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je 13f
    mov %rax, %r10
    and $255, %r10
    @HBC_TAG_KIND@cmp $5, %r10@HBC_TAG_END@
    je 14f
    lea .Lnilmsg(%rip), %rsi
    mov $3, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    ret
13: ret
8:  mov %rdx, %rax
    jmp hbc_print_i64c
11: lea .Lfmsg(%rip), %rsi
    test %rdx, %rdx
    jz 12f
    lea .Ltmsg(%rip), %rsi
12: mov $3, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    ret
9:  mov %rdx, %rax
    mov -8(%rax), %rdx
    jmp hbc_print_str
14: test %rax, %rax
    jns .Ldynfloat_print_legacy
    call hbc_float_unpack
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    mov %rdi, 8(%rsp)
    call hbc_pflush
    movsd (%rsp), %xmm0
    mov 8(%rsp), %rdi
    add $16, %rsp
    jmp hbc_print_num_f64
.Ldynfloat_print_legacy:
    push %rax
    push %rdx
    call hbc_pflush
    pop %rdx
    pop %rax
    movq %rdx, %xmm0
    mov $10, %edi
    movsd .Ldynw_hi(%rip), %xmm1
    ucomisd %xmm1, %xmm0
    ja 15f
    movsd .Ldynw_lo(%rip), %xmm1
    ucomisd %xmm1, %xmm0
    jae 16f
15: mov $20, %edi
16: shl $16, %rdi
    shr $8, %rax
    test %rax, %rax
    jnz 17f
    mov $2, %eax
17: or %rax, %rdi
    jmp hbc_print_num_f64

# hbc_print_dyncell (ains piece 1b step (c)-next): %rax = tag, %rdx =
# payload of a RAW BORROWED Dyn cell consumed by an output verb (the iif
# raw-cell arm). tag 0 prints the computed-width integer (defensive: a
# numeric normally takes the owned hb_ntos arm), 1 prints NIL, 3 prints
# .T./.F., 2/4 print the string bytes (reached only from nested Out*
# renderings - the caller's inline path handles them); tag 6 (array) and
# every other tag (5 is reserved) raise the clean registered type error.
# The cell is BORROWED: nothing is ever freed here.
hbc_print_dyncell:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 90f
    mov %rdx, %rax
    jmp hbc_print_i64
90:
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jz 8f
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 13f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 9f
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    je 9f
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    je 11f
    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je 15f
    jmp hbc_type_error
15: ret
8:  mov %rdx, %rax
    jmp hbc_print_i64c
13: lea .Lnilmsg(%rip), %rsi
    mov $3, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    ret
11: lea .Lfmsg(%rip), %rsi
    test %rdx, %rdx
    jz 12f
    lea .Ltmsg(%rip), %rsi
12: mov $3, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    ret
9:  mov %rdx, %rax
    mov -8(%rax), %rdx
    jmp hbc_print_str

# hbc_dyn_to_i64: tagged pair -> %rax = value, %rdx = format
# (0 runtime, 1 literal/copy). NIL here is
# a Harbour type error (arithmetic/ordering/indexing on NIL); its dialog
# cannot be probed headless, so this fails cleanly - registered failure
# mode alongside hbc_bound_error, NOT a compat success.
hbc_dyn_to_i64:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    je 91f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jnz hbc_type_error
    mov %rdx, %rax
    xor %edx, %edx
    ret
91: mov %rdx, %rax
    mov $1, %edx
    ret
# hbc_aview_get (ains piece 1b, spec v3): rdi = header {kind, ptr, len},
# rsi = 1-based index, rdx = 32-byte out slot in the CALLER frame (only
# DESC kinds fill it). Returns rax = cell tag, rdx = cell payload; a DESC
# child returns rax=6 and rdx=&out-slot with the COMPLETE child header
# {childkind, ptr, len}. kind: 0 RAW8 (stride-8 i64), 1 TAG16 (tagged 16B
# cells), 2/3/4 DESC1/2/3 (2-word child descriptors; childkind = kind-1,
# so DESC1 children are TAG16). A {null,0} descriptor is a NIL cell
# (rax=1, rdx=0), never an accessor error. Out-of-range: hbc_bound_error.
# Clobbers caller-saved only (rbx saved); no calls on success paths;
# same code on both targets.
hbc_aview_get:
    push %rbx
    mov %rdx, %rbx
    mov 16(%rdi), %rcx
    cmp $1, %rsi
    jl 9f
    cmp %rcx, %rsi
    jg 9f
    dec %rsi
    mov 8(%rdi), %r8
    mov (%rdi), %rax
    test %rax, %rax
    jnz 1f
    mov (%r8,%rsi,8), %rdx
    xor %eax, %eax
    pop %rbx
    ret
1:  cmp $1, %rax
    jne 2f
    mov %rsi, %rax
    shl $4, %rax
    add %r8, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rax
    pop %rbx
    ret
2:  mov %rsi, %rax
    shl $4, %rax
    add %r8, %rax
    mov (%rax), %r9
    test %r9, %r9
    jnz 3f
    mov $1, %eax
    xor %edx, %edx
    pop %rbx
    ret
3:  mov 8(%rax), %r10
    mov (%rdi), %rax
    dec %rax
    mov %rax, (%rbx)
    mov %r9, 8(%rbx)
    mov %r10, 16(%rbx)
    mov $6, %eax
    mov %rbx, %rdx
    pop %rbx
    ret
9:  pop %rbx
    jmp hbc_bound_error

# hbc_dyn_to_log: %rax = tag, %rdx = payload -> %rax = 0/1 (the logical
# payload). Only tag 3 is a valid condition: NIL (hk266), integers
# (hk267) and strings are Harbour's type error (clean named exit 1).
hbc_dyn_to_log:
    # Only a logical cell is a valid condition: NIL errors (hk266) and an
    # integer errors (hk267) in Harbour - its dialog cannot be probed
    # headless, so clean named exit 1 (registered failure mode).
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    jne hbc_dynlog_error
    mov %rdx, %rax
    ret

# hbc_dynlog_error: a non-logical Dyn cell reached a condition (noreturn).
hbc_dynlog_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_dynlog
    # @OPERR_GO3@
    lea .Llogmsg(%rip), %rsi
    mov $39, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_dynlog:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_dbfstr_error: a non-character DBF field assigned to a string local
# (issue #1 x3 shape). Harbour would retype the variable; this static
# model reports it by name and exits 1.
hbc_dbfstr_error:
    lea .Ldbfstrmsg(%rip), %rsi
    mov $43, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_dyn_eq: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload ->
# %rax = 1/0. NIL = NIL is .T.; NIL against a payload is .F. (probes n1-n3;
# string casilla x NIL casilla .F. in both directions - hk147). Two string
# casillas compare by CONTENT with Harbour's prefix rule over the right
# operand's length (hbc_str_eq tail call - hk145; before this fix they
# answered .T. by tag alone, a divergence). A string casilla against an
# integer casilla is Harbour's BASE/1071 "Argument error: =" (hk146,
# dialog hangs headless) - clean named exit 1 via hbc_dyncmp_eq_error,
# registered failure mode, not exact equivalence. Leaf routine.
hbc_dyn_eq:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 7f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 6f
    cmp %r8, %rdx
    jne 8f
9:  mov $1, %eax
    ret
8:  xor %eax, %eax
    ret
6:  mov -8(%rdx), %r10
    mov -8(%r8), %r9
    mov %rdx, %rax
    mov %r8, %rcx
    mov %r9, %r8
    mov %r10, %rdx
    jmp hbc_str_eq
7:  @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    je 71f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 72f
    jmp 8b
71: @HBC_TAG_KIND@cmp $2, %rcx@HBC_TAG_END@
    je hbc_dyncmp_eq_error
    jmp 8b
72: @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 8b
    jmp hbc_dyncmp_eq_error

50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    jp 58f
    jne 58f
    mov $1, %eax
    ret
58: xor %eax, %eax
    ret
57:
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 58b
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 58b
    jmp hbc_dyncmp_eq_error

# hbc_dynxcmp: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload,
# %r9d = operator (1=<, 2=>, 3=<=, 4=>=) -> %rax = -1/0/1 (signed).
# Ordering between two Dyn casillas (hk148): int x int numerically;
# string x string byte-wise over the right operand's length (hbc_str_cmp
# tail call); string x integer is Harbour's BASE/1073/1075/1074/1076 per
# operator (hk149-hk152 - dialogs hang headless): clean named exit 1 via
# the hbc_dyncmp_*_error stubs, registered failure modes, not exact
# equivalence. A NIL casilla in an ordering comparison is a Harbour
# type error: hbc_type_error (registered failure mode). Leaf routine.
hbc_dynxcmp:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 70f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jnz 71f
    xor %eax, %eax
    cmp %r8, %rdx
    je 79f
    jl 77f
    mov $1, %eax
    ret
77: mov $-1, %rax
79: ret
71: @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 72f
    jmp hbc_type_error
72: mov -8(%rdx), %r10
    mov -8(%r8), %r11
    mov %rdx, %rax
    mov %r8, %rcx
    mov %r11, %r8
    mov %r10, %rdx
    jmp hbc_str_cmp
70: @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je hbc_type_error
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je hbc_type_error
    cmp $1, %r9d
    je hbc_dyncmp_lt_error
    cmp $2, %r9d
    je hbc_dyncmp_gt_error
    cmp $3, %r9d
    je hbc_dyncmp_le_error
    jmp hbc_dyncmp_ge_error

50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    ja 59f
    jb 60f
    xor %eax, %eax
    ret
59: mov $1, %eax
    ret
60: mov $-1, %rax
    ret
57:
    jmp 70b

# hbc_dynxeq_dd: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload ->
# %rax = 1/0. Harbour's `==` between casillas (hk132/hk133/hk138/hk140):
# NIL x NIL .T., NIL x payload .F., number x number by value, string x
# string the EXACT byte compare (length header at payload-8). Mixed
# number x string raises Harbour's BASE/1070 (hk139/hk139b/hk139c -
# dialog hangs headless): a clean named exit 1, registered failure mode,
# not exact equivalence. Leaf routine: the error path is a noreturn stub.
hbc_dynxeq_dd:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 5f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 2f
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 9f
    cmp %r8, %rdx
    jne 8f
9:  mov $1, %eax
    ret
2:  mov -8(%rdx), %r10
    cmp -8(%r8), %r10
    jne 8f
    xor %r9, %r9
3:  cmp %r10, %r9
    jae 9b
    movzbl (%rdx,%r9), %r11d
    movzbl (%r8,%r9), %eax
    cmp %eax, %r11d
    jne 8f
    inc %r9
    jmp 3b
5:  @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 8f
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 8f
    jmp hbc_dynxeq_error
8:  xor %eax, %eax
    ret
50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    jp 58f
    jne 58f
    mov $1, %eax
    ret
58: xor %eax, %eax
    ret
57:
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 58b
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 58b
    jmp hbc_dynxeq_error
# hbc_dynxcmp_n: ordering between a Dyn and an integer cell (the cells are Dyn-boxed). A float on either
# side takes the numeric float arm of hbc_dynxcmp; any other non-integer cell keeps the type error the integer
# extraction raised before (NIL, string).
hbc_dynxcmp_n:
    cmpb $5, %al
    je hbc_dynxcmp
    cmpb $5, %cl
    je hbc_dynxcmp
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    je 1f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne hbc_type_error
1:  @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    je 2f
    @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne hbc_type_error
2:  jmp hbc_dynxcmp
"#;
        let mut marked = if CLASSES.with(|c| !c.borrow().is_empty()) {
            let m = blob.replace("    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je 13f\n    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je 13f\n    mov %rax, %r10", "    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je 13f\n    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je 13f\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    je 13f\n    mov %rax, %r10");
            debug_assert!(m.contains("$13"), "print blob tag-13 arm must apply");
            m
        } else {
            blob.to_string()
        };
        if ENUM_ARRBASE_USED.with(|v| v.get()) {
            // S13: a borrowed array base (tags 18/19) prints NOTHING, the
            // same rule a Dyn-held array (tag 8) follows (oracle b9).
            marked = marked.replace("    mov %rax, %r10\n    and $255, %r10", "    @HBC_TAG_KIND@cmp $18, %rax@HBC_TAG_END@\n    je 13f\n    @HBC_TAG_KIND@cmp $19, %rax@HBC_TAG_END@\n    je 13f\n    mov %rax, %r10\n    and $255, %r10");
            assert!(marked.contains("$18"), "print blob tag-18 arm must apply");
        }
        out.push_str(&marked);
    }
    if FEDATAWB_USED.with(|v| v.get()) {
        out.push_str(match target { Target::Windows => FEDATAWB_HELPER_WINDOWS, _ => FEDATAWB_HELPER_LINUX });
    }

    out.push_str(r#"
# hbc_bound_error: array index outside 1..=n at runtime (noreturn). Prints
# the Harbour wording and exits 1. Harbour itself opens an interactive
# modal error dialog here (probes a1/a2 hang even with stdin at EOF): a clean
# exit is the registered failure-mode difference, same error condition.
hbc_bound_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_bound
    lea .Lboundmsg(%rip), %rsi
    mov $26, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_div0_error: division by zero at runtime (noreturn). Harbour raises
# the zero-divide error (oracle hk294); the default headless handler substitutes
# nothing and the stale slot prints (probe hk294), so a clean exit 1 is the
# registered failure-mode difference, same error condition.
hbc_div0_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_div0
    lea .Ldiv0msg(%rip), %rsi
    mov $24, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# Integer increment cannot silently wrap. Harbour promotes to double;
# this fixed-I64 increment reports that uncovered boundary before store.
hbc_persistent_scalar_limit:
    lea .Lpersistmsg(%rip), %rsi
    mov $59, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_static_overflow:
    lea .Lstaticovmsg(%rip), %rsi
    mov $48, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_inc_overflow:
    lea .Lincmsg(%rip), %rsi
    mov $50, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# Named admission limit, not a Harbour error or catchable substitute.
hbc_space_range_error:
    lea .Lspace_range_msg(%rip), %rsi
    mov $40, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    jmp hbc_panic_exit

# hbc_f64range_error: a float field (padding + digits, or a non-finite
# star fill) exceeds the helper's bounded compose scratch (456 bytes).
# Harbour grows its print buffer dynamically; beyond this measured
# frontier a clean named exit 1 is the registered limit (63zc).
hbc_f64range_error:
    lea .Lf64rangemsg(%rip), %rsi
    mov $32, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_round: %xmm0 = n, %rdi = d (i64, sign kept) -> %xmm0 = rounded value,
# %rdi = PACKED metadata (dec low16 | length<<16).
# Clean-room implementation, designed from the black-box oracle spec only
# (round-oracle-spec, 2146 cases; no Harbour sources read): scale by 10^|d|
# (exact table to 22, repeated squaring beyond), lift by one ulp factor
# (1+2^-52), round half away from zero, unscale. dec' = max(d,0); length 20
# when v > 9999999999.0 or v < -999999999.0, else 10. d > 308: 10^d
# overflows to +Inf and the natural chain yields NaN (oracle H_0676: a
# non-finite result that every Str width renders as stars). d < -308:
# copysign(0,n) (UNVERIFIED: outside the measured zone; the formula's
# limit). No GPL-derived constants or code.
hbc_round:
    cmp $-308, %rdi
    jl .Lround_zero
    mov %rdi, %rax
    neg %rax
    cmovs %rdi, %rax
    cmp $22, %rax
    ja .Lround_bigp
    lea .Lround_pow10(%rip), %rcx
    movsd (%rcx,%rax,8), %xmm2
    jmp .Lround_scale
.Lround_bigp:
    movsd .Lround_one(%rip), %xmm2
    movsd .Lround_ten(%rip), %xmm3
.Lround_powl:
    test $1, %al
    jz .Lround_pown
    mulsd %xmm3, %xmm2
.Lround_pown:
    mulsd %xmm3, %xmm3
    shr $1, %rax
    jne .Lround_powl
.Lround_scale:
    sub $16, %rsp
    movsd %xmm2, (%rsp)
    test %rdi, %rdi
    js .Lround_negd
    mulsd %xmm2, %xmm0
    jmp .Lround_lift
.Lround_negd:
    divsd %xmm2, %xmm0
.Lround_lift:
    movsd .Lround_lift1(%rip), %xmm3
    mulsd %xmm3, %xmm0
    movq %xmm0, %r10
    movabs $-9223372036854775808, %rax
    and %rax, %r10
    movq %xmm0, %rcx
    movabs $9223372036854775807, %rax
    and %rax, %rcx
    movq %rcx, %xmm1
    addsd .Lround_half(%rip), %xmm1
    movsd .Lround_big62(%rip), %xmm2
    ucomisd %xmm2, %xmm1
    jae .Lround_huger
    cvttsd2siq %xmm1, %rax
    cvtsi2sdq %rax, %xmm2
    jmp .Lround_sign
.Lround_huger:
    movaps %xmm1, %xmm2
.Lround_sign:
    movq %xmm2, %rax
    or %r10, %rax
    movq %rax, %xmm2
    movsd (%rsp), %xmm1
    add $16, %rsp
    test %rdi, %rdi
    js .Lround_mulp
    divsd %xmm1, %xmm2
    jmp .Lround_meta
.Lround_mulp:
    mulsd %xmm1, %xmm2
.Lround_meta:
    movaps %xmm2, %xmm0
    xor %eax, %eax
    test %rdi, %rdi
    js .Lround_len
    mov %rdi, %rax
    cmp $65535, %rax
    jbe .Lround_len
    mov $65535, %eax
.Lround_len:
    movsd .Lround_lenmax(%rip), %xmm2
    ucomisd %xmm2, %xmm0
    ja .Lround_l20
    movsd .Lround_lenmin(%rip), %xmm3
    ucomisd %xmm0, %xmm3
    ja .Lround_l20
    mov $10, %edi
    jmp .Lround_pack
.Lround_l20:
    mov $20, %edi
.Lround_pack:
    shl $16, %rdi
    or %rdi, %rax
    mov %rax, %rdi
    ret
.Lround_zero:
    movq %xmm0, %rax
    movabs $-9223372036854775808, %r10
    and %r10, %rax
    movq %rax, %xmm0
    xor %eax, %eax
    mov $10, %edi
    shl $16, %rdi
    or %rdi, %rax
    mov %rax, %rdi
    ret

# hbc_round_arg_error: Round with a non-numeric argument or fewer than two
# arguments. Harbour raises a recoverable Argument error; the caught value's
# description is the string "Argument error" (oracle K/L sections). Without
# an enclosing BEGIN SEQUENCE/TRY: clean exit 1 (Harbour opens a dialog;
# registered failure-mode difference).
hbc_round_arg_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_roundarg
    lea .Lroundargmsg(%rip), %rsi
    mov $15, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_roundarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_val_arg_error: clean-room Val with no argument or a statically
# non-string first argument. Harbour raises a recoverable Argument error;
# the caught value's description is the string "Argument error" (oracle
# C/D sections). Without an enclosing BEGIN SEQUENCE/TRY: clean exit 1
# (Harbour opens a dialog; registered failure-mode difference).
hbc_val_arg_error:
    # @OPERR_CLR@
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_valarg
    # @OPERR_GO2@
    lea .Lroundargmsg(%rip), %rsi
    mov $15, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_valarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_atokens_arg_error: clean-room hb_ATokens with no argument or a
# statically non-string first argument. Harbour raises a recoverable
# Argument error (oracle C_1600-C_1636, D_1641); see hbc_val_arg_error.
hbc_atokens_arg_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_atokensarg
    lea .Lroundargmsg(%rip), %rsi
    mov $15, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_atokensarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_type_error: NIL used as a number at runtime (arithmetic, ordering or
# array indexing). Harbour raises a type-error dialog; headless probes
# cannot capture it, so this PoC prints and exits 1 (registered failure
# mode, same error condition).
hbc_objnil_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_objnil
    lea .Lobjnilmsg(%rip), %rsi
    mov $21, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_objdyn_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_objdyn
    lea .Lobjdymsg(%rip), %rsi
    mov $28, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall


hbc_divarg_error:
    # @OPERR_CLR@
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_divarg
    # @OPERR_GO2@
    lea .Ldivargmsg(%rip), %rsi
    mov $18, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_strarg_error:
    # @OPERR_CLR@
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_strarg
    # @OPERR_GO2@
    lea .Lstrargmsg(%rip), %rsi
    mov $18, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_type_error:
    # @OPERR_CLR@
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_type
    # @OPERR_GO@
    lea .Ltypemsg(%rip), %rsi
    mov $33, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_str_cache_flush: release only logically freed cached blocks.
# Registry/counters track live ownership, so flushing changes neither.
hbc_str_cache_flush:
    push %rbp
    mov %rsp, %rbp
    push %r12
    push %r13
    mov $-7, %r12
    lea hbc_str_cache(%rip), %r13
.Lcache_flush_l_next:
    mov (%r13,%r12,8), %rdi
    movq $0, (%r13,%r12,8)
    test %rdi, %rdi
    jz .Lcache_flush_l_skip
    mov (%rdi), %rsi
    add $16, %rsi
    call hbc_release
.Lcache_flush_l_skip:
    inc %r12
    cmp $-5, %r12
    jne .Lcache_flush_l_cont
    xor %r12d, %r12d
.Lcache_flush_l_cont:
    cmp $16, %r12
    jl .Lcache_flush_l_next
    movq $0, -64(%r13)
    pop %r13
    pop %r12
    pop %rbp
    ret

# ---- dynamic array heap (mmap) ----
# hbc_alloc: rdi = bytes -> rax = base of a zeroed block.
# Arena allocator (Linux): 4 MiB mmap chunks with a bump pointer (virgin
# zeroed pages, no zeroing needed) plus size-class free lists with
# zero-on-reuse (16B classes up to 16 KiB, 4 KiB classes up to 1 MiB).
# 0 bytes (old failure mode) and blocks over 1 MiB take the raw mmap path.
# Spinlock-guarded: worker threads share this heap. mmap failure is a
# negative errno in rax, never NULL.
hbc_alloc:
    cmpb $0, hbc_heap_off(%rip)
    jne 960f
    test %rdi, %rdi
    je 960f
    cmp $1048576, %rdi
    ja 960f
    mov %rdi, %rsi
    cmp $16384, %rdi
    ja 961f
    lea 15(%rdi), %rcx
    shr $4, %rcx
    dec %rcx
    jmp 962f
961:
    lea 4095(%rdi), %rcx
    shr $12, %rcx
    lea 1023(%rcx), %rcx
962:
    lea hbc_free_lists(%rip), %r8
    lea (%r8,%rcx,8), %r8
    mov $1, %r9d
1:  xor %eax, %eax
    lock cmpxchg %r9, hbc_heap_lock(%rip)
    jne 1b
    mov (%r8), %rax
    test %rax, %rax
    je 2f
    # free-list hit: pop and zero the reused block (mmap contract)
    mov (%rax), %r10
    mov %r10, (%r8)
    movq $0, hbc_heap_lock(%rip)
    cmp $1024, %rcx
    jae 3f
    inc %rcx
    shl $4, %rcx
    jmp 4f
3:  lea -1023(%rcx), %rcx
    shl $12, %rcx
4:  mov %rax, %r10
    mov %rax, %rdi
    xor %eax, %eax
    rep stosb
    mov %r10, %rax
    jmp 964f
2:  # bump path: rounded length in rdx
    cmp $16384, %rsi
    ja 5f
    lea 15(%rsi), %rdx
    and $-16, %rdx
    jmp 6f
5:  lea 4095(%rsi), %rdx
    and $-4096, %rdx
6:  mov hbc_heap_ptr(%rip), %rax
    mov hbc_heap_end(%rip), %r10
    lea (%rax,%rdx), %r11
    cmp %r10, %r11
    ja 7f
    mov %r11, hbc_heap_ptr(%rip)
    movq $0, hbc_heap_lock(%rip)
    jmp 964f
7:  # chunk refill under the lock (rdx <= 1 MiB always fits a 4 MiB chunk)
    push %rsi
    push %rdx
    mov $4194304, %rsi
    xor %edi, %edi
    mov $3, %edx
    mov $0x22, %r10d
    mov $-1, %r8
    xor %r9d, %r9d
    mov $9, %eax
    syscall
    pop %rdx
    pop %rsi
    mov $-4096, %rcx
    cmp %rcx, %rax
    ja 963f
    lea 4194304(%rax), %r10
    mov %r10, hbc_heap_end(%rip)
    lea (%rax,%rdx), %r11
    mov %r11, hbc_heap_ptr(%rip)
    movq $0, hbc_heap_lock(%rip)
    jmp 964f
963:
    movq $0, hbc_heap_lock(%rip)
    jmp hbc_oom
960:
    # raw path: zeroed anonymous mapping (0 bytes fails as before)
    mov %rdi, %rsi
    xor %edi, %edi
    mov $3, %edx
    mov $0x22, %r10d
    mov $-1, %r8
    xor %r9d, %r9d
    mov $9, %eax
    syscall
    mov $-4096, %rcx
    cmp %rcx, %rax
    ja hbc_oom
964:
@REG_ALLOC_L@    incq hbc_mem_allocs(%rip)
    ret

# hbc_release: rdi = base, rsi = length. Pushes the block onto its
# size-class free list (<= 1 MiB) or munmaps it (larger). Preserves every
# register the munmap-based frees used to keep (rdx, r8, r9, r10 saved).
hbc_release:
    cmpb $0, hbc_heap_off(%rip)
    jne 953f
    push %rdx
    push %r8
    push %r9
    push %r10
    cmp $1048576, %rsi
    ja 950f
    cmp $16384, %rsi
    ja 951f
    lea 15(%rsi), %rcx
    shr $4, %rcx
    dec %rcx
    jmp 952f
951:
    lea 4095(%rsi), %rcx
    shr $12, %rcx
    lea 1023(%rcx), %rcx
952:
    lea hbc_free_lists(%rip), %r8
    lea (%r8,%rcx,8), %r8
    mov $1, %r9d
1:  xor %eax, %eax
    lock cmpxchg %r9, hbc_heap_lock(%rip)
    jne 1b
    mov (%r8), %rdx
    mov %rdx, (%rdi)
    mov %rdi, (%r8)
    movq $0, hbc_heap_lock(%rip)
    pop %r10
    pop %r9
    pop %r8
    pop %rdx
    ret
950:
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    pop %r10
    pop %r9
    pop %r8
    pop %rdx
    ret
953:
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    ret

# hbc_alloc_raw: rdi = bytes -> rax = base of a zeroed anonymous mapping
# (always raw; used by the I2 scope arena, whose rewind/flush munmap the
# segments directly - they must never be arena subblocks).
hbc_alloc_raw:
    mov %rdi, %rsi
    xor %edi, %edi
    mov $3, %edx
    mov $0x22, %r10d
    mov $-1, %r8
    xor %r9d, %r9d
    mov $9, %eax
    syscall
    mov $-4096, %rcx
    cmp %rcx, %rax
    ja hbc_oom
@REG_ALLOC_L@    incq hbc_mem_allocs(%rip)
    ret

# hbc_oom: allocation failure or capacity overflow (noreturn)
hbc_oom:
    lea .Loommsg(%rip), %rsi
    mov $14, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_asize_neg: ASize with a negative size (noreturn)
hbc_asize_neg:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_asize
    lea .Lasizenegmsg(%rip), %rsi
    mov $21, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_len_error: len() of a NIL slot (noreturn). Harbour's BASE/1111
# dialog hangs headless (oracle n2): this clean exit 1 is the registered
# failure mode for the same error condition, not a compat success.
hbc_len_error:
    # @OPERR_CLR@
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_len
    # @OPERR_GO2@
    lea .Llenerrmsg(%rip), %rsi
    mov $20, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_len:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_param_error: a NIL casilla passed as a borrowed a[i] argument
# (noreturn). Harbour's dialog hangs headless (same family as BASE/1123,
# oracle n6): clean exit 1, registered failure mode - not a compat success.
hbc_param_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_param
    lea .Lparamerrmsg(%rip), %rsi
    mov $22, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_param:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_aadd_error / hbc_asize_error: AAdd/ASize on a NIL casilla
# (noreturn). Harbour's BASE/1123 and BASE/2023 dialogs hang headless
# (oracles n6/n7): clean exit 1, registered failure modes.
# hbc_snil_error: a NIL casilla (ASize growth, hk13/hk14) read in a
# string context (noreturn). Harbour yields NIL there - its typing is
# dynamic; the static StrOwn cannot, so this is the registered clean
# failure mode.
hbc_snil_error:
    lea .Lsnilmsg(%rip), %rsi
    mov $47, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_dyncmp_eq_error / hbc_dyncmp_ne_error: a numeric Dyn compared
# against a string (noreturn). Harbour raises BASE/1071 and BASE/1072
# wording "Argument error: =" / "Argument error: <>" (hk34/hk38, dialogs
# that hang headless) - clean named exit 1 here, registered failure
# mode, same error condition.
hbc_dyncmp_eq_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_eq
    lea .Ldyncmpeqmsg(%rip), %rsi
    mov $18, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_eq:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_ne_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_ne
    lea .Ldyncmpnemsg(%rip), %rsi
    mov $19, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_ne:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_dynxeq_error: numeric casilla compared against a string under `==`
# (noreturn). Harbour raises BASE/1070 "Argument error: ==" (hk139/
# hk139b/hk139c, dialogs that hang headless) - clean named exit 1 here,
# registered failure mode, same error condition.
hbc_dynxeq_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dynxeq
    lea .Ldynxeqmsg(%rip), %rsi
    mov $19, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dynxeq:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_swxeq_nil_error: a NIL casilla reaches a SWITCH selector (noreturn).
# Harbour raises BASE/3104 "Argument error: SWITCH" (oracle sw-nil-oth:
# fails at entry, before any comparison; dialog hangs headless) - clean
# named exit 1 here, registered failure mode, same error condition.
hbc_swxeq_nil_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_swxeq_nil
    lea .Lswxnilmsg(%rip), %rsi
    mov $23, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_swxeq_nil:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_dyncmp_lt/gt/le/ge_error: a NIL or numeric Dyn ordered against
# a string (noreturn). Harbour raises BASE/1073 "Argument error: <",
# BASE/1075 "Argument error: >", BASE/1074 "Argument error: <=" and
# BASE/1076 "Argument error: >=" (hk41/hk42/hk44-hk50, dialogs that
# hang headless) - clean named exit 1 here, registered failure mode,
# same error condition.
hbc_dyncmp_lt_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_lt
    lea .Ldyncmpltmsg(%rip), %rsi
    mov $18, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_lt:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_gt_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_gt
    lea .Ldyncmpgtmsg(%rip), %rsi
    mov $18, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_gt:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_le_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_le
    lea .Ldyncmplemsg(%rip), %rsi
    mov $19, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_le:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_ge_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_ge
    lea .Ldyncmpgemsg(%rip), %rsi
    mov $19, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_dyncmp_ge:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_arracc_error: a NIL casilla of an array of arrays iterated with
# FOR EACH (noreturn). Harbour raises BASE/1068 "Argument error:
# array access" (hk58, dialog hangs headless) - clean named exit 1
# here, registered failure mode, same error condition.
hbc_arracc_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_arracc
    lea .Larraccmsg(%rip), %rsi
    mov $29, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_arracc:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_aadd_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_aadd
    lea .Laadderrmsg(%rip), %rsi
    mov $21, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_aadd:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error
hbc_asize_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_asize
    lea .Lasizeerrmsg(%rip), %rsi
    mov $22, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqx_asize:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_free: rdi = data pointer (non-null), rsi = element size in bytes.
# Header at -8 holds the capacity in elements; the mapped length is
# 8 + cap*elemsize (munmap needs the allocation length).
hbc_free:
    mov -8(%rdi), %rax
    imul %rsi, %rax
    lea 8(%rax), %rsi
    sub $8, %rdi
@REG_FREE_L@    incq hbc_mem_frees(%rip)
    jmp hbc_release

# hbc_freestr: rdi = string data pointer (non-null). String layout:
# capacity at -16(%rdi), length at -8(%rdi); the mapping is 16 + cap
# bytes starting at rdi-16. The Linux registry snippet is
# formula-agnostic (it validates the computed base and length).
hbc_freestr:
    mov -16(%rdi), %rsi
    add $16, %rsi
    sub $16, %rdi
@REG_FREE_L@    cmp $1048592, %rsi
    ja .Lstr_release_l
    lea hbc_str_cache(%rip), %r11
    mov -64(%r11), %rax
    add %rsi, %rax
    cmp $1048832, %rax
    ja .Lstr_release_l
    cmp $65552, %rsi
    ja .Lstr_free_large_l
    mov (%rdi), %rcx
    and $7, %ecx
    shl $4, %rcx
    lea (%r11,%rcx), %rcx
    jmp .Lstr_free_slots_l
.Lstr_free_large_l:
    lea -56(%r11), %rcx
.Lstr_free_slots_l:
    cmpq $0, (%rcx)
    je .Lstr_free_keep_l
    add $8, %rcx
    cmpq $0, (%rcx)
    jne .Lstr_release_l
.Lstr_free_keep_l:
    mov %rdi, (%rcx)
    mov %rax, -64(%r11)
    incq hbc_mem_frees(%rip)
    ret
.Lstr_release_l:
    incq hbc_mem_frees(%rip)
    jmp hbc_release

# hbc_hfreeblock: rdi = hash block data pointer (non-null). Frees the
# whole block: buckets (cap*4B) + next (cap*4B) + 16-byte header
# [flags @0][capacity @8] + entries (cap*32B), so the mapping base is
# rdi-16-cap*8 and the length is 16 + cap*40. The registry snippet is
# the formula-agnostic Linux one (it compares the computed base and
# length against the recorded allocation).
hbc_hfreeblock:
    mov -8(%rdi), %rax
    mov %rax, %rcx
    shl $3, %rcx
    lea -16(%rdi), %rdx
    sub %rcx, %rdx
    shl $3, %rax
    lea 16(%rax,%rax,4), %rsi
    mov %rdx, %rdi
@REG_FREE_L@    incq hbc_mem_frees(%rip)
    jmp hbc_release

@REG_BAD_L@# hbc_os_bad: munmap reported failure (noreturn).
hbc_os_bad:
    lea .Losbadmsg(%rip), %rsi
    mov $31, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

# hbc_free2: rdi = outer data pointer (non-null), rsi = outer length.
# Frees each live child (i64 arrays in this increment) then the outer block.
hbc_free2:
    push %rbx
    push %r12
    push %r13
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13, %r13
71: cmp %r12, %r13
    jge 72f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 73f
    mov 8(%rbx,%rax),%rdx
    call hbc_float_cells_release
    mov $16, %esi
    call hbc_free
73: inc %r13
    jmp 71b
72: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_dfree: rdi = Dyn-cell array data pointer (non-null), rsi = live
# element count (ains piece 1a). Frees each owned payload (tag 4 string
# copy) then the block itself. Tag 6 (owned subarray) has no cells in
# piece 1a; piece 1b extends the walk recursively with the child length
# from the subarray's own header.
hbc_dfree:
    push %rbx
    push %r12
    push %r13
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13, %r13
881: cmp %r12, %r13
    jge 882f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rcx
    cmp $5, %cl
    jne .Ldfree_not_float
    test %rcx, %rcx
    jns 883f
    jmp .Ldfree_owned
.Ldfree_not_float:
    @HBC_TAG_KIND@cmp $8, %rcx@HBC_TAG_END@
    jne .Ldfree_not_array
    mov 8(%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 883f
    mov -8(%rdi), %rsi
    call hbc_dfree
    jmp 883f
.Ldfree_not_array:
    @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 883f
.Ldfree_owned:
    mov 8(%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 883f
    call hbc_freestr
883: inc %r13
    jmp 881b
882: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_darrclone: rdi = Dyn-cell array DATA pointer (tag-8 payload, live
# count at -8). Deep clone of owned Dyn cells: scalar cells copy verbatim,
# owned tag-8 child arrays recurse, owned string cells (tag 4) and owned
# float cells are re-created so the clone
# owns its payloads independently. Returns rax = new data pointer; the
# caller owns it. Used by Break(Dyn) so the exception entry never shares
# the source slot's array.
hbc_darrclone:
    push %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %rbx
    mov -8(%rbx), %r12
    mov %r12, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %r12, (%rax)
    add $8, %rax
    mov %rax, %r13
    xor %r14, %r14
.Ldacl_loop:
    cmp %r12, %r14
    jge .Ldacl_done
    mov %r14, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rcx
    mov 8(%rbx,%rax), %rdx
    mov %rcx, %rax
    call hbc_float_clone
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Ldacl_not_array
    mov %rdx, %rdi
    call hbc_darrclone
    mov %rax, %rdx
    mov $8, %eax
    jmp .Ldacl_store
.Ldacl_not_array:
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Ldacl_store
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
.Ldacl_store:
    mov %r14, %rcx
    shl $4, %rcx
    mov %rax, (%r13,%rcx)
    mov %rdx, 8(%r13,%rcx)
    inc %r14
    jmp .Ldacl_loop
.Ldacl_done:
    mov %r13, %rax
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_rfree: rdi = block of (ptr,len) pairs, rsi = pair count, rdx =
# pair-levels (>= 2). Generic recursive free: a child of a block with
# more than two pair-levels is freed by hbc_rfree at one level less; a
# child at exactly two pair-levels is a DArr2 block, freed by the tested
# hbc_free2. Depth 4+ needs no new helper. Callee-saved registers are
# preserved (rbx/r12-r14); the extra sub keeps rsp 16-aligned at calls.
hbc_rfree:
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r14
    xor %r13, %r13
71: cmp %r12, %r13
    jge 72f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 73f
    mov 8(%rbx,%rax), %rsi
    cmp $2, %r14
    je 74f
    lea -1(%r14), %rdx
    call hbc_rfree
    jmp 73f
74: call hbc_free2
73: inc %r13
    jmp 71b
72: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    add $8, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_aadd: rdi = slot address (ptr,len), rsi = element size (8 or 16),
# rdx = pointer to the new element. Grows in place; a failed allocation
# leaves the old block and the slot untouched (the slot is replaced only
# after the new block is fully populated).
hbc_aadd:
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %rbx
    mov %rsi, %r14
    mov %rdx, %r12
    mov (%rbx), %r13
    xor %ecx, %ecx
    test %r13, %r13
    jz 51f
    mov -8(%r13), %rcx
51: cmp 8(%rbx), %rcx
    jg 54f
    # grow: newcap = cap ? cap*2 : 4
    mov $4, %eax
    test %rcx, %rcx
    jz 52f
    lea (%rcx,%rcx), %rax
52: mov $0x2000000000000000, %rdx
    cmp %rdx, %rax
    jae hbc_oom
    push %rcx
    push %rax
    mov %rax, %rdi
    imul %r14, %rdi
    jo hbc_oom
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    pop %rdx
    pop %rcx
    mov %rdx, (%rax)
    test %r13, %r13
    jz 53f
    mov 8(%rbx), %r8
    xor %r9, %r9
55: cmp %r8, %r9
    jge 56f
    mov %r9, %r10
    imul %r14, %r10
    mov (%r13,%r10), %rcx
    mov %rcx, 8(%rax,%r10)
    cmp $16, %r14
    jne 57f
    mov 8(%r13,%r10), %rcx
    mov %rcx, 16(%rax,%r10)
57: inc %r9
    jmp 55b
56: sub $16, %rsp
    mov %rax, (%rsp)
    mov %r13, %rdi
    mov %r14, %rsi
    call hbc_free
    mov (%rsp), %rax
    add $16, %rsp
53: add $8, %rax
    mov %rax, (%rbx)
    mov %rax, %r13
54: mov 8(%rbx), %rcx
    mov %rcx, %r10
    imul %r14, %r10
    mov (%r12), %rax
    mov %rax, (%r13,%r10)
    cmp $16, %r14
    jne 58f
    mov 8(%r12), %rax
    mov %rax, 8(%r13,%r10)
58: inc %rcx
    mov %rcx, 8(%rbx)
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_asize: rdi = slot address, rsi = new length, rdx = element size,
# rcx = deep flag (1: free removed children on shrink). Grown i64 slots
# read NIL (probe e1: Harbour grows with NIL); a DArr2 grows with the empty
# (null, 0) child.
hbc_asize:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r14
    mov %rcx, %r15
    test %r12, %r12
    js hbc_asize_neg
    mov 8(%rbx), %rcx
    cmp %rcx, %r12
    jle 59f
    mov (%rbx), %r13
    xor %edx, %edx
    test %r13, %r13
    jz 61f
    mov -8(%r13), %rdx
61: cmp %rdx, %r12
    jle 63f
    mov $4, %eax
    test %rdx, %rdx
    jz 62f
    lea (%rdx,%rdx), %rax
62: cmp %rax, %r12
    jle 64f
    mov %r12, %rax
64: mov $0x2000000000000000, %r8
    cmp %r8, %rax
    jae hbc_oom
    push %rdx
    push %rax
    mov %rax, %rdi
    imul %r14, %rdi
    jo hbc_oom
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    pop %rdx
    pop %rcx
    mov %rdx, (%rax)
    mov 8(%rbx), %r8
    test %r13, %r13
    jz 65f
    xor %r9, %r9
66: cmp %r8, %r9
    jge 69f
    mov %r9, %r10
    imul %r14, %r10
    mov (%r13,%r10), %rcx
    mov %rcx, 8(%rax,%r10)
    cmp $16, %r14
    jne 60f
    mov 8(%r13,%r10), %rcx
    mov %rcx, 16(%rax,%r10)
60: inc %r9
    jmp 66b
69: sub $16, %rsp
    mov %rax, (%rsp)
    mov %r13, %rdi
    mov %r14, %rsi
    call hbc_free
    mov (%rsp), %rax
    add $16, %rsp
65: add $8, %rax
    mov %rax, (%rbx)
    mov %rax, %r13
63: mov 8(%rbx), %rcx
67: cmp %r12, %rcx
    jge 68f
    mov %rcx, %r10
    shl $4, %r10
    cmp $1, %r15
    je 79f
    cmp $3, %r15
    je 79f
    # flat arrays and arrays of strings grow with NIL {1, 0} (probe e1;
    # hk13/hk14 for the string array: grown casillas read NIL)
    movq $1, (%r13,%r10)
    movq $0, 8(%r13,%r10)
    jmp 74f
79: # a DArr2 grows with the empty child (null, 0) - m-probes, unchanged
    movq $0, (%r13,%r10)
    movq $0, 8(%r13,%r10)
74: inc %rcx
    jmp 67b
68: mov %r12, 8(%rbx)
    jmp 75f
59: # shrink: release heap-float cells only in the flat family.
    test %r15,%r15
    jnz 59f
    mov (%rbx),%rdi
    test %rdi,%rdi
    jz 76f
    mov %r12,%rax
    shl $4,%rax
    add %rax,%rdi
    mov 8(%rbx),%rdx
    sub %r12,%rdx
    call hbc_float_cells_release
    jmp 76f
59: # deep families retain their own destructors.
    cmp $2, %r15
    je 80f
    cmp $3, %r15
    je 83f
    test %r15, %r15
    jz 76f
    mov (%rbx), %r13
    mov %r12, %r9
77: cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    mov (%r13,%r10), %rdi
    test %rdi, %rdi
    jz 78f
    mov $16, %esi
    call hbc_free
78: inc %r9
    jmp 77b
80: mov (%rbx), %r13
    mov %r12, %r9
81: cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    @HBC_TAG_KIND@cmpq $2, (%r13,%r10)@HBC_TAG_END@
    jne 82f
    mov 8(%r13,%r10), %rdi
    test %rdi, %rdi
    jz 82f
    call hbc_freestr
82: inc %r9
    jmp 81b
    # kind 3: three levels - removed children are DArr2 blocks, freed
    # with hbc_free2; their DArr1 children are released inside it.
83: mov (%rbx), %r13
    mov %r12, %r9
84: cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    mov (%r13,%r10), %rdi
    test %rdi, %rdi
    jz 85f
    mov 8(%r13,%r10), %rsi
    call hbc_free2
85: inc %r9
    jmp 84b
76: mov %r12, 8(%rbx)
75: pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

    .data
    .align 8
hbc_mem_allocs: .quad 0
hbc_mem_frees:  .quad 0
# Cache-local metadata before the unchanged sixteen small slots:
# used physical bytes at -64; two large slots at -56/-48. Linux MT
# maps these to existing unused TLS64/72/80, not the owner pointer120.
    .zero 64
hbc_str_cache: .zero 128

    .text
# --- TRY/CATCH sequence stack -------------------------------------------
# TRY ... CATCH ... END compiles to a landing pad on the sequence stack:
# hbc_seq_push saves the callee-saved registers, rsp/rbp and the handler
# address; the throwable runtime-error helpers and Break() push the value
# on the exception stack and unwind to the innermost pad. FINALLY bodies
# are local subroutines the normal path and the handler both call; a TRY
# without CATCH re-enters hbc_seq_unwind afterwards. 256 pads of 80 bytes (offset 64 saves the receiving trace top, offset 72 the macro frame mark),
# 256 pending exceptions of 16 bytes. Registered limits: the stacks are
# process-global (TRY inside hb_threadStart code is out of this
# increment), and an unwound frame's owned temporaries leak (error paths).
hbc_seq_push_bo:
    movb $1, hbc_seq_nextbo(%rip)
hbc_seq_push:
    mov hbc_seq_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    lea hbc_seq_bo(%rip), %r11
    add %rax, %r11
    cmpb $0, hbc_seq_nextbo(%rip)
    setne (%r11)
    jne .Lsp_nob
    incq hbc_seq_edepth(%rip)
.Lsp_nob:
    movb $0, hbc_seq_nextbo(%rip)
    imul $80, %rax
    lea hbc_seq_pads(%rip), %r11
    add %rax, %r11
    mov %rbx, 0(%r11)
    mov %rbp, 8(%r11)
    mov %r12, 16(%r11)
    mov %r13, 24(%r11)
    mov %r14, 32(%r11)
    mov %r15, 40(%r11)
    lea 8(%rsp), %rax
    mov %rax, 48(%r11)
    mov %rdi, 56(%r11)
    mov hbc_trace_top(%rip), %rax
    mov %rax, 64(%r11)
    movq $0, 72(%r11)
    # @SEQ_MACRO_MARK@
    incq hbc_seq_depth(%rip)
    ret

hbc_seq_pop:
    decq hbc_seq_depth(%rip)
    push %rax
    push %r11
    mov hbc_seq_depth(%rip), %eax
    lea hbc_seq_bo(%rip), %r11
    cmpb $0, (%r11,%rax)
    jne .Lspop_bo
    decq hbc_seq_edepth(%rip)
.Lspop_bo:
    pop %r11
    pop %rax
    ret

# --- ArrSet owned-value guard stack (separate from the 256 TRY pads) ---
# The ArrSet string/Dyn store keeps its owned RHS pair across the index
# evaluation, and the index may call code that throws under a user TRY.
# The guard must not consume a TRY pad: it records the sequence depth at
# entry in its own 256-entry stack of 32-byte pads (+0 recorded depth,
# +8 tag, +16 payload). hbc_seq_unwind drains every guard recorded above
# the depth it unwinds to, releasing the pair exactly once; the normal
# path pops the guard before the bounds check.
hbc_aux_push:
    mov hbc_aux_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    shl $5, %eax
    lea hbc_aux_pads(%rip), %r11
    add %rax, %r11
    mov hbc_seq_depth(%rip), %rax
    mov %rax, 0(%r11)
    mov %rdi, 8(%r11)
    mov %rsi, 16(%r11)
    movq $0, 24(%r11)
    incq hbc_aux_depth(%rip)
    ret

hbc_aux_pop:
    decq hbc_aux_depth(%rip)
    ret

# hbc_aux_drain: release every guard pad recorded above the current
# hbc_seq_depth. Called from hbc_seq_unwind with the consumed TRY pad
# pointer in %r11 (preserved by the caller). Tag/payload are re-read
# from the pad memory after the release calls, so only %rbx must be
# saved here.
hbc_aux_drain:
    push %rbx
.Lauxdrain:
    mov hbc_aux_depth(%rip), %eax
    test %eax, %eax
    jz .Lauxdone
    dec %eax
    shl $5, %eax
    lea hbc_aux_pads(%rip), %rbx
    add %rax, %rbx
    mov 0(%rbx), %rax
    cmp hbc_seq_depth(%rip), %rax
    jle .Lauxdone
    mov 8(%rbx), %rax
    mov 16(%rbx), %rdx
    decq hbc_aux_depth(%rip)
    call hbc_float_release
    @HBC_TAG_KIND@cmpq $4, 8(%rbx)@HBC_TAG_END@
    jne .Lauxdrain
    mov 16(%rbx), %rdi
    test %rdi, %rdi
    jz .Lauxdrain
    call hbc_freestr
    jmp .Lauxdrain
.Lauxdone:
    pop %rbx
    ret

# hbc_seq_exc_take: -> rax = tag, rdx = payload of the innermost pending
# exception; pops it. Called first thing by a CATCH handler (CatchBind).
hbc_seq_exc_take:
    mov hbc_seq_exc_depth(%rip), %eax
    dec %eax
    mov %eax, hbc_seq_exc_depth(%rip)
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov 0(%r11), %rax
    mov 8(%r11), %rdx
    ret

# hbc_seq_throw_error: rsi = description as a borrowed Dyn string pointer
# (tag 2, length at -8). The caught value IS the description string in
# this increment (the ERROR object lands with the class/tag domain).
hbc_seq_throw_error:
    mov $2, %edi
    jmp hbc_seq_throw_common

# hbc_seq_break: rdi = tag, rsi = payload of the Break() value.
hbc_seq_break:
    jmp hbc_seq_throw_common

hbc_seq_throw_common:
    mov hbc_seq_exc_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov %rdi, 0(%r11)
    mov %rsi, 8(%r11)
    incq hbc_seq_exc_depth(%rip)
hbc_seq_unwind:
    mov hbc_seq_depth(%rip), %eax
    test %eax, %eax
    jz hbc_seq_uncaught
    dec %eax
    mov %eax, hbc_seq_depth(%rip)
    mov hbc_seq_depth(%rip), %ecx
    lea hbc_seq_bo(%rip), %rdx
    cmpb $0, (%rdx,%rcx)
    jne .Lsu_bo
    decq hbc_seq_edepth(%rip)
.Lsu_bo:
    imul $80, %rax
    lea hbc_seq_pads(%rip), %r11
    add %rax, %r11
    push %r11
    push %r11
    call hbc_aux_drain
    pop %r11
    pop %r11
    mov 0(%r11), %rbx
    mov 8(%r11), %rbp
    mov 16(%r11), %r12
    mov 24(%r11), %r13
    mov 32(%r11), %r14
    mov 40(%r11), %r15
    mov 64(%r11), %rax
    mov %rax, hbc_trace_top(%rip)
    # @SEQ_MACRO_UNWIND@
    mov 48(%r11), %rsp
    mov 56(%r11), %r11
    jmp *%r11

# Per-site entries from the throwable helpers.
.Lseqt_bound:
    lea .LseqD_bound(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_div0:
    lea .LseqD_div0(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_type:
    lea .LseqD_type(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_objnil:
    lea .LseqD_objnil(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_objdyn:
    lea .LseqD_objdyn(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_divarg:
    lea .LseqD_divarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_strarg:
    lea .LseqD_strarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_round:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_asize:
    lea .LseqD_asize(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_seq_uncaught:
    mov hbc_seq_exc_depth(%rip), %eax
    test %eax, %eax
    jz .Lseq_unc_generic
    dec %eax
    mov %eax, hbc_seq_exc_depth(%rip)
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov 0(%r11), %rax
    mov 8(%r11), %rsi
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    jne .Lseq_unc_generic
    mov -8(%rsi), %rdx
    mov $1, %eax
    mov $1, %edi
    syscall
    lea .Lnl(%rip), %rsi
    mov $1, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseq_unc_generic:
    lea .Lsequncmsg(%rip), %rsi
    mov $25, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

hbc_seq_overflow:
    lea .Lseqovfmsg(%rip), %rsi
    mov $28, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

    .bss
    .align 8
hbc_seq_depth: .skip 8
hbc_seq_edepth: .skip 8
hbc_seq_nextbo: .skip 8
hbc_seq_bo: .skip 256
hbc_seq_exc_depth: .skip 8
hbc_aux_depth: .skip 8
hbc_seq_pads: .skip 20480
hbc_aux_pads: .skip 8192
hbc_seq_exc: .skip 4096
    .bss
    .align 8
hbc_heap_lock: .skip 8
hbc_heap_ptr: .skip 8
hbc_heap_end: .skip 8
hbc_free_lists: .skip 10240
    .data
@REG_DATA@hbc_heap_off: .byte @HEAP_OFF@
    .text
"#);
    out.push_str(CTOR_HELPERS);
    out.push_str(ARRAY3_HELPER);
    out.push_str(&hash_helpers());
    out.push_str(F64_HELPER);
    out.push_str(IDLESLEEP_LINUX);
    if STR_ORIGIN_USED.with(|v| v.get()) {
        let m = "Limit: Str() width of an integer of unknown origin outside +-999999999\n";
        let bytes: Vec<String> = m.bytes().map(|b| b.to_string()).collect();
        out.push_str(&format!("\nhbc_str_origin_limit:\n    lea .Lstrorigmsg(%rip), %rsi\n    mov ${}, %edx\n    mov $1, %eax\n    mov $1, %edi\n    syscall\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n.Lstrorigmsg:\n    .byte {}\n", m.len(), bytes.join(",")));
    }
    out.push_str("\n    .section .rodata\n");
    emit_strings(&mut out, &strs);
    emit_f64_consts(&mut out);
    // Allocation registry: only instrumented builds (--instrument, the
    // battery's mode) carry it; normal output has no registry at all.
    if method_arrays::active()||timestamp::object_lifetimes(){out=out.replace("    jne .Lauxdrain\n    mov 16(%rbx), %rdi", "    je .Lb2auxstr\n    cmpq $13, 8(%rbx)\n    jne .Lauxdrain\n    mov 16(%rbx), %rdi\n    call hrobj_release\n    jmp .Lauxdrain\n.Lb2auxstr:\n    mov 16(%rbx), %rdi");}
    out = out.replace("@REG_ALLOC_L@", if instrument { REG_ALLOC_L } else { "" });
    out = out.replace("@REG_FREE_L@", if instrument { REG_FREE_L } else { "" });
    out = out.replace("@REG_HFREE_W@", if instrument { REG_HFREE_W } else { "" });
    out = out.replace("@REG_BAD_L@", if instrument { REG_BAD_L } else { "" });
    out = out.replace("@REG_CACHE_ALLOC@", if instrument { REG_ALLOC_L } else { "" });
            out = out.replace("@REG_ALLOC_W@", if instrument { REG_ALLOC_W } else { "" });
    out = out.replace("@REG_FREE_W@", if instrument { REG_FREE_W } else { "" });
    out = out.replace("@REG_SFREE_W@", if instrument { REG_SFREE_W } else { "" });
    out = out.replace("@REG_BAD_W@", if instrument { REG_BAD_W } else { "" });
    out = out.replace("@REG_DATA@", if instrument { REG_DATA } else { "" });
    if gtstd_native {

        // Keep the former helpers under private legacy names, for a narrow
        // diff and to preserve every non-console caller's raw mode.
        out=out.replace("hbc_pstrt:\n", "hbc_pstrt:\n    jmp hbc_print_str\nhbc_pstrt_legacy:\n");
        let begin=out.find("\nhbc_print_i64:\n").expect("Linux numeric printer");
        let end=out[begin..].find("\n# hbc_dyn_to_i64:").map(|n|begin+n).expect("Linux numeric printer end");
        let numeric=out[begin..end].replace("    mov $1, %eax\n    mov $1, %edi\n    syscall\n", "    mov %rsi, %rax\n    call hbc_print_str\n");
        out.replace_range(begin..end,&numeric);
        // Fatal runtime helpers write raw diagnostics before panic_exit.
        // Close deferred console lines before their first write, not after
        // the diagnostic. Catchable branches jump away before these writes.
        let exit = "    mov $60, %eax\n    mov $1, %edi\n    syscall";
        let write = "    mov $1, %eax\n    mov $1, %edi\n    syscall";
        out=out.split("\nhbc_").map(|block| {
            if block.contains(exit) {
                // exit(1) blocks are the fatal helpers: terminate an open
                // console line before their diagnostic write (Harbour's
                // pre-dialog LF, own probes f_line/f_partial).
                block.replace(write, &format!("    call hbc_gtstd_before_fatal_line\n{}",write))
            } else {block.to_string()}
        }).collect::<Vec<_>>().join("\nhbc_");
    }
    if out.contains("call hbc_base_wait") {
        let helper=lf_str!("base_wait_linux.s");
        if gtstd_native {out.push_str(&helper.replace("    syscall\n", "    call hbc_gtstd_wait_write\n"));}
        else {out.push_str(helper);}
    }
    if out.contains("call hbc_sha1_digest") || out.contains("call hbc_hmac_sha1_digest") {out.push_str(lf_str!("../generated/hrsha1.s"));}
    if out.contains("call hbc_tr_dims") || out.contains("call hbc_tr_apply") {out.push_str(lf_str!("../generated/hrtransform.s"));}
    if out.contains("call hbc_base_wait") || out.contains("call hbc_inkey_block_linux") || out.contains("hbc_cursor_") {out.push_str(lf_str!("cursor_linux.s"));}
    if out.contains("call hbc_brat_linux") {out.push_str(lf_str!("brat_linux.s"));}
    if out.contains("call hbc_bat_linux") {out.push_str(lf_str!("bat_linux.s"));}
    if out.contains("call hbc_bsubstr_linux") {out.push_str(lf_str!("bsubstr_linux.s"));}
    if out.contains("call hbc_bslice_linux") {out.push_str(lf_str!("bslice_linux.s"));}
    if out.contains("call hbc_strisutf8_linux") {out.push_str(lf_str!("strisutf8_linux.s"));}
    if out.contains("call hbc_pathexists_linux") {out.push_str(lf_str!("pathexists_linux.s"));}
    if out.contains("call hbc_fileio_memoread") {out.push_str(lf_str!("memoread_linux.s"));}
    if out.contains("call hbc_fileio_") { out.push_str(lf_str!("fileio_linux.s")); }
    if out.contains("hbc_flink_") || out.contains("hbc_ferror_") {out.push_str(lf_str!("flink_linux.s"));}
    if out.contains("call hbc_libname_linux") { out.push_str(lf_str!("libname_linux.s")); }
    if out.contains("call hbc_hextonum_linux") {out.push_str(lf_str!("hextonum_linux.s"));}
    if out.contains("call hbc_base64decode_linux") {out.push_str(lf_str!("base64decode_linux.s"));}
    if out.contains("call hbc_base64_linux") {out.push_str(lf_str!("base64_linux.s"));}
    if out.contains("call hbc_asciilower_linux") {out.push_str(lf_str!("asciilower_linux.s"));}
    if out.contains("call hbc_ctword_linux") {out.push_str(lf_str!("ct_word_linux.s"));}
    if out.contains("call hbc_ctmisc_linux") {out.push_str(lf_str!("ct_misc_linux.s"));}
    if out.contains("call hbc_ctstr_linux") {out.push_str(lf_str!("ct_str_linux.s"));}
    if out.contains("call hbc_ctbin_linux") {out.push_str(lf_str!("ct_bin_linux.s"));}
    if out.contains("call hbc_ctpos_linux") {out.push_str(lf_str!("ct_pos_linux.s"));}
    if out.contains("call hbc_asciiupper_linux") {out.push_str(lf_str!("asciiupper_linux.s"));}
    if out.contains("call hbc_asciisum_linux") {out.push_str(lf_str!("asciisum_linux.s"));}
    if out.contains("call hbc_charnot_linux") {out.push_str(lf_str!("charnot_linux.s"));}
    if out.contains("call hbc_charlist_linux") {out.push_str(lf_str!("charlist_linux.s"));}
    if out.contains("call hbc_strdiff_linux") {out.push_str(lf_str!("strdiff_linux.s"));}
    if out.contains("call hbc_atrepl_linux") {out.push_str(lf_str!("atrepl_linux.s"));}
    if out.contains("call hbc_numtoken_linux") {out.push_str(lf_str!("numtoken_linux.s"));}
    if out.contains("call hbc_strtohex_linux") {out.push_str(lf_str!("strtohex_linux.s"));}
    if out.contains("call hbc_numtohex_linux") {out.push_str(lf_str!("numtohex_linux.s"));}
    if out.contains("call hbc_dirsepadd_linux") {out.push_str(lf_str!("dirsepadd_linux.s"));}
    if out.contains("call hbc_fnameextset_linux") || out.contains("call hbc_fnameextsetdef_linux") {out.push_str(lf_str!("fnameextset_linux.s"));}
    if out.contains("call hbc_fname_linux") || out.contains("call hbc_fnamesplit_linux") {out.push_str(lf_str!("fname_linux.s"));}
    if out.contains("call hbc_hextostr_linux") {out.push_str(lf_str!("hextostr_linux.s"));}
    if out.contains("call hbc_dirseptoos_linux") {out.push_str(lf_str!("dirseptoos_linux.s"));}
    if out.contains("call hbc_dirsepdel_linux") {out.push_str(lf_str!("dirsepdel_linux.s"));}
    if out.contains("call hbc_getenv_linux") {
        out=out.replacen("_start:\n","_start:\n    mov (%rsp), %rax\n    lea 16(%rsp,%rax,8), %rax\n    mov %rax, hbc_getenv_envp(%rip)\n",1);
        out.push_str(lf_str!("getenv_linux.s"));
    }
    out = out.replace("@HEAP_OFF@", if MACHO_MODE.with(|v| v.get()) { "1" } else { "0" });
    if out.contains("call hbc_os_uname_linux") { out.push_str(OS_UNAME_LINUX_HELPER); }
    // Emit the cwd helper only when referenced (independent of output rendering).
    if out.contains("call hbc_curdir_linux") {
        out.push_str(if MACHO_MODE.with(|v| v.get()) { CURDIR_DARWIN_HELPER } else { CURDIR_LINUX_HELPER });
    }
    {
        let active=DBF_USED.with(|v|v.get());
    // Scope arena (Goose hybrid I2): emitted ONLY when the program has at
    // least one eligible slot, so arena-less programs keep byte-identical
    // output (non-contamination gate). Routing lives at hbc_alloc's entry:
    // codegen sets hbc_arena_ok around the root string allocation of an
    // eligible statement and clears it right after; the first allocation
    // inside that call consumes the flag and takes the arena.
    if ARENA_ACTIVE.with(|a| a.get()) {
        out = out.replace("hbc_alloc:\n", "hbc_alloc:\n    cmpb $0, hbc_arena_ok(%rip)\n    je 979f\n    movb $0, hbc_arena_ok(%rip)\n    jmp hbc_aalloc\n979:");
        // Process-exit teardown: the arena's segments and loose blocks are
        // released after the string-cache flush so HB_MEMCHECK balances
        // (t1618).
        out = out.replace("    call hbc_str_cache_flush\n", "    call hbc_str_cache_flush\n    call hbc_arena_flush\n");
        match target {
            Target::Linux => {
                out = out.replace("_start:\n", "_start:\n    mov %rsp, %rdi\n    call hbc_arena_env_init\n");
                out.push_str(ARENA_LINUX);
            }
            Target::Windows => unreachable!("the Windows path returned earlier"),
        }
        // Arena-internal allocations are suballocator traffic, invisible to
        // the instrumented alloc/free balance (their rewinds and the exit
        // flush munmap without touching the registry either).
        out = out.replace("@REG_ARENA_ALLOC@", "    decq hbc_mem_allocs(%rip)\n");
    }
        let mut result=finalize_trace(out,target);
        if gtstd_native {
        result=result.replace("hbc_print_sep:\n    lea .Lpad20(%rip), %rax\n    mov $1, %edx\n    jmp hbc_print_str\n","hbc_print_sep:\n    lea .Lpad20(%rip), %rax\n    mov $1, %edx\n    jmp hbc_gtstd_separator\n");
            // A Dyn render can fail before restoring raw diagnostic mode.
            result=result.replace("hbc_panic_exit:\n", "hbc_panic_exit:\n    movq $0, hbc_console_mode(%rip)\n");
        }
        if THREADS.with(|c| c.get()) { result = finalize_threads(result, target); }
        if active {
            result=result.replace("    call hbc_fn_main\n", "    call hbc_fn_main\n    call hrdbf_app_close_all\n");
            result=result.replace("hbc_panic_exit:\n", "hbc_panic_exit:\n    and $-16, %rsp\n    call hrdbf_app_close_all\n");
            for helper in ["hbc_print_dyn","hbc_print_dyncell"] {
                let label=format!("{}:\n",helper);
                result=result.replace(&label,&format!("{}    cmpb $11, %al\n    je hbc_dbf_print\n    cmpb $12, %al\n    je hbc_dbf_print\n",label));
            }
            result=result.replace("hbc_dyn_to_i64:\n", "hbc_dyn_to_i64:\n    cmpb $12, %al\n    jne .Ldbfi64old\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    sub $8, %rsp\n    call hrdbf_app_integer\n    add $8, %rsp\n    xor %edx, %edx\n    ret\n.Ldbfi64old:\n");
            // D4: kind-5 Dyn float cells (D3 arithmetic results) route to
            // the DBF comparison wrappers exactly like field tags 11/12:
            // numerics widen and compare BY VALUE (hrv_equal/hrv_compare).
            for (helper,wrapper) in [("hbc_dyn_eq","hbc_dbf_equal"),("hbc_dynxeq_dd","hbc_dbf_equal"),("hbc_dynxcmp","hbc_dbf_compare")] {
                let label=format!("{}:\n",helper);
                // TYPES-6: a tag-17 side skips the DBF wrapper; the timestamp
                // patch on the original body resolves 17-17 and 17-11 mixes.
                result=result.replace(&label,&format!("{}    cmpb $17, %al\n    je .Ltswskip{}\n    cmpb $17, %cl\n    je .Ltswskip{}\n    cmpb $5, %al\n    je {}\n    cmpb $5, %cl\n    je {}\n    cmpb $11, %al\n    je {}\n    cmpb $12, %al\n    je {}\n    cmpb $11, %cl\n    je {}\n    cmpb $12, %cl\n    je {}\n.Ltswskip{}:\n",label,helper,helper,wrapper,wrapper,wrapper,wrapper,wrapper,wrapper,helper));
            }
            if result.contains("hbc_eprint_dyn:") {
                for helper in ["hbc_eprint_dyn","hbc_eprint_dyncell"] {let label=format!("{}:\n",helper);result=result.replace(&label,&format!("{}    cmpb $11, %al\n    je hbc_dbf_eprint\n    cmpb $12, %al\n    je hbc_dbf_eprint\n",label));}
            }
            result=result.replace("hbc_hscan:\n", "hbc_hscan:\n    cmpb $2, %sil\n    je hbc_dbf_unsupported\n    cmpb $4, %sil\n    je hbc_dbf_unsupported\n    cmpb $5, %sil\n    je hbc_dbf_unsupported\n    cmpb $11, %sil\n    je hbc_dbf_unsupported\n    cmpb $12, %sil\n    je hbc_dbf_unsupported\n");
            result=result.replace("    mov 16(%rax), %r10\n    @HBC_TAG_KIND@cmp $9, %r10", "    mov 16(%rax), %r10\n    cmpb $5, %r10b\n    je hbc_dbf_unsupported\n    cmpb $11, %r10b\n    je hbc_dbf_unsupported\n    cmpb $12, %r10b\n    je hbc_dbf_unsupported\n    @HBC_TAG_KIND@cmp $9, %r10");
            result.push_str(r#"
    .text
hbc_dbf_unsupported:
    and $-16, %rsp
    call hrdbf_app_unsupported
    ud2
hbc_dbf_equal:
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rcx, %rdx
    mov %r8, %rcx
    sub $8, %rsp
    call hrdbf_app_equal
    add $8, %rsp
    ret
hbc_dbf_compare:
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rcx, %rdx
    mov %r8, %rcx
    sub $8, %rsp
    call hrdbf_app_compare
    add $8, %rsp
    ret
hbc_dbf_print_line:
    cmpb $11, %al
    je .Ldbfprint_date_line
    jmp hbc_print_dyn
.Ldbfprint_date_line:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_pstrt
    leave
    ret
hbc_dbf_print:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, 256(%rsp)
    mov %rdx, 264(%rsp)
    call hbc_pflush
    mov 256(%rsp), %rdi
    mov 264(%rsp), %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_print_str
    leave
    ret
"#);
            if result.contains("hbc_eprint_dyn:") {
                result.push_str(r#"
hbc_dbf_eprint:
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, %rdi
    mov %rdx, %rsi
    mov %rsp, %rdx
    call hrdbf_app_render
    mov %rax, %rdx
    mov %rsp, %rax
    call hbc_eprint_str
    leave
    ret
"#);
            }
            result.push_str(lf_str!("../generated/hrdbf_linux.s"));
            if result.contains("call hrdbf_app_fieldpos") || (result.contains("call hrm_fail") && !MACRO_CONTEXT.with(|c|c.get())) {
                // D6a: on Linux hrdbf_app_fieldpos lives in the runtime blob (it reads the selected work area).
                if !MACRO_CONTEXT.with(|c|c.get()) {result.push_str(MACRO_FAIL_LINUX);}
            }
        }
        finalize_tag_kind_accessors(result,active)
    }
}

// Unify controlled failures only. Normal _start exits are not rewritten.
// Threads F1 (own clone(2)+futex runtime): retarget the mutable codegen
// globals to the %fs TLS block, seed the main thread's TLS at _start,
// exit with exit_group (231) from Main while workers keep exit(60), end
// a panicking worker as just that worker (result NIL for the joiner),
// and render PTR handles (tag 14) as 0x + uppercase hex. Only runs when
// the program used a thread builtin; every replace is verified present.
fn finalize_threads(out: String, target: Target) -> String {
    if target == Target::Windows { return finalize_threads_windows(out); }
    let mut r = out;
    for (sym, off) in [("hbc_trace_top", 0), ("hbc_pending", 8), ("hbc_console_mode", 16)] {
        r = r.replace(&format!("{}(%rip)", sym), &format!("%fs:{}", off));
    }
    for reg in ["%r10", "%r11", "%r13"] {
        r = r.replace(&format!("lea hbc_str_cache(%rip), {}", reg), &format!("mov %fs:48, {}", reg));
    }
    assert!(r.contains("    .globl _start\n_start:\n"), "threads: _start shape changed");
    r = r.replacen("    .globl _start\n_start:\n", "    .globl _start\n_start:\n    call hbc_tls_init\n", 1);
    // The FIRST exit(60) is Main's; the worker boot's exit stays 60.
    assert_eq!(r.matches("    mov $60, %eax\n    xor %edi, %edi\n    syscall").count(), 2, "threads: exit sites changed");
    r = r.replacen("    mov $60, %eax\n    xor %edi, %edi\n    syscall", "    mov $231, %eax\n    xor %edi, %edi\n    syscall", 1);
    let panic_tail = "    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n";
    assert!(r.contains(panic_tail), "threads: panic tail shape changed");
    r = r.replace(panic_tail, "    call hbc_print_trace\n    mov %fs:120, %rbx\n    lea hbc_thr_main_block(%rip), %rax\n    cmp %rax, %rbx\n    je .Lthr_panic_main\n    movq $1, 8(%rbx)\n    movq $0, 16(%rbx)\n    mov $1, %eax\n    xchg %eax, (%rbx)\n    mov %rbx, %rdi\n    mov $1, %esi\n    call hbc_thr_wake\n    call hbc_str_cache_flush\n    mov 56(%rbx), %rdi\n    mov $256, %esi\n    mov $11, %eax\n    syscall\n    mov 40(%rbx), %rdi\n    mov $1048576, %esi\n    mov $11, %eax\n    syscall\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n.Lthr_panic_main:\n    mov $231, %eax\n    mov $1, %edi\n    syscall\n");
    assert!(r.contains("hbc_print_dyn:\n"), "threads: print_dyn shape changed");
    r = r.replace("hbc_print_dyn:\n", "hbc_print_dyn:\n    cmpb $14, %al\n    je hbc_thr_print\n");
    if r.contains("hbc_eprint_dyn:\n") {
        r = r.replace("hbc_eprint_dyn:\n", "hbc_eprint_dyn:\n    cmpb $14, %al\n    je hbc_thr_eprint\n");
    }
    r
}

// Windows leg of finalize_threads: the same TLS retargeting through the
// TEB slots (gs), the main thread's TLS at _start, a panicking worker
// ends only itself (result NIL for the joiner), PTR handles print as hex.
// Main's normal exit is ExitProcess already (ends every thread).
fn finalize_threads_windows(out: String) -> String {
    let mut r = out;
    for (sym, off) in [("hbc_trace_top", 0), ("hbc_pending", 8), ("hbc_console_mode", 16)] {
        r = r.replace(&format!("{}(%rip)", sym), &format!("%fs:{}", off));
    }
    for reg in ["%r10", "%r11", "%r13"] {
        r = r.replace(&format!("lea hbc_str_cache(%rip), {}", reg), &format!("mov %fs:48, {}", reg));
    }
    for off in [120usize, 48, 16, 8, 0] {
        r = r.replace(&format!("%fs:{}", off), &format!("%gs:{}", WTHR_TLS_BASE + off));
    }
    assert!(!r.contains("%fs:"), "threads(windows): unmapped %fs offset");
    assert!(r.contains("    .globl _start\n_start:\n"), "threads: _start shape changed");
    r = r.replacen("    .globl _start\n_start:\n", "    .globl _start\n_start:\n    call hbc_tls_init\n", 1);
    let panic_tail = "    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n";
    assert!(r.contains(panic_tail), "threads(windows): panic tail shape changed");
    r = r.replace(panic_tail, &format!("    call hbc_print_trace\n    mov %gs:{}, %rbx\n    lea hbc_thr_main_block(%rip), %rax\n    cmp %rax, %rbx\n    je .Lthr_panic_main\n    call hbc_pflush\n    movq $1, 8(%rbx)\n    movq $0, 16(%rbx)\n    mov $1, %eax\n    xchg %eax, (%rbx)\n    mov %rbx, %rdi\n    mov $1, %esi\n    call hbc_thr_wake\n    call hbc_str_cache_flush\n    mov 56(%rbx), %rdi\n    call hbc_wsys_11\n    mov 40(%rbx), %rdi\n    call hbc_wsys_11\n    mov $1, %edi\n    call hbc_wsys_60\n.Lthr_panic_main:\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n", WTHR_TLS_BASE + 120));
    assert!(r.contains("hbc_print_dyn:\n"), "threads: print_dyn shape changed");
    r = r.replace("hbc_print_dyn:\n", "hbc_print_dyn:\n    cmpb $14, %al\n    je hbc_thr_print\n");
    if r.contains("hbc_eprint_dyn:\n") {
        r = r.replace("hbc_eprint_dyn:\n", "hbc_eprint_dyn:\n    cmpb $14, %al\n    je hbc_thr_eprint\n");
    }
    r
}


const PLAIN_SEQ: usize = 1 << 40;

fn finalize_trace(out: String, target: Target) -> String {
    finalize_trace_dispatch::finalize_trace_dispatch(out, target)
}

// Final native Linux assembly boundary pass, after all helper appenders.
fn gtstd_terminal_boundaries(out: String) -> String {
    // Include late fixed-message handlers as well as the early runtime.
    // A final exit guard alone cannot preserve message-vs-pending-LF order.
    let out=out.split("\nhbc_").map(|block| {
        let write="    mov $1, %eax\n    mov $1, %edi\n    syscall";
        if block.contains("jmp hbc_panic_exit") {
            // Fatal helpers that only appear after the early pass: same
            // open-line LF as the exit(1) blocks above.
            block.replace(write,&format!("    call hbc_gtstd_before_fatal_line\n{}",write))
        } else if block.contains("mov $60, %eax") {
            block.replace(write,&format!("    call hbc_gtstd_before_fatal\n{}",write))
        } else {block.to_string()}
    }).collect::<Vec<_>>().join("\nhbc_");
    let mut result=String::new();
    let mut owner=String::new();
    for line in out.lines() {
        let t=line.trim();
        if t.ends_with(':') && !t.starts_with('.') && !t.starts_with('#') {
            owner=t.trim_end_matches(':').to_string();
        }
        // These terminal writers may be appended after finalize_trace and
        // write their message on stderr before reaching their exit helper.
        if t=="hrm_fail:" || t=="hbc_sdf_fail:" || t=="hbc_opf_fail:" {
            result.push_str(line);result.push_str("\n    call hbc_gtstd_before_fatal\n");continue;
        }
        // Generated DBF has diagnostic writes in app_open and field get/set
        // as well as app_fail. Guard the syscall values at runtime: ordinary
        // file IO is untouched, only stdout's pending state before stderr.
        if t=="syscall" && owner.starts_with("hrdbf_") {
            result.push_str("    call hbc_gtstd_before_dbf_system\n");
        }
        // A final safety boundary for every direct exit(60), regardless of
        // argument setup order. Earlier diagnostic boundaries own ordering.
        let compact=t.split_whitespace().collect::<String>();
        if compact=="mov$60,%eax" || compact=="movl$60,%eax" {
            result.push_str("    call hbc_gtstd_before_fatal\n");
        }
        result.push_str(line);result.push('\n');
    }
    result
}

fn emit_f64_consts(out: &mut String) {
    F64_CONSTS.with(|c| {
        let v = c.borrow();
        if !v.is_empty() {
            out.push_str("    .balign 8\n");
            for (i, b) in v.iter().enumerate() {
                out.push_str(&format!(".Lf64c{}:\n    .quad {}\n", i, b));
            }
        }
    });
}

fn emit_strings(out: &mut String, strs: &[String]) {
    emit_strings_dispatch::emit_strings_dispatch(out, strs)
}







#[derive(Clone, Copy, PartialEq)]
enum Target { Linux, Windows }

#[path = "llvm_scalar.rs"]
mod llvm_scalar;

// Persistent root values may not escape. Explicit @root calls use the
// distinct stable-root reference category discovered above; owned Dyn
// slots cannot silently join it. Recursive validation rejects other escapes.
// Propagate a distinct stable-root reference category along explicit @ calls.
// Only NIL-initialized STATIC storage starts this category; ordinary Dyn slots
// never acquire the shared-payload layout through type inference.
fn discover_root_params(fs:&[Func]) {
    use std::collections::{HashMap,HashSet};
    fn ex(e:&Expr,out:&mut Vec<(String,usize,String,Vec<bool>)>) {match e {
        Expr::Call(id,args)=>{for(i,a)in args.iter().enumerate(){if let Expr::ByRef(v)=a {out.push((id.clone(),i,v.clone(),args.iter().map(|a|matches!(a,Expr::ByRef(_))).collect()));}ex(a,out);}},
        Expr::Seq(es)|Expr::ArrLit(es)|Expr::BlockLit(_,_,es)=>for e in es{ex(e,out);},
        Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b)|Expr::IdxCompound(_,a,_,b)=>{ex(a,out);ex(b,out);},
        Expr::Set(_,a)|Expr::LNot(a)|Expr::Index(_,a)=>ex(a,out),
        Expr::Index2(_,a,b)=>{ex(a,out);ex(b,out);},
        Expr::Index3(_,a,b,c)=>for e in [a,b,c]{ex(e,out);},
        Expr::Index4(_,a,b,c,d)=>for e in [a,b,c,d]{ex(e,out);},
        Expr::HashLit(es)=>for(a,b)in es{ex(a,out);ex(b,out);},
        Expr::Send(o,_,es)=>{ex(o,out);for e in es{ex(e,out);}},
        _=>{},
    }}
    fn st(ss:&[Stmt],out:&mut Vec<(String,usize,String,Vec<bool>)>) {for s in ss {match s {
        Stmt::Local(_,_,e)|Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::Ret(_,Some(e))|Stmt::CallStmt(_,e)|Stmt::SendStmt(_,e)|Stmt::SelfSet(_,_,e)|Stmt::HDel(_,_,e)|Stmt::HDelAt(_,_,e)|Stmt::HFill(_,_,e)|Stmt::HSetCaseMatch(_,_,e)|Stmt::AIns(_,_,e)|Stmt::ADel(_,_,e)|Stmt::AAdd(_,_,e)|Stmt::ASize(_,_,e)=>ex(e,out),
        Stmt::Print(_,es,_)=>for e in es{ex(e,out);},
        Stmt::ArrSet(_,_,a,b)|Stmt::HSet(_,_,a,b)|Stmt::AAddSub(_,_,a,b)|Stmt::ASizeSub(_,_,a,b)|Stmt::SendSet(_,a,_,b)=>{ex(a,out);ex(b,out);},
        Stmt::ArrSet2(_,_,a,b,c)|Stmt::AAddSub2(_,_,a,b,c)|Stmt::ASizeSub2(_,_,a,b,c)=>for e in [a,b,c]{ex(e,out);},
        Stmt::ArrSet3(_,_,a,b,c,d)|Stmt::AAddSub3(_,_,a,b,c,d)|Stmt::ASizeSub3(_,_,a,b,c,d)=>for e in [a,b,c,d]{ex(e,out);},
        Stmt::ArrSet4(_,_,a,b,c,d,e)=>for e in [a,b,c,d,e]{ex(e,out);},
        Stmt::HCopy(_,_,_,a,b)=>for e in [a,b].into_iter().flatten(){ex(e,out);},
        Stmt::AFill(_,_,a,b,c)=>{ex(a,out);for e in [b,c].into_iter().flatten(){ex(e,out);}},
        Stmt::If(_,c,a,b)=>{ex(c,out);st(a,out);st(b,out);},
        Stmt::While(_,c,b)|Stmt::ForEach(_,_,c,b, _)=>{ex(c,out);st(b,out);},
        Stmt::ForEachMulti(_,_,cs,b, _)=>{for c in cs {ex(c,out);}st(b,out);},
        Stmt::For(_,_,a,b,c,ss)=>{ex(a,out);ex(b,out);ex(c,out);st(ss,out);},
        Stmt::Switch(_,c,arms,other)=>{ex(c,out);for(_,_,b)in arms{st(b,out);}if let Some((_,b))=other{st(b,out);}},
        _=>{},
    }}}
    let mut roots:HashMap<String,HashSet<String>>=HashMap::new();
    let mut edges=HashMap::new();
    for f in fs {
        roots.insert(f.name.clone(),f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s{Some(id.clone())}else{None}).collect());
        let mut es=Vec::new();st(&f.stmts,&mut es);edges.insert(f.name.clone(),es);
    }
    let mut positions:HashMap<String,HashSet<usize>>=HashMap::new();
    let mut variants=std::collections::BTreeSet::new();
    loop {
        let mut changed=false;
        for f in fs {for(id,i,src,mask)in &edges[&f.name] {
            if roots[&f.name].contains(src) {if let Some(dst)=fs.iter().find(|v|v.name==*id) {if let Some(p)=dst.params.get(*i) {
                changed|=roots.get_mut(id).unwrap().insert(p.clone());
                positions.entry(id.clone()).or_default().insert(*i);
                variants.insert((id.clone(),mask.clone()));
            }}}
        }}
        if !changed{break;}
    }
    let mut params=HashMap::new();
    for f in fs {
        params.insert(f.name.clone(),f.params.iter().enumerate().filter(|(i,_)|positions.get(&f.name).map_or(false,|is|is.contains(i))).map(|(_,p)|p.clone()).collect());
    }
    ROOT_PARAMS.with(|m|*m.borrow_mut()=params);
    ROOT_POSITION.with(|m|*m.borrow_mut()=positions);
    ROOT_VARIANTS.with(|m|*m.borrow_mut()=variants);
}

fn validate_persistent(f:&Func)->Result<(),String> {
    use std::collections::HashSet;
    let mut roots:HashSet<String>=f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s {if matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_)|Ty::RefDyn)){None}else{Some(id.clone())}}else{None}).collect();
    for p in &f.params {if root_param(&f.name,p){roots.insert(p.clone());}}
    fn ex(e:&Expr,roots:&HashSet<String>,whole:bool)->bool {match e {
        Expr::Var(v)=>!roots.contains(v)||whole,
        Expr::ByRef(v)|Expr::Inc(v,..)=>!roots.contains(v),
        Expr::Set(v,r)=>!roots.contains(v)&&ex(r,roots,false),
        Expr::Index(_,i)=>ex(i,roots,false),
        Expr::Call(id,args)=>args.iter().enumerate().all(|(i,e)|{
            if let Expr::ByRef(v)=e {if roots.contains(v)&&(root_position(id,i)||(is_builtin(id,"hb_threadonce")&&i==0)){return true;}}
            ex(e,roots,is_builtin(id,"valtype")||is_builtin(id,"len")||is_builtin(id,"hb_isarray"))
        }),
        Expr::Seq(es)|Expr::ArrLit(es)=>es.iter().all(|e|ex(e,roots,false)),
        // Hash literal keys/values follow the ArrLit rule: scalar-producing parts (root[i], len(root), call results) may be stored; a whole root cell, or an expression that merely mentions one, may not be (the literal copies tag/payload without retaining an array payload).
        Expr::HashLit(ps)=>ps.iter().all(|(k,v)|ex(k,roots,false)&&ex(v,roots,false)),
        Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b)=>ex(a,roots,false)&&ex(b,roots,false),
        Expr::LNot(a)=>ex(a,roots,false),
        _=>roots.iter().all(|r|!expr_mentions(e,r)),
    }}
    fn walk(ss:&[Stmt],roots:&HashSet<String>)->Result<(),String> {
        for st in ss {let ok=match st {
            Stmt::Assign(_,dst,Expr::Var(src)) if roots.contains(dst) && roots.contains(src)=>true,
            Stmt::Static(_,_,e)|Stmt::Local(_,_,e)|Stmt::Assign(_,_,e)|Stmt::Ret(_,Some(e))|Stmt::CallStmt(_,e)=>ex(e,roots,false),
            Stmt::Print(_,es,_)=>es.iter().all(|e|ex(e,roots,true)),
            Stmt::ArrSet(_,id,i,e) if roots.contains(id)=>ex(e,roots,false)&&ex(i,roots,false),
            Stmt::If(_,c,a,b)=>{walk(a,roots)?;walk(b,roots)?;ex(c,roots,false)},
            Stmt::While(_,c,b)=>{walk(b,roots)?;ex(c,roots,false)},
            Stmt::For(_,_,a,b,c,body)=>{walk(body,roots)?;ex(a,roots,false)&&ex(b,roots,false)&&ex(c,roots,false)},
            Stmt::Switch(_,c,arms,other)=>{for(_,_,b)in arms{walk(b,roots)?;}if let Some((_,b))=other{walk(b,roots)?;}ex(c,roots,false)},
            _=>roots.iter().all(|r|!stmt_mentions(st,r)),
        };if !ok {return Err(format!("line {}: persistent tagged STATIC cannot escape, alias, borrow, or use an effectful index in this increment",stmt_line(st)));}}
        Ok(())
    }
    walk(&f.stmts,&roots)
}

// Memory(n): oracle (harbour/core 694428e1, gtstd build) table, measured for
// n in -2..2100 plus edge types: non-numeric -> 0; numbers truncate toward
// zero; 0..4 and 101..104 = 9999; 1003 = 200; 1004 = 6400; 1005 = 10; else 0.
fn memory_builtin_source(src: &str) -> Option<String> {
    let mut called = false;
    for (idx, raw) in src.lines().enumerate() {
        let low = raw.to_ascii_lowercase();
        if !low.contains("memory") { continue; }
        // a definition line: [STATIC|INIT|EXIT] FUNCTION|PROCEDURE Memory
        let words: Vec<&str> = low.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')).filter(|w| !w.is_empty()).collect();
        // METHOD Memory(...) declares/defines a class member, not a call (S16b).
        if words.iter().take(2).any(|w| *w == "method") { continue; }
        let kw = words.iter().position(|w| *w == "function" || *w == "procedure");
        if let Some(k) = kw {
            if k <= 1 && words.get(k + 1) == Some(&"memory") { return None; }
        }
        let toks = match tokenizer::tokenize(raw, idx + 1) { Ok(t) => t, Err(_) => continue };
        for (i, t) in toks.iter().enumerate() {
            if let Tok::Ident(id) = t {
                // `o:Memory(` is a message send, not the function (S16b).
                if id.eq_ignore_ascii_case("memory") && matches!(toks.get(i + 1), Some(Tok::LParen))
                    && !(i > 0 && toks[i - 1] == Tok::Colon) { called = true; }
            }
        }
    }
    if !called { return None; }
    Some("\nFUNCTION Memory(n, a2, a3, a4, a5)\n   LOCAL m := 0\n   IF ValType(n) == \"N\"\n      m := Int(n)\n   ENDIF\n   IF m >= 0 .AND. m <= 4\n      RETURN 9999\n   ENDIF\n   IF m >= 101 .AND. m <= 104\n      RETURN 9999\n   ENDIF\n   IF m == 1003\n      RETURN 200\n   ENDIF\n   IF m == 1004\n      RETURN 6400\n   ENDIF\n   IF m == 1005\n      RETURN 10\n   ENDIF\nRETURN 0\n".to_string())
}

// BORROW-1: names a statement writes, for the read-only parameter test.
fn stmt_write_targets(s: &Stmt) -> Vec<&str> {
    match s {
        Stmt::Local(_, n, _) | Stmt::Static(_, n, _) | Stmt::Assign(_, n, _) | Stmt::MemvarSet(_, _, n, _) | Stmt::MemvarDecl(_, _, n)
        | Stmt::MemvarUse(_, n) | Stmt::HDel(_, n, _) | Stmt::HDelAt(_, n, _) | Stmt::HClear(_, n) | Stmt::HFill(_, n, _)
        | Stmt::HSet(_, n, _, _) | Stmt::HSetCaseMatch(_, n, _) | Stmt::ArrSet(_, n, _, _) | Stmt::ArrSet2(_, n, _, _, _)
        | Stmt::ArrSet3(_, n, _, _, _, _) | Stmt::ArrSet4(_, n, _, _, _, _, _) | Stmt::AIns(_, n, _) | Stmt::ADel(_, n, _)
        | Stmt::AFill(_, n, _, _, _) | Stmt::AAdd(_, n, _) | Stmt::AAddSub(_, n, _, _) | Stmt::ASizeSub(_, n, _, _)
        | Stmt::AAddSub2(_, n, _, _, _) | Stmt::ASizeSub2(_, n, _, _, _) | Stmt::AAddSub3(_, n, _, _, _, _)
        | Stmt::ASizeSub3(_, n, _, _, _, _) | Stmt::ASize(_, n, _) | Stmt::For(_, n, _, _, _, _) | Stmt::ForEach(_, n, _, _, _)
        | Stmt::CatchBind(_, n) => vec![n.as_str()],
        Stmt::HMerge(_, a, b) | Stmt::HCopy(_, a, b, _, _) => vec![a.as_str(), b.as_str()],
        Stmt::ForEachMulti(_, vs, _, _, _) => vs.iter().map(|v| v.as_str()).collect(),
        _ => Vec::new(),
    }
}

// BORROW-1 (second compile attempt only): a user-function call argument that
// is a bare local variable becomes `@var` when the callee never writes,
// returns-by-move, captures or re-borrows that parameter. The owner keeps and
// frees the value exactly as with a hand-written `@var`; because the callee
// only reads, by-value (Harbour) and borrow cannot be told apart. Arguments
// of a call whose other arguments mention the same variable stay as they are.
fn borrow_readonly_args(funcs: &mut Vec<Func>) {
    let mut ro: std::collections::HashMap<String, Vec<bool>> = std::collections::HashMap::new();
    let mut dup: std::collections::HashSet<String> = std::collections::HashSet::new();
    for f in funcs.iter() {
        let key = f.name.to_ascii_lowercase();
        if f.init || ro.contains_key(&key) { dup.insert(key.clone()); }
        let mut flags = Vec::new();
        for p in &f.params {
            let bad = std::cell::Cell::new(false);
            visit_stmts_ref(&f.stmts, &mut |st| { if stmt_write_targets(st).iter().any(|n| n.eq_ignore_ascii_case(p)) { bad.set(true); } }, &mut |e| {
                match e {
                    Expr::ByRef(n) | Expr::RefEval(n) | Expr::Inc(n, _, _) if n.eq_ignore_ascii_case(p) => bad.set(true),
                    Expr::BlockLit(..) | Expr::Send(..) | Expr::FuncRef(_) => { if expr_mentions(e, p) { bad.set(true); } }
                    _ => {}
                }
            });
            flags.push(!bad.get());
        }
        ro.insert(key, flags);
    }
    for d in &dup { ro.remove(d); }
    for f in funcs.iter_mut() {
        if f.init { continue; }
        let mut decl: std::collections::HashSet<String> = f.params.iter().map(|p| p.to_ascii_lowercase()).collect();
        let mut stat: std::collections::HashSet<String> = std::collections::HashSet::new();
        let mut blocks: Vec<Expr> = Vec::new();
        let mut forv: std::collections::HashSet<String> = std::collections::HashSet::new();
        visit_stmts_ref(&f.stmts, &mut |st| {
            match st {
                Stmt::For(_, n, ..) => { forv.insert(n.to_ascii_lowercase()); }
                Stmt::Local(_, n, _) => { decl.insert(n.to_ascii_lowercase()); }
                Stmt::Static(_, n, _) | Stmt::MemvarSet(_, _, n, _) | Stmt::MemvarDecl(_, _, n) | Stmt::MemvarUse(_, n) => { stat.insert(n.to_ascii_lowercase()); }
                _ => {}
            }
        }, &mut |e| { if let Expr::BlockLit(..) = e { blocks.push(e.clone()); } });
        visit_stmts_mut(&mut f.stmts, &mut |e, _| {
            if let Expr::Call(id, args) = e {
                if let Some(flags) = ro.get(&id.to_ascii_lowercase()) {
                    let snapshot = args.clone();
                    for (i, a) in args.iter_mut().enumerate() {
                        if let Expr::Var(v) = a {
                            let lv = v.to_ascii_lowercase();
                            if i < flags.len() && flags[i] && decl.contains(&lv) && !stat.contains(&lv) && !forv.contains(&lv)
                                && !blocks.iter().any(|b| expr_mentions(b, v))
                                && snapshot.iter().enumerate().all(|(j, o)| j == i || matches!(o, Expr::Str(_) | Expr::Int(_)) || !expr_mentions(o, v)) {
                                *a = Expr::ByRef(v.clone());
                            }
                        }
                    }
                }
            }
        });
    }
}

fn main() {
    let a: Vec<String> = env::args().collect();
    let stem = a.get(0).map(|s| std::path::Path::new(s).file_stem().map(|x| x.to_string_lossy().to_ascii_lowercase()).unwrap_or_default()).unwrap_or_default();
    let direct = env::var("HBC_BORROW_RETRY").is_ok() || stem == "hbmk2" || a.get(1).map(|s| s.as_str()) == Some("--hbmk2");
    if direct { real_main(); return; }
    // BORROW-1: attempt 1 is the unchanged compiler in a child process. Only a
    // failure whose message is moved gets exactly ONE second
    // attempt with the read-only argument borrow; if that fails too, the error
    // of attempt 1 is what the user sees.
    use std::io::Write;
    let exe = match env::current_exe() { Ok(e) => e, Err(_) => { real_main(); return; } };
    let run = |mark: &str| std::process::Command::new(&exe).args(&a[1..]).env("HBC_BORROW_RETRY", mark)
        .stdin(std::process::Stdio::inherit()).stdout(std::process::Stdio::inherit()).stderr(std::process::Stdio::piped()).output();
    let first = match run("") { Ok(o) => o, Err(_) => { real_main(); return; } };
    let mut out = first;
    if !out.status.success() && String::from_utf8_lossy(&out.stderr).contains("moved") {
        if let Ok(second) = run("*") { if second.status.success() { out = second; } }
    }
    let _ = std::io::stderr().write_all(&out.stderr);
    process::exit(out.status.code().unwrap_or(1));
}

fn real_main() {
    let mut args: Vec<String> = env::args().collect();
    let force_hbc = args.get(1).map(|s| s.as_str()) == Some("--hbc-compile");
    if force_hbc { args.remove(1); }
    if !force_hbc {
        let stem = std::path::Path::new(&args[0]).file_stem().map(|s| s.to_string_lossy().to_ascii_lowercase()).unwrap_or_default();
        if stem == "hbmk2" { process::exit(hbmk2::run(&args[1..])); }
        if args.get(1).map(|s| s.as_str()) == Some("--hbmk2") { process::exit(hbmk2::run(&args[2..])); }
    }
    let mut pos: Vec<&String> = Vec::new();
    let mut target = if cfg!(windows) { Target::Windows } else { Target::Linux };
    let mut macho = cfg!(target_os = "macos");
    let mut macho_arm64 = cfg!(all(target_os = "macos", target_arch = "aarch64"));
    // Mach-O ARM64 EXTERNAL: install name of the extension dylib (C extension + hbhbr.c)
    let mut ext_dylib: Option<String> = None;
    let mut incdirs: Vec<String> = Vec::new();
    let mut with_files: Vec<String> = Vec::new();
    let mut cli_defines: Vec<String> = Vec::new();
    let mut instrument = false;
    let mut llvm = false;
    let mut no_escape = false;
    let mut no_arena = false;
    let mut no_prune = false;
    let mut no_peephole = false;
    let mut no_loopreg = false;
    let mut no_vas = false;
    let mut hash_case_mode = false;
    let mut external_as = false;
    let mut llvm_trace = true;
    let mut harbour_dir: Option<String> = None;
    let mut harbour_dll = false;
    let mut ai = 1;
    while ai < args.len() {
        let a = &args[ai];
        match a.as_str() {
            "--target=linux" => { target = Target::Linux; macho = false; macho_arm64 = false; },
            "--target=windows" => { target = Target::Windows; macho = false; macho_arm64 = false; },
            "--target=macho" => { target = Target::Linux; macho = true; macho_arm64 = false; },
            "--target=macho-arm64" => { target = Target::Linux; macho = true; macho_arm64 = true; },
            "--external-as" => external_as = true,
            "--harbour-rdd" => HB_RDD.with(|v| v.set(true)),
            "--harbour-dll" => harbour_dll = true,
            _ if a.starts_with("--harbour-dir=") => harbour_dir = Some(a["--harbour-dir=".len()..].to_string()),
            _ if a.starts_with("--ext-dylib=") => ext_dylib = Some(a["--ext-dylib=".len()..].to_string()),
            "--hash-logical-case" => hash_case_mode = true,
            "--instrument" => instrument = true,
            "--no-escape-analysis" => no_escape = true,
            "--no-arena" => no_arena = true,
            "--no-prune" => no_prune = true,
            "--no-peephole" => no_peephole = true,
            "--no-loopreg" => no_loopreg = true,
            "--no-vas-arrays" => no_vas = true,
            "--experimental-llvm" => llvm = true,
            "--experimental-llvm-no-trace" => {llvm = true; llvm_trace = false;},
            "-D" | "-d" => { ai += 1; match args.get(ai) {Some(v)=>cli_defines.push(v.clone()),None=>{eprintln!("error: -D needs a definition");process::exit(2);}} }
            _ if a.starts_with("-D") || a.starts_with("-d") => cli_defines.push(a[2..].to_string()),
            "-I" => { ai += 1; incdirs.push(args.get(ai).expect("-I needs a directory").clone()); }
            _ if a.starts_with("-I") => incdirs.push(a[2..].to_string()),
            _ if a.starts_with("--with=") => with_files.push(a["--with=".len()..].to_string()),
            "--version" => { println!("hbc {}", HBC_VERSION); process::exit(0); }
            _ if a.starts_with("--") => { eprintln!("usage: hbc <input.prg> [output] [--target=linux|windows|macho|macho-arm64] [-I dir]...
  target defaults to the compiler host (Linux: ELF, Windows: PE32+, macOS: Mach-O for the host CPU)
  --target overrides it; macho-arm64 emits a native Apple Silicon executable
  omitted output uses the input stem in the current directory (.exe on Windows target), preserving case
  output ending in .s writes assembly; any other name writes the selected target executable directly
  -Dname[=value] or -D name[=value] defines an object-like macro before preprocessing; repeated names use the last value
  --hash-logical-case is obsolete and has no effect (the logical hash flag contract is the default)
  --with=unit.prg compiles and links an extra source unit with the input (repeatable; calls resolve across unit boundaries, hbmk2 several .prg style)
  flag --external-as keeps the external as/ld path; --instrument, --no-arena, --no-prune, --no-peephole, --no-loopreg, --no-escape-analysis, --experimental-llvm[-no-trace]
  --harbour-rdd links Harbour 3.2's own VM + RDD for DBF access (Windows; needs MinGW gcc and --harbour-dir=<install> or HB_DIR; --harbour-dll links harbour-32-x64.dll)"); process::exit(2); }
            _ => pos.push(a),
        }
        ai += 1;
    }
    if pos.is_empty() || pos.len() > 2 {
        eprintln!("usage: hbc <input.prg> [output] [--target=linux|windows|macho|macho-arm64] [-I dir]...
  target defaults to the compiler host (Linux: ELF, Windows: PE32+, macOS: Mach-O for the host CPU)
  --target overrides it; macho-arm64 emits a native Apple Silicon executable
  omitted output uses the input stem in the current directory (.exe on Windows target), preserving case
  output ending in .s writes assembly; any other name writes the selected target executable directly
  -Dname[=value] or -D name[=value] defines an object-like macro before preprocessing; repeated names use the last value
  --hash-logical-case is obsolete and has no effect (the logical hash flag contract is the default)
  --with=unit.prg compiles and links an extra source unit with the input (repeatable; calls resolve across unit boundaries, hbmk2 several .prg style)
  flag --external-as keeps the external as/ld path; --instrument, --no-arena, --no-prune, --no-peephole, --no-loopreg, --no-escape-analysis, --experimental-llvm[-no-trace]
  --harbour-rdd links Harbour 3.2's own VM + RDD for DBF access (Windows; needs MinGW gcc and --harbour-dir=<install> or HB_DIR; --harbour-dll links harbour-32-x64.dll)");
        process::exit(2);
    }
    // Keep argv strings unchanged. The optional derived output owns storage
    // separate from args, so references in pos remain valid through emission.
    let explicit_output = pos.len() == 2;
    let default_output: String;
    if !explicit_output {
        let input = std::path::Path::new(pos[0]);
        let stem = input.file_stem().and_then(|v| v.to_str()).filter(|v| !v.is_empty())
            .unwrap_or_else(|| { eprintln!("error: cannot derive output name from input"); process::exit(2); });
        default_output = if matches!(target, Target::Windows) { format!("{}.exe", stem) } else { stem.to_string() };
        // Do not truncate an extensionless source in the current directory.
        if std::path::Path::new(&default_output).canonicalize().ok().zip(input.canonicalize().ok()).map_or(false, |(a,b)| a==b) {
            eprintln!("error: derived output would replace the input; provide an explicit output filename");
            process::exit(2);
        }
        pos.push(&default_output);
    }
    if macho_arm64 && (llvm || external_as) { eprintln!("error: Mach-O ARM64 requires the internal native backend"); process::exit(1); }
    if macho && (llvm || external_as) { eprintln!("error: Mach-O Intel currently requires the internal native backend; LLVM and --external-as are not ported"); process::exit(1); }
    MACHO_MODE.with(|v| v.set(macho));
    MACHO_ARM64.with(|v| v.set(macho_arm64));
    CURDIR_LINUX_NATIVE.with(|v| v.set(!macho && !llvm && matches!(target, Target::Linux)));
    EXIT_LLVM_MODE.with(|v|v.set(llvm));
    LLVM_STRING_COPY.with(|v| v.set(llvm && matches!(target, Target::Linux)
        && cfg!(all(target_os="linux", target_arch="x86_64"))));
    ORDINARY_NATIVE.with(|v| v.set(!macho && !llvm));
    DYN_SEND_LINUX.with(|v| v.set(!macho && !macho_arm64 && !llvm && matches!(target, Target::Linux)));
    DIRMAKE_WIN.with(|v| v.set(!macho && !llvm && matches!(target, Target::Windows)));
    INKEY_WIN.with(|v| v.set(!macho && !llvm && matches!(target, Target::Windows)));
    DBF_NATIVE.with(|v| v.set(!llvm));
    DBF_WINDOWS.with(|v| v.set(matches!(target, Target::Windows)));
    if llvm && instrument { eprintln!("error: LLVM scalar: --instrument is not supported; registry checks must not be silently omitted"); process::exit(1); }
    if hb_rdd() && (!matches!(target, Target::Windows) || llvm || macho || external_as) {
        eprintln!("error: --harbour-rdd supports only --target=windows with the ordinary native backend (no LLVM, Mach-O or --external-as)");
        process::exit(1);
    }
    if !hb_rdd() && (harbour_dir.is_some() || harbour_dll) { eprintln!("error: --harbour-dir/--harbour-dll require --harbour-rdd"); process::exit(1); }
    // Preprocessing runs automatically on every compile. Errors cite the
    // line in the ORIGINAL file for the main input; lines injected by an
    // #include report against that include file.
    let mut pre = pp::Pp::new(incdirs.clone(), matches!(target, Target::Windows));
    for definition in &cli_defines {
        if let Err(m)=pre.define_cli(definition){eprintln!("error: {}",m);process::exit(2);}
    }
    let mut src = String::new();
    if let Err(m) = pp::process(pos[0], &mut pre, &mut src, 0) {
        eprintln!("error: {}", m);
        process::exit(1);
    }
    // Unit 0 is the main input. Boundaries are emitted-line ranges (the
    // lexer numbers lines 1-based over this same text), so every line a
    // unit's own preprocessing emitted - included or macro-expanded
    // lines included - lands in that unit's range.
    let mut unit_boundaries: Vec<(usize, usize)> = vec![(1, src.lines().count())];
    // --with=FILE units (hbmk2 several .prg inputs, one binary): each unit
    // is preprocessed on its OWN preprocessor - Harbour compiles each file
    // separately, so a #define never leaks across units; only the CLI -D
    // definitions and -I paths are shared. The combined source parses as
    // one program, so a call in one unit resolves against a function
    // defined in another (the hbnf inter-unit wall: month/qtr/week/dayofyr
    // and the acct* pieces). Diagnostic origins keep the unit's own path.
    for wf in &with_files {
        let mut wpre = pp::Pp::new(incdirs.clone(), matches!(target, Target::Windows));
        for definition in &cli_defines {
            if let Err(m) = wpre.define_cli(definition) { eprintln!("error: {}", m); process::exit(2); }
        }
        let unit_start = src.lines().count() + 1;
        if let Err(m) = pp::process(wf, &mut wpre, &mut src, 0) {
            eprintln!("error: {}", m);
            process::exit(1);
        }
        unit_boundaries.push((unit_start, src.lines().count()));
        if wpre.has_bare_text { pre.has_bare_text = true; }
        pre.origins.extend(wpre.origins);
        pre.end_lines.extend(wpre.end_lines);
    }

    if llvm && pre.has_bare_text {
        eprintln!("error: LLVM scalar: bare TEXT literal streams require exact terminal presentation outside this increment");
        process::exit(1);
    }

    // S16: Memory(n) is the pinned build's constant table (oracle probes m1/m2).
    // Appended as an ordinary user FUNCTION only when the program calls
    // Memory( and does not define its own, so every other program is unchanged.
    if let Some(extra) = memory_builtin_source(&src) { src.push_str(&extra); }
    { let extra = prelude::source(&src); if !extra.is_empty() { src.push_str(&extra); } }
    set_unit_boundaries(unit_boundaries);
    TRACE_ORIGINS.with(|m| *m.borrow_mut() = pre.origins.clone());
    PROC_LINES.with(|m| *m.borrow_mut() = pre.end_lines.clone());
    AIDX_USED.with(|c| c.set(false));
    // The helper name must not collide with a user symbol: pick the first
    // `__hbc_aidx[_N]` that does not occur anywhere in the source text.
    let aidx_name = {
        let low = src.to_ascii_lowercase();
        let mut nm = String::from("__hbc_aidx");
        let mut k = 0u32;
        while low.contains(&nm) { k += 1; nm = format!("__hbc_aidx_{}", k); }
        nm
    };
    AIDX_NAME.with(|c| *c.borrow_mut() = aidx_name.clone());
    let mut prog = match parse_units(&src, with_files.is_empty()) {
        Ok(p) => p,
        Err(msg) => { eprintln!("error: {}", msg); process::exit(1); }
    };
    if AIDX_USED.with(|c| c.get()) {
        src.push_str(&format!("\nFUNCTION {}(a, i)\nRETURN a[i]\n", aidx_name));
        AIDX_USED.with(|c| c.set(false));
        prog = match parse_units(&src, with_files.is_empty()) {
            Ok(p) => p,
            Err(msg) => { eprintln!("error: {}", msg); process::exit(1); }
        };
    }
    {
        // TSTATIC-1 guard: per-thread copies only matter once a second thread
        // exists. A program that both declares THREAD STATIC and starts a
        // thread keeps the pinned rejection; the single-threaded program
        // above measured equal to the oracle.
        let ts_lines = THREADSTATIC_LINES.with(|l| l.borrow().clone());
        if !ts_lines.is_empty() {
            let starts_thread = std::cell::Cell::new(false);
            for f in &prog.funcs {
                visit_stmts_ref(&f.stmts, &mut |st| {
                    if let Stmt::CallStmt(_, Expr::Call(id, _)) = st { if is_builtin(id, "hb_threadstart") { starts_thread.set(true); } }
                }, &mut |e| { if let Expr::Call(id, _) = e { if is_builtin(id, "hb_threadstart") { starts_thread.set(true); } } });
            }
            let starts_thread = starts_thread.get();
            if starts_thread {
                eprintln!("error: line {}: THREAD STATIC in a program that starts a thread is not in this increment: Harbour gives every thread its own copy of the variable and this compiler has no per-thread statics", ts_lines[0]);
                process::exit(1);
            }
        }
    }
    if !with_files.is_empty() {
        // Two units defining the same function would silently shadow (the
        // call lookup takes the first table entry) where Harbour's linker
        // fails on the duplicate symbol. Multi-file only: the single-file
        // path keeps its established semantics byte for byte.
        let mut seen: std::collections::HashSet<String> = std::collections::HashSet::new();
        for f in &prog.funcs {
            if !seen.insert(f.name.to_ascii_lowercase()) {
                eprintln!("error: function `{}` is defined in more than one input unit (Harbour link-time duplicate symbol)", f.name);
                process::exit(1);
            }
        }
    }
    let (mut funcs, externs, prog_has_externs, generated_hex_allowed) = real_main_prepare::real_main_prepare(prog, macho, macho_arm64, llvm, target, hash_case_mode);

    // `@x` prescan (hk216 family), syntactic over the whole program: which
    // parameter positions each function receives by reference (call sites
    // come AFTER the callee under definition-before-use, so this must be
    // collected before the per-function check loop), which local names each
    // function passes by reference (they need owned-capable slots), and the
    // exact set of (callee, mask) variants codegen must emit.
    fn scan_byref_expr(e: &Expr, cur: &str, params: &mut std::collections::HashMap<String, Vec<usize>>, names: &mut std::collections::HashMap<String, std::collections::HashSet<String>>, variants: &mut std::collections::BTreeSet<(String, Vec<bool>)>) {
        if let Expr::Call(id, args) = e {
            let mask: Vec<bool> = args.iter().map(|a| matches!(a, Expr::ByRef(_))).collect();
            if mask.iter().any(|b| *b) && !id.starts_with("hb_") && !is_builtin(id, "len") && !is_builtin(id, "eval") {
                let pos: Vec<usize> = (0..args.len()).filter(|i| mask[*i]).collect();
                params.entry(id.clone()).or_default().extend(pos);
                for (i, a) in args.iter().enumerate() {
                    if mask[i] {
                        if let Expr::ByRef(vn) = a { names.entry(cur.to_string()).or_default().insert(vn.clone()); }
                    }
                }
                variants.insert((id.clone(), mask));
            }
        }
        match e {
            Expr::Seq(es) => { for x in es { scan_byref_expr(x, cur, params, names, variants); } }
            Expr::Set(_, r) => scan_byref_expr(r, cur, params, names, variants),
            Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { scan_byref_expr(a, cur, params, names, variants); scan_byref_expr(b, cur, params, names, variants); }
            Expr::LNot(a) => scan_byref_expr(a, cur, params, names, variants),
            Expr::Call(_, args) => { for a in args { if !matches!(a, Expr::ByRef(_)) { scan_byref_expr(a, cur, params, names, variants); } } }
            Expr::Index(_, a) => scan_byref_expr(a, cur, params, names, variants),
            Expr::Index2(_, a, b) => { scan_byref_expr(a, cur, params, names, variants); scan_byref_expr(b, cur, params, names, variants); }
            Expr::Index3(_, a, b, c) => { scan_byref_expr(a, cur, params, names, variants); scan_byref_expr(b, cur, params, names, variants); scan_byref_expr(c, cur, params, names, variants); }
            Expr::Index4(_, a, b, c, d) => { scan_byref_expr(a, cur, params, names, variants); scan_byref_expr(b, cur, params, names, variants); scan_byref_expr(c, cur, params, names, variants); scan_byref_expr(d, cur, params, names, variants); }
            Expr::ArrLit(es) => { for x in es { scan_byref_expr(x, cur, params, names, variants); } }
            Expr::HashLit(ps) => { for (k, v) in ps { scan_byref_expr(k, cur, params, names, variants); scan_byref_expr(v, cur, params, names, variants); } }
            Expr::BlockLit(_, _, body) => { for x in body { scan_byref_expr(x, cur, params, names, variants); } }
            Expr::Send(o, _, args) => { scan_byref_expr(o, cur, params, names, variants); for a in args { scan_byref_expr(a, cur, params, names, variants); } }
            _ => {}
        }
    }
    fn scan_byref_stmts(stmts: &[Stmt], cur: &str, params: &mut std::collections::HashMap<String, Vec<usize>>, names: &mut std::collections::HashMap<String, std::collections::HashSet<String>>, variants: &mut std::collections::BTreeSet<(String, Vec<bool>)>) {
        for st in stmts {
            match st {
                Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::Ret(_, Some(e)) | Stmt::CallStmt(_, e) => scan_byref_expr(e, cur, params, names, variants),
                Stmt::Print(_, es, _) => { for e in es { scan_byref_expr(e, cur, params, names, variants); } }
                Stmt::If(_, c, t, el) => { scan_byref_expr(c, cur, params, names, variants); scan_byref_stmts(t, cur, params, names, variants); scan_byref_stmts(el, cur, params, names, variants); }
                Stmt::While(_, c, b) => { scan_byref_expr(c, cur, params, names, variants); scan_byref_stmts(b, cur, params, names, variants); }
                Stmt::For(_, _, a, b, c, body) => { scan_byref_expr(c,cur,params,names,variants); scan_byref_expr(a, cur, params, names, variants); scan_byref_expr(b, cur, params, names, variants); scan_byref_stmts(body, cur, params, names, variants); }
                Stmt::ForEach(_, _, c, body, _) => { scan_byref_expr(c, cur, params, names, variants); scan_byref_stmts(body, cur, params, names, variants); }
                Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { scan_byref_expr(c, cur, params, names, variants); } scan_byref_stmts(body, cur, params, names, variants); }
                Stmt::Switch(_, sel, arms, otherwise) => { scan_byref_expr(sel, cur, params, names, variants); for (_, _, b) in arms { scan_byref_stmts(b, cur, params, names, variants); } if let Some((_, ob)) = otherwise { scan_byref_stmts(ob, cur, params, names, variants); } }
                _ => {}
            }
        }
    }
    let mut byref_params: std::collections::HashMap<String, Vec<usize>> = std::collections::HashMap::new();
    let mut byref_locals: std::collections::HashMap<String, std::collections::HashSet<String>> = std::collections::HashMap::new();
    let mut byref_variants: std::collections::BTreeSet<(String, Vec<bool>)> = std::collections::BTreeSet::new();
    for f in &funcs {
        scan_byref_stmts(&f.stmts, &f.name, &mut byref_params, &mut byref_locals, &mut byref_variants);
    }
    // Object FOR EACH (S12a; own probes fe1-fe5): Harbour's enumeration
    // protocol passes the loop variable BY REFERENCE to __enumStart and
    // __enumSkip (`o:__enumStart(@x, lDescend)`), so the first declared
    // parameter of those methods (call-site index 1, after Self) is
    // by-ref even when no user call site spells `@`.
    for f in &funcs {
        if enum_protocol_method(&f.name) && f.params.len() >= 2 {
            byref_params.entry(f.name.clone()).or_default().push(1);
            let mut mask = vec![false; f.params.len()];
            mask[1] = true;
            byref_variants.insert((f.name.clone(), mask));
        }
    }
    BYREF_PARAMS.with(|m|*m.borrow_mut()=byref_params.clone());
    for f in &funcs {for (i,p) in f.params.iter().enumerate() {
        if retyped_val_param(f,p) && byref_param(&f.name,i) {eprintln!("error: retyped VAL parameters cannot be passed by reference in this increment");process::exit(1);}
    }}

    let (sigs, has_main) = real_main_pass1::real_main_pass1(&mut funcs, llvm, &byref_params, &byref_locals);
    if let Err(m) = fd1_final_check() { eprintln!("error: {}", m); process::exit(1); }
    if funcs.iter().any(|f|f.stmts.iter().any(|st|matches!(st,Stmt::Static(_,_,Expr::Float(..)|Expr::FloatV(..))))) && (THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || (STR_DYN.with(|v|v.get()) || STR_PRELUDE.with(|v|v.get()))) {eprintln!("error: module STATIC float lifecycle guard excludes threads/macros");process::exit(1);}
    if ERRORLEVEL_USED.with(|v|v.get()) && (THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || (STR_DYN.with(|v|v.get()) || STR_PRELUDE.with(|v|v.get()))) {eprintln!("error: ErrorLevel lifecycle guard excludes threads and macros");process::exit(1);}
    EXIT_QUIT_ROUTE.with(|v|v.set(funcs.iter().any(|f|f.init || f.name.ends_with("$exit")) && QUIT_USED.with(|q|q.get())));
    if EXIT_QUIT_ROUTE.with(|v|v.get()) && (THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || (STR_DYN.with(|v|v.get()) || STR_PRELUDE.with(|v|v.get()))) {
        eprintln!("error: startup QUIT lifecycle guard requires ordinary Linux without threads/macros");process::exit(1);
    }
    if funcs.iter().any(|f|f.name.ends_with("$exit")) {
        if THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {
            eprintln!("error: EXIT hook lifecycle guard excludes threads and macros in this increment");process::exit(1);
        }
        let mut exceptional=false;
        for f in &funcs {visit_stmts_ref(&f.stmts,&mut |st| {if matches!(st,Stmt::Break(..)|Stmt::Try(..)){exceptional=true;}},&mut |_|{});}
        if exceptional {
            eprintln!("error: EXIT hook error guard excludes BREAK/TRY until exceptional teardown is integrated");process::exit(1);
        }
    }
    if VARIADIC_HEADERS.with(|v|!v.borrow().is_empty()) && (THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || (STR_DYN.with(|v|v.get()) || STR_PRELUDE.with(|v|v.get()))) {
        eprintln!("error: variadic header lifecycle guard excludes threads and macros in this increment");process::exit(1);
    }
    // Thread use is discovered during inference, after parser guards.
    // Reject before code generation: INIT persistent storage has no measured
    // thread/TLS lifetime contract in this increment.
    if THREADS.with(|v|v.get()) && funcs.iter().any(|f|f.init && f.stmts.iter().any(|st|matches!(st,Stmt::Static(..)))) {
        eprintln!("error: INIT STATIC thread guard: persistent hook storage is measured only without threads");
        process::exit(1);
    }
    // Borrowed-parameter escape post-pass (see borrow_stmts_ok).
    for f in &funcs {
        if let Some(s) = sigs.iter().find(|s| s.name == f.name) {
            for (i, p) in f.params.iter().enumerate() {
                if s.borrowed.get(i).copied().unwrap_or(false) {
                    if let Some(m) = borrow_stmts_ok(&f.stmts, p) {
                        eprintln!("error: line {}: parameter `{}` of `{}` is borrowed from its caller; it can be read, written and grown in place, but not returned, reassigned, iterated or passed on", m, p, f.name);
                        process::exit(1);
                    }
                }
            }
        }
    }
    if !has_main {
        eprintln!("error: no main function");
        process::exit(1);
    }
    {
        let mut names: Vec<&str> = funcs.iter().map(|f| f.name.as_str()).collect();
        names.sort();
        for w in names.windows(2) {
            if w[0] == w[1] {
                eprintln!("error: duplicate function `{}`", w[0]);
                process::exit(1);
            }
        }
    }

    // Existing enumeration APIs have a string-only result ABI. The case
    // mutation API also has an older numeric-flag contract, not Harbour
    // logical flags. Until their own increments, reject either combination
    // with new integer keys before any emission. Never expose encoded bytes.
    if HASH_I64_LITERAL.with(|v|v.get()) {
        let mut enumeration=false;let mut case_mutation=false;let mut hkeys_calls=0usize;let mut hkeys_stores=0usize;
        for f in &funcs { visit_stmts_ref(&f.stmts,&mut |s| {if matches!(s,Stmt::HSetCaseMatch(..)) {case_mutation=true;} if matches!(s,Stmt::Assign(_,_,Expr::Call(id,_))|Stmt::Local(_,_,Expr::Call(id,_)) if is_builtin(id,"hb_hkeys")) {hkeys_stores+=1;}},&mut |e| {
            if matches!(e,Expr::Call(id,_) if is_builtin(id,"hb_hkeys")) { hkeys_calls+=1; }
            if matches!(e,Expr::Call(id,_) if is_builtin(id,"hb_hkeyat")) { enumeration=true; }
            if matches!(e,Expr::Send(_,method,_) if method.eq_ignore_ascii_case("__enumkey")){enumeration=true;}
        }); }
        if case_mutation { eprintln!("error: Limit: literal integer hash keys cannot be combined with hb_HSetCaseMatch in this increment");process::exit(1); }
        // HKEYS2: hb_HKeys is admitted only as the whole right side of a store
        // (the typed Dyn-cell slot); any other use keeps the string-only limit.
        if hkeys_calls!=hkeys_stores { enumeration=true; }
        if enumeration { eprintln!("error: Limit: literal integer hash keys cannot be combined with hb_HKeys/hb_HKeyAt in this increment (their result ABI is string-only)");process::exit(1); }
    }

    if generated_hex_allowed {
        real_main_prepare::lower_typed_hex_adapter(&mut funcs, &sigs);
    }

    // I1 supplies conservative proof to the I2 arena eligibility consumer.
    if !no_escape {
        let reports = escape_analysis(&funcs, &sigs, &byref_params, &byref_locals);
        if std::env::var("HBC_ESCAPE_DUMP").is_ok() { for r in &reports { r.dump(); } }
        let arena = arena_eligibility(&funcs, &sigs, &reports, std::env::var("HBC_ARENA_DUMP").is_ok());
        ARENA_MAP.with(|m| *m.borrow_mut() = arena);
    }

    // I3 is independent of I1 opt-outs. This recheck collects branch-local
    // types before check_stmts discards their scoped environments.
    vas::classify(&funcs, &sigs, &byref_params, &byref_locals,
        !no_vas && !llvm && !macho && !optional_empty::any_mutable(), prog_has_externs);

    let procmeta = proc_metadata_needed(&funcs, !externs.is_empty());
    PROC_METADATA_LINES.with(|v|v.set(procmeta));
    if std::env::var("HBC_META_DUMP").is_ok() { eprintln!("PROC metadata-lines={}", procmeta); }

    real_main_emit::real_main_emit(&pos, target, macho, macho_arm64, &ext_dylib, instrument, llvm, no_arena, no_prune, no_peephole, no_loopreg, external_as, llvm_trace, &harbour_dir, harbour_dll, explicit_output, &funcs, sigs, &externs);
}





















#[cfg(test)] mod dbf_tag_accessor_tests {
    use super::*;
    #[test] fn standalone_operands_not_address_registers() {
        for (original, low) in [
            ("cmp $12, %rax", "cmpb $12, %al"),
            ("cmp %rcx, %rax", "cmpb %cl, %al"),
            ("test %r10, %r10", "testb %r10b, %r10b"),
            ("cmpq $8, -16(%rbp)", "cmpb $8, -16(%rbp)"),
            ("cmpq $4, (%r11,%r10)", "cmpb $4, (%r11,%r10)"),
        ] {
            let wrapped = format!("@HBC_TAG_KIND@{}@HBC_TAG_END@",original);
            assert_eq!(finalize_tag_kind_accessors(wrapped.clone(),false),original);
            assert_eq!(finalize_tag_kind_accessors(wrapped,true),low);
        }
    }
}

#[cfg(test)]
mod cpp_directive_comment_tests {
    use super::*;
    // The macOS feasibility job assembles the LLVM runtime sidecar
    // (program.ll.runtime.s = emit_asm output) with clang, which runs the
    // C preprocessor on .s files: a standalone comment whose first word is
    // a cpp directive keyword (#error, #line, #pragma, ...) aborts the
    // assemble. Run 44035714366 hit five such comments. Scan the emitted
    // runtime for both native targets so no comment can reintroduce one.
    #[test]
    fn runtime_asm_has_no_cpp_directive_comments() {
        const DIRECTIVES: [&str; 15] = ["error","warning","line","pragma","include",
            "define","undef","if","ifdef","ifndef","elif","else","endif","ident","import"];
        for target in [Target::Linux, Target::Windows] {
            let s = emit_asm(&[], &[], &[], target, false);
            for (i, l) in s.lines().enumerate() {
                let t = l.trim_start();
                if let Some(rest) = t.strip_prefix('#') {
                    let word: String = rest.trim_start().chars()
                        .take_while(|c| c.is_ascii_alphabetic()).collect();
                    assert!(!DIRECTIVES.contains(&word.as_str()),
                        "line {}: comment starts with cpp directive {:?}: {}", i + 1, word, t);
                }
            }
        }
    }
}

#[cfg(test)]
mod nullable_method_string_tests {
    use super::*;
    #[test]
    fn accepts_only_measured_nothrow_string_argument_shapes() {
        let nested = Expr::Call("left".into(), vec![
            Expr::Call("upper".into(), vec![Expr::Str("abc".into())]),
            Expr::Int("2".into()),
        ]);
        assert!(nil_method_arg_nothrow(&nested,&[]));
        assert!(nil_method_arg_nothrow(&Expr::Call("space".into(), vec![
            Expr::Bin('*', Box::new(Expr::Int("2".into())), Box::new(Expr::Int("3".into())))
        ]),&[]));
        let env = vec![Local{name:"s".into(),ty:Ty::StrOwn,moved:false,ro:false,byref:false,kd:false}];
        assert!(nil_method_arg_nothrow(&Expr::Call("lower".into(), vec![Expr::Var("s".into())]),&env));
    }
    #[test]
    fn rejects_throwing_nested_and_unmeasured_argument_shapes() {
        for e in [
            Expr::Call("fresh".into(), vec![]),
            Expr::Call("space".into(), vec![Expr::Call("zero".into(),vec![])]),
            Expr::Bin('/', Box::new(Expr::Int("1".into())), Box::new(Expr::Int("0".into()))),
            Expr::Index("a".into(),Box::new(Expr::Int("1".into()))),
            Expr::Send(Box::new(Expr::Var("o".into())),"echo".into(),vec![]),
            Expr::Call("trim".into(),vec![Expr::Str("x".into())]),
            Expr::Seq(vec![Expr::Str("x".into())]),
        ] { assert!(!nil_method_arg_nothrow(&e,&[])); }
    }
}

#[cfg(test)]
mod nullable_method_dyn_leaf_tests {
    use super::*;
    #[test]
    fn every_nested_dyn_leaf_is_rejected() {
        let env=vec![Local{name:"d".into(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false}];
        for e in [
            Expr::Var("d".into()),
            Expr::Call("left".into(),vec![Expr::Str("abc".into()),Expr::Var("d".into())]),
            Expr::Call("upper".into(),vec![Expr::Call("left".into(),vec![Expr::Str("abc".into()),Expr::Var("d".into())])]),
            Expr::Bin('+',Box::new(Expr::Var("d".into())),Box::new(Expr::Int("1".into()))),
        ] {assert!(!nil_method_arg_nothrow(&e,&env));}
    }
}

#[cfg(test)]
mod datepart_width_storage_tests {
    use super::*;
    #[test]
    fn fixed_width_helpers_keep_the_width_outside_digit_storage() {
        for target in [Target::Linux,Target::Windows] {
            let runtime=emit_asm(&[],&[],&[],target,false);
            let helper=runtime.split("hbc_print_i64w:\n").nth(1).expect("width helper").split("\nhbc_").next().unwrap();
            assert!(helper.contains("mov %edi, -48(%rbp)"));
            assert!(!helper.contains("mov -12(%rbp), %rax"));
            assert!(!helper.contains("mov -48(%rbp), %r11\n"));
            assert!(helper.contains("mov -48(%rbp), %eax") || helper.contains("mov -48(%rbp), %r11d"));
        }
    }
}

#[cfg(test)]
mod dyn_string_concat_tests {
    use super::*;
    #[test]
    fn static_string_anchor_returns_owned_in_either_order() {
        for ty in [Ty::Str,Ty::StrOwn] {
            let mut env=vec![Local{name:"d".into(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false},Local{name:"s".into(),ty,moved:false,ro:false,byref:false,kd:false}];
            for (a,b) in [("d","s"),("s","d")] {
                let e=Expr::Bin('+',Box::new(Expr::Var(a.into())),Box::new(Expr::Var(b.into())));
                assert_eq!(type_expr(&e,&mut env,&mut vec![],1).unwrap(),Ty::StrOwn);
            }
        }
    }
    #[test]
    fn dyn_dyn_keeps_existing_numeric_type() {
        let mut env=vec![Local{name:"d".into(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false}];
        let e=Expr::Bin('+',Box::new(Expr::Var("d".into())),Box::new(Expr::Var("d".into())));
        assert_eq!(type_expr(&e,&mut env,&mut vec![],1).unwrap(),Ty::I64);
    }
    #[test]
    fn both_runtime_profiles_name_the_plus_error() {
        for t in [Target::Linux,Target::Windows] {
            let r=emit_asm(&[],&[],&[],t,false);
            assert!(r.contains("hbc_strarg_error:"));
            assert!(r.contains(".Lseqt_strarg:"));
            assert!(r.contains(".LseqD_strarg:"));
        }
    }
}

#[cfg(test)]
mod dyn_concat_boundary_tests {
 use super::*;
 #[test] fn nested_dyn_producer_is_visible_at_extend_boundary(){
  let env=vec![Local{name:"d".into(),ty:Ty::Dyn,moved:false,ro:false,byref:false,kd:false}];
  let concat=Expr::Bin('+',Box::new(Expr::Var("d".into())),Box::new(Expr::Str("!".into())));
  assert!(has_dyn_string_concat(&concat,&env,&[]));
  assert!(has_dyn_string_concat(&Expr::Call("upper".into(),vec![concat]),&env,&[]));
  assert!(!has_dyn_string_concat(&Expr::Var("d".into()),&env,&[]));
 }
}

// Val and other numeric paths can carry a narrow field in an F64 pair.
// In the measured interior, changing sign with Abs resets such a field
// to ten columns without touching its scale. Outside this band retain
// the old metadata: provenance and promotion differ at the boundaries.
fn cg_abs_narrow_width(out: &mut String) {
    if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) {
        return;
    }
    let k = fresh_lbl();
    let lo = f64_const((-999999999.0f64).to_bits());
    out.push_str(&format!("    mov %rdi, %r10\n    shr $16, %r10\n    test %r10, %r10\n    jz .Labs_width_done{k}\n    cmp $10, %r10\n    jae .Labs_width_done{k}\n    pxor %xmm1, %xmm1\n    ucomisd %xmm1, %xmm0\n    jp .Labs_width_done{k}\n    jae .Labs_width_done{k}\n    ucomisd .Lf64c{lo}(%rip), %xmm0\n    jb .Labs_width_done{k}\n    movzwl %di, %edi\n    or $655360, %rdi\n.Labs_width_done{k}:\n"));
}

// Abs of a numeric Dyn: the result is a Dyn cell of the same kind (integer tag
// stays an integer, a float payload becomes a fresh owned heap float with the
// same metadata). The operand is an owned snapshot, released here.
fn cg_dyn_abs(a:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    cg_mul_snapshot::cg_mul_snapshot(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $5, %al\n    je .Lab_f{k}\n    @HBC_TAG_KIND@cmpq $0, (%rsp)@HBC_TAG_END@\n    je .Lab_i{k}\n    @HBC_TAG_KIND@cmpq $9, (%rsp)@HBC_TAG_END@\n    jne .Lab_e{k}\n.Lab_i{k}:\n    mov 8(%rsp), %rax\n    mov %rax, %rcx\n    neg %rcx\n    test %rax, %rax\n    cmovs %rcx, %rax\n    mov %rax, 24(%rsp)\n    mov (%rsp), %rax\n    mov %rax, 16(%rsp)\n    jmp .Lab_r{k}\n.Lab_f{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_unpack\n"));
    cg_abs_narrow_width(out);
    out.push_str(&format!("    mov %rdi, %rsi\n    movq %xmm0, %rax\n    movabs $0x7FFFFFFFFFFFFFFF, %rcx\n    and %rcx, %rax\n    mov %rax, %rdi\n    call hbc_float_new\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n.Lab_r{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);
    out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n    jmp .Lab_d{k}\n.Lab_e{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);
    out.push_str(&format!("    add $32, %rsp\n    jmp hbc_type_error\n.Lab_d{k}:\n"));
}
// Min/Max with a numeric Dyn operand: both operands are owned snapshots,
// compared as integers when both are integers and as doubles otherwise (the
// first item wins a tie, like the typed forms); the chosen snapshot is the
// result and the other is released. Under an active TRY a landing pad releases
// the first snapshot when the second operand throws.
// Min/Max returns the selected original item, including I64 display
// provenance. Arithmetic snapshots deliberately erase it, so don't reuse
// that conversion for static I64 inputs here.
fn cg_minmax_snapshot(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    if expr_ty::expr_ty(e,env,sigs)==Ty::I64 {
        cg_expr(e,env,sigs,strs,out,target);
        cg_i64_tagged(out);
    } else { cg_mul_snapshot::cg_mul_snapshot(e,env,sigs,strs,out,target); }
}
fn cg_dyn_minmax(is_max:bool,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    let (ji,jf)=if is_max {("jge","jae")} else {("jle","jbe")};
    cg_minmax_snapshot(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $80, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lmm_eval{k}\n    lea .Lmm_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Lmm_eval{k}:\n"));
    cg_minmax_snapshot(b,env,sigs,strs,out,target);
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Lmm_chk{k}\n    call hbc_seq_pop\n.Lmm_chk{k}:\n    movq $0, 72(%rsp)\n"));
    for (tag,pay,dbl,bit,l) in [(0,8,56,1,"a"),(16,24,64,2,"b")] {
        out.push_str(&format!("    mov {tag}(%rsp), %rax\n    mov {pay}(%rsp), %rdx\n    cmp $5, %al\n    je .Lmm_{l}f{k}\n    @HBC_TAG_KIND@cmpq $0, {tag}(%rsp)@HBC_TAG_END@\n    je .Lmm_{l}i{k}\n    @HBC_TAG_KIND@cmpq $9, {tag}(%rsp)@HBC_TAG_END@\n    jne .Lmm_err{k}\n.Lmm_{l}i{k}:\n    cvtsi2sd %rdx, %xmm0\n    movsd %xmm0, {dbl}(%rsp)\n    orq ${bit}, 72(%rsp)\n    jmp .Lmm_{l}d{k}\n.Lmm_{l}f{k}:\n    call hbc_float_unpack\n    movsd %xmm0, {dbl}(%rsp)\n.Lmm_{l}d{k}:\n"));
    }
    out.push_str(&format!("    cmpq $3, 72(%rsp)\n    jne .Lmm_dbl{k}\n    mov 8(%rsp), %r10\n    cmp 24(%rsp), %r10\n    {ji} .Lmm_first{k}\n    jmp .Lmm_second{k}\n.Lmm_dbl{k}:\n    movsd 56(%rsp), %xmm1\n    movsd 64(%rsp), %xmm0\n    ucomisd %xmm0, %xmm1\n    jp .Lmm_second{k}\n    {jf} .Lmm_first{k}\n.Lmm_second{k}:\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    cg_concat_drop::cg_concat_drop(out,0);
    out.push_str(&format!("    jmp .Lmm_done{k}\n.Lmm_first{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!(".Lmm_done{k}:\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $80, %rsp\n    jmp .Lmm_end{k}\n.Lmm_err{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $80, %rsp\n    jmp hbc_type_error\n.Lmm_catch{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lmm_end{k}:\n"));
}


#[cfg(test)]
mod seq_owned_tests {
    use super::*;
    #[test]
    fn accumulator_storage_follows_only_final_list_result() {
        let concat=Expr::Bin('+',Box::new(Expr::Var("s".into())),Box::new(Expr::Str("x".into())));
        let positive=vec![Stmt::Assign(1,"s".into(),Expr::Seq(vec![Expr::Int("1".into()),Expr::Seq(vec![concat.clone()])]))];
        assert!(concat_assigned_in::concat_assigned_in(&positive).contains("s"));
        let prefix_only=vec![Stmt::Assign(1,"s".into(),Expr::Seq(vec![concat,Expr::Int("1".into())]))];
        assert!(!concat_assigned_in::concat_assigned_in(&prefix_only).contains("s"));
    }
    #[test]
    fn final_owned_variable_is_copied_not_moved() {
        let mut env=vec![Local{name:"s".into(),ty:Ty::StrOwn,moved:false,ro:false,byref:false,kd:false}];
        apply_moves(&Expr::Seq(vec![Expr::Int("1".into()),Expr::Var("s".into())]),&mut env,&[],true);
        assert!(!env[0].moved);
    }
}

// Scalar-only default selection. Both arguments become independent snapshots,
// left to right, before matching Harbour value categories. Dyn inputs are
// borrowed variables or this function's own scalar result, never an arbitrary
// owning container producer. Only scalar payloads enter snapshot cleanup.
fn cg_default_value(a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    cg_data_value(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldf_eval{k}\n    lea .Ldf_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldf_eval{k}:\n"));
    cg_data_value(b,env,sigs,strs,out,target);
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldf_check{k}\n    call hbc_seq_pop\n.Ldf_check{k}:\n"));
    for off in [0,16] {
        out.push_str(&format!("    mov {off}(%rsp), %rax\n    and $255, %eax\n    cmp $5, %eax\n    jbe .Ldf_valid{off}_{k}\n    cmp $9, %eax\n    jne .Ldf_limit{k}\n.Ldf_valid{off}_{k}:\n"));
    }
    // Normalize display-provenance integer tag9 to number, float kind5 to
    // number, and borrowed/owned string tags2/4 to character for comparison.
    for (off,reg) in [(0,"%ecx"),(16,"%r8d")] {
        out.push_str(&format!("    mov {off}(%rsp), %rax\n    and $255, %eax\n    cmp $9, %eax\n    je .Ldf_num{off}_{k}\n    cmp $5, %eax\n    je .Ldf_num{off}_{k}\n    cmp $4, %eax\n    jne .Ldf_kind{off}_{k}\n    mov $2, %eax\n    jmp .Ldf_kind{off}_{k}\n.Ldf_num{off}_{k}:\n    xor %eax, %eax\n.Ldf_kind{off}_{k}:\n    mov %eax, {reg}\n"));
    }
    out.push_str(&format!("    cmp %ecx, %r8d\n    je .Ldf_first{k}\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!("    jmp .Ldf_done{k}\n.Ldf_first{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    out.push_str(&format!(".Ldf_done{k}:\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldf_end{k}\n.Ldf_catch{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldf_limit{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    let message="Limit: hb_defaultValue supports scalar values only in this increment\n";
    let si=strs.len();strs.push(message.to_string());
    out.push_str(&format!("    add $64, %rsp\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldf_end{k}:\n",message.len()));
}

// Scalar default setters: evaluate and own the fallback first, then inspect
// the current local slot. The expression result is NIL, not the selected value.
fn cg_default_setter(id:&str,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let name=if let Expr::ByRef(name)=a {name}else{unreachable!("checked")};
    let v=env.iter().rev().find(|v|v.name==*name).expect("checked");let off=v.off;let k=fresh_lbl();
    cg_data_value(b,env,sigs,strs,out,target);
    out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    out.push_str(&format!("    lea -{}(%rbp), %r11\n",off));
    out.push_str("    mov %r11, 32(%rsp)\n    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
    for o in [0,16] {out.push_str(&format!("    mov {o}(%rsp), %rax\n    and $255, %eax\n    cmp $5, %eax\n    jbe .Lds_valid{o}_{k}\n    cmp $9, %eax\n    jne .Lds_limit{k}\n.Lds_valid{o}_{k}:\n"));}
    if is_builtin(id,"__defaultnil") {out.push_str(&format!("    cmpb $1, 16(%rsp)\n    je .Lds_store{k}\n    jmp .Lds_keep{k}\n"));}
    else {
        for (o,reg) in [(0,"%ecx"),(16,"%r8d")] {
            out.push_str(&format!("    mov {o}(%rsp), %rax\n    and $255, %eax\n    cmp $9, %eax\n    je .Lds_num{o}_{k}\n    cmp $5, %eax\n    je .Lds_num{o}_{k}\n    cmp $4, %eax\n    jne .Lds_kind{o}_{k}\n    mov $2, %eax\n    jmp .Lds_kind{o}_{k}\n.Lds_num{o}_{k}:\n    xor %eax, %eax\n.Lds_kind{o}_{k}:\n    mov %eax, {reg}\n"));
        }
        out.push_str(&format!("    cmp %ecx, %r8d\n    je .Lds_keep{k}\n"));
    }
    out.push_str(&format!(".Lds_store{k}:\n"));cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
    out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov 32(%rsp), %r11\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n    jmp .Lds_done{k}\n.Lds_keep{k}:\n",));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!(".Lds_done{k}:\n    add $48, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n    jmp .Lds_end{k}\n.Lds_limit{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    let msg="Limit: default setter supports scalar values only in this increment\n";let si=strs.len();strs.push(msg.to_string());
    out.push_str(&format!("    add $48, %rsp\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Lds_end{k}:\n",msg.len()));
}

// Literal formatter owns its accumulator and each enumKey temporary.
// Variable inputs are read-only and borrowed only across a non-mutating copy.
fn cg_strformat(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let parts=expr_shape::strformat_parts(&args[0]).expect("checked literal format");
    let k=fresh_lbl();
    cg_value::cg_value(&Expr::Str(parts[0].clone()),env,sigs,strs,out,target);
    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    sub $80, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    out.push_str(&format!("    movq $0, 64(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lsf_eval{k}\n    lea .Lsf_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 64(%rsp)\n.Lsf_eval{k}:\n"));
    // Inputs are checked leaves: no language call, mutation or capture.
    // An internal landing pad also covers resolver errors if present.
    // An enumKey getter owns its independent copy.
    for (i,a) in args[1..].iter().enumerate() {
        let t=expr_ty::expr_ty(a,env,sigs);
        if matches!(t,Ty::Str|Ty::StrOwn|Ty::Dyn) {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            if t==Ty::Dyn {out.push_str(&format!("    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n    cmp $2, %al\n    je .Lsf_string{k}_{i}\n    cmp $4, %al\n    jne .Lsf_skip{k}_{i}\n.Lsf_string{k}_{i}:\n    mov %rdx, %rax\n    mov -8(%rdx), %rdx\n"));}
            out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    mov %rax, %rdx\n    mov 24(%rsp), %rcx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcat\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n");
            if t==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if t==Ty::Dyn {out.push_str(&format!(".Lsf_skip{k}_{i}:\n"));if dyn_expr_owned::dyn_expr_owned(a) {cg_dyn_stack_release::cg_dyn_stack_release(out,48,false);}}
        }
        cg_value::cg_value(&Expr::Str(parts[i+1].clone()),env,sigs,strs,out,target);
        out.push_str("    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcat\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    }
    out.push_str(&format!("    cmpq $0, 64(%rsp)\n    je .Lsf_done{k}\n    call hbc_seq_pop\n.Lsf_done{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $80, %rsp\n    jmp .Lsf_end{k}\n.Lsf_catch{k}:\n    mov (%rsp), %rdi\n    call hbc_freestr\n    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lsf_end{k}:\n"));
}

// Convert an admitted Dyn scalar string to an independent input snapshot,
// call the existing typed helper, release the input and return owned output.
fn cg_dyn_string_unary(id:&str,e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();cg_data_value(e,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    jne .Ldsu_limit{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n"));
    if ["trim","ltrim","rtrim","alltrim"].iter().any(|b|is_builtin(id,b)) {
        let mode=if is_builtin(id,"ltrim") {1} else if is_builtin(id,"alltrim") {3} else {2};
        out.push_str(&format!("    mov ${}, %edx\n    call hbc_trim\n",mode));
    }
    else {out.push_str(if is_builtin(id,"upper") {"    call hbc_upper\n"}else{"    call hbc_lower\n"});}
    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n    jmp .Ldsu_end{k}\n.Ldsu_limit{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);let msg="Limit: Dyn string consumer requires a string value in this increment\n";let si=strs.len();strs.push(msg.to_string());
    if is_builtin(id,"upper") && operr_enabled(target) {out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Ldsu_orig{k}\n    add $32, %rsp\n    movq $1102, hbc_err_op(%rip)\n    jmp hbc_type_error\n.Ldsu_orig{k}:\n"));}
    out.push_str(&format!("    add $32, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldsu_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldsu_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldsu_end{k}:\n",msg.len()));
}

// Own Dyn source snapshot is retained through count evaluation. A local
// sequence landing pad releases it when count evaluation throws.
fn cg_dyn_string_slice(id:&str,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();cg_data_value(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldsl_eval{k}\n    lea .Ldsl_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldsl_eval{k}:\n"));
    cg_expr(b,env,sigs,strs,out,target);
    out.push_str(&format!("    mov %rax, 32(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldsl_check{k}\n    call hbc_seq_pop\n.Ldsl_check{k}:\n    cmpb $4, (%rsp)\n    jne .Ldsl_limit{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 32(%rsp), %rdx\n"));
    out.push_str(if is_builtin(id,"left") {"    call hbc_left\n"}else{"    call hbc_right\n"});
    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldsl_end{k}\n.Ldsl_catch{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldsl_limit{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
    if is_builtin(id,"left") {let msg="Limit: Dyn string slice requires a string source in this increment\n";let si=strs.len();strs.push(msg.to_string());
    out.push_str(&format!("    add $64, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldsl_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldsl_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldsl_end{k}:\n",msg.len()));}
    else {
    // Oracle parity: Right of a non-string Dyn source is an empty string.
    out.push_str(&format!("    add $64, %rsp\n    xor %esi, %esi\n    call hbc_stralloc\n    xor %edx, %edx\n.Ldsl_end{k}:\n"));}
}

// Retain an owned Dyn source while numeric operands run once in source order.
// A local sequence pad releases that source on either later-operand throw.
fn cg_dyn_substr(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    cg_data_value(&args[0],env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldss_eval{k}\n    lea .Ldss_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldss_eval{k}:\n"));
    cg_expr(&args[1],env,sigs,strs,out,target);out.push_str("    mov %rax, 32(%rsp)\n");
    if args.len()==3 {cg_expr(&args[2],env,sigs,strs,out,target);} else {out.push_str("    movabs $9223372036854775807, %rax\n");}
    out.push_str(&format!("    mov %rax, 40(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldss_check{k}\n    call hbc_seq_pop\n.Ldss_check{k}:\n    cmpb $4, (%rsp)\n    jne .Ldss_limit{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 32(%rsp), %rdx\n    mov 40(%rsp), %rcx\n    call hbc_substr\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldss_end{k}\n.Ldss_catch{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldss_limit{k}:\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);let msg="Limit: Dyn SubStr requires a string source in this increment\n";let si=strs.len();strs.push(msg.to_string());
    if operr_enabled(target) {out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Ldss_orig{k}\n    add $64, %rsp\n    movq $1110, hbc_err_op(%rip)\n    jmp hbc_type_error\n.Ldss_orig{k}:\n"));}
    out.push_str(&format!("    add $64, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldss_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldss_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldss_end{k}:\n",msg.len()));
}

#[cfg(test)]
mod internal_valtype_dispatch_tests {
    use super::*;
    #[test]
    fn retyped_val_scan_initializes_dispatch_before_building_persistent_set() {
        let previous=USER_FUNC_NAMES.with(|u|u.borrow().clone());
        let old=RETYPED_VAL_FUNCTIONS.with(|u|u.borrow().clone());
        let make_f=||Func {init:false,name:"f".into(),params:vec!["p".into()],ret:None,
            stmts:vec![Stmt::Assign(1,"p".into(),Expr::Call("val".into(),vec![Expr::Var("p".into())]))],
            dyn_names:std::collections::HashSet::new()};
        let make_val=||Func {init:false,name:"val".into(),params:vec!["x".into()],ret:None,
            stmts:vec![Stmt::Ret(1,Some(Expr::Var("x".into())))],dyn_names:std::collections::HashSet::new()};
        // Seed both stale and empty states: production initialization must
        // replace them, not depend on a previous pass or compiler invocation.
        for empty in [true,false] {
            USER_FUNC_NAMES.with(|u|{u.borrow_mut().clear();if !empty {u.borrow_mut().insert("stale".into());}});
            RETYPED_VAL_FUNCTIONS.with(|u|{u.borrow_mut().insert("f".into());});
            init_retyped_val_functions(&[make_f(),make_val()]);
            assert!(!retyped_val_param(&make_f(),"p"));
            assert!(RETYPED_VAL_FUNCTIONS.with(|u|u.borrow().is_empty()));
            assert!(!is_builtin("val","val"));
            init_retyped_val_functions(&[make_f()]);
            assert!(retyped_val_param(&make_f(),"p"));
            assert!(RETYPED_VAL_FUNCTIONS.with(|u|u.borrow().contains("f")));
        }
        USER_FUNC_NAMES.with(|u|*u.borrow_mut()=previous);
        RETYPED_VAL_FUNCTIONS.with(|u|*u.borrow_mut()=old);
    }


    #[test]
    fn compiler_valtype_ignores_user_override_but_source_calls_do_not() {
        USER_FUNC_NAMES.with(|u| {
            let previous = std::mem::replace(&mut *u.borrow_mut(),
                ["valtype", "descend", "time"].iter().map(|s| s.to_string()).collect());
            assert!(!is_builtin("ValType", "valtype"));
            assert!(!is_builtin("Descend", "descend"));
            assert!(!is_builtin("Time", "time"));
            assert!(is_builtin(INTERNAL_VALTYPE, "valtype"));
            assert!(!is_builtin(INTERNAL_VALTYPE, "time"));
            *u.borrow_mut() = previous;
        });
    }

    #[test]
    fn internal_valtype_is_not_a_source_identifier() {
        assert!(!INTERNAL_VALTYPE.chars().all(|c| c.is_ascii_alphanumeric() || c == '_'));
        for text in [INTERNAL_VALTYPE, "ValType\0", "HB_ISCHAR(\0valtype)"] {
            let error = tokenizer::tokenize(text, 1).unwrap_err();
            assert!(error.contains("U+0000"), "{}", error);
        }
        assert!(matches!(&tokenizer::tokenize("ValType", 1).unwrap()[..],
            [Tok::Ident(name)] if name == "valtype"));
    }
}

#[cfg(test)]
mod dyn_for_context_tests {
 use super::*;
 #[test]
 fn numeric_context_resets_for_every_function_kind() {
  let make=|name:&str,stmts:Vec<Stmt>|Func{init:false,name:name.into(),params:vec![],ret:None,stmts,dyn_names:std::collections::HashSet::new()};
  let local=||Stmt::Local(1,"n".into(),Expr::Nil);
  for name in ["main","box__run","threadblock$1"] {
   set_numeric(&make(name,vec![local()]));
   assert!(FOR_LOCAL_NAMES.with(|m|m.borrow().contains("n")));
   set_numeric(&make("next",vec![]));
   assert!(FOR_LOCAL_NAMES.with(|m|m.borrow().is_empty()));
   set_numeric(&make(name,vec![local(),Stmt::Print(2,vec![Expr::BlockLit(991,vec![],vec![Expr::Var("n".into())])],false)]));
   assert!(FOR_LOCAL_NAMES.with(|m|m.borrow().is_empty()));
  }
 }
 #[test]
 fn nested_writes_and_to_set_rejected() {
  let end=Expr::Int("3".into());
  let write=Stmt::Assign(2,"n".into(),Expr::Int("2".into()));
  assert!(!dyn_for_reads_only(&[Stmt::While(1,Expr::Log(true),vec![Stmt::If(2,Expr::Log(true),vec![write],vec![])])],&end,"n"));
  assert!(!dyn_for_reads_only(&[],&Expr::Set("n".into(),Box::new(end)),"n"));
 }
}


#[cfg(test)]
mod object_data_blob_tests {
    use super::*;
    #[test]
    fn object_slot_release_patch_applies_to_every_blob() {
        for (name, blob) in [("linux", HROBJ_BLOB), ("linux-mt", HROBJ_BLOB_MT), ("windows", HROBJ_BLOB_WIN), ("windows-mt", HROBJ_BLOB_MT_WIN)] {
            let p = hrobj_blob_object_slots(blob);
            assert!(p.len() > blob.replace("\r\n", "\n").len(), "{}: patch did not grow the blob", name);
            // a CRLF checkout (Windows, core.autocrlf=true) must give the identical patched text
            let crlf = blob.replace("\r\n", "\n").replace('\n', "\r\n");
            assert_eq!(hrobj_blob_object_slots(&crlf), p, "{}: CRLF input", name);
            assert_eq!(p.matches(".Lhrobj_objfree:").count(), 1, "{}", name);
            assert_eq!(p.matches("\tcmpq\t$13, 16(%rax)\n\tje\t.Lhrobj_objfree\n").count(), 1, "{}", name);
        }
    }
}

#[cfg(test)]
mod object_dyn_slots_tests {
    use super::*;
    fn cls(name: &str) -> ClassInfo {
        ClassInfo { name: name.into(), parent: None, own_start: 0, ndatas: 0, datas: vec![], slots: vec![], virtuals: vec![], inline_methods: std::collections::HashSet::new(), ctor: None, inits: vec![] }
    }
    fn newo(c: &str) -> Expr { Expr::Send(Box::new(Expr::Call(c.into(), vec![])), "new".into(), vec![]) }
    fn asg(n: usize, c: &str) -> Stmt { Stmt::Assign(n, "o".into(), newo(c)) }
    fn setup() { CLASSES.with(|c| { let mut v = c.borrow_mut(); v.clear(); v.push(cls("Dog")); v.push(cls("Cat")); }); }
    // DYNSEND2c (C2 item 1): every Stmt variant that owns a body is walked.
    // A Dog assignment before the construct and a Cat assignment inside its
    // body must charge the SAME binding, so it widens (key = decl line 1).
    #[test]
    fn every_body_variant_is_walked() {
        setup();
        let decl = || Stmt::Local(1, "o".into(), Expr::Nil);
        let t = || Expr::Log(true);
        let wrappers: Vec<(&str, Stmt)> = vec![
            ("if-then", Stmt::If(2, t(), vec![asg(3, "Cat")], vec![])),
            ("if-else", Stmt::If(2, t(), vec![], vec![asg(3, "Cat")])),
            ("while", Stmt::While(2, t(), vec![asg(3, "Cat")])),
            ("for", Stmt::For(2, "i".into(), Expr::Int("1".into()), Expr::Int("2".into()), Expr::Int("1".into()), vec![asg(3, "Cat")])),
            ("foreach", Stmt::ForEach(2, "x".into(), Expr::Nil, vec![asg(3, "Cat")], false)),
            ("foreachmulti", Stmt::ForEachMulti(2, vec!["x".into()], vec![Expr::Nil], vec![asg(3, "Cat")], false)),
            ("switch-arm", Stmt::Switch(2, Expr::Nil, vec![(3, CaseLit::Int("1".into()), vec![asg(3, "Cat")])], None)),
            ("switch-otherwise", Stmt::Switch(2, Expr::Nil, vec![], Some((3, vec![asg(3, "Cat")])))),
            ("try-body", Stmt::Try(2, vec![asg(3, "Cat")], None, None)),
            ("try-catch", Stmt::Try(2, vec![], Some((None, vec![asg(3, "Cat")])), None)),
            ("try-finally", Stmt::Try(2, vec![], None, Some(vec![asg(3, "Cat")]))),
        ];
        for (name, w) in wrappers {
            let got = object_dyn_slots(&[decl(), asg(2, "Dog"), w]);
            assert!(got.contains(&("o".to_string(), 1)), "{} body is not walked", name);
        }
    }
    // Nested blocks: the inner assignment reaches the OUTER binding (innermost declared binding wins).
    #[test]
    fn nested_body_assignment_charges_outer_binding() {
        setup();
        let inner = Stmt::If(3, Expr::Log(true), vec![Stmt::While(4, Expr::Log(true), vec![asg(5, "Cat")])], vec![]);
        let got = object_dyn_slots(&[Stmt::Local(1, "o".into(), newo("Dog")), inner]);
        assert!(got.contains(&("o".to_string(), 1)));
    }
    // Sibling bindings of one name never merge.
    #[test]
    fn sibling_bindings_do_not_merge() {
        setup();
        let a = Stmt::If(2, Expr::Log(true), vec![Stmt::Local(3, "o".into(), newo("Dog"))], vec![]);
        let b = Stmt::If(5, Expr::Log(true), vec![Stmt::Local(6, "o".into(), newo("Cat"))], vec![]);
        assert!(object_dyn_slots(&[a, b]).is_empty());
    }
    // Two declarations of one name on one line: ambiguous key, both stay static (never widened).
    #[test]
    fn same_name_same_line_collision_is_not_widened() {
        setup();
        let a = Stmt::If(2, Expr::Log(true), vec![Stmt::Local(3, "o".into(), newo("Dog")), asg(3, "Cat")], vec![]);
        let b = Stmt::If(2, Expr::Log(true), vec![Stmt::Local(3, "o".into(), newo("Cat"))], vec![]);
        assert!(object_dyn_slots(&[a, b]).is_empty());
        // control: without the collision the same binding widens
        let c = Stmt::If(2, Expr::Log(true), vec![Stmt::Local(3, "o".into(), newo("Dog")), asg(4, "Cat")], vec![]);
        assert!(object_dyn_slots(&[c]).contains(&("o".to_string(), 3)));
    }
}
