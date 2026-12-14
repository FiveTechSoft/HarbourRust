// emit_sarr_desc_dispatch, extracted
// from hbc.rs in round 304
// (2026-12-13). Split of src/hbc.rs,
// same method as rounds 14-303: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// emit_sarr_desc, one level shallower
// here). No blank lines, no column-0
// lines, no line ending with a
// backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or
// multiline string literals. The
// inverse check in move304.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted
// rounds 297-303 patch; rounds
// 292-296 already in remote as
// 184447a, tree identical to
// 1ae914e): the largest whole body
// below the pending giants real_main
// 407, check_stmts 970 and
// emit_asm_inner 3,379 is
// emit_sarr_desc at 40 lines, then
// cg_round_discard_arg / cg_hb_at 39
// and fd1_floaty 38. Chosen because
// the whole-body pattern makes it
// mechanical: hbc.rs keeps a 3-line
// wrapper with the signature intact,
// so the 3 external call sites (the
// module-static array init in
// hbc.rs, the shared-array rebuild
// in cg_stmt_assign, and
// shared_local::emit_literal) keep
// calling the wrapper unchanged, and
// the 1 recursive child-array call
// resolves via super::emit_sarr_desc
// to that same wrapper (precedent
// aview_expr_safe /
// foreach_string_body_safe_m /
// cg_expr). No return, break or
// continue, no nested fn, no
// closures, no thread-locals or
// statics read or written directly
// (fresh_lbl keeps its atomic
// counter in hbc.rs, called once per
// descriptor in the same order). The
// effect is directly probeable: one
// .Lsarrd descriptor per array
// literal (recursion adds one per
// nested child, DArrNew an empty
// one), cell tags 0 int / 1 nil /
// 3 logical / 4 string (with a
// .Lsarrs length pair) / 16 child /
// 105 float (.Lsarrf bits+meta) /
// 106 date (.Lsarrdate pair), via
// the module-static init, the
// rebuild and the shared-local
// routes; float/date/nested-empty
// module-static cells are rejected
// before this fn is reached. The
// span emits one descriptor tree per
// array literal: string cells point
// at an emitted {length, bytes}
// pair, child arrays recurse, and
// the private 105/106 leaves become
// owned float/scalar-date runtime
// cells during build. DESIGN (whole
// body as one helper): the cell arms
// share id, body and the strs
// interning order; splitting by arm
// would scatter the descriptor
// layout contract. EQUIVALENCE:
// every expression is evaluated in
// the original order with the same
// short-circuiting; nothing is
// evaluated in the caller beyond
// passing the same arguments and
// returning the label. Free names
// via super::: type Expr, fns
// emit_sarr_desc (recursion) and
// fresh_lbl, and module float_lit.

use super::{emit_sarr_desc, float_lit, fresh_lbl, Expr};

pub(crate) fn emit_sarr_desc_dispatch(out: &mut String, strs: &mut Vec<String>, expr: &Expr) -> String {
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
