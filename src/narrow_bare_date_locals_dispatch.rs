// narrow_bare_date_locals_dispatch,
// extracted from hbc.rs in round 287
// (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-286: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// narrow_bare_date_locals, one level
// shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move287.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 286:
// narrow_bare_date_locals is 54 lines (a
// one-line signature, a 52-line body and
// the closing brace) with one production
// call site, in real_main_prepare via
// super::; the wrapper keeps the name and
// signature exact, so the caller is
// unchanged. No unit test calls it directly.
// The span is the bare-date-local
// narrowing: a bare LOCAL whose first
// mention is an unconditional Date store
// (Date/SToD/hb_SToD/CToD call, a known
// date local, or either plus/minus an
// integer literal, including as a print
// item assignment) has its invisible NIL
// initializer replaced by SToD(""), so the
// slot is typed Date and the checker still
// rejects later non-Date stores. A bare
// local first assigned a string literal and
// consumed as a date-input string (CToD
// argument or SET DATE FORMAT / Set(4, ..)
// mask) is narrowed to a string slot the
// same way. Byref'd locals and unknown or
// control-flow first mentions fail closed.
// Thread-locals: the body only reads the
// DECIMAL_LOCAL_PROFILE and MACRO_CONTEXT
// profile gates in its early return. Both
// declarations stay in hbc.rs (they have
// many users that do not move together,
// lessons 30/285) and are read here via
// super::, in the same order, exactly once.
// Alternatives studied and left:
// propagate_switch_local and
// rewrite_field_stmts are 51,
// mark_dynplus_rec and
// prepare_variadic_headers are 50;
// real_main still needs a non-self-
// referential span; check_stmts still needs
// the enum-observe design; emit_asm_inner
// is the large remaining span.
// DESIGN (whole body as one helper): the
// gate, the nested date_producer/first_store
// helpers and the per-function scan are one
// pass over the same function list;
// splitting them would publish the known-set
// state for no gain. The whole-body input is
// already exactly the caller's: the function
// slice in, rewritten in place, nothing out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing
// the same slice. The early return is the
// function's own (the whole body moves, so
// it still returns from the same logical
// function); the other two returns are
// inside the nested helpers, which ride
// along. There is no break, and the three
// continues are internal to the body's own
// loops (print-item scan, local scan,
// date-input arm). The closures capture only
// body locals (byrefs, name, date_input),
// as before.
// Free names via super::: types Expr, Func
// and Stmt, fns expr_mentions, is_builtin,
// stmt_mentions and visit_stmts_ref, the
// expr_shape module, and the
// DECIMAL_LOCAL_PROFILE / MACRO_CONTEXT
// thread-locals.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{expr_mentions, expr_shape, is_builtin, stmt_mentions, visit_stmts_ref, Expr, Func, Stmt, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT};

pub(crate) fn narrow_bare_date_locals_dispatch(funcs:&mut [Func]) {
if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) { return; }
fn date_producer(e:&Expr,name:&str,known:&std::collections::HashSet<String>)->bool {
    if expr_mentions(e,name){return false;}
    match e {
        Expr::Call(id,_) => ["date","stod","hb_stod","ctod"].iter().any(|b|is_builtin(id,b)),
        Expr::Var(v) => known.contains(v),
        Expr::Bin('+'|'-',a,b) => date_producer(a,name,known) && matches!(b.as_ref(),Expr::Int(v) if v.parse::<i64>().is_ok()),
        _=>false,
    }
}
fn first_store(s:&Stmt,name:&str,known:&std::collections::HashSet<String>)->bool {
    match s {
        Stmt::Assign(_,id,e) if id==name => date_producer(e,name,known),
        Stmt::Print(_,es,_) => {
            for e in es {
                if !expr_mentions(e,name) { continue; }
                return matches!(e,Expr::Set(id,r) if id==name && date_producer(r,name,known));
            }
            false
        }
        _ => false,
    }
}
for f in funcs {
    let mut known=std::collections::HashSet::new();
    let mut byrefs=std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {if let Expr::ByRef(id)=e {byrefs.insert(id.clone());}});
    for i in 0..f.stmts.len() {
        let name=match &f.stmts[i] {Stmt::Local(_,id,Expr::Nil) if !byrefs.contains(id)=>id.clone(),_=>continue};
        let first=f.stmts[i+1..].iter().find(|s|stmt_mentions(s,&name));
        // Date-input strings: only a dominated literal first store and
        // a direct date consumer justify replacing the invisible NIL.
        // Subsequent non-string assignments remain a checker error.
        let mut date_input=false;
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{
            if let Expr::Call(id,args)=e {
                let value=if is_builtin(id,"set")&&expr_shape::set_date_mask_call(args){args.get(1)}else if is_builtin(id,"ctod"){args.first()}else{None};
                if matches!(value,Some(Expr::Var(v))if v==&name){date_input=true;}
            }
        });
        if date_input&&matches!(first,Some(Stmt::Assign(_,id,Expr::Str(_)))if id==&name) {
            if let Stmt::Local(_,_,e)=&mut f.stmts[i]{*e=Expr::Str(String::new());}
            continue;
        }
        if first.map_or(false,|s|first_store(s,&name,&known)) {
            if let Stmt::Local(_,_,e)=&mut f.stmts[i] {
                *e=Expr::Call("stod".to_string(),vec![Expr::Str(String::new())]);
                known.insert(name.clone());
            }
        }
    }
}
}
