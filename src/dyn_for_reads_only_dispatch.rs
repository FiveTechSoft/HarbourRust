// dyn_for_reads_only_dispatch,
// extracted from hbc.rs in round
// 346 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-345: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// dyn_for_reads_only, one level
// shallower here). The inverse
// check in move346.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// TENTH and LAST round of batch
// 337-346, accumulated uncommitted
// on e2cfbbc9 plus the rounds
// 337-345 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after this round; the
// chain stops here.
// Re-measured on that tree (hbc.rs
// 9,886 lines; census346.log in
// ~/workspace/hr-gate346/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at
// 24, receiver_pin_class stands
// alone at 23, method_lookup, main,
// free_vars, cg_num and
// cg_f64_operand tie at 21, and
// unify_ret, expr_uses_dbf,
// dyn_for_reads_only and
// cg_dyn_minmax tie at 20.
// dyn_for_reads_only goes next as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair rewrites
// the whole emitted assembly for
// threaded programs, and its Windows
// leg is only reached on the Windows
// target; receiver_pin_class reads
// the CLASSES table and is called
// from the checker, the pin pass and
// method-results; method_lookup also
// reads CLASSES and is called from
// checker, codegen and method-
// results; main is the process entry
// point with the borrow-retry child-
// process dance; free_vars is called
// from the checker and block-body
// analysis; cg_num, cg_f64_operand
// and cg_dyn_minmax emit assembly
// (fresh labels, numeric-local
// lowering) from codegen call sites;
// unify_ret reads three thread-
// locals and the method-results
// state from four checker return
// sites; expr_uses_dbf is the DBF-
// detection predicate behind
// stmts_use_dbf, whose answer gates
// the DBF runtime for the whole
// program. This predicate has one
// external call site
// (check_stmt_ret_for, the Dyn FOR
// counter reuse gate) plus the two
// dyn_for_context_tests unit
// asserts in hbc.rs, and only ever
// reads the body and TO expression
// it is handed.
// What it does: answer whether a
// Dyn local reused as a FOR counter
// is only read, never written, by
// the loop body and the TO
// expression. The expr pass clears
// ok on a Set, Inc or ByRef of the
// name, or a block literal
// mentioning it; the stmt pass
// clears targets when an Assign,
// Local, Static, For, ForEach,
// ForEachMulti or ArrSet targets
// the name, exempts Print, Ret, If,
// While, Exit, Loop and CallStmt
// (their nested statements and
// expressions are still visited),
// and clears targets on any other
// statement kind that mentions the
// name at all - so a Try, Switch,
// AAdd or ArrSet2 that merely reads
// the counter also answers false.
// AUDIT: the return type is bool
// and there is no return, break or
// continue in the body; the final
// ok&&targets is the tail value, so
// the wrapper tail call is exact on
// every path. The expr closure
// captures ok mutably and name by
// reference and moves with the
// body, as do the stmt closure
// (capturing targets mutably and
// name) and the two empty closures
// handed to visit_stmts_ref. No
// nested fn and no recursion into
// dyn_for_reads_only itself. No
// thread-local or static is read
// or written and no declaration
// moves. Free names via super:::
// the types Expr and Stmt and the
// fns expr_mentions, stmt_mentions,
// visit_expr_ref and
// visit_stmts_ref, each called in
// the same order and number of
// times as before. The one external
// call site and the unit tests keep
// calling the hbc.rs wrapper with
// name and signature exact, so the
// callers are unchanged.
// DESIGN (whole body as one
// helper): the expr pass and the
// stmt pass share the name and the
// two flags they clear; splitting
// an arm out would publish a
// partial gate for no gain. The
// whole-body input is already
// exactly the caller's: the body,
// the TO expression and the counter
// name in, the reads-only answer
// out.
// EQUIVALENCE: the same bodies and
// TO expressions answer reads-only
// and the same writes and mentions
// answer false, exactly as before,
// so the same Dyn counters are
// reused and the same ones are
// rejected.

use super::{expr_mentions, stmt_mentions, visit_expr_ref, visit_stmts_ref, Expr, Stmt};

pub(crate) fn dyn_for_reads_only_dispatch(body:&[Stmt],end:&Expr,name:&str)->bool {
let mut ok=true;
let mut expr=|e:&Expr| {match e {
    Expr::Set(v,_)|Expr::Inc(v,_,_)|Expr::ByRef(v) if v==name=>ok=false,
    Expr::BlockLit(..) if expr_mentions(e,name)=>ok=false,
    _=>{}
}};
visit_expr_ref(end,&mut expr);
visit_stmts_ref(body,&mut |_|{},&mut expr);
let mut targets=true;
visit_stmts_ref(body,&mut |st| {match st {
    Stmt::Assign(_,v,_)|Stmt::Local(_,v,_)|Stmt::Static(_,v,_)=>if v==name{targets=false;},
    Stmt::For(_,v,_,_,_,_)|Stmt::ForEach(_,v,_,_, _)=>if v==name{targets=false;},
    Stmt::ForEachMulti(_,vs,_,_, _)=>if vs.iter().any(|v| v==name){targets=false;},
    Stmt::Print(..)|Stmt::Ret(..)|Stmt::If(..)|Stmt::While(..)|Stmt::Exit(..)|Stmt::Loop(..)|Stmt::CallStmt(..)=>{},
    Stmt::ArrSet(_,v,_,_)=>if v==name{targets=false;},
    _=>if stmt_mentions(st,name){targets=false;},
}},&mut |_|{});
ok&&targets
}
