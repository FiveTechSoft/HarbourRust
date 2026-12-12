// Pad/val/date/ascan builtin arms of `cg_expr_inner`, extracted
// from hbc.rs in round 61 (2026-12-08). Thirty-seventh split of
// src/hbc.rs, same method as rounds 14-60: the code moved verbatim,
// comments included. This is the contiguous run of arms right after
// the round-58 num/at run and the round-60 strtran/space run, lines
// 17557-17710 of the old hbc.rs: padc/rat/stuff/isdigit/isalpha/
// isupper/islower/strzero (via cg_str_builtin_helper::cg_str_builtin), padl, val (Dyn
// guard + generic), the timestamp family (via timestamp::emit),
// dtos, stod/hb_stod, year, ascan -- 9 match arms, 24 distinct
// builtin names counting the 9 timestamp-family names, 154 lines.
//
// Separability audit (before touching anything): the run is
// contiguous, so one dispatch arm placed where padc stood preserves
// match order exactly. No builtin name of the run appears in any
// other top-level arm guard of `cg_expr_inner` (checked by program
// over the 77 top-level arms; the only other `timestamp::family`
// hit in the function is inside the nested valtype match at line
// 16582, not a top-level arm, so it cannot affect match order).
// The six earlier dispatcher `handles` disjunctions do not include
// any of these names. Free identifiers: `cg_data_value`,
// `cg_dyn_count_or_zero`, `cg_dyn_stack_release`, `cg_expr`,
// `cg_str_builtin_helper` (module), `cg_val_discard_arg`, `cg_value`, `expr_ty`,
// `fresh_lbl`, `is_builtin`, `val_lowering_gap` (all via `super::`),
// the `BLOCK_CAPTURES` thread-local (via `super::`, same pattern as
// SCOPES in round 44), the sibling module `timestamp` (via
// `super::`, same pattern as round 53) and the AST/codegen types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
//
// The single `return;` in the run (val generic arm, empty /
// non-stringable first argument) returns from this dispatcher
// instead of from `cg_expr_inner`; that is equivalent because the
// match is the last statement of `cg_expr_inner` (its closing `}`
// is immediately followed by the function's closing `}`), so the
// arm body ends, the match ends and the function ends either way.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain; bodies stay byte-identical (12-space indent
// kept). The timestamp arm was a one-liner in the match, so it is
// split into a chain-open line plus its body line (same tokens).
// No guard was parenthesised, so no `unused_parens` tweak was
// needed (unlike round 55), and the one-line hb_at arm of round 58
// showed the self-closing one-liner bug is avoided by keeping every
// chain line on its own line with its own trailing newline.
use super::{cg_data_value, cg_dyn_count_or_zero, cg_dyn_stack_release, cg_expr, cg_str_builtin_helper, cg_val_discard_arg, cg_value, expr_ty, fresh_lbl, is_builtin, timestamp, val_lowering_gap, BLOCK_CAPTURES, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the pad/val/date/ascan builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    ["padc", "rat", "stuff", "isdigit", "isalpha", "isupper", "islower", "strzero"].iter().any(|b| is_builtin(id, b))
        || is_builtin(id, "padl")
        || is_builtin(id, "val")
        || timestamp::family(id)
        || is_builtin(id, "dtos")
        || is_builtin(id, "stod")
        || is_builtin(id, "hb_stod")
        || is_builtin(id, "year")
        || is_builtin(id, "ascan")
}

