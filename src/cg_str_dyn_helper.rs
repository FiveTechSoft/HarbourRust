// cg_str_dyn_helper, extracted from hbc.rs in round 161
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-160: the code moved verbatim. This is the whole top-level
// function L15461-L15501 (41 lines) pre-move, confirmed by
// ~/workspace/hr-gate161/audit161.py (AUDIT161 OK), plus its
// header comment L15460, which describes only this function
// and moves with it (round-159/160 precedent).
// Separability audit (before touching anything): the function
// takes the Dyn operand and the usual codegen context, appends
// asm to `out`, and contains no return / break / continue on
// code lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); the only closure is the `|v|` in the
// thread-local flag set, which captures nothing (round-120
// lesson), so it moves verbatim; parameter use args 9, env 3,
// sigs 3, strs 3, out 20, target 3 on code lines; free names
// exactly the 10 imports below (dyn_expr_owned, fresh_lbl,
// cg_expr, cg_dyn_stack_release, lit_origin, the thread-local
// flag, CgLocal, Expr, Sig, Target), so the module needs
// exactly one import statement. ONE call site in the whole
// src/ tree: src/cg_str_dyn.rs:120, the arm dispatcher moved in
// round 124, now qualified with the module path and its import
// re-pointed to the module (round-159 precedent). The module is
// named cg_str_dyn_helper because a module named cg_str_dyn
// ALREADY exists (the dispatcher itself, mod at hbc.rs L82);
// the import brings in the MODULE (round-160 lesson (2):
// importing the function path would bind the function name and
// the module-qualified call site could not resolve).
// The branch labels are the asm marker (round-124 probes): they
// are emitted for every Dyn site whatever the runtime tag is, so
// label counts pin the ARM while the runtime stdout/rc pin the
// BRANCH taken (int vs float vs string vs bad tag). The header of
// this module does not name the labels literally (round-149
// lesson: a literal mention in a comment would inflate the
// label-occurrence counts).
// Coverage note: probes in ~/workspace/hr-gate161/probes/
// (10 probes: the 8 round-124 probes plus 2 new Dyn-via-function
// -result probes), verified mode-stable on the before binary
// (probe161.py, 0 failures): Dyn int, Dyn float, Dyn width,
// Dyn owned temp, Dyn dec, Dyn bad tag (catchable type error
// rc 1), Dyn via a function result (int + float), plus the
// negative controls (typed int / F64: zero branch labels) and
// the two compile rejections.
use super::{cg_dyn_stack_release, cg_expr, dyn_expr_owned, fresh_lbl, lit_origin, STR_ORIGIN_USED, CgLocal, Expr, Sig, Target};

// Dyn is checked at runtime. Static nonnumeric arguments keep BASE rejection.
pub(crate) fn cg_str_dyn(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
    let owned=dyn_expr_owned::dyn_expr_owned(&args[0]);let k=fresh_lbl();
    cg_expr(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    // Harbour evaluates every argument before validating the first one's
    // kind, so width/dec run FIRST (their effects and throws win over the
    // kind error). An owned operand is protected by a landing pad while
    // they run. An invalid kind then throws the catchable type error under
    // TRY and keeps the BASE/1099 message and exit otherwise. The check is
    // inline (same kinds as hrmacro_str_check: 0/9/5 render), so the macro
    // context takes this path too.
    let pad=owned&&args.len()>1;
    out.push_str(&format!("    movq $0, 16(%rsp)\n    movq $0, 32(%rsp)\n    movq $0, 40(%rsp)\n"));
    if pad {
        out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lsdev{k}\n    lea .Lsdynpad{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 16(%rsp)\n.Lsdev{k}:\n"));
    }
    for i in 1..args.len(){cg_expr(&args[i],env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, {}(%rsp)\n",24+i*8));}
    if pad {
        out.push_str(&format!("    cmpq $0, 16(%rsp)\n    je .Lsdnp{k}\n    call hbc_seq_pop\n.Lsdnp{k}:\n"));
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    and $255, %eax\n    je .Lsdynok{k}\n    cmp $9, %eax\n    je .Lsdynok{k}\n    cmp $5, %eax\n    je .Lsdynok{k}\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Lsdynthr{k}\n    call hbc_str_dyn_fail\n.Lsdynthr{k}:\n    add $64, %rsp\n    jmp hbc_type_error\n.Lsdynok{k}:\n"));
    out.push_str(&format!("    mov (%rsp), %rax\n    and $255, %eax\n    cmp $5, %eax\n    je .Lsdynfloat{}\n",k));
    if args.len()!=3{
        STR_ORIGIN_USED.with(|v| v.set(true));
        let chk = if lit_origin::lit_origin(&args[0]) { "" } else { "    lea 999999999(%rdi), %r9\n    cmp $1999999998, %r9\n    ja hbc_str_origin_limit\n" };
        out.push_str(&format!("    mov 8(%rsp), %rdi\n    mov 32(%rsp), %rsi\n    test %rsi, %rsi\n    jnz .Lsdyw{k}\n{chk}.Lsdyw{k}:\n    call hbc_str_int_field\n    jmp .Lsdyndone{k}\n",k=k,chk=chk));
    }else{
        out.push_str(&format!("    cvtsi2sdq 8(%rsp), %xmm0\n    mov $655360, %edi\n    jmp .Lsdynrender{}\n",k));
    }
    out.push_str(&format!(".Lsdynfloat{}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_unpack\n.Lsdynrender{}:\n    mov 32(%rsp), %rsi\n    mov 40(%rsp), %rdx\n    mov ${}, %ecx\n    call hbc_str_f64\n.Lsdyndone{}:\n    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n",k,k,match args.len(){1=>0,2=>1,_=>3},k));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    if pad {
        out.push_str(&format!("    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n    add $64, %rsp\n    jmp .Lsdend{k}\n.Lsdynpad{k}:\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Lsdend{k}:\n"));
    } else {
        out.push_str("    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n    add $64, %rsp\n");
    }
}
