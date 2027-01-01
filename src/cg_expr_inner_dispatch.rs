// cg_expr_inner_dispatch, extracted from
// hbc.rs in round 269 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-268: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of cg_expr_inner, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move269.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 268: cg_expr_inner is
// 141 lines (body 139) with seven call lines:
// one in hbc.rs (in cg_expr, after its min/max
// pre-pass and before its operr rewrite) plus
// six in extracted modules (method_valtype,
// cg_dispbox, cg_dyn_send, cg_send twice,
// cg_seq_set_self), all importing cg_expr_inner
// via super:: and keeping resolving to the
// wrapper below. No direct recursion inside the
// span; the arms call the cg_* builtin modules,
// which may call back into cg_expr /
// cg_expr_inner through the same wrapper,
// exactly as before.
// The span is the whole expression dispatcher:
// the three shared_local pre-checks (constructor,
// literal, optional, each returning early) and
// then the single match over Expr with 130 arm
// lines, 102 handles guards into the already
// extracted cg_* modules and 28 unreachable
// fallthrough arms naming their owner module.
// Alternatives studied and left: real_main (393)
// still needs a non-self-referential span (pos
// borrows args / default_output); check_stmts
// (935) still needs the enum-observe design for
// its post-match observe; check_block_body_inner
// (128, one call line in its check_block_body
// wrapper) is a clean whole-body candidate but
// smaller; stmt_mentions (104) and emit_block
// (88) are smaller still. cg_expr_inner goes now
// because it is the largest remaining clean
// whole-body candidate, like build_class_table
// (round 268) and the whole-body rounds before.
// DESIGN (whole body as one helper): the guard
// order IS the dispatch contract (for example
// cg_lnot_dyn before cg_lnot, cg_var memvar
// before cg_var, cg_dyn_send before cg_send,
// the Call families in their fixed sequence,
// cg_generic_call_builtins last before its
// unreachable), so splitting the match would
// scatter that order across files and risk
// reordering guards. Moving the whole body
// keeps every arm, guard and unreachable in the
// original sequence; the handles of the cg_*
// modules resolve via super:: to the same
// modules, unchanged. The caller keeps the fn
// name and type all seven call lines use and
// one delegating line.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. The 3 returns (the
// shared_local pre-checks) keep their
// destination: returning from the helper
// returns from the wrapper at the same point,
// before the match, exactly as before; there
// is no break or continue. No thread-locals are
// read or written directly in the span;
// fresh_lbl (the shared-optional label) is the
// same fn via super::, and the cg_* arms keep
// their own effects. Side effects are only the
// emitted assembly in out and the string table
// in strs, as before. Closures in the span
// capture only locals of the span itself.
// FREE NAMES: 94 modules (shared_local plus 93
// cg_* arm modules), fn fresh_lbl, types
// CgLocal, Expr, Sig, Target. All resolve via
// super::. NAME SHARING: module and fn share
// the name, so the caller qualifies to the
// module path (round-200 precedent).

