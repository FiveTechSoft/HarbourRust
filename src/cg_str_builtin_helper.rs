// cg_str_builtin_helper, extracted from hbc.rs in round 165
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-164: the code moved verbatim. This is the whole top-level
// function L15635-L15698 (64 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate165/audit165.py (AUDIT165 OK,
// 71 checks), plus its fn-specific header comment L15629-L15634,
// which describes only this function and moves with it
// (round-159/160 precedent). No batch comment stays behind:
// the comment above the fn IS the fn-specific one.
// NAME SHARING (mapped first, as the round-164 brief required):
// src/cg_str_builtins.rs:66 defines a DIFFERENT pub(crate) fn
// cg_str_builtin -- the round-54 dispatcher for the 26 one-arg
// string builtins, called module-qualified from hbc.rs:15398.
// It does NOT move. The candidate here is the top-level
// PadC / RAt / Stuff / IsDigit / IsAlpha / IsUpper / IsLower /
// StrZero helper; the new module takes the `_helper` name
// (round-159/161 precedent) and the fn keeps its name inside
// it, so the one call site imports the MODULE and qualifies
// the call (round-160 lesson (2)).
// Separability audit (before touching anything): the fn
// evaluates its arguments once, left to right, into 16-byte
// stack slots (borrowed strings snapshotted when a later arg
// contains a call; owned temporaries and snapshots released
// after the helper returns), then dispatches on the lowercased
// id -- StrZero via cg_str_f64_helper (f64 first arg) or via
// hbc_str_int_field + hbc_strzero_fix (int first arg), PadC /
// RAt / Stuff / IsDigit / IsAlpha / IsUpper / IsLower via the
// kinds table + hbc_padc / hbc_rat / hbc_stuff / hbc_ischar.
// It contains TWO `return;` (L15640, L15653 pre-move), both
// INTERNAL early exits of the fn's own strzero branches
// (round-163 internal-return shape, NOT the dispatcher case of
// rounds 54-161): the whole fn moves, so each `return;` still
// returns from this fn; no return-equivalence argument is
// needed beyond that, and the fn falls through to its end
// otherwise. No closures -- the only `|` bars are the two of
// the single `||` in `release[i]=owned||snapshot`
// (round-120 lesson). Parameter use (signature + body):
// args 20 / env 10 / sigs 10 / strs 7 / out 28 / target 7.
// Free names exactly {cg_dyn_count_or_zero, cg_expr, cg_value,
// expr_has_call, expr_ty, str_builtin_kinds, str_builtin_ty,
// str_needs_f64, cg_str_f64_helper, CgLocal, Expr, Sig, Target,
// Ty} (the fn's own name, the Ty::*/Expr::* variants, the
// `cg_str_f64` callee behind its module path, keywords, the
// `str` primitive and the `_` wildcard patterns are not free
// names, round-159/162/163/164 lessons), so the module needs
// exactly one `use super` statement (see below). The fn gains
// pub(crate): it is called from a dispatcher module.
// ONE call site, qualified with the module path:
// src/cg_pad_val_builtins.rs:65 (the pad/val dispatcher,
// which routes padc/rat/stuff/isdigit/isalpha/isupper/
// islower/strzero here). `mod cg_str_builtin_helper;` sits at
// hbc.rs L46, right after `mod cg_str_builtins;`.
// Coverage note: probes in ~/workspace/hr-gate165/probes/,
// verified on the before binary (probe165.py, 0 failures):
// 3 new probes (PadC Dyn width via an untyped LOCAL, 2 padc
// calls / 6 .Ldz defs / 2 float_unpack; PadC snapshot via a
// later Chr(42) call arg, strcpy 2 / freestr 3; PadC owned
// Upper temp, strcpy 0 / freestr 2) + the 6 round-162 Str /
// StrZero controls + the round-157 kinds_batch fixture (every
// table row: padc 2 / rat 1 / stuff 1 / ischar 4 / strzero_fix
// 3 / int_field 2 / str_f64 1, exact stdout). The fn emits no
// labels of its own (the .Ldz labels come from the
// cg_dyn_count_or_zero callee, in unchanged call order), so
// coverage is the run + the marker counts.
use super::{cg_dyn_count_or_zero, cg_expr, cg_str_f64_helper, cg_value, expr_has_call, expr_ty, str_builtin_kinds, str_builtin_ty, str_needs_f64, CgLocal, Expr, Sig, Target, Ty};

