// type_expr_call_strfile, extracted from hbc.rs in
// round 249 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-248: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces and no line carries an
// odd number of double quotes), so the dedent cannot
// touch string content. The inverse check in
// move249.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 248: type_expr is 3,068 lines
// and almost all of it is the single Expr::Call arm
// (3,032 lines). The alternatives were the
// threads/mutex/pvalue run (472 lines, over the tramo
// size) and valtype+len (236, with len's match tail to
// audit); the contiguous string/file run from dispbox
// to hb_memcheck (337 lines, between the hb_gtinfo
// block and the afill block) is the clean tramo: one
// theme, 46 is_builtin if-blocks, every block tail an
// unconditional block-level return.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 46 verbatim
// is_builtin conditions in their original order, then
// `return type_expr_call_strfile::type_expr_call_strfile(id,
// args, env, sigs, n);`. If no condition holds, control
// falls to the afill block exactly as before; if one
// holds, this fn re-tests the same conditions in the
// same order and the matching block runs. is_builtin is
// pure for a fixed id (it only reads the USER_FUNC_NAMES
// thread-local and compares names; nothing between the
// guard and the re-test mutates it), so the duplicated
// tests cannot change the outcome or any state. The
// span carries 186 return statements, 0 break and 0
// continue; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly, so a return from
// either fn delivers the same value to the same caller.
// The `?` propagations likewise return the same Err.
// Every block ends in an unconditional return at block
// level (the CharNoList/CharSList block returns its
// Err), so whichever guard condition held, the matching
// block returns; the trailing unreachable! is therefore
// dead by construction, not a new failure mode.
// Match/arm order is untouched: the guard sits where
// dispbox stood, after hb_gtinfo and before afill.
// The blocks type DispBox (literal GTSTD shape), file
// I/O (hb_MemoRead, FCreate/FOpen/FWrite/FClose/
// FReadStr), hex/base64 (hb_HexToNum, hb_base64Decode/
// Encode, hb_StrToHex, hb_NumToHex, hb_HexToStr),
// hb_StrFormat, AsciiSum, the hbct Char*/Word* string
// ops, hb_ASCIIUpper/Lower, DirSep and FName path
// helpers incl. hb_fnamesplit `@` outputs, GetEnv,
// hb_FileExists/hb_DirExists, hb_StrIsUTF8, AscPos/
// ValPos and the hb_B* byte ops, hb_DirBase,
// hb_DiskSpace, hb_osFileMask, hb_osDriveSeparator,
// hb_libName/hb_ps, OS, hb_eol and hb_memcheck.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, is_builtin, is_sarr, static_dyn,
// type_expr; modules box_gtstd, expr_shape,
// module_static, shared_local; thread-locals
// CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, EXTERNS,
// IN_BLOCK, MACRO_CONTEXT, SCALAR_DYN_EMPTY_LOCALS.
// All resolve via super::. Closures capture only
// pattern bindings / locals by reference (thread-local
// `.with` readers, iterator predicates, the hb_StrFormat
// ok_or_else and the DispBox map_err). NAME SHARING:
// module and fn share the name, so the caller qualifies
// to the module path (round-200 precedent).

use super::{
    apply_moves, box_gtstd, expr_shape, is_builtin, is_sarr,
    module_static, shared_local, static_dyn, type_expr,
    Expr, Local, Sig, Ty, CURDIR_LINUX_NATIVE,
    DECIMAL_LOCAL_PROFILE, EXTERNS, IN_BLOCK, MACRO_CONTEXT,
    SCALAR_DYN_EMPTY_LOCALS,
};