use super::{
    cg_abs_dyn, cg_afill_array_builtins, cg_altd_blocknil,
    cg_array_builtins, cg_asc, cg_asc_dyn, cg_bin_builtins,
    cg_bin_expr, cg_bit_misc_builtins, cg_blocklit,
    cg_cell_inc_builtins, cg_char_builtins, cg_ctod, cg_darrnew,
    cg_date_math_builtins, cg_date_time, cg_dbf_result,
    cg_default_builtins, cg_descend, cg_dirmake, cg_dispbox,
    cg_dyn_send, cg_dynchain, cg_errorlevel,
    cg_eval_pcount_builtins, cg_fclose, cg_fcreate_fopen,
    cg_file, cg_fread, cg_freadstr, cg_fwrite,
    cg_generic_call_builtins, cg_hash_builtins,
    cg_hash_scan_builtins, cg_hb_atokens, cg_hb_cstr,
    cg_hb_flink, cg_hb_isstring, cg_hb_jsondecode,
    cg_hb_jsonencode, cg_hb_memoread, cg_hb_ntos_f64,
    cg_hb_sha1, cg_hbc_main_arg, cg_hbc_quit,
    cg_hbc_set_century, cg_hbc_set_datefmt, cg_hbc_set_decimals,
    cg_hbc_set_epoch, cg_hbc_set_fixed, cg_hrbase_wait, cg_iif,
    cg_inc, cg_index_builtins, cg_inkey, cg_int,
    cg_is_output_call, cg_isnumeric_isarray, cg_land_lor_cmp,
    cg_len_builtins, cg_lnot, cg_lnot_dyn, cg_log,
    cg_macro_eval, cg_memvar_read, cg_minmax_dyn,
    cg_mod_chr_round_builtins, cg_mutex_builtins, cg_mvexist,
    cg_mvput, cg_nil, cg_ntos_dyn, cg_num_at_builtins,
    cg_pad_val_builtins, cg_padr, cg_send, cg_seq_set_self,
    cg_set, cg_set_date_mask, cg_setcentury, cg_setcursor,
    cg_str_builtins, cg_str_dyn, cg_str_f64, cg_str_hbntos,
    cg_str_transform_builtins, cg_strtran_space_builtins,
    cg_substr, cg_thread_builtins, cg_threadstart_builtins,
    cg_transform, cg_valtype, cg_var, shared_local, fresh_lbl,
    CgLocal, Expr, Sig, Target, is_builtin,
};

