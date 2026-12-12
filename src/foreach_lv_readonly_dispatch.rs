// foreach_lv_readonly_dispatch, extracted
// from hbc.rs in round 275 (2026-12-12). Split
// of src/hbc.rs, same method as rounds 14-274:
// the code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of foreach_lv_readonly, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can be
// touched), no odd-quote lines and no raw or
// multiline string literals. The inverse check
// in move275.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 274:
// foreach_lv_readonly is 83 lines (body 81 under
// a one-line signature) with one external call
// line in hbc.rs (the for-each arm of
// check_stmts), one in
// check_stmt_foreach_multi_loop (which imports
// it via super::) and three recursive call lines
// in its own If/While/For arms; the wrapper
// keeps the name and type every call line uses,
// and the recursive calls resolve through that
// wrapper via the super:: import, exactly as
// before. Five nested helper fns ride along
// (mentions, at_observer, hex_slice_observer
// with its own nested bound, decode_observer,
// format_observer, in_call -- six counting
// bound): they are local to the body, so moving
// the whole body keeps them local.
// The span is the borrowed-element read-only
// predicate for a for-each loop variable: print
// items must not pass it to a call (in_call,
// with the Empty/ValType and __enumbase
// observer exemptions), assignments must not
// mention it (mentions, with the hb_at /
// hb_hextonum(SubStr) / hb_base64decode /
// hb_strformat / hb_atokens observer exemptions,
// the __enumkey store and the arith_operand
// x := x op c form), array writes and mutators
// must not mention it in index or value, and
// nested If/While/For/ForEach/ForEachMulti
// bodies recurse. Every other statement form is
// accepted. Short-circuit order inside each arm
// is part of the predicate only through purity:
// operands are name comparisons, observer shape
// tests and recursive predicate calls, plus
// reads of the CURDIR_LINUX_NATIVE thread-local.
// Alternatives studied and left: prescan_dyn
// (82, body 80, one call line in real_main_pass1)
// is nearly as large and is the next clean
// whole-body candidate; borrow_stmts_ok (77) is
// smaller; real_main (393) still needs a
// non-self-referential span (pos borrows args /
// default_output); check_stmts (935) still needs
// the enum-observe design for its post-match
// observe; emit_asm_inner (3,357) is the large
// remaining span and would need a separable
// contiguous sub-span study.
// DESIGN (whole body as one helper): the nested
// helpers and the statement match are one
// predicate; splitting observer exemptions from
// the match would scatter the read-only rules
// across files. The whole body inputs are
// already exactly the caller's: stmts and name
// in, bool out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. There is no return, break or
// continue in the span; the bool result is the
// helper's, as before. The only side effect is
// reading the CURDIR_LINUX_NATIVE thread-local,
// on the same static via super::, exactly as
// often and in the same short-circuit order as
// before. Closures capture only locals and
// parameters of the span.
// Free names via super::: types Expr, Stmt; fns
// arith_operand, foreach_lv_readonly (the
// wrapper, for the recursive arms), is_builtin;
// module expr_shape; thread-local
// CURDIR_LINUX_NATIVE.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    arith_operand, expr_shape, foreach_lv_readonly, is_builtin, Expr, Stmt,
    CURDIR_LINUX_NATIVE,
};

