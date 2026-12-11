// The `set` date-mask (`Set(4, ...)` / `SET DATE FORMAT ...`)
// `Expr::Call` arm of `cg_expr_inner`, extracted from hbc.rs in round 99
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-98: the code
// moved verbatim.
// This is the single arm L15922-15934 (13 lines), confirmed by
// ~/workspace/hr-gate99/audit99.py -- the figure inherited from the
// round-98 note was exact this time (unlike hb_cstr, 34 lines not 61,
// and padr, 24 not 73).
// Separability audit (before touching anything; audit99.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `is_builtin(id,"set") && expr_shape::set_date_mask_call(args)` (round-91
// lesson: the other `set_date_mask_call` mentions are the `type_expr`
// guard at L8007, the `apply_moves` guard at L11008 and the `expr_ty`
// guard at L17040 -- different functions, not this match). One dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d` (disjoint
// ids), the dbf-result dispatcher (dbf names), `iif`, the round-82
// `hb_isstring` dispatcher, the round-81 `isnumeric`/`isarray`
// dispatcher, `valtype`, the `__defaultnil`/`hb_default` and
// `hb_defaultvalue` arms, `abs` (Dyn), `min`/`max` (Dyn, len 2), `str`
// (Dyn), `str` (f64), `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83
// `hb_cstr` dispatcher, the `str`/`hb_ntos` arm, the round-84 `cg_substr`
// dispatcher, the round-85 `cg_padr` dispatcher, the round-86
// `cg_hb_atokens` dispatcher, the round-87 `cg_hb_jsonencode`
// dispatcher, the round-88 `cg_hb_jsondecode` dispatcher, the round-89
// `cg_ctod` dispatcher, the round-90 `cg_hb_flink` dispatcher, the
// round-91 `cg_transform` dispatcher, the round-92 `cg_hb_sha1`
// dispatcher, the round-93 `cg_hrbase_wait` dispatcher, the round-94
// `cg_hbc_set_decimals` dispatcher, the round-95 `cg_hbc_set_datefmt`
// dispatcher, the round-96 `cg_hbc_set_epoch` dispatcher, the round-97
// `cg_hbc_set_century` dispatcher and the round-98 `cg_setcentury`
// dispatcher -- all disjoint from `set` with a date-mask call, and no
// other dispatcher `handles` mentions it. 1 `return` / 0 `break` / 0
// `continue`; brace balance 6/6; no nested fns; no closures; no
// `process::exit`. No string-continuation lines, so no round-79 dedent
// hazard: all 11 body lines start with 12 or 16 spaces (indent histogram
// {12: 5, 16: 6}). Free identifiers all resolve via `super::`: `cg_expr`
// and `fresh_lbl` (as in cg_afill_array_builtins.rs /
// cg_array_builtins.rs), the `expr_shape` module (as in
// cg_cell_inc_builtins.rs), type `Expr` (variants `Expr::Var` /
// `Expr::Str` resolve through it); `is_builtin` (re-exported from
// builtin_names.rs, as in cg_hb_isstring.rs) is used only by the guard,
// which lives in `handles`; `format!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93, 94, 95, 96, 97 and 98, unlike rounds 90/92 --
// the dispatcher takes NO `id` parameter. But unlike all previous
// dispatchers, the guard ALSO inspects `args`
// (`expr_shape::set_date_mask_call(args)`), so `handles` is the FIRST
// two-parameter `handles`: `handles(id: &str, args: &[Expr]) -> bool`,
// preserving the exact guard semantics (round-93 lesson -- `is_builtin`
// is case-insensitive and honours USER_FUNC_NAMES; the `&&` needs no
// parentheses in `if` position, round-55 lesson). The dispatch arm
// passes `id,args` to `handles`.
// (b) the body uses `env`, `sigs`, `strs`, `out` and `target` (1, 1, 5,
// 4 and 1 bare uses), so -- unlike rounds 94-98 -- NONE of them is
// underscore-prefixed; the uniform signature stays as-is. `args` keeps
// the exact bound type `&Vec<Expr>` (round-76 lesson); `handles` takes
// `&[Expr]` because `set_date_mask_call` takes `&[Expr]`.
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson). There are no closures at all.
// (d) all 11 body lines start with 12 or 16 spaces, so the dedent strips
// the usual 8 spaces per line (12 -> 4, 16 -> 8, the function-body and
// one-if levels -- NOT the 4-space dedent of rounds 84/89, where the
// body sat inside an extra `if`; the round-89 lesson still applies:
// verify the real indent level before fixing the dedent). The inverse
// check below proves 0 lines different. Every line keeps its own
// trailing newline (round-60 lesson); brace balance of this module is
// verified ignoring braces inside comments and string literals
// (round-68 lesson, stateful scanner). The arm has a guard, so no final
// `unreachable!` arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the round-98 `__setcentury`
// dispatcher, before the `hbc_set_fixed` arm), so guard order is
// unchanged. The `cg_expr_inner` match DOES close as the last statement
// of the function (match closes L16202, fn L16203, per audit99.py), so
// the `return;` at L15927 -- which returns from the dispatcher instead
// of from `cg_expr_inner` -- is equivalent (rounds 87-98 re-confirmed
// the match closes last). The name `cg_set_date_mask` has no double
// underscore, so no round-98 `non_snake_case` hazard.
// Coverage note (round-92 lesson): BOTH branches plus the no-second-arg
// read path are exercised by fixtures already in the gate list --
// `tests/set-date-command/runtime.prg` (the `Var` branch: `SET DATE
// FORMAT TO mask` with a LOCAL var, `call hbc_date_check_mask` +
// `call hbc_date_set_mask` + the panic message), `literal.prg` (the
// literal `standard_date_mask` branch: `SET DATE FORMAT TO
// "dd/mm/yyyy"` / `"MM-DD-YY"` / `("yyyy/mm/dd")`, and the read path
// `Set(4)` with no second argument, which emits only
// `call hbc_date_get_mask`), and the seven `limit-*.prg` named
// rejections (rc 1, no `.s`). Coverage is verified on the before `.s`
// outputs before the gate is accepted.
// 
use super::{cg_expr, expr_shape, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target};

