// type_expr_dispatch, extracted from hbc.rs
// in round 261 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-260: the code moved verbatim,
// modulo a uniform four-space dedent (the span was
// the whole body of type_expr, one level shallower
// here). Five blank lines are exempt from the dedent
// and move byte-exact as they are. No line ends with
// a backslash, so no multiline-string continuation
// can be touched, and no line has an odd quote count.
// The inverse check in move261.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Re-measured after round 260: type_expr is 165
// lines, of which the Expr::Call arm is 129: the
// INTERNAL_CELL_INC and method_results head, the
// dbf_result / mixed-numeric guards, the dispatcher
// guards to the already-extracted Call helpers, the
// PCount block, and the sigtail call; before the
// match sit the @dynchain_d / @dynchain statement-
// and value-position dynamic-send handling, the
// timestamp Bin/Cmp guards and the shared_local
// Dyn shortcuts; after the Call arm, one-line
// dispatch arms for Seq/Var, Bin/Cmp/logic,
// ArrLit/Index, BlockLit and Send/HashLit.
// DESIGN (whole body as one helper): moving only
// the Call arm (129 lines) would leave the pre-match
// guards behind in a stub whose only job is calling
// the arm helper, and moving only the dispatcher
// guards would scatter one ordered guard chain
// across two files for no gain; the whole body is
// 163 lines, in the usual tranche range, and its
// inputs and output are already exactly the
// caller's: e, env, sigs, n in, Result<Ty, String>
// out. real_main was studied and rejected for this
// round: its CLI span builds pos as references into
// args and default_output, so a helper returning it
// would be self-referential; check_stmts still
// needs the observe-enum design (post-match
// vas::observe, arms that continue past it, falls
// and ret crossing). The caller keeps the fn
// signature every existing caller uses (dozens of
// call sites in hbc.rs and the extracted modules
// resolve super::type_expr) and one line:
//   type_expr_dispatch::type_expr_dispatch(e, env,
//       sigs, n)
// EQUIVALENCE: every guard, arm and recursive
// type_expr call runs in the original order exactly
// once; the recursive calls still resolve to the
// hbc.rs wrapper, which delegates here, so the
// recursion shape is unchanged. The 35 return
// statements and `?` propagations are unchanged;
// no break or continue. Side effects (STMT_SEND
// toggling around @dynchain_d branches, thread-
// local reads in the guards, recursive typing of
// arguments in original order) run exactly once,
// inside the helper, as before: nothing is
// evaluated in the caller beyond passing the same
// references. Match/arm and guard order untouched.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// dbf_result, expr_mentions, is_bitindex, is_bitop,
// is_builtin, is_output_call, type_expr; modules
// expr_shape, method_arrays, method_results,
// module_static, shared_local, timestamp and the
// type_expr_* dispatch helpers; constants
// INTERNAL_CDPSELECT, INTERNAL_CELL_INC,
// INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
// INTERNAL_SETTERMCP; thread-locals
// DECIMAL_LOCAL_PROFILE, EXTERNS, IN_BLOCK,
// MACRO_CONTEXT, NUM_LOCALS, STMT_SEND,
// USER_FUNC_NAMES. All resolve via super::.
// Closures in the span capture only locals of the
// span itself (id, args, env) by reference, as
// before. NAME SHARING: module and fn share the
// name, so the caller qualifies to the module path
// (round-200 precedent).

use super::{
    dbf_result, expr_mentions, expr_shape, is_bitindex,
    is_bitop, is_builtin, is_output_call, method_arrays,
    method_results, module_static, shared_local,
    timestamp, type_expr, type_expr_arrlit_index4,
    type_expr_bin_cmp, type_expr_blocklit_hashlit,
    type_expr_call_arrtype, type_expr_call_datearr,
    type_expr_call_dbfresult, type_expr_call_defaultgtinfo,
    type_expr_call_evalval, type_expr_call_hash,
    type_expr_call_jsoncurdir, type_expr_call_mutex2,
    type_expr_call_replicateround, type_expr_call_sigtail,
    type_expr_call_sqrtatokens, type_expr_call_strfile,
    type_expr_call_thread, type_expr_seq_var, Expr,
    Local, Sig, Ty, DECIMAL_LOCAL_PROFILE, EXTERNS,
    IN_BLOCK, INTERNAL_CDPSELECT, INTERNAL_CELL_INC,
    INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
    INTERNAL_SETTERMCP, MACRO_CONTEXT, NUM_LOCALS,
    STMT_SEND, USER_FUNC_NAMES,
};

