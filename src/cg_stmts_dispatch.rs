// cg_stmts_dispatch, extracted from
// hbc.rs in round 309 (2026-12-14).
// Split of src/hbc.rs, same method
// as rounds 14-308: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of cg_stmts, one
// level shallower here). No exempt
// lines: no blank, column-0,
// backslash-ending, odd-quote or
// raw-string lines. The inverse
// check in move309.py re-indents
// and compares 0 lines different,
// before writing hbc.rs.
// Re-measured on the tree after
// round 308 (rewrite_field_expr
// split, uncommitted on f1f1a1be
// with rounds 307-308; remote main
// 906d01f7): cg_stmts at 37 lines
// is the largest whole body below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main (447-line span to its
// column-0 close), now without the
// tie that deferred it in round
// 308; next are validate_persistent
// and str_dyn_fail_helper at 36,
// then cg_sarr_index at 35.
// Audit (the round-308 deferral
// reasons, rechecked): this is the
// central statement dispatcher, 13
// parameters, 17 match arms calling
// 16 cg_stmt_* modules (the
// asize/ains/adel module twice: the
// Dyn-guarded ASize arm and the
// AIns/ADel arm), the shared-local
// collect emitted before every
// statement when shared_local is
// active, and the trace/overflow
// bookkeeping: the previous
// statement's overflow entry is
// closed at the top of the next
// iteration and after the loop
// (the `open` flag), traced
// statements get trace_location
// with the fname split at "__br",
// and every statement pushes its
// OVF_SITES entry (None when
// traced, Some with name/line when
// not) after setting CUR_STMT_LINE.
// It is separable cleanly with the
// whole-body pattern: no return,
// no break, no continue in code
// (the word `continue` appears only
// in the opening comment); three
// closures (the CUR_STMT_LINE set,
// the OVF_SITES push, and the
// ASize Dyn guard's env test), each
// capturing only parameters and
// body locals, moving verbatim.
// Thread-locals CUR_STMT_LINE and
// OVF_SITES are touched once each
// per statement, in the original
// order; their declarations stay in
// hbc.rs and resolve via super::.
// Mutual recursion is unchanged:
// the cg_stmt_* arm modules call
// the hbc.rs cg_stmts wrapper for
// nested bodies, exactly as every
// other caller does, so no call
// site anywhere is touched.
// hbc.rs keeps a 3-line wrapper
// with the signature intact.
// DESIGN (whole body as one
// helper): the per-statement
// bookkeeping and the arm dispatch
// share the `open` flag and the
// loop index; splitting the
// bookkeeping from the match would
// publish that state for no gain.
// The whole-body input is already
// exactly the caller's: thirteen
// parameters in, nothing out.
// EQUIVALENCE: statements are
// visited in the original order
// exactly once, with the same
// collect, overflow-close, trace
// and OVF_SITES effects per
// statement; nothing is evaluated
// in the caller beyond passing the
// same thirteen arguments.
// Free names via super::: the
// types Stmt, CgLocal, Sig,
// Target, CgFrame and Ty; the fns
// stmt_line and trace_location;
// the thread-locals CUR_STMT_LINE
// and OVF_SITES; and the modules
// shared_local, ovf_stmt_end,
// stmt_may_raise_or_call and the
// 16 cg_stmt_* arm modules.

use super::{
    cg_stmt_aadd, cg_stmt_afill, cg_stmt_arrset, cg_stmt_asize_ains_adel,
    cg_stmt_asize_sub, cg_stmt_assign, cg_stmt_catchbind_break,
    cg_stmt_exit_loop_memvar, cg_stmt_for, cg_stmt_foreach,
    cg_stmt_foreach_multi, cg_stmt_hash, cg_stmt_if_while,
    cg_stmt_print_ret_switch, cg_stmt_send_local, cg_stmt_try,
    ovf_stmt_end, shared_local, stmt_line, stmt_may_raise_or_call,
    trace_location, CgFrame, CgLocal, Sig, Stmt, Target, Ty, CUR_STMT_LINE,
    OVF_SITES,
};

pub(crate) fn cg_stmts_dispatch(stmts: &[Stmt], env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
// The arms below `continue`, so a statement's overflow entry is closed
// at the top of the next iteration and after the loop.
let mut open = false;
for (si, s) in stmts.iter().enumerate() {
    if shared_local::active() {out.push_str("    call hbc_sarr_collect\n");}
    if open { ovf_stmt_end::ovf_stmt_end(strs); }
    let traced = stmt_may_raise_or_call::stmt_may_raise_or_call(s, env, sigs);
    CUR_STMT_LINE.with(|c| c.set(stmt_line(s)));
    let name = fname.split("__br").next().unwrap_or(fname);
    if traced {
        trace_location(name, stmt_line(s), strs, out);
    }
    OVF_SITES.with(|v| v.borrow_mut().push(if traced { None } else { Some((name.to_string(), stmt_line(s), None)) }));
    open = true;
    match s {
        Stmt::SendStmt(..) | Stmt::SelfSet(..) | Stmt::SendSet(..) | Stmt::CallStmt(..) | Stmt::Static(..) | Stmt::Local(..) => { cg_stmt_send_local::cg_stmt_send_local(stmts, si, s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::Print(..) | Stmt::Ret(..) | Stmt::Switch(..) => { cg_stmt_print_ret_switch::cg_stmt_print_ret_switch(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::If(..) | Stmt::While(..) => { cg_stmt_if_while::cg_stmt_if_while(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::For(..) => { cg_stmt_for::cg_stmt_for(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::ForEach(..) => { cg_stmt_foreach::cg_stmt_foreach(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::ForEachMulti(..) => { cg_stmt_foreach_multi::cg_stmt_foreach_multi(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::Try(..) => { cg_stmt_try::cg_stmt_try(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::CatchBind(..) | Stmt::Break(..) => { cg_stmt_catchbind_break::cg_stmt_catchbind_break(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::Exit(..) | Stmt::Loop(..) | Stmt::MemvarUse(..) | Stmt::MemvarDecl(..) | Stmt::MemvarSet(..) => { cg_stmt_exit_loop_memvar::cg_stmt_exit_loop_memvar(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::Assign(..) => { cg_stmt_assign::cg_stmt_assign(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::AAdd(..) => { cg_stmt_aadd::cg_stmt_aadd(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::ASize(_, id, _) if env.iter().any(|v| v.name == *id && v.ty == Ty::Dyn) => { cg_stmt_asize_ains_adel::cg_stmt_asize_ains_adel(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::AIns(..) | Stmt::ADel(..) => { cg_stmt_asize_ains_adel::cg_stmt_asize_ains_adel(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::AFill(..) => { cg_stmt_afill::cg_stmt_afill(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::ASize(..) | Stmt::AAddSub(..) | Stmt::ASizeSub(..) | Stmt::AAddSub2(..) | Stmt::ASizeSub2(..) | Stmt::AAddSub3(..) | Stmt::ASizeSub3(..) => { cg_stmt_asize_sub::cg_stmt_asize_sub(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::HSet(..) | Stmt::HMerge(..) | Stmt::HCopy(..) | Stmt::HSetCaseMatch(..) | Stmt::HDel(..) | Stmt::HClear(..) | Stmt::HFill(..) | Stmt::HDelAt(..) => { cg_stmt_hash::cg_stmt_hash(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
        Stmt::ArrSet(..) | Stmt::ArrSet2(..) | Stmt::ArrSet3(..) | Stmt::ArrSet4(..) => { cg_stmt_arrset::cg_stmt_arrset(s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names); }
    }
}
if open { ovf_stmt_end::ovf_stmt_end(strs); }
}