/// True when `id` is the `set` builtin and `args` is a date-mask call
/// (first arg `Int("4")`), exactly the original guard: `is_builtin` (as
/// the guard was) AND `expr_shape::set_date_mask_call(args)`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `__setcentury` dispatcher, before the `hbc_set_fixed` arm).
pub(crate) fn handles(id: &str, args: &[Expr]) -> bool {
    is_builtin(id, "set") && expr_shape::set_date_mask_call(args)
}

/// Codegen for `Set(4, ...)` / `SET DATE FORMAT ...`: the moved arm, verbatim.
pub(crate) fn cg_set_date_mask_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if let Some(value @ Expr::Var(_))=args.get(1) {
        cg_expr(value,env,sigs,strs,out,target);
        let k=fresh_lbl();let si=strs.len();let msg="Limit: Set dateformat runtime value must be a standard mask\n";strs.push(msg.to_string());
        out.push_str(&format!("    sub $48,%rsp\n    mov %rax,(%rsp)\n    mov %rdx,8(%rsp)\n    mov %rax,%rdi\n    mov %rdx,%rsi\n    call hbc_date_check_mask\n    cmp $-1,%rax\n    jne .Lmaskvalid{k}\n    add $48,%rsp\n    lea .Lstr{si}(%rip),%rax\n    mov ${},%edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Lmaskvalid{k}:\n    mov %rax,16(%rsp)\n    call hbc_date_get_mask\n    mov %rax,32(%rsp)\n    mov %rdx,40(%rsp)\n    mov (%rsp),%rdi\n    mov 8(%rsp),%rsi\n    mov 16(%rsp),%rdx\n    mov %rdx,%rcx\n    and $15,%edx\n    shr $4,%rcx\n    call hbc_date_set_mask\n    mov 16(%rsp),%rcx\n    and $15,%ecx\n    mov %rcx,.Ldate_pfmt(%rip)\n    mov 32(%rsp),%rax\n    mov 40(%rsp),%rdx\n    add $48,%rsp\n",msg.len()));
        return;
    }
    out.push_str("    call hbc_date_get_mask\n");
    if let Some((fmt,century))=args.get(1).and_then(expr_shape::standard_date_mask) {
        let Expr::Str(mask)=&args[1]else{unreachable!()};let si=strs.len();strs.push(mask.clone());
        out.push_str(&format!("    sub $16,%rsp\n    mov %rax,(%rsp)\n    mov %rdx,8(%rsp)\n    lea .Lstr{si}(%rip),%rdi\n    mov ${},%esi\n    mov ${fmt},%edx\n    mov ${},%ecx\n    call hbc_date_set_mask\n    movq ${fmt},.Ldate_pfmt(%rip)\n    mov (%rsp),%rax\n    mov 8(%rsp),%rdx\n    add $16,%rsp\n",mask.len(),if century{1}else{0}));
    }
}
