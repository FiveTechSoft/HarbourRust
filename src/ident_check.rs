// Identifier-name checks, extracted from hbc.rs in round 29 (2026-12-08).
// Sixteenth split of src/hbc.rs, same method as rounds 14-28: check_ident,
// check_global_ident and the ASM_RESERVED const moved verbatim, comments
// included, as pub(crate). The cluster is pure: check_ident only checks
// length, check_global_ident only adds the ASM_RESERVED membership test,
// and ASM_RESERVED is used nowhere else (its only other occurrence was
// its own definition). No Ty, no Expr, no thread-locals, no
// compiler-global state. Callers need no edits: hbc.rs re-exports both
// functions (same pattern as visit.rs / Tok in rounds 18 and 21), so the
// 58 call sites in hbc.rs and the `super::{check_ident}` uses in
// parse_send.rs and parse_params.rs resolve unchanged.
const ASM_RESERVED: &[&str] = &[
    "ts_parse", "ts_from_date", "ts_to_date", "ts_midnight", "ts_string", "ts_render", "ts_print",
    "float_new", "float_clone", "float_release", "float_unpack", "float_cells_release", "aclone_i", "aclone_s", "asort_i", "asort_s", "aclone_alloc",
    // Not backend keywords (there is no textual backend anymore), but labels
    // hbc itself emits; a user function with one of these names would
    // collide with a helper symbol.
    "dtos", "stod", "year", "day", "month", "dow", "cdow", "cmonth", "dtoc", "sqrt", "exp", "log", "mod", "padc", "rat", "stuff", "isdigit", "isalpha", "isupper", "islower", "strzero", "ischar", "strzero_fix", "str_f64", "fmt_f64", "date_add", "date_diff", "date_days", "date_from_days", "seconds", "hb_milliseconds",
    "asciisum", "charnot", "charlist", "charnolist", "charslist", "numtoken", "atrepl", "strdiff", "hb_dirbase", "hb_diskspace", "hb_osdriveseparator", "hb_osfilemask", "hb_fnameext", "hb_fnameextset", "hb_fnameextsetdef", "hb_fnamenameext", "hb_fnamename", "hb_fnamedir", "hb_fnamesplit", "hb_dirsepdel", "hb_dirseptoos", "hb_hextostr", "hb_fileexists", "hb_direxists", "hb_strisutf8", "hb_blen", "hb_bleft", "hb_bright", "hb_bsubstr", "hb_bat", "hb_brat", "hb_strformat", "hb_base64decode", "hb_base64encode", "hb_stod", "hb_hextonum", "hb_numtohex", "hb_asciiupper", "hb_asciilower", "hb_strtohex", "hb_dirsepadd", "getenv", "hb_at", "hb_bchar", "hb_bcode", "__defaultnil", "hb_default", "hb_defaultvalue", "hb_sha1", "hb_hmac_sha1", "tr_dims", "tr_apply", "strtran", "space", "substr", "date", "ctod", "date_pack", "date_render", "date_today", "dispbox", "hrbase_wait", "setcursor", "hb_flink", "hb_flinksym", "hb_flinkread", "hb_memowrit", "hb_dircreate", "ferror", "curdir", "fread", "fcreate", "fopen", "fwrite", "fclose","freadstr","hb_flock","hb_funlock","fseek","fcommit","ferase","frename","dirremove","dirchange", "hb_memoread", "memoread", "memowrite", "hb_libname", "hb_ps", "os", "dirmake", "makedir", "inkey", "file", "hrfile_setdefault", "hrfile_setpath", "qout", "qqout", "outstd", "outerr", "empty", "procname", "min", "max", "str", "padr", "hb_ntos", "replicate", "aeval", "hb_isnumeric", "hb_isarray", "hb_isstring", "dfree", "upper", "lower", "left", "right", "at", "int", "abs", "padl", "val", "ascan", "aclone", "atail", "asort", "hb_bitand", "hb_bitor", "hb_bitxor", "hb_bitnot", "hb_bittest", "hb_bitset", "hb_bitreset", "eprint_str", "eprint_sep", "eprint_i64", "eprint_i64c", "eprint_dyn", "eprint_dynlit", "print_dynlit", "eprint_f64", "hb_eol", "procline", "asc", "trim", "ltrim", "rtrim", "alltrim", "chr", "trace_top", "print_trace", "panic_exit", "print_i64", "print_str", "bound_error", "eval", "len", "round", "round_arg_error", "val_arg_error", "atokens_arg_error", "hb_memcheck", "aadd", "asize", "afill", "alloc", "free", "oom", "asize_neg", "mem_allocs", "mem_frees", "hb_hdel", "hb_hhaskey", "hb_hget", "hb_hgetdef", "hb_hsetdef", "hb_hset", "hb_hpos", "hb_hmerge", "hb_hcopy", "hb_hclone", "hb_hcasematch", "hb_hsetcasematch", "hb_hscan", "hb_hkeyat", "hb_hvalueat", "hb_hdelat", "hb_hclear", "hb_hfill",
];

// Variables (locals, params, statics, block params, fields) live in frame
// slots or Dyn cells and never become assembler symbols, so they may use
// any name - including runtime helper names like `month` or `val`.
pub(crate) fn check_ident(id: &str, n: usize) -> Result<(), String> {
    if id.is_empty() || id.len() > 64 {
        return Err(format!("line {}: invalid identifier length", n));
    }
    Ok(())
}

// Names that DO become assembler symbols (functions, classes, MEMVARs)
// must not collide with a helper label hbc emits.
pub(crate) fn check_global_ident(id: &str, n: usize) -> Result<(), String> {
    check_ident(id, n)?;
    if ASM_RESERVED.contains(&id) {
        return Err(format!("line {}: `{}` is reserved by the code generator", n, id));
    }
    Ok(())
}
