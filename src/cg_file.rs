// The `file` (`FILE(x)` / `hrfile_setdefault` / `hrfile_setpath`)
// `Expr::Call` arm of `cg_expr_inner`, extracted from hbc.rs in round 105
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-104: the code
// moved verbatim.
// This is the single arm L15934-15964 (31 lines), confirmed by
// ~/workspace/hr-gate105/audit105.py -- the figure inherited from the
// round-104 note was exact.
// Separability audit (before touching anything; audit105.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact COMPOUND guard text
// `is_builtin(id,"file") || id=="hrfile_setdefault" ||
// id=="hrfile_setpath" => {` (round-91 lesson: the same text also
// appears in other functions -- the `type_expr` guard at L8051, the
// `apply_moves` guard at L13841 and the `expr_ty` guard at L17003 --
// different functions, not this match). One dispatch arm placed
// exactly where it stood preserves match order exactly; the only earlier
// `Expr::Call` arms are `@dynchain`/`@dynchain_d` (disjoint ids), the
// dbf-result dispatcher (dbf names), `iif`, the round-82 `hb_isstring`
// dispatcher, the round-81 `isnumeric`/`isarray` dispatcher, `valtype`,
// the `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
// (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos`
// (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher, the round-85
// `cg_padr` dispatcher, the round-86 `cg_hb_atokens` dispatcher, the
// round-87 `cg_hb_jsonencode` dispatcher, the round-88 `cg_hb_jsondecode`
// dispatcher, the round-89 `cg_ctod` dispatcher, the round-90
// `cg_hb_flink` dispatcher, the round-91 `cg_transform` dispatcher, the
// round-92 `cg_hb_sha1` dispatcher, the round-93 `cg_hrbase_wait`
// dispatcher, the round-94 `cg_hbc_set_decimals` dispatcher, the
// round-95 `cg_hbc_set_datefmt` dispatcher, the round-96 `cg_hbc_set_epoch`
// dispatcher, the round-97 `cg_hbc_set_century` dispatcher, the round-98
// `cg_setcentury` dispatcher, the round-99 `cg_set_date_mask` dispatcher,
// the round-100 `cg_hbc_set_fixed` dispatcher, the round-101 `cg_set`
// dispatcher, the round-102 `cg_setcursor` dispatcher, the round-103
// `cg_inkey` dispatcher and the round-104 `cg_dirmake` dispatcher --
// all disjoint from `file`/`hrfile_setdefault`/`hrfile_setpath`, and no
// other dispatcher `handles` mentions them. 0 `return` / 0 `break` /
// 0 `continue`; brace balance 18/18; no nested fns; no `process::exit`;
// 0 closures in the body (the round-103 caution does not apply --
// audited explicitly by audit105.py; the two `||` matches in the whole
// span are the logical-OR operators of the compound guard on the head
// line, not closures). The `Dyn` branch, audited separately, has
// 0 `return` / 0 `process::exit`. The arm has no multi-line string
// literal and no string-continuation lines, so no round-79 dedent
// hazard. Every line keeps its own trailing newline (round-60 lesson);
// brace balance of this module is verified ignoring braces inside
// comments and string literals (round-68 lesson, stateful scanner).
// The arm has a guard, so no final `unreachable!` arm is needed -- the
// match keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)`
// arm. The single dispatch arm sits exactly where the arm stood (after
// the round-104 `cg_dirmake` dispatcher, before the `fread` arm), so
// guard order is unchanged. The `cg_expr_inner` match DOES close as the
// last statement of the function (match closes L16154, fn L16155, per
// audit105.py) -- moot here anyway, since the body has 0 returns. The
// name `cg_file` has no double underscore, so no round-98
// `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` THREE times (L15935 `let setter=id!="file"`,
// L15941 and L15954 `if id=="hrfile_setpath"{1}else{0}`), so -- like
// rounds 90, 92 and 100 -- the dispatcher DOES take `id: &str`
// (round-74/82 lesson: a dispatcher parameter the body never uses
// raises the warning count; here all three uses are plain comparisons,
// no clone, so `&str`, not `&String` as in round 75). `handles` is a
// ONE-parameter `handles(id: &str) -> bool` preserving the COMPOUND
// guard `is_builtin(id,"file") || id=="hrfile_setdefault" ||
// id=="hrfile_setpath"` character by character, with NO added
// parentheses (round-105 lesson: parenthesised guards trip
// `unused_parens` in `if` position, and the guard must stay exactly as
// written). The dispatch arm passes only `id` to `handles`.
// (b) the body uses `args` 1 time, `env` 5, `sigs` 5, `strs` 4, `out` 21
// and `target` 4 times, so NONE of them carries the `_` prefix.
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO extra
// `e` parameter (round-77/79/80/84 lesson).
// (d) all body lines start with at least 12 spaces (indent histogram
// {12: 7, 16: 19, 20: 3}), so the dedent strips the usual 8 spaces per
// line (12 -> 4, the function-body level -- NOT the 4-space dedent of
// rounds 84/89, where the body sat inside an extra `if`; the round-89
// lesson still applies: verify the real indent level before fixing the
// dedent). The inverse check below proves 0 lines different.
// Reachability note (verified against the `type_expr` guard at
// L8051-8057 before writing this, round-102 lesson): it admits `file` /
// `hrfile_setdefault` / `hrfile_setpath` with exactly one scalar
// argument of type Str|StrOwn|Dyn|I64|Bool|F64|Date; more than one
// argument and static aggregates are rejected before codegen. `file`
// returns Ty::Bool, the setters Ty::Dyn. The code paths are therefore:
// Str|StrOwn (cg_value + call hrfile_app_exists, or hrfile_app_set with
// edi 0/1 for the setters, with a hbc_freestr release when the value is
// a StrOwn temporary); Dyn (cg_data_value + tag checks against 1 for
// NIL, 4 and 2 for strings, fallthrough xor; setters jump to .Lfile_set
// with esi/edx zeroed for NIL); else -- I64/Bool/Date via cg_value, F64
// via cg_f64_load -- (xor eax, then mov $1 for setters). All paths are
// exercised by fixtures already in the gate list plus new probes
// (round-92 lesson, verified on the before binary BEFORE the move):
// tests/file-compat/file_basic.prg (27x exists, 2x set, Dyn via
// File(NIL), else via File(1)/File(.T.)), file_glob.prg (37x exists,
// else via File(1.5)/File(Date())), file_memory.prg (Dyn setter 4x
// .Lfile_notnil/.Lfile_set), file_owned.prg (StrOwn temp 28x freestr,
// Dyn str/int/bool/float/nil, setter StrOwn, setter Dyn str/int/nil),
// file_paths.prg (10x set, Str setters) and file_boundary.prg
// (StrOwn temp 32x freestr), plus five probes in
// ~/workspace/hr-gate105/probes/: probe105-set-int (set default to (7)
// -> setter+else I64, xor + mov $1), probe105-set-f64 (set path to
// (1.5) -> setter+else F64, movsd + xor + mov $1), probe105-set-bool
// (set default to (.T.)), probe105-set-date (set default to (Date()))
// and probe105-set-nil (set default to (NIL) -> Dyn setter, literal NIL
// types as Dyn, round-104 lesson: 1x set, 2x .Lfile_notnil/.Lfile_set).
// All five probes rc 0 in both modes. There are no Windows branches in
// this arm, so no round-104 Windows-verbatim caveat applies.
use super::{cg_data_value, cg_dyn_stack_release, cg_f64_load, cg_value, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is `file`, `hrfile_setdefault` or `hrfile_setpath` --
/// exactly the original compound guard, verbatim, no added parentheses:
/// `is_builtin(id,"file") || id=="hrfile_setdefault" || id=="hrfile_setpath"`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_dirmake` dispatcher, before the `fread` arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id,"file") || id=="hrfile_setdefault" || id=="hrfile_setpath"
}

