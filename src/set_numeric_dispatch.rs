// set_numeric_dispatch, extracted from
// hbc.rs in round 296 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-295: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of set_numeric,
// one level shallower here). No blank
// lines, no column-0 lines, no line
// ending with a backslash (so no
// backslash continuation can be touched),
// no odd-quote lines and no raw or
// multiline string literals. The inverse
// check in move296.py re-indents and
// compares 0 lines different, before
// writing hbc.rs.
// Re-measured on the push-prep6 tree
// (197e71f plus the uncommitted rounds
// 292-295; rounds 278-291 already in
// remote as 4fd2940): set_numeric is 43
// lines (one-line signature, 41-line
// body, closing brace), the round-295
// candidate; lower_dyn_send,
// emit_class_runtime and
// bare_local_stores_only also measure 43
// each; real_main 407, check_stmts 970
// and emit_asm_inner 3,379 remain
// pending.
// Three production call sites, in
// cg_func_dispatch, escape_analysis_
// dispatch and real_main_pass1, which
// keep calling the hbc.rs wrapper with
// name and signature exact, so the
// callers are unchanged; one unit test
// (dyn_for_context_tests) also calls the
// wrapper. No recursion.
// The span publishes the per-function
// context sets the checker and codegen
// read while working on one function:
// SCALAR_DYN_EMPTY_LOCALS (Dyn locals
// born NIL or from the main argument and
// only ever stored proven scalar
// literals or scalar-string producers --
// concatenation of string leaves,
// hb_ps/hb_DirBase, the nwuid fallback
// shapes, Upper/Lower of a scalar
// string, Chr/Space of an integer --
// with any other store, For/ForEach/
// ForEachMulti counter use, byref/inc/
// set expression or codeblock mention
// removing the name), FOR_LOCAL_NAMES
// (declared locals no codeblock
// mentions), OBJ_DYN_SLOTS (from
// object_dyn_slots), NUM_LOCALS (from
// prescan_numeric) and STATIC_DYN
// (NIL statics that are not object
// module statics, plus root params).
// DESIGN (whole body as one helper): the
// five publishes are one context reset;
// splitting by set would scatter the
// reset order across files. The
// whole-body input is already exactly
// the caller's: the function.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same reference.
// There is no return, break or
// continue. The nested scalar_string fn,
// the scalar_literal closure and the
// visit_stmts_ref closures capture only
// the local sets being built and move
// with the body. The five thread-local
// declarations stay in hbc.rs (other
// code reads them; the round-292
// lesson); the body writes each exactly
// once, in the original order, via
// super::.
// Free names via super::: types Expr,
// Func, Stmt and Ty, fns visit_stmts_ref,
// is_builtin, expr_mentions,
// object_dyn_slots, prescan_numeric and
// root_param, modules builtin_names and
// module_static, and the thread-locals
// SCALAR_DYN_EMPTY_LOCALS,
// FOR_LOCAL_NAMES, OBJ_DYN_SLOTS,
// NUM_LOCALS and STATIC_DYN.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{
    builtin_names, expr_mentions, is_builtin, module_static, object_dyn_slots,
    prescan_numeric, root_param, visit_stmts_ref, Expr, Func, Stmt, Ty,
    FOR_LOCAL_NAMES, NUM_LOCALS, OBJ_DYN_SLOTS, SCALAR_DYN_EMPTY_LOCALS, STATIC_DYN,
};

pub(crate) fn set_numeric_dispatch(f: &Func) {
let mut scalar=std::collections::HashSet::new();
visit_stmts_ref(&f.stmts,&mut |st|if let Stmt::Local(_,v,e)=st {if matches!(e,Expr::Nil)||matches!(e,Expr::Call(id,_)if id=="hbc_main_arg"){scalar.insert(v.clone());}},&mut |_|{});
// Syntactic scalar producer proof only, never a speculative type check.
// String concatenation of measured string leaves/producers cannot install
// an array/object into an ordinary Dyn local. Variables/user calls remain
// excluded; arity and argument typing still run in the normal checker.
fn scalar_string(e:&Expr)->bool {match e {
    Expr::Str(_)=>true,
    Expr::Bin('+',a,b)=>scalar_string(a)&&scalar_string(b),
    Expr::Call(id,args) if ["hb_ps","hb_dirbase"].iter().any(|n|is_builtin(id,n))=>args.is_empty(),
    Expr::Call(id,args) if builtin_names::is_nwuid_fallback(id) => matches!(args.as_slice(), [] | [Expr::Nil | Expr::Int(_) | Expr::Var(_)]),
    Expr::Call(id,args) if ["upper","lower"].iter().any(|n|is_builtin(id,n))=>args.len()==1&&scalar_string(&args[0]),
    Expr::Call(id,args) if ["chr","space"].iter().any(|n|is_builtin(id,n))=>matches!(args.as_slice(),[Expr::Int(_)]),
    _=>false
}}
let scalar_literal=|e:&Expr|matches!(e,Expr::Nil|Expr::Int(_)|Expr::Float(..)|Expr::FloatV(..)|Expr::Str(_)|Expr::Log(_))||matches!(e,Expr::Call(id,_)if id=="hbc_main_arg")||scalar_string(e);
visit_stmts_ref(&f.stmts,&mut |st|match st {
    Stmt::Assign(_,v,e)|Stmt::Local(_,v,e) if !scalar_literal(e)=>{scalar.remove(v);},
    Stmt::For(_,v,..)|Stmt::ForEach(_,v,..)=>{scalar.remove(v);},
    Stmt::ForEachMulti(_,vs,..)=>{for v in vs {scalar.remove(v);}},
    _=>{}
},&mut |_|{});
visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|match e {
    Expr::ByRef(v)|Expr::Inc(v,..)|Expr::Set(v,_)=>{scalar.remove(v);},
    Expr::BlockLit(..)=>scalar.retain(|v|!expr_mentions(e,v)),
    _=>{}
});
SCALAR_DYN_EMPTY_LOCALS.with(|v|*v.borrow_mut()=scalar);
let mut locals=std::collections::HashSet::new();
visit_stmts_ref(&f.stmts,&mut |s|if let Stmt::Local(_,v,_)=s{locals.insert(v.clone());},&mut |_|{});
// Captures anywhere in the function are excluded, including a block
// created before the FOR and called indirectly from its body.
visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|if let Expr::BlockLit(..)=e{locals.retain(|v|!expr_mentions(e,v));});
FOR_LOCAL_NAMES.with(|m|*m.borrow_mut()=locals);
OBJ_DYN_SLOTS.with(|s| *s.borrow_mut()=object_dyn_slots(&f.stmts));
NUM_LOCALS.with(|s| *s.borrow_mut()=prescan_numeric(f));
STATIC_DYN.with(|s|{
    let mut roots:std::collections::HashSet<String>=f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s {if !matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_))){Some(id.clone())}else{None}}else{None}).collect();
    for p in &f.params {if root_param(&f.name,p){roots.insert(p.clone());}}
    *s.borrow_mut()=roots;
});
}
