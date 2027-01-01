// type_expr_call_jsoncurdir, extracted from hbc.rs
// in round 256 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-255: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces, no line ends with a
// backslash, and the only odd-quote line is the
// hb_jsonEncode comment carrying escaped quotes), so
// the dedent cannot touch string content. The inverse
// check in move256.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 255: type_expr is 1,308 lines
// and almost all of it is the single Expr::Call arm
// (1,272 lines). This round takes the
// hb_jsonencode..curdir run (202 lines, between the
// sqrtatokens dispatcher guard and the replicate
// block), 23 if-blocks.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 23 verbatim block
// conditions in their original order, each condition
// parenthesised, then `return
// type_expr_call_jsoncurdir::type_expr_call_jsoncurdir(
// id, args, env, sigs, n);` (the span never reads the
// whole call expression, so it is not passed). args
// keeps the caller's &Vec<Expr> type. If no condition
// holds, control falls to the replicate block exactly
// as before; if one holds, this fn re-tests the same
// conditions in the same order and the matching block
// runs.
// MIXED CONDITIONS, audited: 20 conditions are pure
// is_builtin tests, an array-any of pure is_builtin
// tests (the flink family), plain id equality tests, or
// disjunctions of those. Three are mixed: the Dyn ctod
// block (ctod with args.len()==1 and a Dyn-var shape
// test on args[0]) and the two set blocks
// (hbc_set_deleted / hbc_set_fixed, or set with a
// literal Int selector "11" / "2" shape test on
// args.first()). Their extra tests are pure reads:
// args.len(), args.first(), matches! shape tests, and
// an env.iter().rev().any(...) predicate that only
// reads name/ty; the array-any closures only capture id
// by reference. is_builtin is pure for a fixed id (it
// only reads the USER_FUNC_NAMES thread-local and
// compares names). Nothing between the guard and the
// re-test mutates env, args, id or USER_FUNC_NAMES,
// and short-circuit order inside each condition is
// preserved verbatim (args[0] is only indexed after
// the args.len test holds; args.first() cannot panic),
// so the duplicated tests cannot change the outcome or
// any state, and cannot panic where the original would
// not. REPEATED NAMES: ctod appears in the mixed block
// and again in the next, pure block; set appears in
// both mixed blocks and again in the pure block after
// them. The guard disjoins every condition verbatim
// and this fn re-tests in original order, so a typed
// shape or a wrong arity failing the mixed ctod
// condition falls through to the pure ctod block, a
// Set(5)/Set(4)/Set(99) failing both mixed set
// conditions falls through to the pure set block, and
// Set(11)/Set(2) still hit their mixed blocks first,
// exactly as before. No block can fall out of the
// span: every block tail is an unconditional return
// (hrbase_wait carries its reject return and its Ok
// return on one line), so whichever guard condition
// held, the matching block returns; the trailing
// unreachable! is therefore dead by construction, not
// a new failure mode, and no handled-signal design is
// needed.
// The span carries 72 return statements, no break and
// no continue; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly. The `?`
// propagations likewise return the same Err.
// Match/arm order is untouched: the guard sits where
// hb_jsonencode stood, after the sqrtatokens guard and
// before the replicate block.
// The blocks type hb_JsonEncode, hb_JsonDecode, CToD
// (Dyn and static), the flink family, Transform,
// hb_Sha1/hb_Hmac_Sha1, WAIT, SET DECIMALS, ALTD/
// ctinit/ctexit, quit/main-arg/blocknil, SET DATE/
// CENTURY/EPOCH, __SetCentury, SET DELETED, SET
// FIXED, Set, SetCursor, InKey, DirMake, File and
// CurDir.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, is_builtin, ty_name, type_expr; modules
// dyn_expr_owned, expr_shape, num_fold, timestamp;
// thread-locals CURDIR_LINUX_NATIVE, DBF_USED,
// DBF_WINDOWS, DECIMAL_LOCAL_PROFILE, DIRMAKE_USED,
// DIRMAKE_WIN, FILE_USED, INKEY_USED, INKEY_WIN,
// MACHO_MODE, MACRO_CONTEXT, ORDINARY_NATIVE, THREADS.
// All resolve via super::. Closures capture only
// pattern bindings / locals by reference (the array-any
// and env predicates, the Transform owned test, the
// thread-local readers).
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    apply_moves, dyn_expr_owned, expr_shape, is_builtin,
    num_fold, timestamp, ty_name, type_expr, Expr, Local,
    Sig, Ty, CURDIR_LINUX_NATIVE, DBF_USED, DBF_WINDOWS,
    DECIMAL_LOCAL_PROFILE, DIRMAKE_USED, DIRMAKE_WIN,
    FILE_USED, INKEY_USED, INKEY_WIN, MACHO_MODE,
    MACRO_CONTEXT, ORDINARY_NATIVE, THREADS,
};

