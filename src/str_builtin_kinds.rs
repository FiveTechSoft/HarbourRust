// str_builtin_kinds, extracted from hbc.rs in round 157
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-156: the code moved verbatim. This is the whole top-level
// function L15444-L15454 (11 lines) pre-move, confirmed by
// ~/workspace/hr-gate157/audit157.py (AUDIT157 OK).
// Separability audit (before touching anything): the function
// is a pure table lookup -- it returns Option<&'static [u8]>
// and contains no return / break / continue on code lines
// (word-boundary regex, comments stripped first, round-119/149
// lesson); no closures -- the `|` bars (3x, L15450) are match
// pattern alternation, not a `|name|` closure form (round-120
// lesson); parameter use id 2 / argc 2 / l 2 (signature +
// one use each); free names NONE beyond std (to_ascii_lowercase
// / as_str are inherent str methods, byte-string literals need
// no import), so the module needs NO `use super::{...}` at all.
// Two call sites, both qualified with the module path: the
// checker (hbc.rs L7247, `let Some(kinds)=... else {`) and
// cg_str_builtin (src/cg_str_builtin_helper.rs, `.expect("checked")`). The header
// comment L15440-L15443 STAYS in hbc.rs: it describes the whole
// Str batch (kinds + arity + ty) and the siblings
// str_builtin_arity / str_builtin_ty stay behind. The `_ => None`
// arm is reachable: PadC with 1 or 4 args, RAt with 1 or 3,
// StrZero with 4 -- the checker then errors with "takes ...
// arguments in this increment" (probes kinds_reject_*).
// Coverage note: probes in ~/workspace/hr-gate157/probes/,
// verified mode-stable on the before binary (probe157.py, 0
// failures): kinds_batch (every table row: PadC 2/3-arg, RAt,
// Stuff, IsDigit/IsAlpha/IsUpper/IsLower, StrZero 1/2/3-arg)
// plus three checker rejections exercising the None arm and
// the kinds bytes. No asm marker exists to count -- the table
// emits no code -- so coverage is the run + the rejections.
pub(crate) fn str_builtin_kinds(id: &str, argc: usize) -> Option<&'static [u8]> {
    let l=id.to_ascii_lowercase();
    match (l.as_str(),argc) {
        ("padc",2) => Some(b"si"), ("padc",3) => Some(b"sis"),
        ("rat",2) => Some(b"ss"),
        ("stuff",4) => Some(b"siis"),
        ("isdigit"|"isalpha"|"isupper"|"islower",1) => Some(b"s"),
        ("strzero",1) => Some(b"n"), ("strzero",2) => Some(b"ni"), ("strzero",3) => Some(b"nii"),
        _ => None,
    }
}
