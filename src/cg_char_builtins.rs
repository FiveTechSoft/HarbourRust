// Char/word-builtin arms of `cg_expr_inner`, extracted from hbc.rs
// in round 55 (2026-12-08). Thirty-first split of src/hbc.rs, same
// method as rounds 14-54: the code moved verbatim, comments
// included. This is the contiguous run of char*/word* builtins
// right after the round-54 string-builtin run, lines 17475-17550
// of the old hbc.rs: charadd/charand/charor/charxor/charsub,
// wordrem/wordonly/wordone/charrepl, charodd/chareven/charmix/
// charshl/charshr/charrll/charrlr, charswap/charrem/charone/
// charonly/charmirr/wordswap, ascpos/valpos -- 5 match arms,
// 24 distinct builtin names, 76 lines.
//
// Separability audit (before touching anything): no `return`,
// `break` or `continue` in the run; no builtin name of the run
// appears in any other arm of `cg_expr_inner` (checked by
// program); the run is contiguous, so one dispatch arm placed
// where charadd stood preserves match order exactly.
// Free identifiers: `cg_value`, `expr_ty`, `is_builtin` (all via
// `super::`) and the AST/codegen types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty`.
//
// Mechanical changes, all forced by the move: each arm
// `Expr::Call(id,args) if <guard> => { ... }` becomes a branch
// `if <guard> { ... }` / `} else if <guard> { ... }` of one
// if/else chain, bodies dedented 4 spaces. `handles` is the
// disjunction of the 24 distinct builtin names, used as the guard
// of the single replacement arm in `cg_expr_inner`. One extra
// mechanical tweak: the three guards that were parenthesised in
// match-guard position (wordrem, charodd, charswap arms) lost
// their outer parens here, because in `if` position rustc lints
// them as unnecessary (`unused_parens`); they were inert either
// way, and the verbatim check against HEAD passes modulo exactly
// those three lines.
use super::{cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the char/word builtins handled here.
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "charadd")
        || is_builtin(id, "charand")
        || is_builtin(id, "charor")
        || is_builtin(id, "charxor")
        || is_builtin(id, "charsub")
        || is_builtin(id, "wordrem")
        || is_builtin(id, "wordonly")
        || is_builtin(id, "wordone")
        || is_builtin(id, "charrepl")
        || is_builtin(id, "charodd")
        || is_builtin(id, "chareven")
        || is_builtin(id, "charmix")
        || is_builtin(id, "charshl")
        || is_builtin(id, "charshr")
        || is_builtin(id, "charrll")
        || is_builtin(id, "charrlr")
        || is_builtin(id, "charswap")
        || is_builtin(id, "charrem")
        || is_builtin(id, "charone")
        || is_builtin(id, "charonly")
        || is_builtin(id, "charmirr")
        || is_builtin(id, "wordswap")
        || is_builtin(id, "ascpos")
        || is_builtin(id, "valpos")
}