pub(crate) fn type_expr_call_jsoncurdir(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id,"hb_jsonencode") {
        // hb_jsonEncode(value): a clean-room JSON writer fitted to
        // the black-box oracle (tests/jsonencode-bb/README.md):
        // hashes and dynamic arrays render in insertion order with
        // no spaces ({"a":1}; nil -> null, logicals -> true/false,
        // nested containers recurse), strings escape \" \\ \n \t
        // \r and \u00XX for the other control bytes, floats keep
        // the item's written decimals (1.0 -> "1.0") and dates
        // render as their DToS text inside a JSON string.
        // Admitted: typed scalars (integer, float, string, logical,
        // date), Hash, DArr/DArrU/DArr2/DArrS and Dyn (its runtime
        // cell tags 0/9/1/2/3/4/5/8 encode; any other tag is the
        // clean runtime type error). An owned Dyn temporary stays a
        // named rejection (its release would need unwind cleanup).
        if args.len()!=1 { return Err(format!("line {}: `hb_jsonEncode` takes one argument in this increment",n)); }
        let t=type_expr(&args[0],env,sigs,n)?;
        if matches!(t,Ty::DArr3|Ty::DArr4) {
            return Err(format!("line {}: `hb_jsonEncode` for DArr3/DArr4 is outside this increment",n));
        }
        if !matches!(t,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Hash|Ty::DArr|Ty::DArrU|Ty::DArr2|Ty::DArrDyn|Ty::DArrS|Ty::Dyn) {
            return Err(format!("line {}: `hb_jsonEncode` takes a typed scalar, Hash or dynamic array in this increment ({})",n,ty_name(t)));
        }
        if t==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(&args[0]) {
            return Err(format!("line {}: `hb_jsonEncode` with an owned dynamic temporary is outside this increment (bind it to a variable first)",n));
        }
        apply_moves(&args[0],env,sigs,false);
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_jsondecode") {
        // hb_jsonDecode(text): the clean-room parser (hrjson.c)
        // returns the decoded value as a Dyn casilla: numbers
        // (integer exact; floats keep the literal's written
        // decimals as the Dyn float pair's dec), strings (owned,
        // unescaped), true/false, null -> NIL and arrays as
        // tag-8 blocks the ordinary AAdd/Len/indexing machinery
        // accepts. A parse failure decodes to NIL (the oracle:
        // 'not json' -> U). A JSON OBJECT is not representable in
        // the hbc Dyn union (its ValType has no tag-test by
        // design) - the clean runtime type error, a registered
        // divergence from Harbour's H. The @var second argument
        // form stays a named rejection (the oracle's return
        // contract there is unmeasured).
        if args.len()!=1 { return Err(format!("line {}: `hb_jsonDecode` takes exactly one argument in this increment",n)); }
        let t=type_expr(&args[0],env,sigs,n)?;
        if !matches!(t,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `hb_jsonDecode` takes a string in this increment",n));
        }
        apply_moves(&args[0],env,sigs,false);
        return Ok(Ty::Dyn);
    }
    if is_builtin(id,"ctod") && args.len()==1 && matches!(&args[0],Expr::Var(v) if env.iter().rev().any(|l|l.name==*v&&l.ty==Ty::Dyn)) {
        // CTOD of a dynamic (untyped LOCAL) variable holding a string:
        // same Dyn string consumer gate as UPPER/LOWER/ALLTRIM.
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: Dyn string consumers require ordinary Linux without threads or macros in this increment",n));}
        apply_moves(&args[0],env,sigs,false);
        return Ok(Ty::Date);
    }
    if is_builtin(id,"ctod") {
        if args.len()!=1 { return Err(format!("line {}: `ctod` takes one argument",n)); }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: `ctod` expects a string",n));
        }
        return Ok(Ty::Date);
    }
    if ["hb_flink","hb_flinksym","hb_flinkread","hb_memowrit","hb_dircreate","ferror"].iter().any(|b|is_builtin(id,b)) {
        if (!CURDIR_LINUX_NATIVE.with(|v|v.get()) && !((is_builtin(id,"ferror") || is_builtin(id,"hb_memowrit")) && super::DIRMAKE_WIN.with(|v|v.get()))) || THREADS.with(|v|v.get()) {return Err(format!("line {}: Linux filesystem links/FError are measured only on ordinary Linux",n));}
        let valid=if is_builtin(id,"ferror"){args.is_empty()}else if is_builtin(id,"hb_flinkread")||is_builtin(id,"hb_dircreate"){args.len()<=1}else if is_builtin(id,"hb_memowrit"){args.len()==2}else{args.is_empty()||args.len()==2};
        if !valid {return Err(format!("line {}: filesystem link builtin arity is outside the measured subset",n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: filesystem link builtin requires typed strings",n));}apply_moves(a,env,sigs,false);}
        return Ok(if is_builtin(id,"hb_flinkread"){Ty::StrOwn}else if is_builtin(id,"hb_memowrit"){Ty::Bool}else{Ty::I64});
    }
    if is_builtin(id,"transform") {
        // Transform(value, picture): typed numeric, string, date and
        // logical values with a typed string picture. Dyn values and
        // pictures keep a named rejection. Clean-room, black-box
        // observed rules only (tests/transform-bb/README.md).
        if !ORDINARY_NATIVE.with(|v|v.get()) || THREADS.with(|v|v.get()) {return Err(format!("line {}: Transform is measured only on ordinary Linux or Windows native without threads",n));}
        if args.len()!=2 {return Err(format!("line {}: `Transform` takes a typed value and a typed string picture in this increment",n));}
        let vt=type_expr(&args[0],env,sigs,n)?;
        // TYPES-7: a timestamp value (a tracked hb_DateTime/SToT/DToT
        // cell, or a Dyn cell in a Linux DBF program, where a field
        // read rides as tag 17) takes a literal picture: without '@'
        // the oracle renders the default "MM/DD/YY HH:MM:SS.mmm" and
        // ignores digit templates of any length (probes p6/p8); a
        // leading @D clips to the date part (probes p4/p5/p9). Other
        // pictures stay a named rejection.
        if timestamp::known(&args[0]) || (vt==Ty::Dyn && DBF_USED.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())) {
            let okp=match &args[1] { Expr::Str(s)=>{let u=s.to_ascii_uppercase(); !u.contains('@') || u.starts_with("@D")}, _=>false };
            if !okp {return Err(format!("line {}: `Transform` of a timestamp takes a literal picture with no '@' (default rendering) or a leading @D (date part) in this increment",n));}
            apply_moves(&args[0],env,sigs,false);
            return Ok(Ty::StrOwn);
        } // end of the TYPES-7 timestamp picture check
        if !matches!(vt,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Date|Ty::Bool) {return Err(format!("line {}: `Transform` takes a typed number, string, date or logical value in this increment ({})",n,ty_name(vt)));}
        let pt=type_expr(&args[1],env,sigs,n)?;
        if !matches!(pt,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: `Transform` picture must be a typed string in this increment ({})",n,ty_name(pt)));}
        let owned=|e:&Expr,ty:Ty|ty==Ty::StrOwn && !matches!(e,Expr::Var(_));
        if owned(&args[0],vt) && owned(&args[1],pt) {return Err(format!("line {}: `Transform` with two owned temporaries is outside this increment; bind one to a local",n));}
        if matches!(vt,Ty::Str|Ty::StrOwn) && !matches!(&args[1],Expr::Var(_)|Expr::Str(_)) {return Err(format!("line {}: `Transform` with a string value needs a variable or literal picture in this increment (a call could free or change the borrowed value, or throw past an owned temporary)",n));}
        for a in args {apply_moves(a,env,sigs,false);}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_sha1") || is_builtin(id,"hb_hmac_sha1") {
        let nstr=if is_builtin(id,"hb_sha1"){1}else{2};
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || THREADS.with(|v|v.get()) {return Err(format!("line {}: SHA1/HMAC is measured only on ordinary Linux without threads",n));}
        if args.len()!=nstr && args.len()!=nstr+1 {return Err(format!("line {}: SHA1/HMAC requires typed string data/key and optional logical raw flag",n));}
        for a in &args[..nstr] {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: SHA1/HMAC data/key requires typed strings",n));}apply_moves(a,env,sigs,false);}
        if args.len()>nstr && type_expr(&args[nstr],env,sigs,n)?!=Ty::Bool {return Err(format!("line {}: SHA1/HMAC raw flag requires a logical value",n));}
        return Ok(Ty::StrOwn);
    }
    if id=="hrbase_wait" {
        if args.len()>1||!args.iter().all(|a|matches!(a,Expr::Str(_)))||!CURDIR_LINUX_NATIVE.with(|v|v.get())||THREADS.with(|v|v.get()) {return Err(format!("line {}: WAIT literal prompt is measured only on ordinary Linux GTSTD",n));}return Ok(Ty::I64);
    }
    if id=="hbc_set_decimals" {
        if args.len()!=1 || !matches!(&args[0],Expr::Int(_)) {return Err(format!("line {}: internal SET DECIMALS store expects one integer",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit") {
        // Reached only outside a bare `ALTD()` statement (that form is
        // accepted in check_stmts): the value form has no defined result.
        let _ = args;
        return Err(format!("line {}: `ALTD()` is accepted only as a statement in this increment (it has no value here; a user function ALTD overrides it)",n));
    }
    if id=="hbc_quit" {return Ok(Ty::I64);}
    if id=="hbc_main_arg" {return Ok(Ty::Dyn);}
    if id=="hbc_blocknil" {return type_expr(&args[0],env,sigs,n);}
    if id=="hbc_set_datefmt" || id=="hbc_set_century" || id=="hbc_set_epoch" {
        if args.len()!=1 || !matches!(&args[0],Expr::Int(_)) {return Err(format!("line {}: internal SET DATE/CENTURY store expects one integer",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"__setcentury") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: __SetCentury requires ordinary Linux without threads or macros",n));}
        if args.len()>1 || !args.iter().all(|a|matches!(a,Expr::Str(_)|Expr::Log(_)|Expr::Int(_)|Expr::Nil)){return Err(format!("line {}: __SetCentury supports zero or one literal string/logical/integer/NIL argument in this increment",n));}
        return Ok(Ty::Bool);
    }
    if id=="hbc_set_deleted" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="11") {
        // Selector 11 is exported by both native DBF blobs.
        if !DBF_USED.with(|v|v.get()) || super::hb_rdd() || MACRO_CONTEXT.with(|v|v.get()) || args.len()>2 || args.is_empty() {return Err(format!("line {}: SET DELETED is supported after a native DBF operation without macros only",n));}
        let value=if id=="hbc_set_deleted" {args.first()}else{args.get(1)};
        if value.map_or(false,|a|!matches!(a,Expr::Log(_)|Expr::Nil)){return Err(format!("line {}: Set DELETED accepts literal logical or NIL only",n));}
        return Ok(Ty::Bool);
    }
    if id=="hbc_set_fixed" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="2") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || args.len()>2 || args.is_empty() {return Err(format!("line {}: SET FIXED supports ordinary Linux without macros only",n));}
        let value=if id=="hbc_set_fixed" {args.first()}else{args.get(1)};
        if value.map_or(false,|a|!matches!(a,Expr::Log(_)|Expr::Nil)){return Err(format!("line {}: Set FIXED accepts literal logical or NIL only",n));}
        return Ok(Ty::Bool);
    }
    if is_builtin(id,"set") {
        if DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) && expr_shape::set_date_mask_call(args) && (args.len()==1 || args.len()==2&&(expr_shape::standard_date_mask(&args[1]).is_some() || matches!(&args[1],Expr::Var(_))&&matches!(type_expr(&args[1],env,sigs,n)?,Ty::Str|Ty::StrOwn))) {return Ok(Ty::StrOwn);}
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || !(args.len()==1||args.len()==2) || !matches!(args.first(),Some(Expr::Int(v)) if v=="5") {return Err(format!("line {}: unknown function `set` (only literal epoch5 or checked standard dateformat4 on ordinary Linux is measured in this increment)",n));}
        if let Some(value)=args.get(1) {if !matches!(value,Expr::Nil) && !matches!(value,Expr::Int(v) if v.parse::<u16>().ok().map_or(false,|n|n<=9999)) {return Err(format!("line {}: Set epoch value requires NIL or an integer literal0..9999 in this increment",n));}}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"setcursor") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) {return Err(format!("line {}: SetCursor is measured only on ordinary Linux GTSTD",n));}
        if args.len()>1{return Err(format!("line {}: SetCursor takes zero or one typed integer argument",n));}
        for a in args {if type_expr(a,env,sigs,n)?!=Ty::I64{return Err(format!("line {}: SetCursor requires a typed integer mode",n));}apply_moves(a,env,sigs,false);}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"inkey") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !INKEY_WIN.with(|v|v.get()) {
            return Err(format!("line {}: INKEY supports ordinary Linux and Windows PE stdin only in this increment; Darwin and LLVM are not measured",n));
        }
        if args.len()>1 {return Err(format!("line {}: INKEY supports zero arguments or one numeric literal from 0.01 to 86400 seconds in this increment; mask and extra arguments are not covered",n));}
        if let Some(a)=args.first() {
            let blocking=CURDIR_LINUX_NATIVE.with(|v|v.get()) && num_fold::num_lit(a).map_or(false,|(x,_)|x==0.0);
            if num_fold::inkey_literal_ms(a).is_none() && !blocking {
                return Err(format!("line {}: INKEY supports zero arguments or one numeric literal from 0.01 to 86400 seconds (also literal zero for blocking Linux stdin); negative, NIL, non-numeric and runtime timeouts are not covered",n));
            }
        }
        INKEY_USED.with(|v|v.set(true));
        return Ok(Ty::I64);
    }
    if is_builtin(id,"dirmake") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !MACHO_MODE.with(|v|v.get()) && !DIRMAKE_WIN.with(|v|v.get()) {
            return Err(format!("line {}: DIRMAKE supports ordinary Linux, Darwin and Windows PE only in this increment; LLVM is not measured",n));
        }
        if args.len()>1 {return Err(format!("line {}: DIRMAKE supports zero or one scalar argument in this increment; extra argument evaluation is not covered",n));}
        for a in args {
            if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn|Ty::I64|Ty::Bool|Ty::F64|Ty::Date) {
                return Err(format!("line {}: DIRMAKE supports zero or one scalar argument in this increment; static aggregates are not covered",n));
            }
        }
        DIRMAKE_USED.with(|v|v.set(true));
        return Ok(Ty::I64);
    }
    if is_builtin(id,"file") || id=="hrfile_setdefault" || id=="hrfile_setpath" {
        if args.len()!=1 {return Err(format!("line {}: {} expects exactly one argument",n,id));}
        let t=type_expr(&args[0],env,sigs,n)?;
        if !matches!(t,Ty::Str|Ty::StrOwn|Ty::Dyn|Ty::I64|Ty::Bool|Ty::F64|Ty::Date) {return Err(format!("line {}: FILE supports scalar arguments in this increment",n));}
        FILE_USED.with(|v|v.set(true));
        return Ok(if id=="file" {Ty::Bool}else{Ty::Dyn});
    }
    if is_builtin(id,"curdir") {
        if !CURDIR_LINUX_NATIVE.with(|v| v.get()) && !MACHO_MODE.with(|v| v.get()) && !super::LLVM_PRINT_CURDIR.with(|v|v.get()) && !DIRMAKE_WIN.with(|v|v.get()) {
            return Err(format!("line {}: CurDir is measured only on the ordinary Linux backend in this increment", n));
        }
        if args.len() > 1 || args.iter().any(|a| !matches!(a, Expr::Str(_) | Expr::Nil)) {
            return Err(format!("line {}: CurDir supports no argument or one literal string/NIL in this increment; dynamic/extra argument evaluation is not covered", n));
        }
        return Ok(Ty::StrOwn);
    }
    unreachable!("jsoncurdir builtin dispatcher guard")
}
