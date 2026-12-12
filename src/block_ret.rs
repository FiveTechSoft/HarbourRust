// Block-return-kind helpers, extracted from hbc.rs in rounds 16-17 (2026-12-08).
// Fourth split of src/hbc.rs, same method as rounds 14-16 (float_lit,
// num_fold, block_ret): block_bool_tail and bret_name moved in round 16,
// block_body_kind in round 17. Free variables are only Expr, BRet and Sig
// (all defined in hbc.rs); no Ty, no compiler-global state. Callers use the
// qualified path block_ret::... (repo convention). block_body_kind takes
// is_output_call as a parameter instead of calling it: is_output_call
// depends on is_builtin, which reads the thread-local USER_FUNC_NAMES and
// the INTERNAL_* consts, so it lives in builtin_names.rs (round 30), not
// in this module.
use super::{BRet, Expr, Sig};

// Classify a block body's return kind from its last expression, with the
// proven local owned-string case registered before checking. The checker
// decides admissibility; this only classifies what the checker admitted.
// A logical block tail (issue #1 3.4, `{|x| x > 2}`): a comparison, a
// logical connective or a logical literal. Syntactic, so the checker (which
// also requires the tail to type Bool) and every classifier agree.
pub(crate) fn block_bool_tail(e: &Expr) -> bool {
    matches!(e, Expr::Cmp(..) | Expr::LAnd(..) | Expr::LOr(..) | Expr::LNot(..) | Expr::Log(_))
}

pub(crate) fn bret_name(k: BRet) -> &'static str {
    match k { BRet::Int => "integer", BRet::Nil => "NIL", BRet::Bool => "logical", BRet::StrOwn => "owned string" }
}

// What a codeblock body's LAST expression returns (original t1.prg piece):
// Int = an i64 in %rax; Nil = a payload-free Dyn NIL pair (%rax=1, %rdx=0,
// oracles t1a-t1h: eval returns NIL). StrOwn uses the ordinary native pair
// (pointer in %rax, length in %rdx). The kind travels WITH the type so a
// block's runtime return convention is never assumed from a variable or a
// block id: assignment, parameter passing and function returns carry it,
// and routes that would mix kinds are named rejections, not miscompiles.
pub(crate) fn block_body_kind(id: usize, body: &[Expr], sigs: &[Sig], is_output: fn(&str) -> bool) -> BRet {
    if super::local_eval_string::returns_owned_string(id) { return BRet::StrOwn; }
    match body.last() {
        Some(Expr::Call(id, _)) if is_output(id) || sigs.iter().any(|s| s.name == *id && s.nil_ret_only) => BRet::Nil,
        Some(e) if block_bool_tail(e) => BRet::Bool,
        _ => BRet::Int,
    }
}