// Arguments evaluate once, left to right, into 16-byte slots. A borrowed
// string is snapshotted (hbc_strcpy) when a later argument contains a call
// that could mutate or reassign its owner; owned temporaries and snapshots
// are released after the helper returns. Slots map onto the SysV argument
// registers in order (a string takes two). StrZero reuses Str's integer
// field and zero-fills the fresh owned result in place.
pub(crate) fn cg_str_builtin(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let l=id.to_ascii_lowercase();
    if l=="strzero" && str_needs_f64::str_needs_f64(args,env,sigs) {
        cg_str_f64_helper::cg_str_f64(args,env,sigs,strs,out,target);
        out.push_str("    call hbc_strzero_fix\n");
        return;
    }
    if l=="strzero" {
        cg_expr(&args[0],env,sigs,strs,out,target);
        out.push_str("    mov %rax, %rdi\n");
        if args.len()==2 {
            out.push_str("    sub $16, %rsp\n    mov %rdi, (%rsp)\n");
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rsi\n    mov (%rsp), %rdi\n    add $16, %rsp\n");
        } else { out.push_str("    xor %esi, %esi\n"); }
        // hbc_str_int_field already treats a width below 1 as absent
        // (Harbour oracle sz9: StrZero(7, 0) is ten digits).
        out.push_str("    call hbc_str_int_field\n    call hbc_strzero_fix\n");
        return;
    }
    let kinds=str_builtin_kinds::str_builtin_kinds(id,args.len()).expect("checked");
    let frame=args.len()*16+16;
    let res=frame-16;
    out.push_str(&format!("    sub ${}, %rsp\n",frame));
    let mut release=vec![false;args.len()];
    for i in 0..args.len() {
        if kinds[i]==b's' {
            let owned=expr_ty::expr_ty(&args[i],env,sigs)==Ty::StrOwn && !matches!(&args[i],Expr::Var(_));
            cg_value::cg_value(&args[i],env,sigs,strs,out,target);
            let snapshot=!owned && args[i+1..].iter().any(expr_has_call);
            if snapshot { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n"); }
            release[i]=owned||snapshot;
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
        } else {
            if l=="padc" && expr_ty::expr_ty(&args[i],env,sigs)==Ty::Dyn {
                // Dyn width: integers exact, floats truncate toward zero
                // (Harbour parity), a non-numeric width is 0 (empty result).
                cg_dyn_count_or_zero(&args[i],env,sigs,strs,out,target);
            } else {
                cg_expr(&args[i],env,sigs,strs,out,target);
            }
            out.push_str(&format!("    mov %rax, {}(%rsp)\n",i*16));
        }
    }
    let regs=["%rdi","%rsi","%rdx","%rcx","%r8","%r9"];
    let mut r=0;
    for i in 0..args.len() {
        out.push_str(&format!("    mov {}(%rsp), {}\n",i*16,regs[r])); r+=1;
        if kinds[i]==b's' { out.push_str(&format!("    mov {}(%rsp), {}\n",i*16+8,regs[r])); r+=1; }
    }
    match l.as_str() {
        "padc" => { if args.len()==2 { out.push_str("    xor %ecx, %ecx\n    xor %r8d, %r8d\n"); } out.push_str("    call hbc_padc\n"); }
        "rat" => out.push_str("    call hbc_rat\n"),
        "stuff" => out.push_str("    call hbc_stuff\n"),
        _ => {
            let (lo,hi,fold)=match l.as_str() { "isdigit"=>(48,57,0), "isupper"=>(65,90,0), "islower"=>(97,122,0), _=>(97,122,1) };
            out.push_str(&format!("    mov ${}, %edx\n    mov ${}, %ecx\n    mov ${}, %r8d\n    call hbc_ischar\n",lo,hi,fold));
        }
    }
    out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",res,res+8));
    for i in 0..args.len() { if release[i] { out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16)); } }
    out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n    add ${}, %rsp\n",res,res+8,frame));
    if str_builtin_ty::str_builtin_ty(id)!=Ty::StrOwn { out.push_str("    xor %edx, %edx\n"); }
}
