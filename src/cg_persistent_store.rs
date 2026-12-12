// cg_persistent_store, extracted from hbc.rs in round 196
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-195: the code moved verbatim. This is the whole top-level
// function L17103-L17125 (23 lines by brace count) pre-move.
// NO comment moves with it: the comment block L17089-L17100
// documents the CgFrame enum at L17101 (lesson 190), and the
// single blank L17102 sits above the fn; the splice removes
// the fn plus ONE blank (L17102), leaving exactly one blank
// (L17126) between the enum and the arena_return_rewind
// comment (L17127). One mod line is added after mod
// cg_persistent_scalar (hbc.rs L170): mod cg_persistent_store.
// hbc.rs: 27719 -> 27696 lines (-23 net).
// NAME SHARING: the module is named the same as the fn, so
// the one hbc.rs call site qualifies to the module path
// (round-160 lesson (2)):
// cg_persistent_store::cg_persistent_store(...), and the
// fn keeps its name inside src/cg_persistent_store.rs (no
// _helper suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// return / break / continue in the span (word-boundary
// regex, lesson 119); ONE closure, the AVIEW_FRAME_END
// with-closure at L17108, which captures only `es`, a local
// binding of the fn's own if-let pattern, so it moves
// verbatim with the fn (lesson 120). The word `match` is
// ABSENT (only the matches! macro at L17118, lesson 187);
// ZERO arrows, ZERO nested fn items. Free names:
// AVIEW_FRAME_END (thread_local static), static_dyn (fn),
// fresh_lbl (fn), module_static (module), cg_value
// (module), cg_persistent_scalar (module, already
// qualified at both in-fn call sites), Ty, plus the
// signature types CgLocal, Expr, Sig, Target -- so the
// module needs the one import line below.
// Labels: the Var-retain branch emits ONE dot-label
// definition per call, Lpretain with a fresh number, with
// 1 jne jump to it, 1 addq retain and 1 jc hbc_oom; the
// ArrLit branch emits no labels (one hbc_alloc call); the
// shared tail emits no labels (one hbc_persistent_release
// call). No numeric labels.
// Call sites: hbc.rs:19331 only, the fall-through of the
// static-store dispatch; post-move it lands at L19308
// (-23). No other src file calls the fn (the
// cg_persistent_scalar.rs header mentions the name in
// prose only). One prose comment in hbc.rs (L10698,
// frame-slot free/store semantics) mentions the name --
// comment only, stays.
// Coverage note: probes in ~/workspace/hr-gate196/probes/,
// verified on the before binary (probe196.py, PROBE196 OK,
// 245 probes x 2 modes -- 10 new + 235 round-195/194/193/
// 192/191/190/189/188/187/186/185/184/183/182/181/180/179/
// 178/177/176/175/174/173/172/171/170/169 controls). The
// retain branch needs FUNCTION-LOCAL STATICs (declared
// inside Main): p196-retain-local pins 1 Lpretain def, 1
// jne, 1 addq, prints 7; p196-retain-local-nul the same
// with NIL. The ArrLit branch is reachable only via a
// function-local STATIC NIL: p196-arrlit-local pins 4
// alloc (3 background + 1 branch), 0 Lpretain, 0 Lpscalar,
// 0 sarr_build, prints 1. The else branch: p196-else-i64
// (1 imul, prints 42), p196-else-dyn (1 Lpscalar def, 3
// je, prints 7), p196-else-bool (1 mov $3, prints .T.).
// MODULE-level STATICs bind RefDyn, so the retain guard is
// false and the else branch runs instead: p196-retain and
// p196-retain-nul pin 0 Lpretain, 1 Lpscalar. The
// RefDyn-guard distinguishing case (RefDyn target + a
// static_dyn Var) is a CHECKER rejection: p196-refdyn
// pins "persistent tagged STATIC cannot escape, alias,
// borrow, or use an effectful index in this increment".
// The shared-array shape p196-retain-arr pins the S4
// path (2 sarr_build, 1 release, 0 Lpretain, 0 Lpscalar).
// Release counts decompose as (#static stores) + (#STATIC
// vars): each store tail emits 1, each STATIC var emits 1
// at function exit. Branches without an admissible probe:
// none -- every arm has a probe or a checker rejection
// above; the module-level ArrLit shape stays a rejection
// (p195-arrlit4 control).

use super::{cg_persistent_scalar, cg_value, fresh_lbl, module_static, static_dyn, AVIEW_FRAME_END, CgLocal, Expr, Sig, Target, Ty};
pub(crate) fn cg_persistent_store(v:&CgLocal,e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    if module_static::current_string_slot(&v.name) && matches!(e, Expr::Str(_)) {
        cg_value::cg_value(e,env,sigs,strs,out,target);
        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n");
    } else if let Expr::ArrLit(es)=e {
        // Keep each element's evaluated pair in a distinct frame scratch
        // before allocation. Recursive calls can replace the root, never
        // the not-yet-installed new buffer. No partial buffer is exposed.
        let end=AVIEW_FRAME_END.with(|c|{let end=c.get()+16*es.len();c.set(end);end});
        for(i,e)in es.iter().enumerate(){
            cg_persistent_scalar::cg_persistent_scalar(e,env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",end-i*16,end-i*16-8));
        }
        // Header: free-capacity bytes, reference count, logical length.
        // Payload-8 stays the length used by existing accessors.
        out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n    movq ${}, (%rax)\n    movq $1, 8(%rax)\n    movq ${}, 16(%rax)\n    add $24, %rax\n",24+16*es.len(),16+16*es.len(),es.len()));
        for(i,_)in es.iter().enumerate(){out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov %r10, {}(%rax)\n    mov -{}(%rbp), %r10\n    mov %r10, {}(%rax)\n",end-i*16,i*16,end-i*16-8,i*16+8));}
        out.push_str("    mov %rax, %rdx\n    mov $8, %eax\n");
    }else if module_static::current(&v.name)!=Some(Ty::RefDyn) && matches!(e, Expr::Var(id) if static_dyn(id)) {
        cg_value::cg_value(e,env,sigs,strs,out,target);
        let k=fresh_lbl();
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    jne .Lpretain{}\n    addq $1, -16(%rdx)\n    jc hbc_oom\n.Lpretain{}:\n",k,k));
    }else{cg_persistent_scalar::cg_persistent_scalar(e,env,sigs,strs,out,target);}
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    out.push_str(&format!("    mov -{}(%rbp), %rdi\n    call hbc_persistent_release\n    mov -{}(%rbp), %r11\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n",v.off,v.off));
}
