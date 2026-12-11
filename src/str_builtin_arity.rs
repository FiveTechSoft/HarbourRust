// str_builtin_arity, extracted from hbc.rs in round 158
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-157: the code moved verbatim. This is the whole top-level
// function L15445-L15450 (6 lines) pre-move, confirmed by
// ~/workspace/hr-gate158/audit158.py (AUDIT158 OK).
// Separability audit (before touching anything): the function
// is a pure table lookup -- it returns &'static str and contains
// no return / break / continue on code lines (word-boundary
// regex, comments stripped first, round-119/149 lesson); no
// closures and no `|` bars at all; parameter use id 2
// (signature + match scrutinee); free names NONE beyond std
// (to_ascii_lowercase / as_str are inherent str methods), so
// the module needs NO `use super` statement at all. ONE call
// site, qualified with the module path: the checker (hbc.rs
// L7249, inside the "takes {} arguments" error). The header
// comment L15441-L15444 STAYS in hbc.rs: it describes the whole
// Str batch and the functions below it (cg_str_dyn, ...) stay
// behind; check_str_num_args is its own module since round 163. Every row is reachable: padc
// ("two or three", probe kinds_reject_arity), rat ("two",
// probe arity_rat), stuff ("four", probe arity_stuff),
// strzero ("one to three", probe kinds_reject_strzero), and
// the `_ => "exactly one"` default (IsDigit with 2 args,
// probe arity_default -- kinds is None there, so the checker
// reports the arity string).
// Coverage note: probes in ~/workspace/hr-gate158/probes/,
// verified mode-stable on the before binary (probe158.py, 0
// failures): the four rejection probes above plus kinds_batch
// and kinds_reject_kind (round 157). No asm marker exists to
// count -- the table emits no code -- so coverage is the run +
// the rejections.
pub(crate) fn str_builtin_arity(id: &str) -> &'static str {
    match id.to_ascii_lowercase().as_str() {
        "padc" => "two or three", "rat" => "two", "stuff" => "four",
        "strzero" => "one to three", _ => "exactly one",
    }
}
