// The Call dbf-result `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 80 (2026-12-08). Split of src/hbc.rs, same
// method as rounds 14-79: the code moved verbatim, comments included.
// This is the single 236-line guarded arm, old hbc.rs lines
// 15679-15914: every call whose id has a dbf result type
// (`dbf_result(id).is_some()`). It covers `dbusearea` on both paths
// (!hb_rdd alias-stage + open, hb_rdd open6), `dbseek`/`ordlistadd`
// (Dyn seek via `hrdbf_app_seek_dyn`, StrOwn release), `fieldget` /
// `dbskip`, `dbappend` / `dbcommit` / `dbdelete` / `dbrecall`,
// `dbsetfound`, `dbaliasexpr` (alias-enter, fail, select/restore),
// `dbselect`, `dbselectalias`, `dbusedfn`, `dbcloseall`, `dbselectfn`,
// `dbaliasfn`, `dbgoto`, `dbsetorder`, `fieldput` (owned Dyn cell +
// stack release), `ordcreate`, `ordsetfocus`, `dbffieldput` under
// hb_rdd, `dbffieldref` (alias-enter + fieldpos + get, area restore),
// and the fallback `_` arm (`dbclosearea`/`dbgotop`/`dbgobottom`/
// `ordlistclear`/`found`/`recno`/`lastrec`/`fcount`/`bof`/`eof`/
// `deleted`).
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate80/audit80.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (124 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arm is `@dynchain`/`@dynchain_d`
// (L15556-15574), whose ids are disjoint from every `dbf_result` id,
// and no other dispatcher `handles` mentions dbf names. No
// `return`/`break`/`continue` in the span; brace balance 90/90; no
// nested fns; one closure (`flag`, `|e: &Expr|`, moves verbatim -- its
// `e` is a closure parameter shadowing the outer expression, so the
// dispatcher needs NO extra `e` parameter). The match IS the last
// statement of `cg_expr_inner` (closes at old line 17001, function at
// 17002, nothing after), which would make returns equivalent in the
// dispatcher (round-74 lesson) -- moot here, there are none. Free
// identifiers all resolve via `super::`: fns `cg_data_value`,
// `cg_dyn_stack_release`, `cg_value`, `dbf_result`, `expr_ty`, `hb_rdd`
// (private fns of hbc.rs, visible to its child modules); thread-locals
// `DBF_ALIASES`, `DBF_FIELD_SITE`; types `CgLocal`, `Expr`, `Sig`,
// `Target`, `Ty`. Forced deviations from the usual dispatcher shape:
// (a) the arm is guarded, so the guard moves into `handles(id: &str)`
// (round-78 lesson): `dbf_result(id).is_some()`. No final
// `unreachable!` arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The dispatch arm sits
// exactly where the arm stood (after `Expr::Var`, before `iif`), so
// guard order is unchanged.
// (b) the dispatcher takes the bindings with EXACTLY the types the
// match binds (`id: &String`, `args: &Vec<Expr>`): the body uses
// `id.as_str()` seven times, which only types through `&String`
// (round-75 and round-76 lessons). With the exact bound types the body
// stays 100% verbatim (inverse check: 0 lines different).
// (c) `id` IS used in the body (7 times, never shadowed), so the
// parameter keeps its name -- no `_id` rename (round-74 lesson does
// not apply).
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner). No true
// multiline string literal lives in the span (all asm strings use
// `\n` escapes on one line), so the round-79 dedent hazard does not
// apply -- verified before moving, and by the inverse check below.
//
use super::{cg_data_value, cg_dyn_stack_release, cg_value, dbf_result, expr_ty, hb_rdd, DBF_ALIASES, DBF_FIELD_SITE, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names a call with a dbf result type. Positional: the
/// dispatcher must stay exactly where the arm stood (after `Expr::Var`,
/// before `iif`).
pub(crate) fn handles(id: &str) -> bool {
    dbf_result(id).is_some()
}

/// Codegen for dbf-result calls: the moved arm, verbatim.
pub(crate) fn cg_dbf_result_builtin(id: &String, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    match id.as_str() {
        "indexkey" => {
            out.push_str("    call hrdbf_app_indexkey\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        },
        "dbusearea" if !hb_rdd() => {
            if let Expr::Str(al)=&args[3] {
                // D6a: the literal alias reaches the runtime work-area slot.
                let it=strs.len();strs.push(al.to_ascii_uppercase());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_stage\n", it, al.len()));
            }
            cg_value::cg_value(&args[2],env,sigs,strs,out,target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            out.push_str(if matches!(args[0],Expr::Log(true)){"    mov $1, %edx\n"}else{"    xor %edx, %edx\n"});
            out.push_str(if matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("DBFCDX")){"    mov $1, %ecx\n"}else{"    xor %ecx, %ecx\n"});
            // hrdbf_app_open mode: 0 readonly exclusive, 1 read-write
            // exclusive, 2 readonly shared.
            out.push_str(if matches!(&args[5],Expr::Log(false)){"    mov $1, %r8d\n"}else if matches!(&args[4],Expr::Log(true)){"    mov $2, %r8d\n"}else{"    xor %r8d, %r8d\n"});
            out.push_str("    call hrdbf_app_open\n");
            if expr_ty::expr_ty(&args[2],env,sigs)==Ty::StrOwn && !matches!(&args[2],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    add $16, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbfcreatememo" => {
            out.push_str("    sub $32, %rsp\n");
            for (i,a) in args.iter().enumerate(){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            } // Both strings stay live until the write completes.
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hrdbf_app_creatememo\n");
            for (i,a) in args.iter().enumerate(){
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}
            } // The result is true on return; a failure stops with a diagnostic.
            out.push_str("    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        }, // end of memo table creation emission
        "dbfindexon" | "dbfindextag" => {
            // TYPES-10 INDEX ON: hrdbf_app_indexon(field ptr,len, file
            // ptr,len, descending) in the SysV order of every other
            // hrdbf_app_* call; all three arguments are literals
            // (checked above), so there is nothing to release.
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
            out.push_str(if matches!(&args[2],Expr::Log(true)){"    mov $1, %eax\n"}else{"    xor %eax, %eax\n"});
            out.push_str("    mov %eax, 32(%rsp)\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8d\n");
            out.push_str(if id=="dbfindextag" {"    call hrdbf_app_indextag\n"} else {"    call hrdbf_app_indexon\n"});
            out.push_str("    xor %edx, %edx\n    add $48, %rsp\n");
        }, // end of the dbfindexon emission
        "ordlistadd" | "dbseek" => {
            if id=="dbseek" && !matches!(expr_ty::expr_ty(&args[0],env,sigs),Ty::Str|Ty::StrOwn) {
                // cg_data_value normalizes the Dyn operand to an
                // exclusively owned cell (Var reads clone). The runtime
                // extracts the character bytes (length header at
                // payload[-1]); the owned cell is released after the
                // call like any Dyn consumer. SysV arg order (tag,
                // payload, soft, last) like every other hrdbf_app_* call;
                // the Windows blob re-marshals.
                cg_data_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n");
                for (i,a) in args.iter().enumerate().skip(1){cg_value::cg_value(a,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, {}(%rsp)\n",8+i*8));}
                out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hrdbf_app_seek_dyn\n");
                out.push_str("    mov %rax, 32(%rsp)\n");
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            } else {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n");
            for (i,a) in args.iter().enumerate().skip(1){cg_value::cg_value(a,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, {}(%rsp)\n",8+i*8));}
                out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n");
                out.push_str(if id=="ordlistadd"{"    call hrdbf_app_order_add\n"}else{"    call hrdbf_app_seek\n"});
                out.push_str("    mov %rax, 32(%rsp)\n");
                if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)){out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            }
            out.push_str("    mov 32(%rsp), %rax\n    xor %edx, %edx\n    add $48, %rsp\n");
        },
        "fieldget" | "dbskip" => {
            if args.is_empty(){out.push_str("    mov $1, %eax\n");}else{
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn{out.push_str("    call hbc_dyn_to_i64\n");}
            }
            out.push_str("    mov %rax, %rdi\n");
            if id=="fieldget"{out.push_str("    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_get\n");}
            else{out.push_str("    call hrdbf_app_skip\n    mov $1, %eax\n    xor %edx, %edx\n");}
        },
        "dbusearea" if hb_rdd() => {
            let flag=|e: &Expr| matches!(e, Expr::Log(true)) as u64;
            let flags = flag(&args[0]) | ((matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("DBFCDX")) as u64)<<1) | (flag(&args[4])<<2) | (flag(&args[5])<<3);
            let alias=match &args[3] {Expr::Str(a)=>a.clone(),_=>unreachable!("checked")};
            let ia=strs.len();strs.push(alias.clone());
            cg_value::cg_value(&args[2],env,sigs,strs,out,target);
            out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov ${}, %edx\n    lea .Lstr{}(%rip), %rcx\n    mov ${}, %r8d\n    call hrdbf_app_open6\n", flags, ia, alias.len()));
            if expr_ty::expr_ty(&args[2],env,sigs)==Ty::StrOwn && !matches!(&args[2],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    add $16, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbappend" | "dbcommit" | "dbdelete" | "dbrecall" => {
            out.push_str(&format!("    call hrdbf_app_{}\n    mov $1, %eax\n    xor %edx, %edx\n", match id.as_str() {"dbappend"=>"append","dbcommit"=>"commit","dbdelete"=>"delete",_=>"recall"}));
        },
        "dbsetfound" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_set_found\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbaliasexpr" => {
            let alias=match &args[0] {Expr::Str(a)=>a.to_ascii_uppercase(),_=>unreachable!("checked")};
            let alias_msg=format!("Error BASE/1002  Alias does not exist: {}\n",alias);
            let (ia,ial)=(strs.len(),strs.len()+1);
            strs.push(alias_msg.clone());strs.push(alias.clone());
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            out.push_str(&format!("    sub $32, %rsp\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_enter\n    test %rax, %rax\n    jnz .Ldbfaexpr_in{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfaexpr_in{}:\n    mov %rax, (%rsp)\n",ial,alias.len(),k,ia,alias_msg.len(),k));
            cg_data_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hrdbf_app_select\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
        },
        "dbselect" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_select\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbselectalias" => {
            let v=match &args[0] {Expr::Str(v)=>v.to_ascii_uppercase(),_=>unreachable!("checked")};
            let it=strs.len();strs.push(v.clone());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_select_alias\n    mov $1, %eax\n    xor %edx, %edx\n", it, v.len()));
        },
        "dbusedfn" => { out.push_str("    call hrdbf_app_used\n"); },
        "dbcloseall" => { out.push_str("    call hrdbf_app_close_all\n    mov $1, %eax\n    xor %edx, %edx\n"); },
        "dbselectfn" => {
            if args.is_empty() { out.push_str("    call hrdbf_app_selected\n"); }
            else {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_alias_area\n");
                if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");}
                out.push_str("    add $16, %rsp\n");
            }
        },
        "dbaliasfn" => {
            if args.is_empty() { out.push_str("    xor %edi, %edi\n"); }
            else { cg_value::cg_value(&args[0],env,sigs,strs,out,target); out.push_str("    mov %rax, %rdi\n"); }
            out.push_str("    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_alias\n");
        },
        "dbgoto" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_goto\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbsetorder" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_ordselect\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "fieldput" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, 16(%rsp)\n");
            cg_data_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov 16(%rsp), %rdi\n    mov %rax, %rsi\n    call hrdbf_app_fieldput\n");
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "ordcreate" => {
            let mut ix=Vec::new();
            for a in args.iter() { let v=match a {Expr::Str(v)=>v.clone(),_=>unreachable!("checked")}; ix.push((strs.len(),v.len())); strs.push(v); }
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    lea .Lstr{}(%rip), %rdx\n    mov ${}, %ecx\n    lea .Lstr{}(%rip), %r8\n    mov ${}, %r9d\n    call hrdbf_app_ordcreate\n    mov $1, %eax\n    xor %edx, %edx\n", ix[0].0, ix[0].1, ix[1].0, ix[1].1, ix[2].0, ix[2].1));
        },
        "ordsetfocus" => {
            let v=match &args[0] {Expr::Str(v)=>v.clone(),_=>unreachable!("checked")};
            let it=strs.len();strs.push(v.clone());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_ordsetfocus\n", it, v.len()));
        },
        "dbffieldput" if hb_rdd() => {
            // ALIAS->NAME := e / FIELD->NAME := e (flag only): the value as an
            // owned Dyn cell, the field by name like dbffieldref, then
            // the RDD's direct field store.
            let name=match &args[0] {Expr::Str(f)=>f.clone(),_=>unreachable!("checked")};
            let alias=match &args[1] {Expr::Str(a)=>a.to_ascii_uppercase(),_=>unreachable!("checked")};
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            let alias_msg=format!("Error BASE/1002  Alias does not exist: {}\n",alias);
            let field_msg=format!("Error BASE/1003  Variable does not exist: {}\n",name.to_ascii_uppercase());
            let (ia,ifd,iname,ial)=(strs.len(),strs.len()+1,strs.len()+2,strs.len()+3);
            strs.push(alias_msg.clone());strs.push(field_msg.clone());strs.push(name.clone());strs.push(alias.clone());
            cg_data_value(&args[2],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 16(%rsp)\n");
            if !alias.is_empty() {
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_enter\n    test %rax, %rax\n    jnz .Ldbfput_alias{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfput_alias{}:\n    mov %rax, 16(%rsp)\n", ial, alias.len(), k, ia, alias_msg.len(), k));
            }
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jg .Ldbfput_ok{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfput_ok{}:\n    mov %rax, %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hrdbf_app_put\n", iname, name.len(), k, ifd, field_msg.len(), k));
            if !alias.is_empty() { out.push_str("    mov 16(%rsp), %rdi\n    call hrdbf_app_area_restore\n"); }
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbffieldput" => {
            // Native single-workarea store: same Dyn value marshaling,
            // the run-time fieldpos lookup dbffieldref uses, then the
            // direct ordinal store. An alias never opened in the
            // program fails at compile time like the read path.
            let name=match &args[0] {Expr::Str(f)=>f.clone(),_=>unreachable!("checked")};
            let alias=match &args[1] {Expr::Str(a)=>a.to_ascii_uppercase(),_=>unreachable!("checked")};
            let known=alias.is_empty()||DBF_ALIASES.with(|v|v.borrow().contains(&alias));
            let alias_msg=format!("Error BASE/1002  Alias does not exist: {}\n",alias);
            let field_msg=format!("Error BASE/1003  Variable does not exist: {}\n",name.to_ascii_uppercase());
            let (ia,ifd,iname)=(strs.len(),strs.len()+1,strs.len()+2);
            strs.push(alias_msg.clone());strs.push(field_msg.clone());strs.push(name.clone());
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            if !known {
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n",ia,alias_msg.len()));
            } else {
                cg_data_value(&args[2],env,sigs,strs,out,target);
                // D6b: on Linux the alias names its own area (the value above was evaluated in the selected one).
                let enter=!alias.is_empty() && matches!(target,Target::Linux);
                let ial=strs.len(); if enter { strs.push(alias.clone()); }
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                if enter { out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_enter\n    test %rax, %rax\n    jnz .Ldbfput_in{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfput_in{}:\n    mov %rax, 16(%rsp)\n",ial,alias.len(),k,ia,alias_msg.len(),k)); }
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jg .Ldbfput_ok{}\n",iname,name.len(),k));
                if !alias.is_empty() {out.push_str(&format!("    jz .Ldbfput_nofield{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfput_nofield{}:\n",k,ia,alias_msg.len(),k));}
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbfput_ok{}:\n    mov %rax, %rdi\n    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    call hrdbf_app_fieldput\n",ifd,field_msg.len(),k));
                if enter { out.push_str("    mov 16(%rsp), %rdi\n    call hrdbf_app_select\n"); }
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
                out.push_str("    add $32, %rsp\n");
            }
            out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbffieldref" if hb_rdd() => {
            // Same contract as the default lowering below, with real
            // work areas: alias-> selects that area for the read.
            let name=match &args[0] {Expr::Str(f)=>f.clone(),_=>unreachable!("checked")};
            let alias=match args.get(1) {Some(Expr::Str(a))=>a.to_ascii_uppercase(),_=>String::new()};
            let alias_msg=format!("Error BASE/1002  Alias does not exist: {}\n",alias);
            let field_msg=format!("Error BASE/1003  Variable does not exist: {}\n",name.to_ascii_uppercase());
            let (ia,ifd,iname,ial)=(strs.len(),strs.len()+1,strs.len()+2,strs.len()+3);
            strs.push(alias_msg.clone());strs.push(field_msg.clone());strs.push(name.clone());strs.push(alias.clone());
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            out.push_str("    sub $32, %rsp\n");
            if !alias.is_empty() {
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_enter\n    test %rax, %rax\n    jnz .Ldbffield_alias{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbffield_alias{}:\n    mov %rax, (%rsp)\n", ial, alias.len(), k, ia, alias_msg.len(), k));
            }
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jg .Ldbffield_ok{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbffield_ok{}:\n    mov %rax, %rdi\n    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_get\n", iname, name.len(), k, ifd, field_msg.len(), k));
            if !alias.is_empty() { out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hrdbf_app_area_restore\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n"); }
            out.push_str("    add $32, %rsp\n");
        },
        "dbffieldref" => {
            // Field by name (bare identifier, alias->name, FIELD->name):
            // run-time lookup in the open workarea, then the ordinal read
            // FieldGet uses. hrdbf_app_fieldpos: -1 no workarea, 0 no
            // such field. Failures raise Harbour's run-time errors with
            // the Called-from frames (hrm_fail, terminal profile).
            let name=match &args[0] {Expr::Str(f)=>f.clone(),_=>unreachable!("checked")};
            let alias=match args.get(1) {Some(Expr::Str(a))=>a.to_ascii_uppercase(),_=>String::new()};
            let known=alias.is_empty()||DBF_ALIASES.with(|v|v.borrow().contains(&alias));
            let alias_msg=format!("Error BASE/1002  Alias does not exist: {}\n",alias);
            let field_msg=format!("Error BASE/1003  Variable does not exist: {}\n",name.to_ascii_uppercase());
            let (ia,ifd,iname)=(strs.len(),strs.len()+1,strs.len()+2);
            strs.push(alias_msg.clone());strs.push(field_msg.clone());strs.push(name.clone());
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            // D6b: on Linux an alias names its own area: select it for the read, restore afterwards.
            let enter=known && !alias.is_empty() && matches!(target,Target::Linux);
            let ial=strs.len(); if enter { strs.push(alias.clone()); }
            if !known {
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n",ia,alias_msg.len()));
            } else {
                if enter { out.push_str(&format!("    sub $32, %rsp\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_alias_enter\n    test %rax, %rax\n    jnz .Ldbffield_in{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbffield_in{}:\n    mov %rax, (%rsp)\n",ial,alias.len(),k,ia,alias_msg.len(),k)); }
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jg .Ldbffield_ok{}\n",iname,name.len(),k));
                if !alias.is_empty() {out.push_str(&format!("    jz .Ldbffield_nofield{}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbffield_nofield{}:\n",k,ia,alias_msg.len(),k));}
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ldbffield_ok{}:\n    mov %rax, %rdi\n    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_get\n",ifd,field_msg.len(),k));
                if enter { out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hrdbf_app_select\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n"); }
            }
        },
        _ => {
            let helper=match id.as_str(){"dbclosearea"=>"close","dbgotop"=>"top","dbgobottom"=>"bottom","ordlistclear"=>"order_clear","found"=>"found","recno"=>"recno","lastrec"=>"lastrec","reccount"=>"reccount","fcount"=>"fcount","bof"=>"bof","eof"=>"eof","deleted"=>"deleted",_=>unreachable!()};
            out.push_str(&format!("    call hrdbf_app_{}\n",helper));
            if matches!(id.as_str(),"dbclosearea"|"dbgotop"|"dbgobottom"|"ordlistclear"){out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
        }
    }
}