/// Codegen for the char/word builtins in `handles`: the moved arms, verbatim.
pub(crate) fn cg_char_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub") {
        let op=if is_builtin(id,"charadd"){0}else if is_builtin(id,"charand"){1}else if is_builtin(id,"charor"){2}else if is_builtin(id,"charsub"){4}else{3};
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        cg_value::cg_value(&args[1],env,sigs,strs,out,target);
        out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
        out.push_str(&format!("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov ${}, %r8d\n    call hbc_ctbin_linux\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n",op));
        for (k,a) in args.iter().enumerate() {
            if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",k*16));}
        }
        out.push_str("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n");
    } else if is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl") {
        let repl=is_builtin(id,"charrepl");
        let mode=if is_builtin(id,"wordrem"){0}else if is_builtin(id,"wordonly"){1}else if is_builtin(id,"wordone"){if args.len()==2{3}else{2}}else{4};
        out.push_str("    sub $160, %rsp\n");
        for (k,a) in args.iter().enumerate() {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",k*16,k*16+8));
        }
        // block at 64(%rsp): [s ptr,s len, a ptr,a len, b ptr,b len, flag]
        let (si,ai,bi,fi):(usize,Option<usize>,Option<usize>,Option<usize>)= if repl {(1,Some(0),Some(2),if args.len()==4{Some(3)}else{None})} else if args.len()==2 {(1,Some(0),None,None)} else {(0,None,None,None)};
        let mv=|out:&mut String,from:usize,to:usize,len:bool| {out.push_str(&format!("    mov {}(%rsp), %rax\n    mov %rax, {}(%rsp)\n",from*16+if len{8}else{0},64+to*8));};
        mv(out,si,0,false);mv(out,si,1,true);
        if let Some(ai)=ai {mv(out,ai,2,false);mv(out,ai,3,true);} else {out.push_str("    movq $0, 80(%rsp)\n    movq $0, 88(%rsp)\n");}
        if let Some(bi)=bi {mv(out,bi,4,false);mv(out,bi,5,true);} else {out.push_str("    movq $0, 96(%rsp)\n    movq $0, 104(%rsp)\n");}
        if let Some(fi)=fi {out.push_str(&format!("    mov {}(%rsp), %eax\n    mov %rax, 112(%rsp)\n",fi*16));} else {out.push_str("    movq $0, 112(%rsp)\n");}
        out.push_str(&format!("    lea 64(%rsp), %rdi\n    mov ${}, %esi\n    call hbc_ctword_linux\n    mov %rax, 128(%rsp)\n    mov %rdx, 136(%rsp)\n",mode));
        for (k,a) in args.iter().enumerate() {
            if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",k*16));}
        }
        out.push_str("    mov 128(%rsp), %rax\n    mov 136(%rsp), %rdx\n    add $160, %rsp\n");
    } else if is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr") {
        let mode=if is_builtin(id,"charodd"){0}else if is_builtin(id,"chareven"){1}else if is_builtin(id,"charmix"){2}else if is_builtin(id,"charshl"){3}else if is_builtin(id,"charshr"){4}else if is_builtin(id,"charrll"){5}else{6};
        out.push_str("    sub $64, %rsp\n");
        for (k,a) in args.iter().enumerate() {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",k*16,k*16+8));
        }
        out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n");
        if args.len()==2 && mode==2 {out.push_str("    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n");}
        else if args.len()==2 {out.push_str("    mov 16(%rsp), %rdx\n    xor %ecx, %ecx\n");}
        else {out.push_str("    xor %edx, %edx\n    xor %ecx, %ecx\n");}
        out.push_str(&format!("    mov ${}, %r8d\n    call hbc_ctmisc_linux\n    mov %rax, 40(%rsp)\n    mov %rdx, 48(%rsp)\n",mode));
        for (k,a) in args.iter().enumerate() {
            if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",k*16));}
        }
        out.push_str("    mov 40(%rsp), %rax\n    mov 48(%rsp), %rdx\n    add $64, %rsp\n");
    } else if is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap") {
        let mode=if is_builtin(id,"charswap"){0}else if is_builtin(id,"charrem"){1}else if is_builtin(id,"charone"){if args.len()==2{3}else{2}}else if is_builtin(id,"charonly"){4}else if is_builtin(id,"charmirr"){5}else{6};
        let two_str = mode==1||mode==3||mode==4;
        out.push_str("    sub $96, %rsp\n");
        for (k,a) in args.iter().enumerate() {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",k*16,k*16+8));
        }
        let (si,ti,fi):(usize,Option<usize>,Option<usize>)=if two_str {(1,Some(0),None)} else {(0,None,if args.len()==2{Some(1)}else{None})};
        out.push_str(&format!("    mov {}(%rsp), %rdi\n    mov {}(%rsp), %rsi\n",si*16,si*16+8));
        if let Some(ti)=ti {out.push_str(&format!("    mov {}(%rsp), %rdx\n    mov {}(%rsp), %rcx\n",ti*16,ti*16+8));} else {out.push_str("    xor %edx, %edx\n    xor %ecx, %ecx\n");}
        if let Some(fi)=fi {out.push_str(&format!("    mov {}(%rsp), %r9\n",fi*16));} else {out.push_str("    xor %r9d, %r9d\n");}
        out.push_str(&format!("    mov ${}, %r8d\n    call hbc_ctstr_linux\n    mov %rax, 64(%rsp)\n    mov %rdx, 72(%rsp)\n",mode));
        for (k,a) in args.iter().enumerate() {
            if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",k*16));}
        }
        out.push_str("    mov 64(%rsp), %rax\n    mov 72(%rsp), %rdx\n    add $96, %rsp\n");
    } else if is_builtin(id,"ascpos")||is_builtin(id,"valpos") {
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        if args.len()==2 {cg_value::cg_value(&args[1],env,sigs,strs,out,target);out.push_str("    mov %rax, 16(%rsp)\n");}else{out.push_str("    movq $0, 16(%rsp)\n");}
        out.push_str(&format!("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov ${}, %ecx\n    mov ${}, %r8d\n    call hbc_ctpos_linux\n    mov %rax, 24(%rsp)\n",if is_builtin(id,"valpos"){1}else{0},if args.len()==1{1}else{0}));
        if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 24(%rsp), %rax\n    add $48, %rsp\n    xor %edx, %edx\n");
    }
}