/// Codegen for `FILE(x)`, `hrfile_setdefault` and `hrfile_setpath`:
/// the moved arm, verbatim. String and Dyn-string arguments call
/// `hrfile_app_exists` (or `hrfile_app_set` for the setters, edi 0 for
/// default / 1 for path); Dyn non-strings and other scalars yield 0
/// (1 for the setters); a StrOwn temporary is released with
/// `hbc_freestr`.
pub(crate) fn cg_file_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let a=&args[0];let t=expr_ty::expr_ty(a,env,sigs);let setter=id!="file";
    if matches!(t,Ty::Str|Ty::StrOwn) {
        let temp=t==Ty::StrOwn&&!matches!(a,Expr::Var(_));
        cg_value::cg_value(a,env,sigs,strs,out,target);
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");
        if setter {
            out.push_str(&format!("    mov %rax, %rsi\n    mov ${}, %edi\n    call hrfile_app_set\n",if id=="hrfile_setpath"{1}else{0}));
        } else {out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrfile_app_exists\n");}
        out.push_str("    mov %rax, 16(%rsp)\n");
        if temp {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n");
    } else if t==Ty::Dyn {
        cg_data_value(a,env,sigs,strs,out,target);let k=fresh_lbl();
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        if setter {
            out.push_str(&format!("    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@\n    jne .Lfile_notnil{}\n    xor %esi, %esi\n    xor %edx, %edx\n    jmp .Lfile_set{}\n.Lfile_notnil{}:\n",k,k,k));
        }
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    je .Lfile_str{}\n    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Lfile_str{}\n    xor %eax, %eax\n    jmp .Lfile_done{}\n.Lfile_str{}:\n",k,k,k,k));
        if setter {
            out.push_str(&format!("    mov %rdx, %rsi\n    mov -8(%rdx), %rdx\n.Lfile_set{}:\n    mov ${}, %edi\n    call hrfile_app_set\n",k,if id=="hrfile_setpath"{1}else{0}));
        } else {out.push_str("    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hrfile_app_exists\n");}
        out.push_str(&format!(".Lfile_done{}:\n    mov %rax, 16(%rsp)\n",k));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n");
    } else {
        if t==Ty::F64 {cg_f64_load(a,env,sigs,strs,out,target);}else{cg_value::cg_value(a,env,sigs,strs,out,target);}
        out.push_str("    xor %eax, %eax\n");
    }
    if setter {out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
    else {out.push_str("    xor %edx, %edx\n");}
}