/// Codegen for the pad/val/date/ascan builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_pad_val_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {

    if ["padc","rat","stuff","isdigit","isalpha","isupper","islower","strzero"].iter().any(|b|is_builtin(id,b)) {
            cg_str_builtin_helper::cg_str_builtin(id,args,env,sigs,strs,out,target);
    } else if is_builtin(id,"padl") {
            // PadL(c, width [, fill]): source borrows, width borrows,
            // fill borrows; the save block is 96 bytes (6 words) with
            // the fill slot defaulting to (0,0) for the space pad.
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $96, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
                // DC1: extract a Dyn width by value (the tag was read as the
                // width); Harbour defaults a non-numeric PadL width to 0
                // (oracle dc_str_p/dc_log_p), so the or-zero extraction. A
                // float width truncates toward zero (Harbour parity).
                cg_dyn_count_or_zero(&args[1],env,sigs,strs,out,target);
            } else { cg_expr(&args[1],env,sigs,strs,out,target); }
            out.push_str("    mov %rax, 16(%rsp)\n    movq $0, 32(%rsp)\n    movq $0, 40(%rsp)\n");
            if args.len()==3 {
                cg_value::cg_value(&args[2],env,sigs,strs,out,target);
                out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n");
            }
            out.push_str("    mov 16(%rsp), %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 32(%rsp), %rcx\n    mov 40(%rsp), %r8\n    call hbc_padl\n");
            if temp {
                out.push_str("    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n");
            }
            out.push_str("    add $96, %rsp\n");
    } else if is_builtin(id,"val") && args.len()==1 && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
            let k=fresh_lbl();cg_data_value(&args[0],env,sigs,strs,out,target);
            out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    jne .Ldval_bad{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_val\n    movsd %xmm0, 16(%rsp)\n    mov %rdi, 24(%rsp)\n"));
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str(&format!("    movsd 16(%rsp), %xmm0\n    mov 24(%rsp), %rdi\n    add $32, %rsp\n    jmp .Ldval_end{k}\n.Ldval_bad{k}:\n"));
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str(&format!("    add $32, %rsp\n    call hbc_val_arg_error\n    xor %eax, %eax\n    cvtsi2sd %rax, %xmm0\n    mov $655370, %rdi\n.Ldval_end{k}:\n"));
    } else if is_builtin(id,"val") {
            // Clean-room Val: the result follows the f64 pair convention
            // (xmm0 = value, rdi = packed dec | len<<16), like round. No
            // argument or a statically non-string first argument emits a
            // runtime "Argument error" throw (catchable by BEGIN
            // SEQUENCE) after EVERY argument was evaluated for effects;
            // extras beyond the first are evaluated and ignored.
            // Admission invariant: the checker applies val_lowering_gap to
            // every Val argument; assert the SAME classifier here -
            // reaching the panic means a checker bug, never user input.
            for a in args.iter() {
                if let Some(gap) = val_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_)))) {
                    panic!("internal checker bug: `Val` argument with {} reached codegen (type_expr applies val_lowering_gap to every Val argument)", gap);
                }
            }
            let stringable = |a: &Expr| !matches!(a, Expr::ArrLit(_) | Expr::HashLit(_)) && matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn);
            if args.is_empty() || !stringable(&args[0]) {
                for a in args.iter() {
                    cg_val_discard_arg(a, env, sigs, strs, out, target);
                }
                out.push_str("    call hbc_val_arg_error\n    xor %eax, %eax\n    cvtsi2sd %rax, %xmm0\n    mov $655370, %rdi\n");
                return;
            }
            // The helper is pure (a parse; no observable effects), so it
            // runs IMMEDIATELY after the first argument is evaluated -
            // the argument's value is bound before any later argument,
            // exactly Harbour's left-to-right binding. This closes two
            // hazards at once: a later argument can no longer free the
            // string out from under the saved pointer (Val(s, Consume(s))
            // would otherwise call hbc_val on freed bytes), and no owned
            // temporary stays live across a later argument that can
            // raise (Val("1"+"2", Round()) leaked the temporary on the
            // unwind). The result is a plain f64 pair, so nothing heap
            // is live while the extras are evaluated.
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_val\n");
            out.push_str("    movsd %xmm0, 8(%rsp)\n    mov %rdi, 16(%rsp)\n");
            if temp {
                out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
            }
            for a in args.iter().skip(1) {
                cg_val_discard_arg(a, env, sigs, strs, out, target);
            }
            out.push_str("    movsd 8(%rsp), %xmm0\n    mov 16(%rsp), %rdi\n    add $32, %rsp\n");
    } else if timestamp::family(id) {
            timestamp::emit(id,args,env,sigs,strs,out,target);
    } else if is_builtin(id,"dtos") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn{out.push_str("    cmp $11, %rax\n    jne hbc_type_error\n    mov %rdx, %rax\n");}
            out.push_str("    mov %rax, %rdi\n    call hbc_dtos\n");
    } else if is_builtin(id,"stod") || is_builtin(id,"hb_stod") {
            if id == super::builtin_names::INTERNAL_STOD_ARGV && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn {
                let k = fresh_lbl();
                // Read the argv-owned slot without cloning or freeing it.
                cg_expr(&args[0],env,sigs,strs,out,target);
                out.push_str(&format!("    cmp $4, %rax\n    jne .Largv_stod_empty{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_stod\n    jmp .Largv_stod_end{k}\n.Largv_stod_empty{k}:\n    xor %eax, %eax\n.Largv_stod_end{k}:\n"));
                return;
            }
            let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_stod\n");
            if temp {
                out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");
            }
            out.push_str("    add $16, %rsp\n");
    } else if is_builtin(id,"year") {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hbc_year\n");
    } else if is_builtin(id,"ascan") {
            // AScan(a, target): the array slot borrows by address (count
            // at off-8, cells pointer at off); the target borrows. The
            // element family picks the helper (integer compare vs exact
            // byte compare).
            let av = match &args[0] { Expr::Var(v) => v.clone(), _ => unreachable!("checked") };
            let var = env.iter().rev().find(|x| x.name == *av).expect("checked");
            match expr_ty::expr_ty(&args[1], env, sigs) {
                Ty::Str | Ty::StrOwn => {
                    cg_value::cg_value(&args[1],env,sigs,strs,out,target);
                    out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    mov (%rsp), %rdx\n    mov 8(%rsp), %rcx\n    call hbc_ascan_s\n", var.off, var.off - 8));
                    // cg_value borrows variables but owns temporary StrOwn
                    // expressions. Save the scan result across their release.
                    if expr_ty::expr_ty(&args[1],env,sigs)==Ty::StrOwn && !matches!(&args[1],Expr::Var(_)) {
                        out.push_str("    mov %rax, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n");
                    }
                    out.push_str("    add $32, %rsp\n");
                }
                Ty::Block(k, _) => {
                    // Block scan: (%rsp) holds the 0-based position across
                    // the indirect calls. Integer arrays convert each cell
                    // through hbc_dyn_to_i64 (integer tags only, else type
                    // error); string arrays hand the element as a borrowed
                    // {ptr, len} Str pair. Each element is passed like an
                    // Eval argument; a 2-parameter block also gets the
                    // 1-based position. Blocks with captures receive the
                    // owner's %rbp in %r10 right before the call.
                    let is_str = expr_ty::expr_ty(&args[0], env, sigs) == Ty::DArrS;
                    let blk_id = match &args[1] { Expr::BlockLit(id, _, _) => Some(*id), _ => None };
                    let has_caps = blk_id.map(|id| !BLOCK_CAPTURES.with(|m| m.borrow().get(&id).map(|v| v.is_empty()).unwrap_or(true))).unwrap_or(false);
                    let l = fresh_lbl();
                    out.push_str(&format!("    sub $16, %rsp\n    movq $0, (%rsp)\n.Lascb{l}:\n    mov (%rsp), %r8\n    cmp -{cnt}(%rbp), %r8\n    jae .Lascbz{l}\n    mov -{ptr}(%rbp), %r9\n    shl $4, %r8\n    add %r8, %r9\n", l=l, cnt=var.off-8, ptr=var.off));
                    if is_str {
                        out.push_str("    mov 8(%r9), %rax\n    test %rax, %rax\n    jnz 81f\n    xor %edx, %edx\n    jmp 82f\n81:  mov -8(%rax), %rdx\n82:  sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    } else {
                        out.push_str("    mov (%r9), %rax\n    mov 8(%r9), %rdx\n    call hbc_dyn_to_i64\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    }
                    if k == 2 {
                        out.push_str("    mov 16(%rsp), %rax\n    inc %rax\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
                    }
                    cg_expr(&args[1],env,sigs,strs,out,target);
                    if has_caps {
                        out.push_str("    mov %rbp, %r10\n");
                    }
                    out.push_str(&format!("    mov %rax, %r11\n    test $1, %r11\n    jz 8f\n    dec %r11\n    mov 8(%r11), %r10\n    lea 16(%r11,%r10), %r10\n    mov (%r11), %r11\n8:\n    call *%r11\n    add ${a}, %rsp\n    test %rax, %rax\n    jnz .Lascbf{l}\n    incq (%rsp)\n    jmp .Lascb{l}\n.Lascbf{l}:\n    mov (%rsp), %rax\n    inc %rax\n    jmp .Lascbe{l}\n.Lascbz{l}:\n    xor %eax, %eax\n.Lascbe{l}:\n    add $16, %rsp\n    xor %edx, %edx\n", a=16*k, l=l));
                }
                _ => {
                    cg_expr(&args[1],env,sigs,strs,out,target);
                    out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    mov (%rsp), %rdx\n    call hbc_ascan\n    add $16, %rsp\n", var.off, var.off - 8));
                }
            }
    }
}
