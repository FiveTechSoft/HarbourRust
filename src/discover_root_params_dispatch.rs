// discover_root_params_dispatch, extracted
// from hbc.rs in round 285 (2026-12-12). Split
// of src/hbc.rs, same method as rounds
// 14-284: the code moved verbatim, modulo a
// uniform four-space dedent (the span was the
// whole body of discover_root_params, one
// level shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move285.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 284:
// discover_root_params is 57 lines (a one-line
// signature, a 55-line body and the closing
// brace) with one production call site, in
// real_main_prepare via super::; the wrapper
// keeps the name and signature exact, so the
// caller is unchanged. Two nested helper fns
// ride along (ex and st): they are local to
// the body, so moving the whole body keeps
// them local; their recursion is between the
// nested helpers themselves.
// The span is the stable-root propagation:
// only NIL-initialized STATIC storage seeds
// the category; explicit @root arguments to
// known functions propagate it to the callee
// parameter at that position, to a fixpoint
// over the call edges collected by ex/st.
// It publishes three thread-locals at the
// end, in the original order: ROOT_PARAMS
// (function -> root parameter names),
// ROOT_POSITION (function -> root argument
// positions) and ROOT_VARIANTS (the set of
// (callee, by-ref mask) variants seen).
// THREAD-LOCALS: the three declarations stay
// in hbc.rs -- root_param/root_position and
// other modules (collect_byref_variants,
// type_expr_call_mutex2) also read them, so
// the users do not all move together
// (round-30 lesson). The moved body touches
// them exactly as before, through the super::
// imports below: three whole-map assignments
// via .with, no reads, same order, same
// values; nothing else shared is touched.
// Alternatives studied and left: real_main
// still needs a non-self-referential span;
// check_stmts still needs the enum-observe
// design; emit_asm_inner is the large
// remaining span; borrow_readonly_args and
// narrow_bare_date_locals are similar-sized
// whole bodies for a later round.
// DESIGN (whole body as one helper): edge
// collection, the fixpoint and the three
// publications are one analysis; splitting
// the fixpoint from the publication would
// scatter the root category across files.
// The whole-body input is already exactly
// the caller's: the function slice in, the
// published thread-locals out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same slice. There is no return or continue
// in the span, and its one break exits the
// body's own fixpoint loop when nothing
// changed, so it is internal to the moved
// body. The closures capture only the body's
// own locals (the filter_map/map over
// statements and parameters, the find over
// fs, and the three .with setters capturing
// params/positions/variants by move into the
// assignment, as before).
// Free names via super::: types Expr, Func
// and Stmt, thread-locals ROOT_PARAMS,
// ROOT_POSITION and ROOT_VARIANTS.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{Expr, Func, Stmt, ROOT_PARAMS, ROOT_POSITION, ROOT_VARIANTS};