pub(crate) fn foreach_lv_readonly_dispatch(stmts: &[Stmt], name: &str) -> bool {
fn mentions(e: &Expr, name: &str) -> bool {
    match e {
        e if format_observer(e)||decode_observer(e,name)=>false,
        Expr::Seq(es) => es.iter().any(|e| mentions(e, name)),
        Expr::Set(v, r) => *v == name || mentions(r, name),
        Expr::Var(v) => v == name,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => mentions(a, name) || mentions(b, name),
        Expr::Call(_, args) => args.iter().any(|a| mentions(a, name)),
        Expr::Send(recv,method,args) if (method.eq_ignore_ascii_case("__enumindex")||method.eq_ignore_ascii_case("__enumkey")||method.eq_ignore_ascii_case("__enumisfirst")||method.eq_ignore_ascii_case("__enumislast")) && args.is_empty() && matches!(recv.as_ref(),Expr::Var(v) if v==name)=>false,
        Expr::Send(recv,_,args)=>mentions(recv,name)||args.iter().any(|a|mentions(a,name)),
        Expr::Index(id, i) | Expr::Index2(id, i, _) | Expr::Index3(id, i, _, _) | Expr::Index4(id, i, ..) => id == name || mentions(i, name),
        Expr::IdxCompound(id, i, _, r) => id == name || mentions(i, name) || mentions(r, name),
        _ => false,
    }
}
fn at_observer(e:&Expr,name:&str)->bool {
    CURDIR_LINUX_NATIVE.with(|v|v.get()) && matches!(e,Expr::Call(f,aa) if is_builtin(f,"hb_at") && (2..=4).contains(&aa.len())
        && matches!(&aa[0],Expr::Str(_)) && matches!(&aa[1],Expr::Var(v) if v==name)
        && aa.iter().skip(2).all(|e|matches!(e,Expr::Int(_)|Expr::Nil)))
}
fn hex_slice_observer(e:&Expr,name:&str)->bool {
    fn bound(e:&Expr,name:&str)->bool {match e {
        Expr::Int(_)=>true,Expr::Var(v)=>v!=name,
        Expr::Bin('+'|'-'|'*',a,b)=>bound(a,name)&&bound(b,name),_=>false
    }}
    CURDIR_LINUX_NATIVE.with(|v|v.get()) && matches!(e,Expr::Call(f,aa) if is_builtin(f,"hb_hextonum") && matches!(aa.as_slice(),[Expr::Call(g,bb)] if is_builtin(g,"substr") && (2..=3).contains(&bb.len()) && matches!(&bb[0],Expr::Var(v) if v==name) && bb.iter().skip(1).all(|a|bound(a,name))))
}
fn decode_observer(e:&Expr,name:&str)->bool {
    CURDIR_LINUX_NATIVE.with(|v|v.get()) && matches!(e,Expr::Call(f,aa) if is_builtin(f,"hb_base64decode") && matches!(aa.as_slice(),[Expr::Var(v)]if v==name))
}
fn format_observer(e:&Expr)->bool {
    CURDIR_LINUX_NATIVE.with(|v|v.get()) && matches!(e,Expr::Call(f,aa) if is_builtin(f,"hb_strformat") && aa.first().and_then(expr_shape::strformat_parts).map_or(false,|p|p.len()==aa.len()) && aa[1..].iter().all(|a|matches!(a,Expr::Var(_)|Expr::Str(_)|Expr::Int(_)|Expr::Log(_)|Expr::Nil)||matches!(a,Expr::Send(r,m,bb)if m.eq_ignore_ascii_case("__enumkey")&&bb.is_empty()&&matches!(r.as_ref(),Expr::Var(_)))))
}
fn in_call(e: &Expr, name: &str) -> bool {
    match e {
        e if at_observer(e,name)||hex_slice_observer(e,name)||format_observer(e)||decode_observer(e,name)=>false,
        Expr::Seq(es) => es.iter().any(|e| in_call(e, name)),
        Expr::Set(_, r) => in_call(r, name),
        Expr::Call(id,args) if CURDIR_LINUX_NATIVE.with(|v|v.get()) && is_builtin(id,"empty") && matches!(args.as_slice(),[Expr::Var(v)] if v==name)=>false,
        Expr::Call(id, args) if CURDIR_LINUX_NATIVE.with(|v|v.get()) && is_builtin(id,"valtype") && matches!(args.as_slice(),[Expr::Var(v)] if v==name) => false,
        // S13: ValType/Len over the container base reference observes
        // the collection, not the borrowed cell (hk_ebase).
        Expr::Call(id, args) if CURDIR_LINUX_NATIVE.with(|v|v.get()) && (is_builtin(id,"valtype") || is_builtin(id,"len")) && matches!(args.as_slice(),[Expr::Send(r,m,ar)] if m.eq_ignore_ascii_case("__enumbase") && ar.is_empty() && matches!(r.as_ref(),Expr::Var(v) if v==name)) => false,
        Expr::Call(_, args) => args.iter().any(|a| mentions(a, name)),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => in_call(a, name) || in_call(b, name),
        Expr::Index(_, i) | Expr::Index2(_, i, _) | Expr::Index3(_, i, _, _) | Expr::Index4(_, i, ..) => in_call(i, name),
        _ => false,
    }
}
stmts.iter().all(|s| match s {
    Stmt::Print(_, items, _) => items.iter().all(|i| !in_call(i, name)),
    Stmt::Assign(_,id,Expr::Send(recv,method,args)) if id!=name && method.eq_ignore_ascii_case("__enumkey") && args.is_empty() && matches!(recv.as_ref(),Expr::Var(v) if v==name)=>true,
    // S13: the base reference is NOT storable (review C2: its tags
    // point at the loop's stack stash, so a holder that outlives the
    // loop, a reused slot or a returned/stored holder would read dead
    // memory). Only ValType/Len(x:__enumbase()) are accepted, inside
    // the loop. Holder forms (oracle probes b2/b6/b7/b9/b10) stay a
    // named rejection until a slot-based slice.
    Stmt::Assign(_,id,e) if id!=name && (at_observer(e,name)||hex_slice_observer(e,name)||format_observer(e)||decode_observer(e,name))=>true,
    Stmt::Assign(_,id,Expr::Call(f,aa)) if CURDIR_LINUX_NATIVE.with(|v|v.get()) && id!=name && is_builtin(f,"hb_atokens")
        && matches!(aa.as_slice(),[Expr::Var(v),Expr::Str(_)] if v==name)=>true,
    // HKEYS-4: `x := x + c` where the loop variable is only a direct
    // operand of + - * (runtime tag check, as in a printed expression).
    Stmt::Assign(_, id, e) if id != name && arith_operand(e, name) => true,
    Stmt::Assign(_, _, e) | Stmt::Ret(_, Some(e)) => !mentions(e, name),
    Stmt::CallStmt(_, e) => !mentions(e, name),
    Stmt::ArrSet(_, _, ie, e) => !mentions(ie, name) && !mentions(e, name),
    Stmt::ArrSet2(_, _, i1, i2, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(e, name),
    Stmt::ArrSet3(_, _, i1, i2, i3, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(e, name),
    Stmt::ArrSet4(_, _, i1, i2, i3, i4, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(i4, name) && !mentions(e, name),
    Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) | Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e) => !mentions(e, name),
    Stmt::AFill(_, _, e, se, ce) => !mentions(e, name) && se.as_ref().map_or(true, |x| !mentions(x, name)) && ce.as_ref().map_or(true, |x| !mentions(x, name)),
    Stmt::AAddSub(_, _, i, e) | Stmt::ASizeSub(_, _, i, e) => !mentions(i, name) && !mentions(e, name),
    Stmt::AAddSub2(_, _, i, j, e) | Stmt::ASizeSub2(_, _, i, j, e) => !mentions(i, name) && !mentions(j, name) && !mentions(e, name),
    Stmt::AAddSub3(_, _, i, j, k, e) | Stmt::ASizeSub3(_, _, i, j, k, e) => !mentions(i, name) && !mentions(j, name) && !mentions(k, name) && !mentions(e, name),
    Stmt::Local(_, _, e) | Stmt::Static(_, _, e) => !mentions(e, name),
    Stmt::If(_, _, a, b) => foreach_lv_readonly(a, name) && foreach_lv_readonly(b, name),
    Stmt::While(_, _, b) => foreach_lv_readonly(b, name),
    Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => foreach_lv_readonly(b, name),
    _ => true,
})
}
