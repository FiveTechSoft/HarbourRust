// proc_metadata_needed_dispatch,
// extracted from hbc.rs in round
// 316 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-315: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// proc_metadata_needed, one level
// shallower here). The inverse
// check in move316.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree after
// round 315 (mark_stod_argv
// split, uncommitted on
// f1f1a1be with rounds 307-315;
// remote main 906d01f7): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), three whole bodies
// tie at 32 lines:
// proc_metadata_needed,
// cg_data_value and
// bare_block_locals, then
// lift_thread_blocks at 31.
// Chosen from the tie as the
// smallest blast radius
// (precedent round 308):
// cg_data_value is DATA-slot
// code generation with some
// fourteen free names including
// fresh_lbl and method_arrays,
// and bare_block_locals rewrites
// the statement list of every
// function; this one is a pure
// read-only predicate over the
// checked program. Both others
// are deferred.
// What it does: it is the
// program-wide fail-closed proof
// that lets code generation skip
// the per-statement proc-line
// stores. Metadata stays enabled
// when there are externs, or
// when any function contains a
// node that could invoke stack
// introspection: a procname,
// procline or eval builtin call,
// a call that is neither a
// direct user function nor one
// of the 39 listed safe
// builtins, or any expression
// or statement kind outside the
// explicitly walked set (a
// future kind lands in the
// conservative true arm).
// Literals, variables, binary,
// comparison and logical
// operators, negation and
// assignment expressions are
// walked through; local, static,
// assign, call, print, return,
// if, while, for, try and break
// statements recurse into their
// parts; catch-bind, exit and
// loop need nothing. The caller
// stores the verdict in
// PROC_METADATA_LINES, which
// stays in hbc.rs.
// AUDIT: one early return,
// inside the nested expr helper
// (the procname/procline/eval
// arm), equivalent here; no
// break or continue. The two
// nested fn items expr and
// stmts cannot capture, and
// recurse only into themselves
// and each other, in the same
// order; closures capture only
// the nested helpers' own
// parameters (funcs, id). No
// direct thread-local or static
// access: shared state is read
// only inside is_builtin, called
// the same number of times in
// the same short-circuit order.
// Free names: Func, Expr, Stmt
// and is_builtin, all via
// super::; their declarations
// stay where they were. The
// one call site in real_main
// keeps calling the hbc.rs
// wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the expr and stmts
// walkers and the safe-builtin
// list are one proof; splitting
// them would publish the
// walkers for no gain. The
// whole-body input is already
// exactly the caller's: the
// function list and whether
// externs exist, verdict out.
// EQUIVALENCE: the same nodes
// are walked in the same order,
// the same calls short-circuit
// the same way, and the same
// verdict reaches
// PROC_METADATA_LINES, as
// before.

use super::{is_builtin, Expr, Func, Stmt};

pub(crate) fn proc_metadata_needed_dispatch(funcs: &[Func], externs: bool) -> bool {
fn expr(e: &Expr, funcs: &[Func]) -> bool {
    match e {
        Expr::Int(_) | Expr::Float(..) | Expr::Str(_) | Expr::Log(_) | Expr::Nil | Expr::Var(_) => false,
        Expr::Bin(_,a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => expr(a,funcs)||expr(b,funcs),
        Expr::LNot(a) | Expr::Set(_,a) => expr(a,funcs),
        Expr::Call(id,args) => {
            if ["procname", "procline", "eval"].iter().any(|n|is_builtin(id,n)) { return true; }
            let direct = funcs.iter().any(|f| f.name == *id);
            let safe_builtin = ["str", "len", "hb_ntos", "chr", "asc", "replicate", "space", "strtran", "substr", "upper", "lower", "left", "right", "at", "trim", "ltrim", "rtrim", "alltrim", "int", "abs", "padr", "valtype", "hb_eol", "empty", "round", "min", "max", "qout", "qqout", "outstd", "outerr", "padc", "rat", "stuff", "isdigit", "isalpha", "isupper", "islower", "strzero"].iter().any(|n|is_builtin(id,n));
            (!direct && !safe_builtin) || args.iter().any(|a|expr(a,funcs))
        }
        _ => true,
    }
}
fn stmts(ss:&[Stmt],funcs:&[Func])->bool {
    ss.iter().any(|s|match s {
        Stmt::Local(_,_,e)|Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::CallStmt(_,e) => expr(e,funcs),
        Stmt::Print(_,es,_) => es.iter().any(|e|expr(e,funcs)),
        Stmt::Ret(_,e) => e.as_ref().map_or(false,|e|expr(e,funcs)),
        Stmt::If(_,e,a,b) => expr(e,funcs)||stmts(a,funcs)||stmts(b,funcs),
        Stmt::While(_,e,b) => expr(e,funcs)||stmts(b,funcs),
        Stmt::For(_,_,a,b,c,ss) => expr(a,funcs)||expr(b,funcs)||expr(c,funcs)||stmts(ss,funcs),
        Stmt::Try(_,b,c,f) => stmts(b,funcs)||c.as_ref().map_or(false,|(_,cb)|stmts(cb,funcs))||f.as_ref().map_or(false,|fb|stmts(fb,funcs)),
        Stmt::CatchBind(..) => false,
        Stmt::Break(_,e) => expr(e,funcs),
        Stmt::Exit(_)|Stmt::Loop(_) => false,
        _ => true,
    })
}
externs || funcs.iter().any(|f| stmts(&f.stmts,funcs))
}
