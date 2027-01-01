// Builtin-name classification, extracted from hbc.rs in round 30 (2026-12-08).
// Seventeenth split of src/hbc.rs, same method as rounds 14-29: the
// is_builtin / is_output_call / is_bitop / is_bitindex cluster moved
// verbatim, comments included, as pub(crate). The blocker named in rounds
// 17, 27-29 -- is_builtin reads the USER_FUNC_NAMES thread-local -- turned
// out to be separable after all: the thread-local moves WITH the cluster,
// so no call site needs the set passed as a parameter (there are ~780
// is_builtin / is_output_call / is_bitop / is_bitindex call sites in hbc.rs
// plus a dozen sibling modules, so threading it through would have been a
// rewrite, not a split). The six INTERNAL_* consts move too: they are the
// sentinel ids is_builtin matches on, and they are used in hbc.rs and in
// expr_shape.rs (INTERNAL_CELL_INC). Direct USER_FUNC_NAMES users stay
// working: hbc.rs re-exports the thread-local (same pattern as visit.rs /
// Tok / ident_check in rounds 18, 21 and 29), so the two set sites, the
// contains site, the unit tests and timestamp.rs resolve unchanged.
// Byte builtins reuse only the existing measured typed byte paths. No F64,
// Dyn coercion or encoding-aware Chr/Asc behavior is introduced here.
thread_local! {
    // Names of the functions the program defines, lowercased. Harbour lets a
    // program's own function replace an RTL function of the same name (the
    // procname oracle's recurse.prg defines DESCEND), so a call to one of
    // these names is a user call, never the builtin.
    pub(crate) static USER_FUNC_NAMES: std::cell::RefCell<std::collections::HashSet<String>> = std::cell::RefCell::new(std::collections::HashSet::new());
}

// This name cannot be produced by the identifier lexer. Compiler-created
// ValType calls implement predicate semantics, not source-level RTL lookup.
pub(crate) const INTERNAL_VALTYPE: &str = "\0valtype";
// Str() calls of the generated ATSAY prelude (unspellable in source, like the other internal ids): they sit behind ValType(v) == "N", so the macro-context error path of Str(Dyn) is unreachable there.
pub(crate) const INTERNAL_STR_PRELUDE: &str = "\0str_prelude";
pub(crate) const INTERNAL_STOD_ARGV: &str = "\0hb_stod_argv";
pub(crate) const INTERNAL_STOD: &str = "\0date_literal";
pub(crate) const INTERNAL_GTINFO: &str = "\0gtinfo_literal";
pub(crate) const INTERNAL_CDPSELECT: &str = "\0cdpselect_en";
pub(crate) const INTERNAL_SETTERMCP: &str = "\0settermcp_raw_en";
pub(crate) const INTERNAL_DECL_ARRAY: &str = "\0decl_array";
pub(crate) const INTERNAL_STR_ARRAY: &str = "\0str_array";
// A statement marker, not a callable expression or a declaration.
pub(crate) const INTERNAL_MEMVAR_WRITE: &str = "\0memvar_write";
pub(crate) const INTERNAL_MEMVAR_READ: &str = "\0memvar_read";
pub(crate) const INTERNAL_CELL_INC: &str = "\0cell_increment";
// Parser-only FIELD declaration, removed before ordinary call resolution.
pub(crate) const INTERNAL_FIELD_DECL: &str = "\0field_declaration";

pub(crate) fn is_builtin(id: &str, name: &str) -> bool {
    if id==INTERNAL_DECL_ARRAY || id==INTERNAL_STR_ARRAY {return name.eq_ignore_ascii_case("array");}
    if id == INTERNAL_VALTYPE { return name.eq_ignore_ascii_case("valtype"); }
    if id == INTERNAL_STR_PRELUDE { return name.eq_ignore_ascii_case("str"); }
    if id == INTERNAL_STOD_ARGV {return name.eq_ignore_ascii_case("hb_stod");}
    if id == INTERNAL_STOD {return name.eq_ignore_ascii_case("stod");}
    if USER_FUNC_NAMES.with(|u| { let u = u.borrow(); !u.is_empty() && u.contains(&id.to_ascii_lowercase()) }) { return false; }
    id.eq_ignore_ascii_case(name)
        || (name=="dirmake" && id.eq_ignore_ascii_case("makedir"))
        || (name=="hb_memoread" && id.eq_ignore_ascii_case("memoread"))
        || (name=="hb_memowrit" && id.eq_ignore_ascii_case("memowrite"))
        || (name=="chr" && id.eq_ignore_ascii_case("hb_bchar"))
        || (name=="asc" && id.eq_ignore_ascii_case("hb_bcode"))
}

pub(crate) fn is_output_call(id: &str) -> bool { ["qout", "qqout", "outstd", "outerr"].iter().any(|v| is_builtin(id, v)) }

pub(crate) fn is_bitop(id: &str) -> bool { ["hb_bitand", "hb_bitor", "hb_bitxor", "hb_bitnot"].iter().any(|v| is_builtin(id,v)) }

pub(crate) fn is_bitindex(id: &str) -> bool { ["hb_bittest", "hb_bitset", "hb_bitreset"].iter().any(|v| is_builtin(id,v)) }

// `EXTERNAL` is a user linkage decision, not an alias of this builtin.
pub(crate) fn is_workdays(id: &str) -> bool {
    is_builtin(id, "ft_workdays") && !super::EXTERNS.with(|names| names.borrow().contains(id))
}

// Preserve source and C extension dispatch for the same public name.
pub(crate) fn is_posix_getpid(id: &str) -> bool {
    is_builtin(id, "posix_getpid") && !super::EXTERNS.with(|names| names.borrow().contains(id))
}

// The fallback assumes that the original hbnf transport and station
// lookup are not replaced by another source unit or C extension.
pub(crate) fn is_nwuid_fallback(id: &str) -> bool {
    const DEPS: &[&str] = &["ft_nwuid", "ft_int86", "ft_nwlstat", "_ft_nwkstat",
        "hb_bchar", "i2bin", "hb_blen", "space", "alltrim", "strtran", "hb_bsubstr"];
    is_builtin(id, "ft_nwuid")
        && !super::EXTERNS.with(|names| {
            let names = names.borrow();
            DEPS.iter().any(|name| names.contains(*name))
        })
        && !USER_FUNC_NAMES.with(|names| {
            let names = names.borrow();
            DEPS.iter().any(|name| names.contains(*name))
        })
}

pub(crate) const INTERNAL_SETTIME_ARGV: &str = "\0ft_settime_argv";

pub(crate) fn is_ft_settime(id: &str) -> bool {
    id == INTERNAL_SETTIME_ARGV
        || is_builtin(id, "ft_settime") && !super::EXTERNS.with(|names| names.borrow().contains(id))
}

pub(crate) fn is_ft_sleep(id: &str) -> bool {
    is_builtin(id, "ft_sleep")
        && !super::EXTERNS.with(|names| {
            let names = names.borrow();
            names.contains(id) || names.contains("hb_idlesleep")
        })
        && !USER_FUNC_NAMES.with(|names| names.borrow().contains("hb_idlesleep"))
}

pub(crate) fn is_ft_setdate(id: &str) -> bool {
    is_builtin(id, "ft_setdate") && !super::EXTERNS.with(|names| names.borrow().contains(id))
}

pub(crate) fn is_hb_rat(id: &str) -> bool {
    is_builtin(id, "hb_rat") && !super::EXTERNS.with(|names| names.borrow().contains(id))
}