pub(crate) fn cg_expr_inner_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
if shared_local::active() && shared_local::constructor(e).is_some(){shared_local::emit_constructor(e,strs,out);return;}
if shared_local::active() && shared_local::literal(e) {shared_local::emit_literal(e,strs,out);return;}
if let Some(p)=shared_local::optional(e) {
    let v=env.iter().rev().find(|v|v.name==p).expect("shared optional");let k=fresh_lbl();
    out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    cmp $1, %rax\n    jne .Lsharedopt{k}\n",v.off,v.off-8));
    shared_local::emit_literal(&Expr::DArrNew,strs,out);out.push_str(&format!(".Lsharedopt{k}:\n"));return;
}
match e {
    Expr::Seq(es) if cg_seq_set_self::handles_seq() => { cg_seq_set_self::cg_seq_builtin(es, env, sigs, strs, out, target); }
    Expr::Seq(_) => unreachable!("seq handled by cg_seq_set_self"),
    Expr::Set(id, rhs) if cg_seq_set_self::handles_set() => { cg_seq_set_self::cg_set_builtin(id, rhs, env, sigs, strs, out, target); }
    Expr::Set(_, _) => unreachable!("set handled by cg_seq_set_self"),
    Expr::SelfObj if cg_seq_set_self::handles_selfobj() => { cg_seq_set_self::cg_selfobj_builtin(env, out); }
    Expr::SelfObj => unreachable!("selfobj handled by cg_seq_set_self"),
    Expr::SelfGet(name) if cg_seq_set_self::handles_selfget() => { cg_seq_set_self::cg_selfget_builtin(name, e, env, sigs, strs, out, target); }
    Expr::SelfGet(_) => unreachable!("selfget handled by cg_seq_set_self"),
    Expr::Call(id, a) if cg_dynchain::handles(id) => { cg_dynchain::cg_dynchain_builtin(id, a, env, sigs, strs, out, target); }
    Expr::Send(recv, name, _) if cg_dyn_send::handles(name) => { cg_dyn_send::cg_dyn_send_builtin(recv, name, env, sigs, strs, out, target); }
    Expr::Send(recv, name, args) if cg_send::handles() => { cg_send::cg_send_builtin(recv, name, args, e, env, sigs, strs, out, target); }
    Expr::Send(_, _, _) => unreachable!("send handled by cg_send"),
    Expr::ByRef(_) => unreachable!("`@` arguments are emitted at the call site"),
    Expr::RefEval(_) => unreachable!("checked: `(@x)` sends raise before receiver emission"),
    Expr::FuncRef(_) => unreachable!("`@f()` is marshaled by the hb_threadStart call site"),
    Expr::Int(v) if cg_int::handles() => { cg_int::cg_int_builtin(v, out); }
    Expr::Int(_) => unreachable!("int handled by cg_int"),
    Expr::Float(..) | Expr::FloatV(..) => unreachable!("floats load through cg_f64_load (xmm0/rdi), never the rax/rdx channel"),
    Expr::Nil if cg_nil::handles() => { cg_nil::cg_nil_builtin(out); }
    Expr::Nil => unreachable!("nil handled by cg_nil"),
    Expr::Str(_) => unreachable!("string literals are emitted via cg_str_ref"),
    Expr::Log(b) if cg_log::handles() => { cg_log::cg_log_builtin(b, out); }
    Expr::Log(_) => unreachable!("log handled by cg_log"),
    Expr::LNot(a) if cg_lnot_dyn::handles(a, env, sigs, target) => { cg_lnot_dyn::cg_lnot_dyn_builtin(a, env, sigs, strs, out, target); }
    Expr::LNot(a) if cg_lnot::handles() => { cg_lnot::cg_lnot_builtin(a, env, sigs, strs, out, target); }
    Expr::LNot(_) => unreachable!("lnot handled by cg_lnot"),
    Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) if cg_land_lor_cmp::handles() => { cg_land_lor_cmp::cg_land_lor_cmp_builtin(e, env, sigs, strs, out, target); }
    Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) => unreachable!("land/lor/cmp handled by cg_land_lor_cmp"),
    Expr::Inc(id, delta, prefix) if cg_inc::handles() => { cg_inc::cg_inc_builtin(id, delta, prefix, env, out); }
    Expr::Inc(..) => unreachable!("inc handled by cg_inc"),
    Expr::Var(id) if cg_var::handles_memvar(id, env) => { cg_var::cg_var_memvar_builtin(id, strs, out); }
    Expr::Var(id) if cg_var::handles() => { cg_var::cg_var_builtin(id, env, out); }
    Expr::Var(_) => unreachable!("var handled by cg_var"),
    Expr::Call(id, args) if cg_dbf_result::handles(id) => { cg_dbf_result::cg_dbf_result_builtin(id, args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_iif::handles(id) => { cg_iif::cg_iif_builtin(e, args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_hb_isstring::handles(id) => { cg_hb_isstring::cg_hb_isstring_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_isnumeric_isarray::handles(id) => { cg_isnumeric_isarray::cg_isnumeric_isarray_builtin(id, args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_valtype::handles(id) => { cg_valtype::cg_valtype_builtin(id, args, e, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_default_builtins::handles(id) => { cg_default_builtins::cg_default_builtin(id, args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_abs_dyn::handles(id, args, env, sigs) => { cg_abs_dyn::cg_abs_dyn_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_minmax_dyn::handles(id, args, e, env, sigs) => { cg_minmax_dyn::cg_minmax_dyn_builtin(id, args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_str_dyn::handles(id, args, env, sigs) => { cg_str_dyn::cg_str_dyn_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_str_f64::handles(id, args, env, sigs) => { cg_str_f64::cg_str_f64_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_hb_ntos_f64::handles(id, args, env, sigs) => { cg_hb_ntos_f64::cg_hb_ntos_f64_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_ntos_dyn::handles(id, args, env, sigs) => { cg_ntos_dyn::cg_ntos_dyn_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id,args) if cg_hb_cstr::handles(id) => { cg_hb_cstr::cg_hb_cstr_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id, args) if cg_str_hbntos::handles(id) => { cg_str_hbntos::cg_str_hbntos_builtin(id, args, env, sigs, strs, out, target); }
    Expr::Call(id,args) if cg_substr::handles(id) => { cg_substr::cg_substr_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_padr::handles(id) => { cg_padr::cg_padr_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,_) if cg_date_time::handles(id) => { cg_date_time::cg_date_time_builtin(id, out); }
    Expr::Call(id, args) if cg_errorlevel::handles(id) => { cg_errorlevel::cg_errorlevel_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id, args) if cg_descend::handles(id) => { cg_descend::cg_descend_builtin(args, env, sigs, strs, out, target); }
    Expr::Call(id,args) if cg_hb_atokens::handles(id) => { cg_hb_atokens::cg_hb_atokens_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hb_jsonencode::handles(id) => { cg_hb_jsonencode::cg_hb_jsonencode_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hb_jsondecode::handles(id) => { cg_hb_jsondecode::cg_hb_jsondecode_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_ctod::handles(id) => { cg_ctod::cg_ctod_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hb_flink::handles(id) => { cg_hb_flink::cg_hb_flink_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_transform::handles(id) => { cg_transform::cg_transform_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hb_sha1::handles(id) => { cg_hb_sha1::cg_hb_sha1_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hrbase_wait::handles(id) => { cg_hrbase_wait::cg_hrbase_wait_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hbc_set_decimals::handles(id) => { cg_hbc_set_decimals::cg_hbc_set_decimals_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hbc_set_datefmt::handles(id) => { cg_hbc_set_datefmt::cg_hbc_set_datefmt_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,_) if cg_altd_blocknil::handles(id) => { cg_altd_blocknil::cg_altd_blocknil_builtin(out); }
    Expr::Call(id, args) if cg_hbc_main_arg::handles(id) => { cg_hbc_main_arg::cg_hbc_main_arg_builtin(args, out); }
    Expr::Call(id, _) if cg_hbc_quit::handles(id) => { cg_hbc_quit::cg_hbc_quit_builtin(out); }
    Expr::Call(id,args) if cg_hbc_set_epoch::handles(id) => { cg_hbc_set_epoch::cg_hbc_set_epoch_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hbc_set_century::handles(id) => { cg_hbc_set_century::cg_hbc_set_century_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_setcentury::handles(id) => { cg_setcentury::cg_setcentury_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_set_date_mask::handles(id,args) => { cg_set_date_mask::cg_set_date_mask_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hbc_set_fixed::handles(id,args) => { cg_hbc_set_fixed::cg_hbc_set_fixed_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_set::handles(id) => { cg_set::cg_set_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_setcursor::handles(id) => { cg_setcursor::cg_setcursor_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_inkey::handles(id) => { cg_inkey::cg_inkey_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_dirmake::handles(id) => { cg_dirmake::cg_dirmake_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_file::handles(id) => { cg_file::cg_file_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_fread::handles(id) => { cg_fread::cg_fread_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_dispbox::handles(id) => { cg_dispbox::cg_dispbox_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_fcreate_fopen::handles(id) => { cg_fcreate_fopen::cg_fcreate_fopen_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_fwrite::handles(id) => { cg_fwrite::cg_fwrite_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if is_builtin(id,"ferase") || is_builtin(id,"frename") || is_builtin(id,"dirremove") || is_builtin(id,"dirchange") => { cg_fclose::cg_admin_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if is_builtin(id,"hb_flock") || is_builtin(id,"hb_funlock") => { cg_fclose::cg_lock_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if is_builtin(id,"fseek") || is_builtin(id,"fcommit") => { cg_fclose::cg_position_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_fclose::handles(id) => { cg_fclose::cg_fclose_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hb_memoread::handles(id) => { cg_hb_memoread::cg_hb_memoread_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_freadstr::handles(id) => { cg_freadstr::cg_freadstr_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_str_builtins::handles(id) => { cg_str_builtins::cg_str_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_char_builtins::handles(id) => { cg_char_builtins::cg_char_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_bin_builtins::handles(id) => { cg_bin_builtins::cg_bin_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_str_transform_builtins::handles(id) => { cg_str_transform_builtins::cg_str_transform_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_num_at_builtins::handles(id) => { cg_num_at_builtins::cg_num_at_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id, args) if cg_is_output_call::handles(id) => { cg_is_output_call::cg_is_output_call_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id, args) if cg_asc_dyn::handles(id, args, env, sigs) => { cg_asc_dyn::cg_asc_dyn_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id, args) if cg_asc::handles(id) => { cg_asc::cg_asc_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_strtran_space_builtins::handles(id) => { cg_strtran_space_builtins::cg_strtran_space_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_memvar_read::handles(id) => { cg_memvar_read::cg_memvar_read_builtin(args,strs,out); }
    Expr::Call(id,args) if cg_mvput::handles(id) => { cg_mvput::cg_mvput_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_mvexist::handles(id) => { cg_mvexist::cg_mvexist_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_macro_eval::handles(id) => { cg_macro_eval::cg_macro_eval_builtin(args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_pad_val_builtins::handles(id) => { cg_pad_val_builtins::cg_pad_val_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_array_builtins::handles(id) => { cg_array_builtins::cg_array_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_date_math_builtins::handles(id) => { cg_date_math_builtins::cg_date_math_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_mod_chr_round_builtins::handles(id) => { cg_mod_chr_round_builtins::cg_mod_chr_round_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_len_builtins::handles(id) => { cg_len_builtins::cg_len_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hash_builtins::handles(id) => { cg_hash_builtins::cg_hash_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_threadstart_builtins::handles(id) => { cg_threadstart_builtins::cg_threadstart_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_thread_builtins::handles(id) => { cg_thread_builtins::cg_thread_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_mutex_builtins::handles(id) => { cg_mutex_builtins::cg_mutex_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_hash_scan_builtins::handles(id) => { cg_hash_scan_builtins::cg_hash_scan_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_afill_array_builtins::handles(id) => { cg_afill_array_builtins::cg_afill_array_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_bit_misc_builtins::handles(id) => { cg_bit_misc_builtins::cg_bit_misc_builtin(id,args,env,sigs,strs,out,target); }
    Expr::DArrNew if cg_darrnew::handles() => { cg_darrnew::cg_darrnew_builtin(out); }
    Expr::DArrNew => unreachable!("darrnew handled by cg_darrnew"),
    Expr::HashLit(_) => unreachable!("hash literals are emitted in statement position (local/assign initializers)"),
    Expr::BlockLit(id, _, _) if cg_blocklit::handles_closure(id) => { cg_blocklit::cg_blocklit_closure_builtin(id, env, out); }
    Expr::BlockLit(id, _, _) if cg_blocklit::handles() => { cg_blocklit::cg_blocklit_builtin(id, out); }
    Expr::BlockLit(_, _, _) => unreachable!("blocklit handled by cg_blocklit"),
    Expr::Call(id,args) if cg_eval_pcount_builtins::handles(id) => { cg_eval_pcount_builtins::cg_eval_pcount_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_cell_inc_builtins::handles(id) => { cg_cell_inc_builtins::cg_cell_inc_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(id,args) if cg_generic_call_builtins::handles(id) => { cg_generic_call_builtins::cg_generic_call_builtin(id,args,env,sigs,strs,out,target); }
    Expr::Call(_, _) => unreachable!("generic call handled by cg_generic_call_builtins"),
    Expr::ArrLit(_) => unreachable!("array literals are emitted via cg_array_value"),
    Expr::IdxCompound(id, ie, op, re) if cg_index_builtins::handles() => { cg_index_builtins::cg_idx_compound_builtin(id, ie, op, re, env, sigs, strs, out, target); }
    Expr::IdxCompound(_, _, _, _) => unreachable!("index compound handled by cg_index_builtins"),
    Expr::Index(id, ie) if cg_index_builtins::handles() => { cg_index_builtins::cg_index_builtin(id, ie, env, sigs, strs, out, target); }
    Expr::Index(_, _) => unreachable!("index handled by cg_index_builtins"),
    Expr::Index2(id, ie, ie2) if cg_index_builtins::handles() => { cg_index_builtins::cg_index2_builtin(id, ie, ie2, env, sigs, strs, out, target); }
    Expr::Index2(_, _, _) => unreachable!("index2 handled by cg_index_builtins"),
    Expr::Index3(id, ie, ie2, ie3) if cg_index_builtins::handles() => { cg_index_builtins::cg_index3_builtin(id, ie, ie2, ie3, env, sigs, strs, out, target); }
    Expr::Index3(_, _, _, _) => unreachable!("index3 handled by cg_index_builtins"),
    Expr::Index4(id, ie, ie2, ie3, ie4) if cg_index_builtins::handles() => { cg_index_builtins::cg_index4_builtin(id, ie, ie2, ie3, ie4, env, sigs, strs, out, target); }
    Expr::Index4(_, _, _, _, _) => unreachable!("index4 handled by cg_index_builtins"),
    Expr::Bin(op, a, b) if cg_bin_expr::handles() => { cg_bin_expr::cg_bin_expr_builtin(op, a, b, e, env, sigs, strs, out, target); }
    Expr::Bin(_, _, _) => unreachable!("bin handled by cg_bin_expr"),
}
}
