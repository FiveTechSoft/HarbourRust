// str_builtin_ty, extracted from hbc.rs in round 158
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-157: the code moved verbatim. This is the whole top-level
// function L15451-L15457 (7 lines) pre-move, confirmed by
// ~/workspace/hr-gate158/audit158.py (AUDIT158 OK).
// Separability audit (before touching anything): the function
// is a pure table lookup -- it returns Ty and contains no
// return / break / continue on code lines (word-boundary regex,
// comments stripped first, round-119/149 lesson); no closures
// -- the `|` bars (3x, L15454) are match pattern alternation,
// not a `|name|` closure form (round-120 lesson); parameter use
// id 2 (signature + match scrutinee); free names exactly {Ty}
// (hbc.rs L304 `enum Ty`), so the module needs exactly one
// import: `use super::Ty;` (single-item form, precedent
// cg_altd_blocknil.rs:88). THREE call sites, all qualified
// with the module path: the checker (hbc.rs L7260,
// `return Ok(...)`), cg_str_builtin (src/cg_str_builtin_helper.rs, the
// `xor %edx, %edx` emission for non-StrOwn rows -- an asm
// marker, 5x in the kinds_batch .s), type_expr (L16098,
// `return ...`). The header comment L15441-L15444 STAYS in
// hbc.rs: it describes the whole Str batch. Every row is
// reachable: rat -> I64 (kinds_batch prints it right-aligned),
// isdigit/isalpha/isupper/islower -> Bool (kinds_batch prints
// .T.), padc/stuff/strzero -> StrOwn (kinds_batch prints them
// as strings).
// Coverage note: probes in ~/workspace/hr-gate158/probes/,
// verified mode-stable on the before binary (probe158.py, 0
// failures): kinds_batch (every ty row + the xor marker count
// 13 in both modes) plus the six rejection probes.
use super::Ty;

pub(crate) fn str_builtin_ty(id: &str) -> Ty {
    match id.to_ascii_lowercase().as_str() {
        "rat" => Ty::I64,
        "isdigit"|"isalpha"|"isupper"|"islower" => Ty::Bool,
        _ => Ty::StrOwn,
    }
}