pub(crate) fn discover_root_params_dispatch(fs:&[Func]) {
use std::collections::{HashMap,HashSet};
fn ex(e:&Expr,out:&mut Vec<(String,usize,String,Vec<bool>)>) {match e {
    Expr::Call(id,args)=>{for(i,a)in args.iter().enumerate(){if let Expr::ByRef(v)=a {out.push((id.clone(),i,v.clone(),args.iter().map(|a|matches!(a,Expr::ByRef(_))).collect()));}ex(a,out);}},
    Expr::Seq(es)|Expr::ArrLit(es)|Expr::BlockLit(_,_,es)=>for e in es{ex(e,out);},
    Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b)|Expr::IdxCompound(_,a,_,b)=>{ex(a,out);ex(b,out);},
    Expr::Set(_,a)|Expr::LNot(a)|Expr::Index(_,a)=>ex(a,out),
    Expr::Index2(_,a,b)=>{ex(a,out);ex(b,out);},
    Expr::Index3(_,a,b,c)=>for e in [a,b,c]{ex(e,out);},
    Expr::Index4(_,a,b,c,d)=>for e in [a,b,c,d]{ex(e,out);},
    Expr::HashLit(es)=>for(a,b)in es{ex(a,out);ex(b,out);},
    Expr::Send(o,_,es)=>{ex(o,out);for e in es{ex(e,out);}},
    _=>{},
}}
fn st(ss:&[Stmt],out:&mut Vec<(String,usize,String,Vec<bool>)>) {for s in ss {match s {
    Stmt::Local(_,_,e)|Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::Ret(_,Some(e))|Stmt::CallStmt(_,e)|Stmt::SendStmt(_,e)|Stmt::SelfSet(_,_,e)|Stmt::HDel(_,_,e)|Stmt::HDelAt(_,_,e)|Stmt::HFill(_,_,e)|Stmt::HSetCaseMatch(_,_,e)|Stmt::AIns(_,_,e)|Stmt::ADel(_,_,e)|Stmt::AAdd(_,_,e)|Stmt::ASize(_,_,e)=>ex(e,out),
    Stmt::Print(_,es,_)=>for e in es{ex(e,out);},
    Stmt::ArrSet(_,_,a,b)|Stmt::HSet(_,_,a,b)|Stmt::AAddSub(_,_,a,b)|Stmt::ASizeSub(_,_,a,b)|Stmt::SendSet(_,a,_,b)=>{ex(a,out);ex(b,out);},
    Stmt::ArrSet2(_,_,a,b,c)|Stmt::AAddSub2(_,_,a,b,c)|Stmt::ASizeSub2(_,_,a,b,c)=>for e in [a,b,c]{ex(e,out);},
    Stmt::ArrSet3(_,_,a,b,c,d)|Stmt::AAddSub3(_,_,a,b,c,d)|Stmt::ASizeSub3(_,_,a,b,c,d)=>for e in [a,b,c,d]{ex(e,out);},
    Stmt::ArrSet4(_,_,a,b,c,d,e)=>for e in [a,b,c,d,e]{ex(e,out);},
    Stmt::HCopy(_,_,_,a,b)=>for e in [a,b].into_iter().flatten(){ex(e,out);},
    Stmt::AFill(_,_,a,b,c)=>{ex(a,out);for e in [b,c].into_iter().flatten(){ex(e,out);}},
    Stmt::If(_,c,a,b)=>{ex(c,out);st(a,out);st(b,out);},
    Stmt::While(_,c,b)|Stmt::ForEach(_,_,c,b, _)=>{ex(c,out);st(b,out);},
    Stmt::ForEachMulti(_,_,cs,b, _)=>{for c in cs {ex(c,out);}st(b,out);},
    Stmt::For(_,_,a,b,c,ss)=>{ex(a,out);ex(b,out);ex(c,out);st(ss,out);},
    Stmt::Switch(_,c,arms,other)=>{ex(c,out);for(_,_,b)in arms{st(b,out);}if let Some((_,b))=other{st(b,out);}},
    _=>{},
}}}
let mut roots:HashMap<String,HashSet<String>>=HashMap::new();
let mut edges=HashMap::new();
for f in fs {
    roots.insert(f.name.clone(),f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s{Some(id.clone())}else{None}).collect());
    let mut es=Vec::new();st(&f.stmts,&mut es);edges.insert(f.name.clone(),es);
}
let mut positions:HashMap<String,HashSet<usize>>=HashMap::new();
let mut variants=std::collections::BTreeSet::new();
loop {
    let mut changed=false;
    for f in fs {for(id,i,src,mask)in &edges[&f.name] {
        if roots[&f.name].contains(src) {if let Some(dst)=fs.iter().find(|v|v.name==*id) {if let Some(p)=dst.params.get(*i) {
            changed|=roots.get_mut(id).unwrap().insert(p.clone());
            positions.entry(id.clone()).or_default().insert(*i);
            variants.insert((id.clone(),mask.clone()));
        }}}
    }}
    if !changed{break;}
}
let mut params=HashMap::new();
for f in fs {
    params.insert(f.name.clone(),f.params.iter().enumerate().filter(|(i,_)|positions.get(&f.name).map_or(false,|is|is.contains(i))).map(|(_,p)|p.clone()).collect());
}
ROOT_PARAMS.with(|m|*m.borrow_mut()=params);
ROOT_POSITION.with(|m|*m.borrow_mut()=positions);
ROOT_VARIANTS.with(|m|*m.borrow_mut()=variants);
}