pub(crate) fn type_expr_call_strfile(id: &str, args: &[Expr], env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id,"dispbox") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) {return Err(format!("line {}: literal GTSTD boxes are measured only on ordinary Linux",n));}
        box_gtstd::shape(args).map_err(|e|format!("line {}: {}",n,e))?;
        return Ok(Ty::Dyn);
    }
    if is_builtin(id,"hb_memoread") {
        if (!CURDIR_LINUX_NATIVE.with(|v|v.get()) && !super::DIRMAKE_WIN.with(|v|v.get())) || super::THREADS.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: MemoRead requires native Linux or Windows without threads or macros",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_MemoRead requires one typed string path in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_MemoRead requires one typed string path in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"ferase") || is_builtin(id,"frename") || is_builtin(id,"dirremove") || is_builtin(id,"dirchange") {
        if (!CURDIR_LINUX_NATIVE.with(|v|v.get()) && !super::DIRMAKE_WIN.with(|v|v.get())) || super::THREADS.with(|v|v.get()) {return Err(format!("line {}: file administration requires native Linux or Windows without threads",n));}
        if args.len()!=if is_builtin(id,"frename"){2}else{1} {return Err(format!("line {}: invalid file administration arity",n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: typed path required",n));} apply_moves(a,env,sigs,false);}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_flock") || is_builtin(id,"hb_funlock") {
        if (!super::DIRMAKE_WIN.with(|v|v.get()) && !CURDIR_LINUX_NATIVE.with(|v|v.get())) || super::THREADS.with(|v|v.get()) {return Err(format!("line {}: region locks require native Linux or Windows without threads",n));}
        if args.len()!=3 {return Err(format!("line {}: region locks require handle, offset, length",n));}
        for (i,a) in args.iter().enumerate() {let t=type_expr(a,env,sigs,n)?; if t!=Ty::I64 && !(i==0 && t==Ty::Dyn && matches!(a,Expr::Var(_))) {return Err(format!("line {}: integer lock arguments required",n));} apply_moves(a,env,sigs,false);}
        return Ok(Ty::Bool);
    }
    if is_builtin(id,"fseek") || is_builtin(id,"fcommit") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !super::DIRMAKE_WIN.with(|v|v.get()) {return Err(format!("line {}: FSeek/FCommit require native Linux or Windows",n));}
        let seek=is_builtin(id,"fseek");
        if (seek && !(args.len()==2 || args.len()==3)) || (!seek && args.len()!=1) {return Err(format!("line {}: invalid file positioning argument count",n));}
        for (i,a) in args.iter().enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            if t!=Ty::I64 && !(i==0 && t==Ty::Dyn && matches!(a,Expr::Var(_))) {return Err(format!("line {}: integer file positioning arguments required",n));}
            apply_moves(a,env,sigs,false);
        }
        return Ok(if seek {Ty::I64} else {Ty::Dyn});
    }
    if ["fcreate","fopen","fwrite","fclose","freadstr"].iter().any(|b|is_builtin(id,b)) {
        let win = super::DIRMAKE_WIN.with(|v|v.get());
        let win_basic = win && ["fcreate","fopen","fclose","fwrite","freadstr"].iter().any(|b|is_builtin(id,b));
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !win_basic { return Err(format!("line {}: typed file I/O is measured only on ordinary Linux",n)); }
        let two=is_builtin(id,"fwrite")||is_builtin(id,"freadstr");
        let readwrite = is_builtin(id,"fopen") && matches!(args, [_, Expr::Int(text)] if (text.parse::<i64>() == Ok(2) || (win && text.parse::<i64>().is_ok_and(|m| matches!(m,0|1|16|17|18|32|33|34|48|49|50|64|65|66)))));
        let normal_attr = is_builtin(id,"fcreate") && matches!(args, [_, Expr::Int(text)] if text.parse::<i64>() == Ok(0));
        if !(is_builtin(id,"fopen") && args.len()==2) && !readwrite && !normal_attr && args.len()!=if two {2} else {1} { return Err(format!("line {}: `{}` supports {} argument(s) in typed file I/O",n,id,if two {2} else {1})); }
        for (i,a) in args.iter().enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            let string=(i==0&&(is_builtin(id,"fcreate")||is_builtin(id,"fopen"))) || (i==1&&is_builtin(id,"fwrite"));
            let profile = DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
                && !super::method_results::active() && !shared_local::active() && !IN_BLOCK.with(|v| v.get());
            let method = super::CUR_METHOD_CLASS.with(|v| v.get());
            let dyn_text = !win && string && t == Ty::Dyn && profile && method >= 0 &&
                ((is_builtin(id,"fcreate") && args.len() == 1 && matches!(a, Expr::Var(v)
                    if super::CUR_PARAMS.with(|p| p.borrow().contains(v)) && !static_dyn(v)
                    && env.iter().rev().find(|l| l.name == *v).is_some_and(|l| !l.byref)))
                || (is_builtin(id,"fwrite") && i == 1 && type_expr(&args[0],env,sigs,n)? == Ty::I64
                    && matches!(a, Expr::SelfGet(v) if super::virtual_lookup(method as u32, v).is_none()
                        && super::data_lookup(method as u32, v).is_some())));
            if if string {!dyn_text && !matches!(t,Ty::Str|Ty::StrOwn)} else {t!=Ty::I64 && !(i==0 && t==Ty::Dyn && matches!(a,Expr::Var(_)))} { return Err(format!("line {}: `{}` requires typed strings and integer handles (Dyn variables checked at runtime)",n,id)); }
            apply_moves(a,env,sigs,false);
        }
        // Zero may abort the external runtime; dynamic counts and
        // unbounded requests are deliberately not admitted yet.
        if is_builtin(id,"freadstr") && !matches!(&args[1],Expr::Int(v) if v.parse::<u64>().map_or(false,|v|v>=1&&v<=1048576)) { return Err(format!("line {}: FReadStr count must be a literal in 1..1048576 in this increment",n)); }
        return Ok(if is_builtin(id,"freadstr") {Ty::StrOwn} else if is_builtin(id,"fclose") {Ty::Bool} else {Ty::I64});
    }
    if is_builtin(id,"hb_hextonum") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_HexToNum requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_HexToNum requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_HexToNum requires a typed string in this increment",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_base64decode") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || IN_BLOCK.with(|v|v.get()) || shared_local::active() {return Err(format!("line {}: hb_base64Decode requires ordinary Linux without threads, macros, blocks or shared arrays in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_base64Decode requires exactly one string in this increment",n));}
        let t=type_expr(&args[0],env,sigs,n)?;
        if !matches!(t,Ty::Str|Ty::StrOwn) && !(t==Ty::Dyn && matches!(&args[0],Expr::Var(_))) {return Err(format!("line {}: hb_base64Decode requires a typed string or Dyn variable in this increment",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_strformat") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) || !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || IN_BLOCK.with(|v|v.get()) || shared_local::active() {
            return Err(format!("line {}: hb_StrFormat requires ordinary Linux without threads, macros, blocks or shared arrays in this increment",n));
        }
        let parts=args.first().and_then(expr_shape::strformat_parts).ok_or_else(||format!("line {}: hb_StrFormat requires a literal format containing only %s and %% in this increment",n))?;
        if parts.len()!=args.len() {return Err(format!("line {}: hb_StrFormat requires exactly one argument per %s in this increment",n));}
        for a in &args[1..] {
            if !matches!(a,Expr::Var(_)|Expr::Str(_)|Expr::Int(_)|Expr::Log(_)|Expr::Nil) && !matches!(a,Expr::Send(recv,m,aa) if m.eq_ignore_ascii_case("__enumkey") && aa.is_empty() && matches!(recv.as_ref(),Expr::Var(_))) {
                return Err(format!("line {}: hb_StrFormat arguments must be scalar leaves or active hash enumKey getters in this increment",n));
            }
            let t=type_expr(a,env,sigs,n)?;
            if !matches!(t,Ty::Str|Ty::StrOwn|Ty::Dyn|Ty::I64|Ty::Bool) {return Err(format!("line {}: hb_StrFormat arguments must be string, Dyn, integer, logical or NIL in this increment",n));}
            apply_moves(a,env,sigs,false);
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_base64encode") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_base64Encode requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_base64Encode requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_base64Encode requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"asciisum") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: AsciiSum requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: AsciiSum requires exactly one typed string or NIL in this increment",n));}
        if !matches!(&args[0],Expr::Nil) && !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: AsciiSum requires a typed string or a NIL literal in this increment",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"charnolist") || is_builtin(id,"charslist") {
        return Err(format!("line {}: CharNoList/CharSList are not modelled: the oracle result depends on stale memory from earlier calls (length and trailing bytes vary), so it cannot be reproduced",n));
    }
    if is_builtin(id,"charlist") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: CharList requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: CharList requires exactly one typed string in this increment",n));}
        if !matches!(&args[0],Expr::Nil) && !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: CharList requires a typed string or a NIL literal in this increment (other non-string arguments return an empty string in the oracle)",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"charnot") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: CharNot requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: CharNot requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: CharNot requires a typed string in this increment (a non-string argument returns NIL in the oracle)",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_asciiupper") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_ASCIIUpper requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_ASCIIUpper requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_ASCIIUpper requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_asciilower") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_ASCIILower requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_ASCIILower requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_ASCIILower requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_strtohex") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_StrToHex requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_StrToHex requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_StrToHex requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_numtohex") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_NumToHex requires ordinary Linux without threads or macros in this increment",n));}
        if args.is_empty() || args.len()>2 {return Err(format!("line {}: hb_NumToHex takes one or two typed integers in this increment",n));}
        for a in args { if type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hb_NumToHex requires typed integers in this increment",n));} }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_dirsepadd") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_DirSepAdd requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_DirSepAdd requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_DirSepAdd requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_dirsepdel") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_DirSepDel requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_DirSepDel requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_DirSepDel requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_dirseptoos") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_DirSepToOS requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_DirSepToOS requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_DirSepToOS requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_hextostr") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_HexToStr requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_HexToStr requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_HexToStr requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnameextset") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_FNameExtSet requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=2 {return Err(format!("line {}: hb_FNameExtSet requires exactly two typed string leaves in this increment",n));}
        for a in args {
            if !matches!(a,Expr::Str(_)|Expr::Var(_)) {return Err(format!("line {}: hb_FNameExtSet requires literal or variable string leaves; effectful/computed arguments are not measured",n));}
            if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_FNameExtSet requires typed strings in this increment",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnameextsetdef") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_FNameExtSetDef requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=2 {return Err(format!("line {}: hb_FNameExtSetDef requires exactly two typed string leaves in this increment",n));}
        for a in args {
            if !matches!(a,Expr::Str(_)|Expr::Var(_)) {return Err(format!("line {}: hb_FNameExtSetDef requires literal or variable string leaves; effectful/computed arguments are not measured",n));}
            if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_FNameExtSetDef requires typed strings in this increment",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnameext") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_fnameext requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_fnameext requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_fnameext requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnamenameext") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_fnamenameext requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_fnamenameext requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_fnamenameext requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnamename") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_fnamename requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_fnamename requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_fnamename requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnamedir") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_fnamedir requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_fnamedir requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_fnamedir requires a typed string in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fnamesplit") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_fnamesplit requires ordinary Linux without threads or macros in this increment",n));}
        if args.is_empty() || args.len()>5 {return Err(format!("line {}: hb_fnamesplit takes a typed string path and up to four `@` output variables in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_fnamesplit requires a typed string path in this increment",n));}
        let mut seen: Vec<&str> = Vec::new();
        for a in args.iter().skip(1) {
            match a {
                Expr::ByRef(vn) => {
                    let var = env.iter().rev().find(|x| x.name == *vn);
                    if !matches!(var, Some(v) if v.ty == Ty::Dyn) {return Err(format!("line {}: hb_fnamesplit's `@` outputs must be dynamic LOCAL variables in this increment",n));}
                    if seen.contains(&vn.as_str()) {return Err(format!("line {}: hb_fnamesplit's `@` outputs must be distinct variables in this increment",n));}
                    seen.push(vn.as_str());
                }
                // The parser also represents an omitted argument as NIL.
                // Neither form names a destination; codegen passes zero.
                Expr::Nil => {},
                _ => return Err(format!("line {}: hb_fnamesplit's outputs must be `@` variables in this increment",n)),
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id,"getenv") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || EXTERNS.with(|v|!v.borrow().is_empty()) {return Err(format!("line {}: GetEnv requires ordinary Linux without threads, macros or C extensions in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: GetEnv requires exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: GetEnv requires a typed string key in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_FileExists/hb_DirExists require ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_FileExists/hb_DirExists require exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_FileExists/hb_DirExists require a typed string in this increment",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::Bool);
    }
    if is_builtin(id,"hb_strisutf8") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_StrIsUTF8 require ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_StrIsUTF8 require exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_StrIsUTF8 require a typed string in this increment",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::Bool);
    }
    if is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hbct CharAdd/CharAnd/CharOr/CharXor require ordinary Linux without threads or macros",n));}
        if args.len()!=2 {return Err(format!("line {}: hbct CharAdd/CharAnd/CharOr/CharXor require exactly two typed string arguments (NIL/missing/other-type behavior is not in this increment)",n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hbct CharAdd/CharAnd/CharOr/CharXor require typed strings",n));}}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hbct CharSwap/CharRem/CharOne/CharOnly/CharMirr/WordSwap require ordinary Linux without threads or macros",n));}
        let two_str = is_builtin(id,"charrem")||is_builtin(id,"charonly");
        let ok = if two_str {args.len()==2} else if is_builtin(id,"charswap") {args.len()==1} else {args.len()==1||args.len()==2};
        if !ok {return Err(format!("line {}: hbct string function argument count not in this increment (missing/extra arguments not measured)",n));}
        let flag = args.len()==2 && (is_builtin(id,"charmirr")||is_builtin(id,"wordswap"));
        for (k,a) in args.iter().enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            if flag && k==1 {if t!=Ty::Bool {return Err(format!("line {}: hbct CharMirr/WordSwap flag must be a typed logical (NIL/other types not in this increment)",n));}}
            else if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hbct string functions require typed strings (NIL/other types not in this increment)",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hbct CharOdd/CharEven/CharMix/CharShl/CharShr/CharRll/CharRlr require ordinary Linux without threads or macros",n));}
        let want = if is_builtin(id,"charodd")||is_builtin(id,"chareven") {1} else {2};
        if args.len()!=want {return Err(format!("line {}: hbct string function argument count not in this increment (missing/extra arguments not measured)",n));}
        let shift = is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr");
        for (k,a) in args.iter().enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            if shift && k==1 {if t!=Ty::I64 {return Err(format!("line {}: hbct CharShl/CharShr/CharRll/CharRlr count must be a typed integer (float/NIL/other types not in this increment)",n));}}
            else if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hbct string functions require typed strings (NIL/other types not in this increment)",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hbct WordRem/WordOnly/WordOne/CharRepl require ordinary Linux without threads or macros",n));}
        let ok = if is_builtin(id,"charrepl") {args.len()==3||args.len()==4} else if is_builtin(id,"wordone") {args.len()==1||args.len()==2} else {args.len()==2};
        if !ok {return Err(format!("line {}: hbct string function argument count not in this increment (missing/extra arguments not measured)",n));}
        let flag = args.len()==4;
        for (k,a) in args.iter().enumerate() {
            let t=type_expr(a,env,sigs,n)?;
            if flag && k==3 {if t!=Ty::Bool {return Err(format!("line {}: hbct CharRepl flag must be a typed logical (NIL/other types not in this increment)",n));}}
            else if !matches!(t,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hbct string functions require typed strings (NIL/other types not in this increment)",n));}
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"ascpos")||is_builtin(id,"valpos") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hbct AscPos/ValPos require ordinary Linux without threads or macros",n));}
        if args.is_empty()||args.len()>2 {return Err(format!("line {}: hbct AscPos/ValPos require a typed string and an optional typed integer position",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hbct AscPos/ValPos require a typed string first argument",n));}
        if args.len()==2 && type_expr(&args[1],env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hbct AscPos/ValPos position must be a typed integer (string/float/NIL positions are not in this increment)",n));}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat") {
        let byte_name=if is_builtin(id,"hb_brat"){"hb_BRAt"}else{"hb_BAt"};
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: {byte_name} requires ordinary Linux without threads or macros",n));}
        if args.len()!=2 {return Err(format!("line {}: {byte_name} requires exactly two string leaves; optional bounds not measured",n));}
        if args.iter().any(|a|!matches!(a,Expr::Str(_)|Expr::Var(_))) {return Err(format!("line {}: {byte_name} requires literal or variable leaves; computed/effectful arguments not measured",n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: {byte_name} requires typed strings",n));}}
        return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_bsubstr") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_BSubStr requires ordinary Linux without threads or macros",n));}
        if args.len()!=2 && args.len()!=3 {return Err(format!("line {}: hb_BSubStr requires string,start and optional count leaves",n));}
        if !matches!(&args[0],Expr::Str(_)|Expr::Var(_)) || args[1..].iter().any(|a|!matches!(a,Expr::Int(_)|Expr::Var(_))) {return Err(format!("line {}: hb_BSubStr requires literal or variable leaves; computed/effectful arguments not measured",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_BSubStr requires typed string",n));}
        for a in &args[1..] {if type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hb_BSubStr requires typed integer positions",n));}}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_bleft")||is_builtin(id,"hb_bright") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_BLeft/hb_BRight require ordinary Linux without threads or macros",n));}
        if args.len()!=2 {return Err(format!("line {}: hb_BLeft/hb_BRight require string and integer leaves",n));}
        if !matches!(&args[0],Expr::Str(_)|Expr::Var(_)) || !matches!(&args[1],Expr::Int(_)|Expr::Var(_)) {return Err(format!("line {}: hb_BLeft/hb_BRight require literal or variable leaves; computed/effectful args not measured",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)||type_expr(&args[1],env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: hb_BLeft/hb_BRight require typed string and integer",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_blen") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_BLen require ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=1 {return Err(format!("line {}: hb_BLen require exactly one typed string in this increment",n));}
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: hb_BLen require a typed string in this increment",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::I64);
    }
    if is_builtin(id,"hb_dirbase") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || !args.is_empty() {return Err(format!("line {}: hb_DirBase requires no arguments on ordinary Linux without threads/macros",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_diskspace") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_DiskSpace requires ordinary Linux without threads or macros",n));}
        if args.len()!=2 || !matches!(&args[0],Expr::Var(_)|Expr::Str(_)) || !matches!(&args[1],Expr::Int(v)if matches!(v.as_str(),"0"|"1"|"2"|"3")) {return Err(format!("line {}: hb_DiskSpace requires a typed string leaf and literal selector0..3 in this increment",n));}
        let path_ty=type_expr(&args[0],env,sigs,n)?;
        let scalar_dyn=path_ty==Ty::Dyn && matches!(&args[0],Expr::Var(v)if SCALAR_DYN_EMPTY_LOCALS.with(|m|m.borrow().contains(v))&&!static_dyn(v)&&!is_sarr(v)&&!module_static::is_module_binding(v)&&env.iter().rev().any(|x|x.name==*v&&!x.byref));
        if !matches!(path_ty,Ty::Str|Ty::StrOwn) && !scalar_dyn {return Err(format!("line {}: hb_DiskSpace requires a typed string or proven ordinary scalar Dyn local path",n));}
        apply_moves(&args[0],env,sigs,false);return Ok(Ty::F64);
    }
    if is_builtin(id,"hb_osfilemask") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_osFileMask requires ordinary Linux without threads or macros in this increment",n));}
        if !args.is_empty() {return Err(format!("line {}: hb_osFileMask takes no arguments in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_osdriveseparator") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_osDriveSeparator requires ordinary Linux without threads or macros in this increment",n));}
        if !args.is_empty() {return Err(format!("line {}: hb_osDriveSeparator takes no arguments in this increment",n));}
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id,"hb_libname") || is_builtin(id,"hb_ps") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) { return Err(format!("line {}: library filenames are measured only on ordinary Linux",n)); }
        if is_builtin(id,"hb_ps") {
            if !args.is_empty() { return Err(format!("line {}: hb_ps takes no arguments in this increment",n)); }
        } else {
            if args.is_empty() || args.len()>2 { return Err(format!("line {}: hb_libName takes one or two string/NIL arguments",n)); }
            for a in args { if !matches!(a,Expr::Nil) && !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) { return Err(format!("line {}: hb_libName requires typed string/NIL arguments",n)); } }
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "os") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !super::LLVM_PRINT_OS.with(|v|v.get()) {
            return Err(format!("line {}: OS is measured only on the ordinary Linux backend in this increment", n));
        }
        if !args.is_empty() { return Err(format!("line {}: OS takes no arguments in this increment", n)); }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "hb_eol") {
        if !args.is_empty() { return Err(format!("line {}: `hb_eol` takes no arguments in this increment", n)); }
        return Ok(Ty::Str);
    }
    if super::builtin_names::is_posix_getpid(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get()) || !args.is_empty() {
            return Err(format!("line {}: posix_getpid requires a direct zero-argument call on native Linux without threads or macros", n));
        }
        return Ok(Ty::I64);
    }
    if super::builtin_names::is_nwuid_fallback(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get()) {
            return Err(format!("line {}: ft_NWUID requires native Linux without threads or macros", n));
        }
        match args {
            [] | [Expr::Nil] => (),
            [arg @ (Expr::Int(_) | Expr::Var(_))]
                if type_expr(arg, env, sigs, n)? == Ty::I64 => apply_moves(arg, env, sigs, false),
            _ => return Err(format!("line {}: ft_NWUID expects no arguments, literal NIL or one I64 literal or variable", n)),
        }
        return Ok(Ty::Str);
    }
    if super::builtin_names::is_ft_setdate(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get()) {
            return Err(format!("line {}: ft_SetDate requires native Linux without threads or macros", n));
        }
        match args {
            [] | [Expr::Nil] => (),
            [arg] if type_expr(arg, env, sigs, n)? == Ty::Date => apply_moves(arg, env, sigs, false),
            _ => return Err(format!("line {}: ft_SetDate expects no argument, literal NIL or one typed Date", n)),
        }
        return Ok(Ty::Bool);
    }
    if super::builtin_names::is_ft_settime(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get()) {
            return Err(format!("line {}: ft_SetTime requires native Linux without threads or macros", n));
        }
        match args {
            [] | [Expr::Nil] => (),
            [arg] => {
                let ty = type_expr(arg, env, sigs, n)?;
                let entry_text = ty == Ty::Dyn && id == super::builtin_names::INTERNAL_SETTIME_ARGV
                    && matches!(arg, Expr::Var(_));
                if !entry_text && !matches!(ty, Ty::Str | Ty::StrOwn) {
                    return Err(format!("line {}: ft_SetTime expects no argument, literal NIL or one string", n));
                }
                apply_moves(arg, env, sigs, false);
            }
            _ => return Err(format!("line {}: ft_SetTime expects no argument, literal NIL or one string", n)),
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "hb_memcheck") {
        // alloc/free balance counters (test harness only).
        if !args.is_empty() {
            return Err(format!("line {}: `hb_memcheck` takes no arguments", n));
        }
        return Ok(Ty::I64);
    }
    unreachable!("string/file builtin dispatcher guard")
}
