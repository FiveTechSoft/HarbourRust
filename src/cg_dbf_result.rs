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
        "hrdbcodepage" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_codepage\n    xor %edx, %edx\n");
        },
        "__hrdbexporttextscope"|"__hrdbimporttextscope"=>{
            // Stack option record: fields pointer, length, FOR/WHILE code
            // pointers, scope, count, format; path allocation saved separately.
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $80, %rsp\n    mov %rax, 56(%rsp)\n    mov %rdx, 64(%rsp)\n");
            let Expr::Str(fields)=&args[1] else{unreachable!()};
            let k=strs.len();strs.push(fields.clone());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n    mov %rax, (%rsp)\n    movq ${}, 8(%rsp)\n",k,fields.len()));
            for i in 2..4{if let Expr::BlockLit(bid,..)=&args[i]{out.push_str(&format!("    lea hbc_blk_{}(%rip), %rax\n",bid));}else{out.push_str("    xor %eax, %eax\n");}
                out.push_str(&format!("    mov %rax, {}(%rsp)\n",i*8));}
            for i in 4..7{
                cg_value::cg_value(&args[i],env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n",i*8));
            }
            out.push_str("    mov 56(%rsp), %rdi\n    mov 64(%rsp), %rsi\n    mov %rsp, %rdx\n");
            out.push_str(if id=="__hrdbexporttextscope"{"    call hrdbf_app_export_text_scope\n"}else{"    call hrdbf_app_import_text_scope\n"});
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn&&!matches!(&args[0],Expr::Var(_)){
                out.push_str("    mov %rax, 72(%rsp)\n    mov 56(%rsp), %rdi\n    call hbc_freestr\n    mov 72(%rsp), %rax\n");
            }
            out.push_str("    add $80, %rsp\n    xor %edx, %edx\n");
        },
        "hrdbsortto" | "hrdbtotalto" | "__hrdbsortto" | "__hrdbtotalto" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n");
            out.push_str(if id.starts_with("__"){"    mov $1, %r8d\n"}else{"    xor %r8d, %r8d\n"});
            out.push_str(if matches!(id.as_str(),"hrdbsortto"|"__hrdbsortto"){"    call hrdbf_app_sort_to\n"}else{"    call hrdbf_app_total_to\n"});
            out.push_str("    mov %rax, 24(%rsp)\n");
            for (j,arg) in args.iter().enumerate(){
                if expr_ty::expr_ty(arg,env,sigs)==Ty::StrOwn && !matches!(arg,Expr::Var(_)){
                    out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",16*j));
                }
            }
            out.push_str("    mov 24(%rsp), %rax\n    add $48, %rsp\n    xor %edx, %edx\n");
        },
        "hrdbcopystructure" | "hrdbexportsnapshot" | "hrdbappendfrom" | "__hrdbappendfrom" | "hrdbexportcsv" | "__hrdbexportcsv" | "hrdbexportsdf" | "__hrdbexportsdf" | "hrdbimportsdf" | "__hrdbimportsdf" | "hrdbimportcsv" | "__hrdbimportcsv" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            out.push_str(if id=="hrdbcopystructure" || id=="__hrdbappendfrom" || id=="__hrdbexportsdf" || id=="__hrdbexportcsv" || id=="__hrdbimportsdf" || id=="__hrdbimportcsv" {"    mov $1, %edx\n"}else{"    xor %edx, %edx\n"});
            out.push_str(if matches!(id.as_str(),"hrdbappendfrom"|"__hrdbappendfrom") {"    call hrdbf_app_append_from\n"} else if matches!(id.as_str(),"hrdbexportcsv"|"__hrdbexportcsv") {"    call hrdbf_app_export_csv\n"} else if matches!(id.as_str(),"hrdbexportsdf"|"__hrdbexportsdf") {"    call hrdbf_app_export_sdf\n"} else if matches!(id.as_str(),"hrdbimportsdf"|"__hrdbimportsdf") {"    call hrdbf_app_import_sdf\n"} else if matches!(id.as_str(),"hrdbimportcsv"|"__hrdbimportcsv") {"    call hrdbf_app_import_csv\n"} else {"    call hrdbf_app_copy_snapshot\n"});
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)){
                out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");
            }
            out.push_str("    add $16, %rsp\n    xor %edx, %edx\n");
        },
        "fieldname" | "fieldtype" | "fieldlen" | "fielddec" |
        "hb_fieldtype" | "hb_fieldlen" | "hb_fielddec" => {
            let operation = match id.as_str() {
                "fieldname" => 0,
                "fieldtype" | "hb_fieldtype" => 1,
                "fieldlen" | "hb_fieldlen" => 2,
                _ => 3,
            };
            cg_value::cg_value(&args[0], env, sigs, strs, out, target);
            out.push_str(&format!("    mov %rax, %rdi\n    mov ${}, %esi\n    call hrdbf_app_metadata\n", operation));
            if operation < 2 {
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            }
        },
        "hrdbdisplay" => {
            // The native renderer knows the scale stored in DBF numeric tags.
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            let k=super::fresh_lbl();
            out.push_str(&format!("    cmp $11, %al\n    je .Ldbdisp{k}\n    cmp $12, %al\n    jne hbc_type_error\n.Ldbdisp{k}:\n    sub $256, %rsp\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov %rsp, %rdx\n    call hrdbf_app_render\n    mov %rax, %rsi\n    mov %rsp, %rdi\n    call hbc_strcpy\n    add $256, %rsp\n"));
        },
        "directory" => {
            let default = Expr::Str("*.*".to_string());
            let mask = args.first().unwrap_or(&default);
            cg_value::cg_value(mask,env,sigs,strs,out,target);
            out.push_str("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if let Some(attr)=args.get(1) {
                cg_value::cg_value(attr,env,sigs,strs,out,target);
                out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, %rcx\n    mov %rax, %rdx\n");
            } else { out.push_str("    xor %edx, %edx\n    xor %ecx, %ecx\n"); }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_fileio_directory\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
            if let Some(attr)=args.get(1) { if expr_ty::expr_ty(attr,env,sigs)==Ty::StrOwn && !matches!(attr,Expr::Var(_)) { out.push_str("    mov 32(%rsp), %rdi\n    call hbc_freestr\n"); } }
            if expr_ty::expr_ty(mask,env,sigs)==Ty::StrOwn && !matches!(mask,Expr::Var(_)) { out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n"); }
            out.push_str("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $64, %rsp\n");
        },
        "dbstruct" => {
            out.push_str("    lea hbc_alloc(%rip), %rdi\n    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_dbstruct\n    mov -8(%rax), %rdx\n");
        },
        "rddsetdefault"|"dbsetdriver" => {
            // Return a fresh owned string even when used as a setter.
            // The RDD receives a borrowed string pair; free temporary input
            // only after the RDD copies the prior default.
            out.push_str("    sub $16, %rsp\n");
            if let Some(a)=args.first().filter(|a| !matches!(a,Expr::Nil)) {
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            }else{out.push_str("    xor %edi, %edi\n    xor %esi, %esi\n");}
            out.push_str("    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_rdddefault\n    mov %rax, 8(%rsp)\n");
            if args.first().is_some_and(|a| expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_))) {
                out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
            }
            out.push_str("    mov 8(%rsp), %rax\n    mov -8(%rax), %rdx\n    add $16, %rsp\n");
        },
        "rddlist" => {
            if args.is_empty(){out.push_str("    mov $-1, %rdi\n");}
            else {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    test %rax, %rax\n    jl hbc_type_error\n    mov %rax, %rdi\n");
            }
            out.push_str("    lea hbc_alloc(%rip), %rsi\n    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_rddlist\n    mov -8(%rax), %rdx\n");
        },
        "dbrelation"|"dbrselect" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rsi\n");
            out.push_str(if id=="dbrelation"{"    xor %edi, %edi\n"}else{"    mov $1, %edi\n"});
            out.push_str("    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_relmeta\n");
            if id=="dbrelation"{out.push_str("    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");}
            else{out.push_str("    mov %rdx, %rax\n    xor %edx, %edx\n");}
        },
        "dbf" => {
            out.push_str("    xor %edi, %edi\n    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_alias\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");
        },
        "header"|"lupdate" => {
            out.push_str(if id=="header"{"    mov $3, %edi\n"}else{"    mov $4, %edi\n"});
            out.push_str("    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_dbinfo\n    mov %rdx, %rax\n    xor %edx, %edx\n");
        },
        "neterr" => {
            if let Some(a)=args.first().filter(|a|!matches!(a,Expr::Nil)){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, %rdi\n");
            }else{out.push_str("    mov $-1, %rdi\n");}
            out.push_str("    call hrdbf_app_neterr\n    xor %edx, %edx\n");
        },
        "hrdbtryappend" => {
            out.push_str("    call hrdbf_app_try_append\n    xor %edx, %edx\n");
        },
        "recsize" => {
            out.push_str("    mov $7, %edi\n    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_dbinfo\n    mov %rdx, %rax\n    xor %edx, %edx\n");
        },
        "dbfieldinfo"|"dbrecordinfo" => {
            out.push_str("    sub $16, %rsp\n");
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n");
            if let Some(a)=args.get(1).filter(|a|!matches!(a,Expr::Nil)){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, %rsi\n");
            }else{out.push_str("    xor %esi, %esi\n");}
            out.push_str(&format!("    mov (%rsp), %rdi\n    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_{}\n    add $16, %rsp\n",if id=="dbfieldinfo"{"fieldinfo"}else{"recordinfo"}));
        },
        "rddinfo" => {
            out.push_str("    sub $32, %rsp\n");
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n");
            if let Some(a)=args.get(2).filter(|a|!matches!(a,Expr::Nil)){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, 8(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_driver_mode\n    mov %rax, 16(%rsp)\n");
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_)){
                    out.push_str("    mov 8(%rsp), %rdi\n    call hbc_freestr\n");
                }
                out.push_str("    mov 16(%rsp), %rsi\n");
            }else{out.push_str("    mov $2, %esi\n");}
            out.push_str("    mov (%rsp), %rdi\n    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_rddinfo\n    add $32, %rsp\n");
        },
        "dbinfo"|"dbfilter"|"rddname"|"dbdriver" => {
            if id=="dbinfo"{
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    test %rax, %rax\n    jl hbc_type_error\n    mov %rax, %rdi\n");
            }else if id=="dbfilter"{out.push_str("    mov $-1, %rdi\n");}
            else{out.push_str("    mov $-2, %rdi\n");}
            out.push_str("    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_dbinfo\n");
            if id!="dbinfo"{out.push_str("    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");}
        },
        "orddescend" if args.len()==3 => {
            cg_value::cg_value(&args[2],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_orddescend_set\n    xor %edx, %edx\n");
        },
        "ordkeycount" if args.len()==3 => {
            out.push_str("    sub $32, %rsp\n");
            cg_data_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_value::cg_value(&args[2],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hrdbf_app_ordkeycount_raw\n    mov %rax, 16(%rsp)\n");
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n    xor %edx, %edx\n");
        },
        "ordkeycount" | "ordkeyno" if args.is_empty() => {
            out.push_str(&format!("    call hrdbf_app_{}\n    xor %edx, %edx\n",id));
        },
        "indexkey"|"ordbagname"|"ordbagext"|"ordcount"|"dborderinfo"|"ordinfo"|"ordkey"|"ordfor"|"ordisunique"|"orddescend"|"ordkeyval"|"ordkeycount"|"ordkeyno" => {
            if matches!(id.as_str(),"dborderinfo"|"ordinfo"){
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    test %rax, %rax\n    jl hbc_type_error\n    mov %rax, %rdi\n    mov $1, %esi\n    xor %edx, %edx\n    lea hbc_strcpy(%rip), %rcx\n    call hrdbf_app_ordmeta\n");
            } else {
                let op=match id.as_str(){"ordbagname"=>-1,"ordbagext"=>-2,"ordcount"=>-3,"indexkey"=>-4,"ordkey"=>-5,"ordfor"=>-6,"ordisunique"=>-7,"orddescend"=>-8,"ordkeyval"=>-9,"ordkeycount"=>-10,"ordkeyno"=>-11,_=>unreachable!()};
                out.push_str("    sub $32, %rsp\n");
                if let Some(a)=args.first(){cg_data_value(a,env,sigs,strs,out,target);}
                else{out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
                out.push_str(&format!("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov ${}, %rdi\n    mov %rax, %rsi\n    lea hbc_strcpy(%rip), %rcx\n    call hrdbf_app_ordmeta\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n",op));
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
                out.push_str("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $32, %rsp\n");
                if matches!(id.as_str(),"ordcount"|"ordisunique"|"orddescend"|"ordkeycount"|"ordkeyno"){out.push_str("    mov %rdx, %rax\n    xor %edx, %edx\n");}
                else if id!="ordkeyval"{out.push_str("    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");}
            }
        },
        "dbusearea"|"hrdbtryusearea" => {
            let flag=|i:usize| matches!(args.get(i),Some(Expr::Log(true))) as u64;
            let (new,shared,readonly)=(flag(0),flag(4),flag(5));
            let owned_temp=|a:&Expr| expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_));
            // Save evaluated driver mode, filename, alias in distinct stack
            // slots. The global native alias staging buffer is populated
            // immediately before open; nested filename/alias expressions
            // cannot consume it. Each expression is evaluated once.
            out.push_str("    sub $48, %rsp\n");
            let driver=match &args[1]{
                Expr::Nil=>Some(2),
                Expr::Str(d) if d.is_empty()=>Some(2),
                Expr::Str(d) if d.eq_ignore_ascii_case("HRVFP")=>Some(3),
                Expr::Str(d)=>Some(if d.eq_ignore_ascii_case("DBFCDX"){1}else{0}),
                _=>None,
            };
            if let Some(mode)=driver {
                out.push_str(&format!("    movq ${mode}, 32(%rsp)\n"));
            }else{
                cg_value::cg_value(&args[1],env,sigs,strs,out,target);
                out.push_str("    mov %rax, 40(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_driver_mode\n    mov %rax, 32(%rsp)\n");
                if owned_temp(&args[1]){out.push_str("    mov 40(%rsp), %rdi\n    call hbc_freestr\n");}
            }
            cg_value::cg_value(&args[2],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            let alias=args.get(3).filter(|a| !matches!(a,Expr::Nil));
            if let Some(a)=alias {
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
            }else{
                out.push_str("    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n");
            }
            let k=super::fresh_lbl();
            if hb_rdd() {
                // Preserve pre-B16C flags; bit 4 denotes omitted driver.
                let fixed=new | (shared<<2) | (readonly<<3);
                out.push_str(&format!("    mov 32(%rsp), %rdx\n    cmp $2, %rdx\n    je .Ldbuse_default{k}\n    shl $1, %rdx\n    jmp .Ldbuse_mode{k}\n.Ldbuse_default{k}:\n    mov $16, %edx\n.Ldbuse_mode{k}:\n    or ${fixed}, %edx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rcx\n    mov 24(%rsp), %r8\n    call hrdbf_app_open6\n"));
            }else{
                let writable=(shared<<1)|(1-readonly);
                out.push_str(&format!("    mov 24(%rsp), %rsi\n    test %rsi, %rsi\n    jz .Ldbuse_alias{k}\n    mov 16(%rsp), %rdi\n    call hrdbf_app_alias_stage\n.Ldbuse_alias{k}:\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov ${new}, %edx\n    mov 32(%rsp), %rcx\n    mov ${writable}, %r8d\n    call hrdbf_app_{}\n",if id=="hrdbtryusearea"{"try_open"}else{"open"}));
            }
            if id=="hrdbtryusearea"{out.push_str("    mov %rax, 32(%rsp)\n");}
            if owned_temp(&args[2]){out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            if alias.is_some_and(owned_temp){out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");}
            if id=="hrdbtryusearea"{out.push_str("    mov 32(%rsp), %rax\n    add $48, %rsp\n    xor %edx, %edx\n");}
            else{out.push_str("    add $48, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");}
        },
        "@dbcreate_rows" => {
            let k = super::fresh_lbl();
            let win = matches!(target, Target::Windows);
            let external = hb_rdd();
            let Expr::Int(mode) = &args[2] else { unreachable!() };
            let rows_ty = expr_ty::expr_ty(&args[1],env,sigs);
            // The validated image is independent of source ownership. Save
            // the evaluated pair, validate it, then release owned temporaries.
            out.push_str("    sub $3312, %rsp\n");
            cg_value::cg_value(&args[1],env,sigs,strs,out,target);
            if rows_ty==Ty::DArrRef2 {
                out.push_str("    mov 8(%rax), %rdx\n    mov (%rax), %rax\n");
            }
            let helper = if rows_ty==Ty::Dyn {"hrdbf_build_dyn_rows"} else {"hrdbf_build_rows_mode"};
            out.push_str(&format!("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    lea 64(%rsp), %rdx\n    mov ${mode}, %ecx\n    call {helper}\n    test %rax, %rax\n    jz .Ldbr_error{k}\n    mov %rax, 32(%rsp)\n"));
            if matches!(&args[1],Expr::Call(_,_)|Expr::ArrLit(_)|Expr::Send(..)) {
                if rows_ty==Ty::DArr2 {
                    out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_free2\n");
                } else if rows_ty==Ty::Dyn && super::dyn_expr_owned::dyn_expr_owned(&args[1]) {
                    // Registry arrays (tag 16) are GC roots, not owned
                    // buffers. An owned tag-8 result requires deep release.
                    out.push_str(&format!("    cmpq $8, (%rsp)\n    jne .Ldbr_keep{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Ldbr_keep{k}:\n"));
                }
            }
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 16(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            if external {
                out.push_str(&format!("    lea 64(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    mov ${mode}, %r8d\n    call hrdbf_app_create_rows_rdd_mode\n"));
            } else if win {
                out.push_str("    lea 64(%rsp), %rdx\n    mov 32(%rsp), %rcx\n    call hrdbf_app_createwin_path\n");
            } else {
                out.push_str(&format!(r#"    test %rsi, %rsi
    jz .Ldbr_error{k}
    cmp $258, %rsi
    ja .Ldbr_error{k}
    xor %ecx, %ecx
.Ldbr_path{k}:
    cmpb $0, (%rdi,%rcx)
    je .Ldbr_error{k}
    inc %rcx
    cmp %rsi, %rcx
    jb .Ldbr_path{k}
    cmpb $47, -1(%rdi,%rsi)
    je .Ldbr_error{k}
    lea .Ldbr_ext{k}(%rip), %rdx
    mov $4, %ecx
    call hbc_fnameextsetdef_linux
    mov %rax, 40(%rsp)
    mov %rdx, 48(%rsp)
    call hbc_date_today
    mov $100, %ecx
    xor %edx, %edx
    div %ecx
    movb %dl, 67(%rsp)
    xor %edx, %edx
    div %ecx
    movb %dl, 66(%rsp)
    sub $1900, %eax
    movb %al, 65(%rsp)
    mov 40(%rsp), %rdi
    mov 48(%rsp), %rsi
    cmpb $131, 64(%rsp)
    jne .Ldbr_plain{k}
    lea 64(%rsp), %rdx
    mov 32(%rsp), %rcx
    call hrdbf_app_creatememo
    mov 40(%rsp), %rdi
    call hbc_freestr
    jmp .Ldbr_done{k}
.Ldbr_plain{k}:
    mov $578, %edx
    call hbc_fileio_open
    mov %rax, 48(%rsp)
    mov 40(%rsp), %rdi
    call hbc_freestr
    cmpq $0, 48(%rsp)
    jl .Ldbr_error{k}
    mov 48(%rsp), %rdi
    lea 64(%rsp), %rsi
    mov 32(%rsp), %rdx
    call hbc_fileio_write
    mov %rax, 56(%rsp)
    mov 48(%rsp), %rdi
    call hbc_fileio_close
    test %eax, %eax
    jz .Ldbr_error{k}
    mov 56(%rsp), %rax
    cmp 32(%rsp), %rax
    jne .Ldbr_error{k}
.Ldbr_done{k}:
"#));
            }
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {
                out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");
            }
            let arg = if win && !external { "%rcx" } else { "%rdi" };
            let fail = if external { "hrdbf_app_create_rows_fail" } else { "hrdbf_app_fail" };
            out.push_str(&format!(r#"    jmp .Ldbr_ok{k}
.Ldbr_error{k}:
    lea .Ldbr_msg{k}(%rip), {arg}
    call {fail}
    ud2
.Ldbr_msg{k}:
    .ascii "dbCreate failed (field structure, path or write)"
    .byte 10,0
.Ldbr_ext{k}:
    .byte 46,100,98,102
.Ldbr_ok{k}:
    add $3312, %rsp
    mov $1, %eax
    xor %edx, %edx
"#));
        },
        "dbfcreatewin" => {
            let Expr::Str(hex) = &args[1] else { unreachable!() };
            let k = strs.len();
            strs.push(String::new());
            if let Expr::Str(path) = &args[0] {
            let path_bytes = path.bytes().chain(std::iter::once(0)).map(|b| b.to_string()).collect::<Vec<_>>().join(",");
            let bytes = (0..hex.len()).step_by(2).map(|i| u8::from_str_radix(&hex[i..i+2],16).unwrap().to_string()).collect::<Vec<_>>().join(",");
            out.push_str(&format!("    jmp .Ldbcw_run{k}\n.Ldbcw_data{k}:\n    .byte {bytes}\n.Ldbcw_path{k}:\n    .byte {path_bytes}\n.Ldbcw_run{k}:\n    lea .Ldbcw_path{k}(%rip), %rdi\n    lea .Ldbcw_data{k}(%rip), %rsi\n    mov ${}, %edx\n    call hrdbf_app_createwin\n    xor %edx, %edx\n", hex.len()/2));
            } else {
                let bytes = (0..hex.len()).step_by(2).map(|i| u8::from_str_radix(&hex[i..i+2],16).unwrap().to_string()).collect::<Vec<_>>().join(",");
                out.push_str(&format!("    jmp .Ldbcw_run{k}\n.Ldbcw_data{k}:\n    .byte {bytes}\n.Ldbcw_run{k}:\n"));
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, %rdi\n    mov %rdx, %rsi\n    lea .Ldbcw_data{k}(%rip), %rdx\n    mov ${}, %ecx\n    call hrdbf_app_createwin_path\n    xor %edx, %edx\n", hex.len()/2));
            }
        },
        "dbcreateindex" => {
            // Both string pairs remain live across argument evaluation and RDD call.
            out.push_str("    sub $32, %rsp\n");
            for (i,a) in args.iter().enumerate() {
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hrdbf_app_createindex\n");
            for (i,a) in args.iter().enumerate() {
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {
                    out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));
                }
            }
            out.push_str("    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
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
        "dbfindextagopts" | "dbfindexonopts" => {
            out.push_str("    sub $48, %rsp\n");
            for (i,a) in args.iter().enumerate(){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    mov 40(%rsp), %r9\n");
            out.push_str(if id=="dbfindexonopts" {"    call hrdbf_app_indexon_opts\n"} else {"    call hrdbf_app_indextag_opts\n"});
            out.push_str("    add $48, %rsp\n    xor %edx, %edx\n");
        },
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
            out.push_str(if id=="dbfindextag" && matches!(&args[2],Expr::Log(true)) {"    call hrdbf_app_indextag_ex\n"} else if id=="dbfindextag" {"    call hrdbf_app_indextag\n"} else {"    call hrdbf_app_indexon\n"});
            out.push_str("    xor %edx, %edx\n    add $48, %rsp\n");
        }, // end of the dbfindexon emission
        "ordlistadd" | "dbsetindex" | "dbseek" => {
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
                out.push_str(if id!="dbseek"{"    call hrdbf_app_order_add\n"}else{"    call hrdbf_app_seek\n"});
                out.push_str("    mov %rax, 32(%rsp)\n");
                if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)){out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            }
            if id=="dbsetindex" {out.push_str("    mov $1, %eax\n    xor %edx, %edx\n    add $48, %rsp\n");}
            else {out.push_str("    mov 32(%rsp), %rax\n    xor %edx, %edx\n    add $48, %rsp\n");}
        },
        "dbselectarea" | "dbselectfn" | "fieldpos"
            if args.len() == 1 && expr_ty::expr_ty(&args[0],env,sigs) == Ty::Dyn => {
            // Alias() returns an owned cell. Snapshot borrowed locals through
            // the standard scalar path before calling any work-area helper.
            cg_data_value(&args[0],env,sigs,strs,out,target);
            let k = super::fresh_lbl();
            out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    je .Lwa_string{k}\n    cmp $2, %al\n    je .Lwa_string{k}\n"));
            if id == "dbselectarea" {
                out.push_str(&format!("    test %al, %al\n    je .Lwa_integer{k}\n    cmp $9, %al\n    je .Lwa_integer{k}\n    cmp $12, %al\n    jne .Lwa_bad{k}\n.Lwa_integer{k}:\n    call hbc_dyn_to_i64\n    mov %rax, %rdi\n    call hrdbf_app_select\n    jmp .Lwa_done{k}\n"));
            }
            out.push_str(&format!(".Lwa_bad{k}:\n"));
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str(&format!("    add $32, %rsp\n    jmp hbc_type_error\n.Lwa_string{k}:\n    test %rdx, %rdx\n    jz .Lwa_bad{k}\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n"));
            match id.as_str() {
                "dbselectarea" => out.push_str("    call hrdbf_app_select_alias\n"),
                "dbselectfn" => out.push_str("    call hrdbf_app_alias_area\n"),
                _ => out.push_str(&format!("    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jns .Lwa_done{k}\n    xor %eax, %eax\n")),
            }
            out.push_str(&format!(".Lwa_done{k}:\n"));
            if id != "dbselectarea" { out.push_str("    mov %rax, 16(%rsp)\n"); }
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            if id == "dbselectarea" { out.push_str("    mov $1, %eax\n"); }
            else { out.push_str("    mov 16(%rsp), %rax\n"); }
            out.push_str("    add $32, %rsp\n    xor %edx, %edx\n");
        },
        "fieldpos" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_fieldpos\n    test %rax, %rax\n    jns .Lfieldpos_ok{}\n    xor %eax, %eax\n.Lfieldpos_ok{}:\n    mov %rax, 8(%rsp)\n",k,k));
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {
                out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
            }
            out.push_str("    mov 8(%rsp), %rax\n    add $16, %rsp\n    xor %edx, %edx\n");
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
        "ordcondset" => {
            out.push_str("    sub $48, %rsp\n");
            if let Some(a)=args.first().filter(|a|!matches!(a,Expr::Nil)){
                cg_value::cg_value(a,env,sigs,strs,out,target);
            }else{out.push_str("    xor %eax, %eax\n    xor %edx, %edx\n");}
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            for (i,slot) in [(10,16),(13,24)]{
                if let Some(a)=args.get(i).filter(|a|!matches!(a,Expr::Nil)){cg_value::cg_value(a,env,sigs,strs,out,target);}
                else{out.push_str("    xor %eax, %eax\n");}
                out.push_str(&format!("    mov %rax, {}(%rsp)\n",slot));
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hrdbf_app_ordcondset\n    mov %rax, 32(%rsp)\n");
            if let Some(a)=args.first(){if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_)){out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}}
            out.push_str("    mov 32(%rsp), %rax\n    add $48, %rsp\n    xor %edx, %edx\n");
        },
        "ordkeyadd"|"ordkeydel" => {
            out.push_str("    sub $32, %rsp\n");
            if let Some(a)=args.first(){cg_data_value(a,env,sigs,strs,out,target);}
            else{out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n");
            out.push_str(if id=="ordkeyadd"{"    mov $1, %edx\n"}else{"    xor %edx, %edx\n"});
            out.push_str("    call hrdbf_app_ordkeychange\n    mov %rax, 16(%rsp)\n");
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n    xor %edx, %edx\n");
        },
        "orddestroy" => {
            out.push_str("    sub $48, %rsp\n");
            for (i,a) in args.iter().take(2).enumerate(){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            if args.len()==1 {out.push_str("    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n");}
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    ");
            out.push_str(if args.len()==3 {"    call hrdbf_app_orddestroy_last\n"}else{"    call hrdbf_app_orddestroy\n"});
            out.push_str("    mov %rax, 32(%rsp)\n");
            for (i,a) in args.iter().take(2).enumerate(){
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_)){out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}
            }
            out.push_str("    mov 32(%rsp), %rax\n    add $48, %rsp\n    xor %edx, %edx\n");
        },
        "ordskipunique" => {
            if args.is_empty(){out.push_str("    mov $1, %rax\n");}
            else {cg_value::cg_value(&args[0],env,sigs,strs,out,target);}
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_ordskipunique\n    xor %edx, %edx\n");
        },
        "ordkeygoto" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n    call hrdbf_app_ordkeygoto\n    xor %edx, %edx\n");
        },
        "ordname" => {
            if args.is_empty() {out.push_str("    xor %edi, %edi\n");}
            else {cg_value::cg_value(&args[0],env,sigs,strs,out,target);out.push_str("    mov %rax, %rdi\n");}
            out.push_str("    lea hbc_strcpy(%rip), %rsi\n    call hrdbf_app_ordname\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");
        },
        "ordnumber" | "indexord" => {
            if args.is_empty(){out.push_str("    xor %edi, %edi\n    xor %esi, %esi\n    call hrdbf_app_ordnumber\n    xor %edx, %edx\n");}
            else {
                cg_value::cg_value(&args[0],env,sigs,strs,out,target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_ordnumber\n    mov %rax, 8(%rsp)\n");
                if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)){out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
                out.push_str("    mov 8(%rsp), %rax\n    add $16, %rsp\n    xor %edx, %edx\n");
            }
        },
        "ordscope" => {
            out.push_str("    sub $48, %rsp\n");
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, 16(%rsp)\n");
            if let Some(a)=args.get(1){cg_data_value(a,env,sigs,strs,out,target);}
            else {out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
            out.push_str(&format!("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov 16(%rsp), %rdi\n    mov ${}, %esi\n    mov %rax, %rdx\n    mov 8(%rsp), %rcx\n    lea hbc_strcpy(%rip), %r8\n    call hrdbf_app_ordscope\n    mov %rax, 24(%rsp)\n    mov %rdx, 32(%rsp)\n",if args.len()==2{1}else{0}));
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    mov 24(%rsp), %rax\n    mov 32(%rsp), %rdx\n    add $48, %rsp\n");
        },
        "dbpack" | "__dbpack" | "dbzap" | "__dbzap" | "ordlistrebuild" | "dbreindex" => {
            let op=match id.as_str() {"dbpack" | "__dbpack"=>"pack","dbzap" | "__dbzap"=>"zap",_=>"reindex"};
            out.push_str(&format!("    call hrdbf_app_{}\n    mov $1, %eax\n    xor %edx, %edx\n",op));
        },
        "dbcommitall" => {
            out.push_str("    call hrdbf_app_commit_all\n    mov $1, %eax\n    xor %edx, %edx\n");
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
            out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n");
            // The external RDD seam restores the saved Harbour workarea.
            out.push_str(if hb_rdd() { "    call hrdbf_app_area_restore\n" } else { "    call hrdbf_app_select\n" });
            out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
        },
        "dbselectarea" => {
            let ty=expr_ty::expr_ty(&args[0],env,sigs);
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            if ty==Ty::I64 {
                out.push_str("    mov %rax, %rdi\n    call hrdbf_app_select\n");
            } else {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hrdbf_app_select_alias\n");
                if ty==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {
                    out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
                }
                out.push_str("    add $16, %rsp\n");
            }
            out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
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
        "dbsetfilter" if matches!(args.first(),Some(Expr::BlockLit(..))) => {
            let Expr::BlockLit(bid,..)=&args[0] else {unreachable!()};
            if let Some(Expr::Str(text))=args.get(1){
                let k=strs.len();strs.push(text.clone());
                out.push_str(&format!("    lea hbc_blk_{}(%rip), %rdi\n    lea .Lstr{}(%rip), %rsi\n    mov ${}, %edx\n    call hrdbf_app_filter_block_text\n    xor %edx, %edx\n",bid,k,text.len()));
            }else{
                out.push_str(&format!("    lea hbc_blk_{}(%rip), %rdi\n    call hrdbf_app_filter_block\n    xor %edx, %edx\n",bid));
            }
        },
        "dbeval" => {
            out.push_str("    sub $48, %rsp\n");
            for i in 0..6 {
                match args.get(i) {
                    Some(Expr::BlockLit(bid,..)) => out.push_str(&format!("    lea hbc_blk_{}(%rip), %rax\n",bid)),
                    None | Some(Expr::Nil) => out.push_str(if i==3 || i==4 {"    mov $-1, %rax\n"}else{"    xor %eax, %eax\n"}),
                    Some(a) => cg_value::cg_value(a,env,sigs,strs,out,target),
                }
                out.push_str(&format!("    mov %rax, {}(%rsp)\n",i*8));
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    mov 40(%rsp), %r9\n    call hrdbf_app_eval\n    add $48, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbsetfilter" | "dbsetrelation" | "dbaddrelation" => {
            let relation=id!="dbsetfilter";
            out.push_str("    sub $32, %rsp\n");
            for (i,a) in args.iter().enumerate(){
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            if relation{
                out.push_str("    mov 16(%rsp), %rdi\n    mov 24(%rsp), %rsi\n    mov (%rsp), %rdx\n    mov 8(%rsp), %rcx\n");
                out.push_str(if id=="dbaddrelation" {"    call hrdbf_app_relation_add\n"}else{"    call hrdbf_app_relation\n"});
            }else{out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hrdbf_app_filter\n");}
            for (i,a) in args.iter().enumerate(){
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)){
                    out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));
                }
            }
            out.push_str("    add $32, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "dbclearfilter" | "dbclearrelation" => {
            out.push_str("    xor %edi, %edi\n    xor %esi, %esi\n");
            if id=="dbclearrelation"{out.push_str("    xor %edx, %edx\n    xor %ecx, %ecx\n    call hrdbf_app_relation\n");}
            else{out.push_str("    call hrdbf_app_filter\n");}
            out.push_str("    xor %edx, %edx\n");
        },
        "dbrefresh" => {
            out.push_str("    call hrdbf_app_refresh\n    xor %edx, %edx\n");
        },
        "dbrlock" | "dbrunlock" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rdi\n");
            if id=="dbrlock" {out.push_str("    call hrdbf_app_rlock_at\n    xor %edx, %edx\n");}
            else {out.push_str("    call hrdbf_app_runlock_at\n    mov $1, %eax\n    xor %edx, %edx\n");}
        },
        "dbrlocklist" => {
            out.push_str("    lea hbc_alloc(%rip), %rdi\n    call hrdbf_app_rlock_list\n    mov -8(%rax), %rdx\n");
        },
        "rlock" | "flock" => {
            out.push_str(if id=="rlock" {"    call hrdbf_app_rlock\n"}else{"    call hrdbf_app_flock\n"});
            out.push_str("    xor %edx, %edx\n");
        },
        "dbunlock" | "dbunlockall" => {
            out.push_str(if id=="dbunlock" {"    call hrdbf_app_unlock\n"}else{"    call hrdbf_app_unlock_all\n"});
            out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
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
            out.push_str("    sub $48, %rsp\n");
            for (i,a) in args.iter().take(3).enumerate() {
                cg_value::cg_value(a,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            }
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    mov 40(%rsp), %r9\n    ");
            out.push_str(if args.len()==4 {"    call hrdbf_app_ordcreate_replace\n"}else{"    call hrdbf_app_ordcreate\n"});
            for (i,a) in args.iter().take(3).enumerate() {
                if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)) {
                    out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));
                }
            }
            out.push_str("    add $48, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n");
        },
        "ordsetfocus" => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    lea hbc_strcpy(%rip), %rdx\n    call hrdbf_app_ordsetfocus\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
            if expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_)) {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
            out.push_str("    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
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
        "reccount" if matches!(target, Target::Windows) && !hb_rdd() => {
            // The shipped PE DBF blob predates the RecCount export.
            // Used() is safe with no open area. LastRec() has the same
            // physical count when the current area is open.
            let k=DBF_FIELD_SITE.with(|c|{let k=c.get();c.set(k+1);k});
            out.push_str(&format!("    call hrdbf_app_used\n    test %rax, %rax\n    jz .Ldbfrec_count_done{}\n    call hrdbf_app_lastrec\n.Ldbfrec_count_done{}:\n", k,k));
        },
        _ => {
            let helper=match id.as_str(){"dbclosearea"=>"close","dbgotop"=>"top","dbgobottom"=>"bottom","ordlistclear"|"dbclearindex"=>"order_clear","found"=>"found","recno"=>"recno","lastrec"=>"lastrec","reccount"=>"reccount","fcount"=>"fcount","bof"=>"bof","eof"=>"eof","deleted"=>"deleted",_=>unreachable!()};
            out.push_str(&format!("    call hrdbf_app_{}\n",helper));
            if matches!(id.as_str(),"dbclosearea"|"dbgotop"|"dbgobottom"|"ordlistclear"|"dbclearindex"){out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");}
        }
    }
}
