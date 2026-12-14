// bare_local_stores_only_dispatch,
// extracted from hbc.rs in round 299
// (2026-12-13). Split of src/hbc.rs, same
// method as rounds 14-298: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// bare_local_stores_only, one level
// shallower here). No blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation
// can be touched), no odd-quote lines and
// no raw or multiline string literals.
// The inverse check in move299.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted rounds
// 297-298 patch; rounds 292-296 already
// in remote as 184447a, tree identical
// to 1ae914e): bare_local_stores_only
// measures 43 lines (one-line signature,
// 41-line body, closing brace);
// real_main 407, check_stmts 970 and
// emit_asm_inner 3,379 remain pending.
// Chosen: the last 43-line whole body.
// Its three call sites are the
// bare_local_is_tokens / bare_local_is_
// hkeys / bare_local_is_hvalues wrappers
// in hbc.rs, which keep calling the
// hbc.rs wrapper, so the callers are
// unchanged. The definite-initialization
// proof is probeable after all: a true
// verdict gives the bare LOCAL a typed
// string/flat-array slot and the exact-
// shape store compiles and runs, while
// a false verdict leaves a Dyn slot and
// the same store is rejected by name
// (type mismatch in assignment, or the
// hb_HKeys/hb_HValues bare-LOCAL rule),
// so the p299 probes discriminate the
// verdict, not just compilation.
// The span is the shared proof behind
// the three wrappers: under the
// ordinary-Linux decimal-local profile
// (no macro context, no shared locals),
// a bare LOCAL may take the typed slot
// replacing its invisible initial NIL
// only when every store is the one
// exact builtin call (hb_atokens with a
// variable source and a literal
// separator, or hb_hkeys/hb_hvalues
// with a variable source other than the
// local itself), no mention is reachable
// before a dominating store (if/else
// joins with ready = both branches;
// while/for/foreach bodies never
// initialize the suffix; try/switch/
// memvar/catch mentions fail closed),
// the name is never redeclared, used as
// a loop variable, taken by reference,
// set/incremented as an expression, or
// captured by a codeblock (the escape
// scan over the whole statement list),
// and at least one such store exists.
// DESIGN (whole body as one helper): the
// profile gate, the escape scan and the
// recursive definite-initialization walk
// are one proof in a fixed order;
// splitting by phase would scatter the
// fail-closed rules. The whole-body
// inputs are already exactly the
// callers': stmts, idx, name, builtin.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references.
// The two early returns (profile gate,
// escaped) return from the helper
// exactly as they returned from
// bare_local_stores_only (same bool
// shape, the wrapper tail-calls the
// helper); there is no break and no
// continue. The nested recursive walk
// moves with the body (only the body
// calls it, plus its own recursion; its
// early None returns and ? propagation
// are internal to walk). The escape-scan
// closure captures only body locals
// (escaped, name). The three thread-
// local declarations (CURDIR_LINUX_
// NATIVE, DECIMAL_LOCAL_PROFILE,
// MACRO_CONTEXT) stay in hbc.rs (other
// code reads them); the body reads each
// once, in the original order, via
// super::, and shared_local::active()
// is called once, last, as before.
// Free names via super::: types Expr
// and Stmt, fns expr_mentions,
// is_builtin, stmt_mentions and
// visit_stmts_ref, module shared_local,
// and the thread-locals
// CURDIR_LINUX_NATIVE,
// DECIMAL_LOCAL_PROFILE and
// MACRO_CONTEXT.

use super::{
    expr_mentions, is_builtin, shared_local, stmt_mentions, visit_stmts_ref, Expr, Stmt,
    CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT,
};

pub(crate) fn bare_local_stores_only_dispatch(stmts:&[Stmt],idx:usize,name:&str,builtin:&str)->bool {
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