pub(crate) fn type_expr_dispatch(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
if let Expr::Call(id, a) = e { if id == "@dynchain_d" {
    // statement position: the result is discarded inside each branch, so the branches may differ in type
    for c in a[1..].chunks(2) {
        STMT_SEND.with(|f| f.set(true));
        type_expr(&c[1], env, sigs, n)?;
        STMT_SEND.with(|f| f.set(false));
    }
    return Ok(Ty::I64);
} }
if let Expr::Call(id, a) = e { if id == "@dynchain" {
    let mut ty: Option<Ty> = None;
    for c in a[1..].chunks(2) {
        let t = type_expr(&c[1], env, sigs, n)?;
        match &ty { None => ty = Some(t), Some(p) if *p == t => {}, Some(p) => return Err(format!("line {}: the methods `obj:&name(...)` can reach return different types ({:?} and {:?}); not in this increment", n, p, t)) }
    }
    return Ok(ty.expect("dynamic send candidates"));
} }
if matches!(e,Expr::Bin(_,a,b) if timestamp::known(a)||timestamp::known(b)){
    return Err(format!("line {}: timestamp arithmetic and comparison are not in phase 1",n));
}

if let Expr::Cmp(_,a,b)=e{if timestamp::known(a)||timestamp::known(b){let ta=type_expr(a,env,sigs,n)?;let tb=type_expr(b,env,sigs,n)?;if !matches!(ta,Ty::Dyn|Ty::Date)||!matches!(tb,Ty::Dyn|Ty::Date){return Err(format!("line {}: timestamp comparison requires Dyn cells or a Date mix; other mixed static kinds are outside phase4",n));}}}

if shared_local::active() && (shared_local::literal(e)||shared_local::constructor(e).is_some()) {return Ok(Ty::Dyn);}
if shared_local::optional(e).is_some() {return Ok(Ty::Dyn);}
match e {
    Expr::Seq(..) | Expr::Set(..) | Expr::Int(..) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(..) | Expr::Inc(..) | Expr::Var(..) => type_expr_seq_var::type_expr_seq_var(e, env, sigs, n),

    Expr::Call(id, args) => {
        if id==INTERNAL_CELL_INC {
            if !DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get()){return Err(format!("line {}: expression ++/-- requires a variable lvalue in this increment (cell update needs ordinary Linux without macros)",n));}
            if let Some((v,ies))=expr_shape::cell_path(&args[0]){if shared_local::active()&&shared_local::current(v){
                if module_static::is_module_binding(v)||!matches!(env.iter().find(|x|x.name==v),Some(x)if x.ty==Ty::Dyn&&!x.moved&&!x.ro&&!x.byref){return Err(format!("line {}: shared cell increment requires a local shared array",n));}
                for i in ies{if expr_mentions(i,v)||type_expr(i,env,sigs,n)?!=Ty::I64{return Err(format!("line {}: shared cell increment requires integer indexes independent of its root",n));}}
                return Ok(Ty::I64);
            }}
            if let Expr::Index(v,i)=&args[0] {
                if module_static::current(v).is_some()||!matches!(env.iter().find(|x|x.name==*v),Some(x)if matches!(x.ty,Ty::Arr(_))&&!x.moved&&!x.ro){return Err(format!("line {}: cell increment covers fixed integer arrays only",n));}
                if type_expr(i,env,sigs,n)?!=Ty::I64{return Err(format!("line {}: cell increment needs an integer index",n));}
                type_expr(&args[0],env,sigs,n)?;return Ok(Ty::I64);
            }
            return Err(format!("line {}: nested cell increment requires local shared identity",n));
        }
        if method_results::active() && id!="@dbcreate_rows" && !USER_FUNC_NAMES.with(|v|v.borrow().contains(id)) && !is_output_call(id) && !is_builtin(id,"valtype") && !(method_arrays::active() && is_builtin(id,"len")) {
            for a in args {if type_expr(a,env,sigs,n)?==Ty::Dyn{return Err(format!("line {}: B1 Dyn builtin consumer `{}` is not covered; use ValType, output, or a direct function",n,id));}}
        }
        if let Some(ty) = dbf_result(id) {
            return type_expr_call_dbfresult::type_expr_call_dbfresult(ty, id, args, env, sigs, n);
        }

        if !is_builtin(id,"round") && !is_output_call(id) && args.iter().any(|e| NUM_LOCALS.with(|ns|ns.borrow().iter().any(|v|expr_mentions(e,v)))) {
            return Err(format!("line {}: mixed numeric LOCAL cannot cross a function or unsupported builtin ABI",n));
        }

        if (is_builtin(id,"__defaultnil") || is_builtin(id,"hb_default")) || (is_builtin(id,"hb_defaultvalue")) || (is_bitindex(id))
            || (is_bitop(id)) || (is_builtin(id, "min") || is_builtin(id, "max")) || (is_builtin(id, "empty"))
            || (is_builtin(id, "procname") || is_builtin(id, "procline")) || (is_builtin(id,"fread"))
            || (id==INTERNAL_SETTERMCP || is_builtin(id,"hb_settermcp") && !EXTERNS.with(|v|v.borrow().contains(id)))
            || (id==INTERNAL_CDPSELECT || is_builtin(id,"hb_cdpselect") && !EXTERNS.with(|v|v.borrow().contains(id)))
            || (id==INTERNAL_GTINFO || is_builtin(id,"hb_gtinfo") && !EXTERNS.with(|v|v.borrow().contains(id))) {
            return type_expr_call_defaultgtinfo::type_expr_call_defaultgtinfo(id, args, env, sigs, n);
        }
        if is_builtin(id,"dispbox") || is_builtin(id,"hb_memoread")
            || ["fcreate","fopen","fwrite","fclose","freadstr","hb_flock","hb_funlock","fseek","fcommit","ferase","frename","dirremove","dirchange"].iter().any(|b|is_builtin(id,b)) || is_builtin(id,"hb_hextonum")
            || is_builtin(id,"hb_base64decode") || is_builtin(id,"hb_strformat") || is_builtin(id,"hb_base64encode") || is_builtin(id,"asciisum")
            || is_builtin(id,"charnolist") || is_builtin(id,"charslist") || is_builtin(id,"charlist") || is_builtin(id,"charnot")
            || is_builtin(id,"hb_asciiupper") || is_builtin(id,"hb_asciilower") || is_builtin(id,"hb_strtohex") || is_builtin(id,"hb_numtohex")
            || is_builtin(id,"hb_dirsepadd") || is_builtin(id,"hb_dirsepdel") || is_builtin(id,"hb_dirseptoos") || is_builtin(id,"hb_hextostr")
            || is_builtin(id,"hb_fnameextset") || is_builtin(id,"hb_fnameextsetdef") || is_builtin(id,"hb_fnameext")
            || is_builtin(id,"hb_fnamenameext") || is_builtin(id,"hb_fnamename") || is_builtin(id,"hb_fnamedir")
            || is_builtin(id,"hb_fnamesplit") || is_builtin(id,"getenv") || is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists")
            || is_builtin(id,"hb_strisutf8")
            || is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub")
            || is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap")
            || is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr")
            || is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl")
            || is_builtin(id,"ascpos")||is_builtin(id,"valpos") || is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat")
            || is_builtin(id,"hb_bsubstr") || is_builtin(id,"hb_bleft")||is_builtin(id,"hb_bright") || is_builtin(id,"hb_blen")
            || is_builtin(id,"hb_dirbase") || is_builtin(id,"hb_diskspace") || is_builtin(id,"hb_osfilemask")
            || is_builtin(id,"hb_osdriveseparator") || is_builtin(id,"hb_libname") || is_builtin(id,"hb_ps") || is_builtin(id, "os")
            || is_builtin(id, "hb_eol") || is_builtin(id, "hb_memcheck") || super::builtin_names::is_posix_getpid(id)
                || super::builtin_names::is_nwuid_fallback(id)
                || super::builtin_names::is_ft_setdate(id) || super::builtin_names::is_ft_settime(id) {
            return type_expr_call_strfile::type_expr_call_strfile(id, args, env, sigs, n);
        }
        if is_builtin(id, "afill") || is_builtin(id, "array") || is_builtin(id, "hb_isstring")
            || is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray") || is_builtin(id, "valtype") || is_builtin(id, "len") {
            return type_expr_call_arrtype::type_expr_call_arrtype(e, id, args, env, sigs, n);
        }
        if is_builtin(id, "hb_hkeys") || is_builtin(id, "hb_hhaskey") || is_builtin(id, "hb_hpos")
            || is_builtin(id, "hb_hkeyat") || is_builtin(id, "hb_hvalueat") || is_builtin(id, "hb_hscan")
            || is_builtin(id, "hb_hcasematch") || is_builtin(id, "hb_hget") || is_builtin(id, "hb_hgetdef")
            || is_builtin(id, "hb_hsetdef") || is_builtin(id, "hb_hclone") || is_builtin(id, "hb_hvalues") {
            return type_expr_call_hash::type_expr_call_hash(id, args, env, sigs, n);
        }
        if (is_builtin(id, "eval")) || (is_builtin(id, "iif"))
            || (["lower","upper","alltrim","trim","ltrim","rtrim"].iter().any(|b|is_builtin(id,b)) && args.len()==1 && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Index(v,_) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Hash&&!l.moved)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))))
            || (["ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b))) || (["upper", "lower"].iter().any(|b| is_builtin(id,b)))
            || (["left","right"].iter().any(|b|is_builtin(id,b)) && args.len()==2 && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Index(v,_) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Hash&&!l.moved)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))))
            || (["left", "right"].iter().any(|b| is_builtin(id,b))) || (is_builtin(id,"strdiff")) || (is_builtin(id,"atrepl"))
            || (is_builtin(id,"numtoken")) || (is_builtin(id,"hb_at")) || super::builtin_names::is_hb_rat(id) || (is_builtin(id, "at")) || (id=="__mvput") || (id=="__mvexist")
            || (id==INTERNAL_MEMVAR_READ) || (id=="&")
            || (["padc","rat","stuff","isdigit","isalpha","isupper","islower","strzero"].iter().any(|b|is_builtin(id,b)))
            || (is_builtin(id, "padl"))
            || (is_builtin(id,"val") && args.len()==1 && matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)))
            || (is_builtin(id, "val")) {
            return type_expr_call_evalval::type_expr_call_evalval(e, id, args, env, sigs, n);
        }
        if timestamp::family(id){return timestamp::check(id,args,env,sigs,n);}
        if super::builtin_names::is_workdays(id) || is_builtin(id, "dtos") || is_builtin(id, "stod") || is_builtin(id,"hb_stod") || is_builtin(id, "year")
            || ["day","month","dow"].iter().any(|b|is_builtin(id,b)) || ["cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b))
            || is_builtin(id, "aclone") || is_builtin(id, "atail") || is_builtin(id, "asort") || is_builtin(id, "ascan") {
            return type_expr_call_datearr::type_expr_call_datearr(id, args, env, sigs, n);
        }
        if (["sqrt","exp","log"].iter().any(|b|is_builtin(id,b))) || (is_builtin(id,"tone")) || is_builtin(id, "hb_idlesleep") || super::builtin_names::is_ft_sleep(id)
            || (is_builtin(id, "mod")) || (is_builtin(id, "int")) || (is_builtin(id, "abs")) || (is_builtin(id,"str"))
            || (is_builtin(id,"hb_ntos")) || (is_builtin(id,"hb_cstr"))
            || (is_builtin(id,"substr") && (2..=3).contains(&args.len()) && (matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) || matches!(&args[0],Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue"))))
            || (is_builtin(id,"substr")) || (is_builtin(id,"padr")) || (is_builtin(id,"date")) || (is_builtin(id,"errorlevel"))
            || (is_builtin(id,"hb_milliseconds")) || (is_builtin(id,"seconds")) || (is_builtin(id,"time")) || (is_builtin(id,"descend"))
            || (is_builtin(id,"hb_atokens")) {
            return type_expr_call_sqrtatokens::type_expr_call_sqrtatokens(id, args, env, sigs, n);
        }
        if (is_builtin(id,"hb_jsonencode")) || (is_builtin(id,"hb_jsondecode"))
            || (is_builtin(id,"ctod") && args.len()==1 && matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)))
            || (is_builtin(id,"ctod"))
            || (["hb_flink","hb_flinksym","hb_flinkread","hb_memowrit","hb_dircreate","ferror"].iter().any(|b|is_builtin(id,b)))
            || (is_builtin(id,"transform")) || (is_builtin(id,"hb_sha1") || is_builtin(id,"hb_hmac_sha1")) || (id=="hrbase_wait")
            || (id=="hbc_set_decimals") || (is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit")) || (id=="hbc_quit")
            || (id=="hbc_main_arg") || (id=="hbc_blocknil") || (id=="hbc_set_datefmt" || id=="hbc_set_century" || id=="hbc_set_epoch")
            || (is_builtin(id,"__setcentury"))
            || (id=="hbc_set_deleted" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="11"))
            || (id=="hbc_set_fixed" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="2")) || (is_builtin(id,"set"))
            || (is_builtin(id,"setcursor")) || (is_builtin(id,"inkey")) || (is_builtin(id,"dirmake"))
            || (is_builtin(id,"file") || id=="hrfile_setdefault" || id=="hrfile_setpath") || (is_builtin(id,"curdir")) {
            return type_expr_call_jsoncurdir::type_expr_call_jsoncurdir(id, args, env, sigs, n);
        }
        if (is_builtin(id,"replicate")) || (is_output_call(id)) || (is_builtin(id, "asc")) || (is_builtin(id,"strtran"))
            || (is_builtin(id,"space")) || (is_builtin(id, "chr")) || (is_builtin(id, "round")) {
            return type_expr_call_replicateround::type_expr_call_replicateround(id, args, env, sigs, n);
        }
        if is_builtin(id, "pcount") {
            if !args.is_empty() {return Err(format!("line {}: PCount takes no arguments in this increment",n));}
            if IN_BLOCK.with(|v|v.get()) {return Err(format!("line {}: PCount inside a codeblock is not in this increment",n));}
            return Ok(Ty::I64);
        }
        if is_builtin(id, "hb_threadstart") || is_builtin(id, "hb_threadjoin") || is_builtin(id, "hb_threadwait")
            || is_builtin(id, "hb_threadself") || is_builtin(id, "hb_threadid") || is_builtin(id, "hb_threadismain")
            || is_builtin(id, "hb_threaddetach") || is_builtin(id, "hb_threadwaitforall") || is_builtin(id, "hb_mutexcreate")
            || is_builtin(id, "hb_mutexlock") || is_builtin(id, "hb_mutexunlock") || is_builtin(id, "hb_mutexeval") {
            return type_expr_call_thread::type_expr_call_thread(id, args, env, sigs, n);
        }
        if is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") || is_builtin(id, "hb_mutexsubscribe")
            || is_builtin(id, "hb_mutexsubscribenow") || is_builtin(id, "hb_threadonce") || is_builtin(id, "hb_mutexqueueinfo")
            || is_builtin(id, "hb_pvalue") {
            return type_expr_call_mutex2::type_expr_call_mutex2(id, args, env, sigs, n);
        }
        return type_expr_call_sigtail::type_expr_call_sigtail(id, args, env, sigs, n);
    }
    Expr::Bin(..) | Expr::Nil | Expr::ByRef(..) | Expr::RefEval(..) | Expr::FuncRef(..) | Expr::Log(..) | Expr::LNot(..) | Expr::LAnd(..) | Expr::LOr(..) | Expr::Cmp(..) => type_expr_bin_cmp::type_expr_bin_cmp(e, env, sigs, n),
    Expr::ArrLit(..) | Expr::IdxCompound(..) | Expr::Index(..) | Expr::Index2(..) | Expr::Index3(..) | Expr::Index4(..) => type_expr_arrlit_index4::type_expr_arrlit_index4(e, env, sigs, n),
    Expr::BlockLit(..) | Expr::SelfObj => type_expr_blocklit_hashlit::type_expr_blocklit_hashlit(e, env, sigs, n),
    Expr::Send(_recv, name, _args) if name.starts_with("&dyn#") => type_expr_blocklit_hashlit::type_expr_blocklit_hashlit(e, env, sigs, n),
    Expr::Send(..) | Expr::SelfGet(..) | Expr::DArrNew | Expr::HashLit(..) => type_expr_blocklit_hashlit::type_expr_blocklit_hashlit(e, env, sigs, n),
}
}
