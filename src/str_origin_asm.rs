// str_origin_asm, extracted from hbc.rs in round 204
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-203: the code moved verbatim. This is the whole top-level
// function (11 lines) plus the BI1 comment that describes its
// asm (2 lines, moved with the fn -- rounds 201/203
// precedent: the comment describing the fn moves with it).
// The LIT_ORIGIN thread_local! stays in hbc.rs (it is filled
// by lit_origin_names and read by lit_origin, both already
// moved). The fn picks the asm that sets the default-width
// mode of hbc_str_int_field for a typed integer argument
// already in %rdi: an Int literal -> `xor %esi, %esi`; a Bin
// argument -> `mov $-2, %rsi`; a lit-origin Var -> `xor
// %esi, %esi`; anything else -> `lea 999999999(%rdi), %r9 /
// cmp $1999999998, %r9 / ja hbc_str_origin_limit` and sets
// STR_ORIGIN_USED (so the helper is emitted).
// FREE NAMES: lit_origin (the sibling module), STR_ORIGIN_USED
// (the thread_local in hbc.rs) and Expr resolve via `super::`.
// The one closure `|v|` captures nothing -- it is the with()
// parameter of STR_ORIGIN_USED.with(|v| v.set(true)) -- so it
// moves verbatim (round-120 lesson).
// NAME SHARING: the module is named the same as the fn, so the
// two call sites qualify to the module path (round-160
// lesson (2)): str_origin_asm::str_origin_asm(...) in
// cg_hb_cstr.rs and cg_str_hbntos.rs, which already import the
// name -- after the move it denotes the module.
// No `.L` labels in the span.

use super::{lit_origin, Expr, STR_ORIGIN_USED};

// BI1: asm that sets the default-width mode of hbc_str_int_field for an integer argument already in %rdi
// (leaves %rsi = 0, or -2 for a direct arithmetic argument). Unknown origin: loud stop outside +-999999999.
pub(crate) fn str_origin_asm(arg: &Expr) -> String {
    match arg {
        Expr::Int(_) => "    xor %esi, %esi\n".to_string(),
        Expr::Bin(..) => "    mov $-2, %rsi\n".to_string(),
        _ if lit_origin::lit_origin(arg) => "    xor %esi, %esi\n".to_string(),
        _ => {
            STR_ORIGIN_USED.with(|v| v.set(true));
            "    lea 999999999(%rdi), %r9\n    cmp $1999999998, %r9\n    ja hbc_str_origin_limit\n    xor %esi, %esi\n".to_string()
        }
    }
}
