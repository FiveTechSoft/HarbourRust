// type_expr_call_dbfresult, extracted from hbc.rs
// in round 259 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-258: the code moved verbatim,
// modulo a uniform twelve-space dedent (the span sat
// inside the `if let Some(ty) = dbf_result(id)` block
// at the head of the Expr::Call arm of the type_expr
// match, three levels shallower here); the span has no
// blank lines and no multiline-string continuations
// (every line indents at least sixteen spaces, no line
// ends with a backslash, and no line has an odd quote
// count), so the dedent cannot touch string content.
// The inverse check in move259.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Re-measured after round 258: type_expr is 820 lines
// and almost all of it is the single Expr::Call arm
// (784 lines). This round takes the dbf_result block
// at the head of the arm (124 lines, between the
// method_results Dyn-consumer guard and the
// mixed-numeric-LOCAL guard): the typing and shape
// checks for every DBF work-area call dbf_result
// recognises (dbUseArea, dbSeek, OrdListAdd, the memo
// and index internals, dbSkip/FieldGet/FieldPut and
// the field-store internal, OrdCreate/OrdSetFocus
// rejection on the native path, dbDelete/dbRecall,
// dbCommit, the select/alias/used internals, dbGoTo,
// dbSetOrder, and the no-argument tail), plus the
// IndexKey native-adapter gate and the --harbour-rdd
// sub-branch.
// DESIGN (handled signal): the caller keeps the
// verbatim condition and passes the already-resolved
// result type in:
//   if let Some(ty) = dbf_result(id) {
//       return type_expr_call_dbfresult::
//           type_expr_call_dbfresult(ty, id, args,
//               env, sigs, n);
//   }
// Only the block's interior (122 lines) moves; the
// if-let line and its closing brace stay in the
// caller in this three-line form. This is cleaner
// than the dispatcher-guard shape of rounds 254-258
// for a single conditional block: dbf_result is
// called exactly once, at its original position
// (after the INTERNAL_CELL_INC block and the
// method_results guard, before the mixed-numeric-
// LOCAL guard), so no purity argument for a duplicated
// test is needed and no trailing unreachable! is
// needed either (the helper body is unconditional and
// its last statement is the original `return Ok(ty);`).
// For the record, dbf_result is in fact pure: it only
// reads is_builtin(id, "indexkey") (a borrow+contains
// on the USER_FUNC_NAMES thread-local plus a name
// comparison), a borrow+contains on the EXTERNS
// thread-local, and hb_rdd() (a Cell get on HB_RDD),
// then matches on id; it mutates nothing. The design
// simply does not rely on that.
// EQUIVALENCE: handled vs fall-through is the
// Option itself. Some(ty) means the helper runs and
// the caller returns its Result directly; every path
// through the interior returns (44 return statements,
// including the --harbour-rdd `return Ok(ty);` and the
// tail `return Ok(ty);`, plus the `?` propagations
// from the recursive type_expr calls on arguments),
// so a handled call never falls through to the
// mixed-numeric-LOCAL guard or the dispatcher guards
// below, exactly as the original block never fell
// out. None means the guard is not taken and control
// falls to the mixed-numeric-LOCAL guard exactly as
// before: in particular a user-defined IndexKey (the
// is_builtin test inside dbf_result fails) and an
// EXTERNAL-declared IndexKey (the EXTERNS test fails)
// both fall past the span, probed live (the user form
// compiles to the user function; the EXTERNAL form to
// the extern call hbc_fn_indexkey, failing at link,
// both modes, before and after). Side effects inside
// the block (INDEXKEY_INTRINSIC and DBF_USED set,
// DBF_ALIASES pushes, the recursive type_expr calls
// on arguments in their original order) run exactly
// once, inside the helper, as before: the guard only
// evaluates dbf_result, as the original condition did.
// The span never reads the whole call expression, so
// it is not passed; id keeps the caller's &String
// type (the interior calls id.as_str()), args the
// &Vec<Expr> type and env the &mut [Local] slice; ty
// is Copy. Returns and `?` propagations are equivalent
// because the helper returns the same
// Result<Ty, String> and the caller returns its value
// directly. No break, no continue. Match/arm order is
// untouched.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// dbf_windows_literal_path, hb_rdd, type_expr;
// thread-locals DBF_ALIASES, DBF_NATIVE, DBF_USED,
// DBF_WINDOWS, DYN_SEND_LINUX, INDEXKEY_INTRINSIC.
// All resolve via super::. The scalar/lit closures in
// the --harbour-rdd sub-branch capture nothing (their
// parameters only); the DBF_ALIASES closures capture
// the local alias binding by reference.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    dbf_windows_literal_path, hb_rdd, type_expr, Expr,
    Local, Sig, Ty, DBF_ALIASES, DBF_NATIVE, DBF_USED,
    DBF_WINDOWS, DYN_SEND_LINUX, INDEXKEY_INTRINSIC,
};

// DBF callbacks outlive the call site (filters) or execute inside the RDD.
// Only literal, frame-independent blocks may cross this ABI.
fn dbf_block(e: &Expr, predicate: bool, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<(), String> {
    let Expr::BlockLit(_, params, body) = e else {
        return Err(format!("line {}: DBF callback requires a literal zero-argument block", n));
    };
    let mut names = Vec::new();
    let mut unsafe_shape = false;
    for b in body {
        super::free_vars(b, &mut names);
        super::visit_expr_ref(b, &mut |x| {
            unsafe_shape |= matches!(x, Expr::SelfObj | Expr::SelfGet(..) | Expr::ByRef(..) | Expr::RefEval(..)
                | Expr::BlockLit(..) | Expr::Index(..) | Expr::Index2(..) | Expr::Index3(..) | Expr::Index4(..) | Expr::IdxCompound(..));
        });
    }
    if !params.is_empty() || !names.is_empty() || unsafe_shape {
        return Err(format!("line {}: DBF callback requires zero parameters and no frame captures, Self, indexed locals or nested blocks", n));
    }
    let t = type_expr(e, env, sigs, n)?;
    if (predicate && t != Ty::Block(0, super::BRet::Bool))
        || (!predicate && !matches!(t, Ty::Block(0, super::BRet::Int | super::BRet::Bool | super::BRet::Nil))) {
        return Err(format!("line {}: DBF predicate must return logical; action must return integer, logical or NIL", n));
    }
    Ok(())
}

pub(crate) fn type_expr_call_dbfresult(ty: Ty, id: &String, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if id == "directory" {
        if !super::DIRMAKE_WIN.with(|v|v.get()) || super::THREADS.with(|v|v.get()) { return Err(format!("line {}: Directory B06B2 requires native Windows x64 without threads",n)); }
        if args.len()>2 { return Err(format!("line {}: Directory B06B2 accepts mask and optional attributes",n)); }
        for a in args { if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) { return Err(format!("line {}: Directory requires a typed string mask/attributes",n)); } super::apply_moves(a,env,sigs,false); }
        return Ok(ty);
    }
    if matches!(id.as_str(),"indexkey"|"ordkey"|"ordfor"|"ordisunique"|"orddescend"|"ordkeyval"|"indexord") {
        INDEXKEY_INTRINSIC.with(|used|used.set(true));
        if !DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get()) {
            return Err(format!("line {}: IndexKey() requires Linux/Windows x86-64 DBF adapter",n));
        }
    }
    if !DBF_NATIVE.with(|v|v.get()) {return Err(format!("line {}: DBF file adapter requires the Linux/Windows x86-64 ordinary native backend",n));}
    DBF_USED.with(|v|v.set(true));
    if DBF_WINDOWS.with(|v|v.get()) {
        let path=if matches!(id.as_str(),"dbusearea"|"hrdbtryusearea") {args.get(2)} else if id=="ordlistadd" || id=="dbsetindex" || id=="dbcreateindex" || id=="ordcreate" {args.first()} else {None};
        if let Some(Expr::Str(p))=path {if !(id=="ordcreate"&&p.is_empty())&&!dbf_windows_literal_path(p) {return Err(format!("line {}: Windows DBF path requires bounded ASCII ordinary relative/drive-absolute form; NUL, devices, UNC, namespaces and long paths are unsupported",n));}}
    }
    if id=="hrdbcodepage" {
        let windows = DBF_WINDOWS.with(|v| v.get());
        if hb_rdd() || !(windows || DYN_SEND_LINUX.with(|v| v.get())) {
            return Err(format!("line {}: HRDbCodepage requires native Linux/Windows x86-64 DBF", n));
        }
        if windows {
            if !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0062B2B_CODEPAGE") {
                return Err(format!("line {}: regenerate Windows DBF ASM before HRDbCodepage", n));
            }
        } else if !include_str!("../generated/hrdbf_linux.s").contains("hrdbf_app_codepage:") {
            return Err(format!("line {}: regenerate Linux DBF ASM before HRDbCodepage", n));
        }
        if args.len()!=1 || type_expr(&args[0],env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: HRDbCodepage expects one integer",n));}
        return Ok(ty);
    }
    if matches!(id.as_str(),"header"|"lupdate"|"neterr"|"hrdbtryappend"|"hrdbtryusearea"){
        if hb_rdd(){return Err(format!("line {}: {} V0054C requires native DBF",n,id));}
        if matches!(id.as_str(),"neterr"|"hrdbtryappend"|"hrdbtryusearea") && DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0054C_NETERR"){
            return Err(format!("line {}: regenerate Windows DBF ASM before {}",n,id));
        }
        if id=="neterr" {
            if args.len()>1 || (args.len()==1 && !matches!(args[0],Expr::Nil) && type_expr(&args[0],env,sigs,n)?!=Ty::Bool){
                return Err(format!("line {}: NetErr expects optional logical or NIL",n));
            }
            return Ok(ty);
        }
        if id!="hrdbtryusearea"{
            if !args.is_empty(){return Err(format!("line {}: {} takes no arguments",n,id));}
            return Ok(ty);
        }
        if !matches!(args.first(),Some(Expr::Log(true))){return Err(format!("line {}: HrDbTryUseArea requires literal .T. (NEW)",n));}
    }
    if id=="recsize" {
        if !args.is_empty(){return Err(format!("line {}: RecSize takes no arguments",n));}
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbfieldinfo"|"dbrecordinfo"){
        if hb_rdd(){return Err(format!("line {}: {} V0054B requires native DBF; external RDD pending",n,id));}
        if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0054B_METADATA"){
            return Err(format!("line {}: regenerate Windows DBF ASM before {}",n,id));
        }
        let field=id=="dbfieldinfo";
        if args.is_empty()||args.len()>2||(field&&args.len()!=2)||type_expr(&args[0],env,sigs,n)?!=Ty::I64{
            return Err(format!("line {}: {} expects integer selector and {} ordinal; read-only",n,id,if field{"integer field"}else{"optional record"}));
        }
        if let Some(a)=args.get(1){
            if (field||!matches!(a,Expr::Nil))&&type_expr(a,env,sigs,n)?!=Ty::I64{
                return Err(format!("line {}: {} invalid ordinal",n,id));
            }
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbf"|"dbdriver") {
        if !args.is_empty(){return Err(format!("line {}: {} takes no arguments",n,id));}
        return Ok(ty);
    }
    if id=="rddinfo" {
        if hb_rdd(){return Err(format!("line {}: RddInfo V0054A requires native DBF; external RDD support pending",n));}
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0054A_RDDINFO"){
            return Err(format!("line {}: regenerate Windows DBF ASM before RddInfo",n));
        }
        if args.is_empty()||args.len()>3||type_expr(&args[0],env,sigs,n)?!=Ty::I64
            ||args.get(1).is_some_and(|a|!matches!(a,Expr::Nil)){
            return Err(format!("line {}: RddInfo expects integer selector [, NIL [, driver]]; read-only",n));
        }
        if let Some(a)=args.get(2){
            if !matches!(a,Expr::Nil)&&!matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){
                return Err(format!("line {}: RddInfo driver must be a string or NIL",n));
            }
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbrelation"|"dbrselect") {
        if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16C_RELATION_META") {
            return Err(format!("line {}: B16C Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if args.len()!=1 || type_expr(&args[0],env,sigs,n)?!=Ty::I64 {
            return Err(format!("line {}: {} expects one integer relation ordinal",n,id));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"rddsetdefault"|"dbsetdriver") {
        if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16C_DEFAULT_DRIVER") {
            return Err(format!("line {}: B16C Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if args.len()>1 || (args.len()==1 && !matches!(&args[0],Expr::Nil)
            && !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)) {
            return Err(format!("line {}: {} expects optional RDD string or NIL",n,id));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbusearea"|"hrdbtryusearea") {
        if !(3..=6).contains(&args.len()) {
            return Err(format!("line {}: dbUseArea expects new, driver, filename [, alias, shared, readonly]; optional operands accept NIL",n));
        }
        if ![0,4,5].iter().all(|i| matches!(args.get(*i),None|Some(Expr::Nil|Expr::Log(_)))) {
            return Err(format!("line {}: dbUseArea expects literal logical flags or NIL",n));
        }
        let edit = matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("HRVFP"));
        if edit && (hb_rdd() || id!="dbusearea" || !matches!(args.get(4),Some(Expr::Log(false))) ||
            !matches!(args.get(5),Some(Expr::Log(false))) ||
            !(DBF_WINDOWS.with(|v|v.get()) || DYN_SEND_LINUX.with(|v|v.get()))) {
            return Err(format!("line {}: HRVFP requires native dbUseArea with explicit exclusive writable flags",n));
        }
        let explicit=edit || matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("DBFNTX")||v.eq_ignore_ascii_case("DBFCDX"));
        if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !explicit && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16C_DEFAULT_DRIVER") {
            return Err(format!("line {}: B16C Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        match &args[1] {
            Expr::Nil => {},
            Expr::Str(v) if v.is_empty()||explicit => {},
            Expr::Str(_) => return Err(format!("line {}: DBF driver must be DBFNTX, DBFCDX or NIL",n)),
            a => if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {
                return Err(format!("line {}: DBF driver must be a typed string or NIL",n));
            },
        }
        if !matches!(type_expr(&args[2],env,sigs,n)?,Ty::Str|Ty::StrOwn) {
            return Err(format!("line {}: DBF filename must be a string",n));
        }
        if let Some(a)=args.get(3) {
            if !matches!(a,Expr::Nil) && !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {
                return Err(format!("line {}: DBF alias must be a typed string or NIL",n));
            }
            if let Expr::Str(a)=a {
                DBF_ALIASES.with(|v|{let mut v=v.borrow_mut();let a=a.to_ascii_uppercase();if !a.is_empty()&&!v.contains(&a){v.push(a);}});
            }
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbsortto"|"hrdbtotalto"|"__hrdbsortto"|"__hrdbtotalto"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: SORT/TOTAL requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0059_SORT_TOTAL"){
            return Err(format!("line {}: regenerate Windows DBF ASM before SORT/TOTAL",n));
        }
        if args.len()!=2 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) || !matches!(type_expr(&args[1],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: SORT/TOTAL expects character path and character field specification",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbappendfrom"|"__hrdbappendfrom"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: APPEND FROM requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0053_IMPORT_FIX01"){
            return Err(format!("line {}: regenerate Windows DBF ASM before APPEND FROM",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: APPEND FROM expects one character path",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"__hrdbexporttextscope"|"__hrdbimporttextscope"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: transfer clauses require native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0057_TRANSFER"){
            return Err(format!("line {}: regenerate Windows DBF ASM before using transfer clauses",n));
        }
        if args.len()!=7||!matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)||!matches!(&args[1],Expr::Str(_))||!matches!(&args[4],Expr::Int(v) if ["0","1","2","3"].contains(&v.as_str()))||!matches!(&args[6],Expr::Int(v) if v=="0"||v=="1")||type_expr(&args[5],env,sigs,n)?!=Ty::I64{
            return Err(format!("line {}: invalid transfer path, fields, scope or NEXT/RECORD integer",n));
        }
        for a in &args[2..4]{if !matches!(a,Expr::Nil){dbf_block(a,true,env,sigs,n)?;}}
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbexportcsv"|"__hrdbexportcsv"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: COPY TO DELIMITED requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0055A_CSV"){
            return Err(format!("line {}: regenerate Windows DBF ASM before COPY TO DELIMITED",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: CSV export expects one character path",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbexportsdf"|"__hrdbexportsdf"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: COPY TO SDF requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0056A_SDF"){
            return Err(format!("line {}: regenerate Windows DBF ASM before COPY TO SDF",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: SDF export expects one character path",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbimportcsv"|"__hrdbimportcsv"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: APPEND FROM DELIMITED requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0055B_CSV_IMPORT"){
            return Err(format!("line {}: regenerate Windows DBF ASM before APPEND FROM DELIMITED",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: CSV import expects one character path",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbimportsdf"|"__hrdbimportsdf"){
        if hb_rdd() || (!DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())){
            return Err(format!("line {}: APPEND FROM SDF requires native Linux/Windows x86-64 DBF",n));
        }
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0056B_SDF_IMPORT"){
            return Err(format!("line {}: regenerate Windows DBF ASM before APPEND FROM SDF",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: SDF import expects one character path",n));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"hrdbcopystructure"|"hrdbexportsnapshot"){
        if hb_rdd(){return Err(format!("line {}: native DBF export is not available with --harbour-rdd",n));}
        if DBF_WINDOWS.with(|v|v.get()) && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16D_EXPORT"){
            return Err(format!("line {}: B16D Windows DBF export needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){
            return Err(format!("line {}: {} expects one character path",n,id));
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbstruct"|"dbinfo"|"dbfilter"|"rddname"|"rddlist") {
        if !DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get()) {
            return Err(format!("line {}: DBF metadata requires Linux/Windows x86-64 DBF adapter",n));
        }
        match id.as_str(){
            "dbinfo" => if args.len()!=1||type_expr(&args[0],env,sigs,n)?!=Ty::I64 {
                return Err(format!("line {}: DbInfo expects one integer read-only selector",n));
            },
            "rddlist" => {
                if args.len()>1||(args.len()==1&&type_expr(&args[0],env,sigs,n)?!=Ty::I64){
                    return Err(format!("line {}: RddList expects optional integer driver type",n));
                }
            },
            _ => if !args.is_empty(){return Err(format!("line {}: {} takes no arguments",n,id));},
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"ordkey"|"ordfor"|"ordisunique"|"orddescend"|"ordkeyval") {
        if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B1_ORDER_METADATA") {
            return Err(format!("line {}: B16B1 Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if id=="orddescend"&&args.len()==3 {
            if hb_rdd()||!matches!(args[0],Expr::Nil)||!matches!(args[1],Expr::Nil)||type_expr(&args[2],env,sigs,n)?!=Ty::Bool{return Err(format!("line {}: OrdDescend setter requires native DBF and (NIL,NIL,lDescending)",n));}
            if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B6_OPTIONS"){return Err(format!("line {}: regenerate Windows DBF ASM before OrdDescend setter",n));}
            return Ok(ty);
        }
        if args.len()>1 {return Err(format!("line {}: {} expects optional order ordinal or name; bag selector and setters are not supported",n,id));}
        if let Some(a)=args.first(){if !matches!(a,Expr::Nil)&&!matches!(type_expr(a,env,sigs,n)?,Ty::I64|Ty::Str|Ty::StrOwn){return Err(format!("line {}: invalid {} order selector",n,id));}}
        return Ok(ty);
    }
    if matches!(id.as_str(),"indexkey"|"ordbagname"|"ordbagext"|"ordcount"|"dborderinfo"|"ordinfo") {
        if !DYN_SEND_LINUX.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get()) {
            return Err(format!("line {}: order metadata requires Linux/Windows x86-64 DBF adapter",n));
        }
        match id.as_str() {
            "ordbagext" => if !args.is_empty(){return Err(format!("line {}: OrdBagExt takes no arguments",n));},
            "dborderinfo"|"ordinfo" => if args.len()!=1 || type_expr(&args[0],env,sigs,n)?!=Ty::I64 {
                return Err(format!("line {}: DbOrderInfo expects one integer read-only selector",n));
            },
            _ => {
                if args.len()>1{return Err(format!("line {}: {} expects at most one argument",n,id));}
                if let Some(a)=args.first(){
                    let t=type_expr(a,env,sigs,n)?;
                    let valid=match id.as_str(){
                        "indexkey"=>t==Ty::I64,
                        "ordcount"=>matches!(t,Ty::Str|Ty::StrOwn),
                        _=>matches!(t,Ty::I64|Ty::Str|Ty::StrOwn),
                    };
                    if !valid{return Err(format!("line {}: invalid {} selector type",n,id));}
                }
            }
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"ordcondset"|"ordkeyadd"|"ordkeydel"){
        if hb_rdd(){return Err(format!("line {}: custom-order subset requires native DBF",n));}
        if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0052_CUSTOM"){return Err(format!("line {}: regenerate Windows DBF ASM before custom orders",n));}
        if id=="ordcondset"{
            if args.len()>14{return Err(format!("line {}: OrdCondSet supports FOR text, descending and custom only",n));}
            for (i,a) in args.iter().enumerate(){
                if matches!(a,Expr::Nil){continue;}
                let ok=match i{
                    0=>matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn),
                    2|11=>matches!(a,Expr::Log(true)),
                    10|13=>type_expr(a,env,sigs,n)?==Ty::Bool,
                    _=>false,
                };
                if !ok{return Err(format!("line {}: unsupported OrdCondSet argument {}",n,i+1));}
            }
        }else{
            if args.len()>3||args.iter().skip(1).any(|a|!matches!(a,Expr::Nil)){return Err(format!("line {}: {} supports order selector and NIL bag/key only",n,id));}
            if let Some(a)=args.first(){if !matches!(a,Expr::Nil)&&!matches!(type_expr(a,env,sigs,n)?,Ty::I64|Ty::Str|Ty::StrOwn){return Err(format!("line {}: invalid order selector",n));}}
        }
        return Ok(ty);
    }
    if id=="orddestroy" {
        if hb_rdd(){return Err(format!("line {}: OrdDestroy currently requires native DBF",n));}
        if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B5_DESTROY"){return Err(format!("line {}: regenerate Windows DBF ASM before OrdDestroy",n));}
        if args.is_empty()||args.len()>3||(args.len()==3&&!matches!(args[2],Expr::Log(true))) {return Err(format!("line {}: OrdDestroy expects tag, optional bag and optional literal .T. to retire last structural tag",n));}
        if args.len()==3&&DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0052B_ORDERS"){return Err(format!("line {}: regenerate Windows DBF ASM before OrdDestroy retirement",n));}
        for a in args.iter().take(2) {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: OrdDestroy requires typed strings",n));}}
        return Ok(ty);
    }
    if id=="ordskipunique" {
        if DBF_WINDOWS.with(|v|v.get())&&!hb_rdd()&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B6_SKIPUNIQUE") {
            return Err(format!("line {}: B16B6 Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if args.len()>1||(!args.is_empty()&&type_expr(&args[0],env,sigs,n)?!=Ty::I64){return Err(format!("line {}: OrdSkipUnique expects an optional integer direction",n));}
        return Ok(ty);
    }
    if matches!(id.as_str(),"ordscope"|"ordkeycount"|"ordkeyno"|"ordkeygoto"|"ordname"|"ordnumber") {
        match id.as_str() {
            "ordscope" => {
                if args.is_empty() || args.len()>2 || type_expr(&args[0],env,sigs,n)?!=Ty::I64 {
                    return Err(format!("line {}: OrdScope expects integer boundary 0/1 and optional scalar bound, or 2 with explicit bound/NIL",n));
                }
                if let Expr::Int(v)=&args[0] {
                    if v!="0"&&v!="1"&&v!="2" {return Err(format!("line {}: OrdScope boundary must be 0, 1 or 2",n));}
                    if v=="2"&&args.len()!=2 {return Err(format!("line {}: OrdScope(2) requires an explicit bound or NIL",n));}
                }
                if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !matches!(&args[0],Expr::Int(v) if v=="0"||v=="1")
                    && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B3_BOTH_SCOPES") {
                    return Err(format!("line {}: B16B3 Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
                }
                if let Some(a)=args.get(1) {
                    if !matches!(a,Expr::Nil)&&!matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::I64|Ty::F64|Ty::Date|Ty::Dyn) {
                        return Err(format!("line {}: OrdScope bound must be character, numeric, date or NIL",n));
                    }
                }
            },
            "ordkeycount" if args.len()==3 => {
                if hb_rdd()||!matches!(args[1],Expr::Nil)||type_expr(&args[2],env,sigs,n)?!=Ty::Bool{return Err(format!("line {}: raw OrdKeyCount requires native DBF (order,NIL,lRaw)",n));}
                if !matches!(args[0],Expr::Nil)&&!matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64|Ty::Str|Ty::StrOwn){return Err(format!("line {}: invalid raw OrdKeyCount selector",n));}
                if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B6_OPTIONS"){return Err(format!("line {}: regenerate Windows DBF ASM before raw OrdKeyCount",n));}
            },
            "ordkeycount"|"ordkeyno" => {
                if args.len()>1 {return Err(format!("line {}: {} expects optional order ordinal or name; bag and raw selectors are unsupported",n,id));}
                if let Some(a)=args.first() {
                    if DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && !include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B2_KEY_POSITION") {
                        return Err(format!("line {}: B16B2 Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
                    }
                    if !matches!(a,Expr::Nil)&&!matches!(type_expr(a,env,sigs,n)?,Ty::I64|Ty::Str|Ty::StrOwn|Ty::Dyn) {
                        return Err(format!("line {}: invalid {} order selector",n,id));
                    }
                }
            },
            "ordkeygoto" => if args.len()!=1||type_expr(&args[0],env,sigs,n)?!=Ty::I64{return Err(format!("line {}: OrdKeyGoto expects one integer logical key position",n));},
            "ordname" => if args.len()>1 || (args.len()==1&&type_expr(&args[0],env,sigs,n)?!=Ty::I64){return Err(format!("line {}: OrdName expects an optional integer order",n));},
            "ordnumber" => if args.len()>1 || (args.len()==1&&!matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)){return Err(format!("line {}: OrdNumber expects an optional order name string",n));},
            _ => unreachable!(),
        }
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbsetfilter"|"dbclearfilter"|"dbsetrelation"|"dbaddrelation"|"dbclearrelation"|"dbeval"){
        if hb_rdd(){return Err(format!("line {}: B10 requires native DBF runtime",n));}
        if id=="dbsetfilter" && matches!(args.first(), Some(Expr::BlockLit(..))) {
            if args.len()>2 || (args.len()==2 && !matches!(&args[1],Expr::Str(_))) {
                return Err(format!("line {}: dbSetFilter(block[, literal text])",n));
            }
            dbf_block(&args[0], true, env, sigs, n)?;
            return Ok(ty);
        }
        if id=="dbeval" {
            if args.is_empty() || args.len()>6 {return Err(format!("line {}: dbEval(action[, for, while, next, record, rest])",n));}
            dbf_block(&args[0], false, env, sigs, n)?;
            for a in args.iter().skip(1).take(2) {
                if !matches!(a,Expr::Nil) {dbf_block(a,true,env,sigs,n)?;}
            }
            for a in args.iter().skip(3).take(2) {
                if !matches!(a,Expr::Nil) && type_expr(a,env,sigs,n)?!=Ty::I64 {return Err(format!("line {}: DBEval NEXT/RECORD requires integer or NIL",n));}
            }
            if let Some(a)=args.get(5) {
                if !matches!(a,Expr::Nil) && type_expr(a,env,sigs,n)?!=Ty::Bool {return Err(format!("line {}: DBEval REST requires logical or NIL",n));}
            }
            return Ok(ty);
        }
        let valid=match id.as_str(){
            "dbsetfilter"=>args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn),
            "dbsetrelation"|"dbaddrelation"=>args.len()==2 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) && matches!(type_expr(&args[1],env,sigs,n)?,Ty::Str|Ty::StrOwn),
            _=>args.is_empty(),
        };
        if !valid{return Err(format!("line {}: B10 expects string predicate, alias/field, or no arguments for clear",n));}
        return Ok(ty);
    }
    if matches!(id.as_str(),"dbrlock"|"dbrunlock") {
        if args.len()!=1 || type_expr(&args[0],env,sigs,n)?!=Ty::I64 {
            return Err(format!("line {}: {} expects one integer record number",n,id));
        }
        return Ok(ty);
    }
    if id=="dbcreateindex" {
        if args.len()!=2 {return Err(format!("line {}: dbCreateIndex expects a filename and key expression",n));}
        for a in args {
            if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn) {
                return Err(format!("line {}: dbCreateIndex expects typed strings",n));
            }
        }
        return Ok(ty);
    }
    if hb_rdd() && matches!(id.as_str(), "dbappend"|"dbcommit"|"dbdelete"|"dbrecall"|"dbgoto"|"fieldput"|"ordcreate"|"ordsetfocus"|"dbsetorder"|"dbffieldput") {
        let scalar = |t: Ty| matches!(t, Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn);
        let lit = |e: &Expr| matches!(e, Expr::Str(_));
        let why: Option<&str> = match id.as_str() {
            "dbappend"|"dbcommit"|"dbdelete"|"dbrecall" => if args.is_empty() {None} else {Some("no arguments")},
            "dbgoto" => if args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {None} else {Some("one integer record number")},
            "dbsetorder" => if args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {None} else {Some("one integer order position")},
            "fieldput" => if args.len()==2 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) && scalar(type_expr(&args[1],env,sigs,n)?) {None} else {Some("FieldPut(nField, value) with an integer position and a C/N/D/L value")},
            "ordcreate" => {if args.len()!=3 {Some("ordCreate(cBag, cTag, cKeyExpr) with typed strings")} else {for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: OrdCreate expects three typed strings",n));}} None}},
            "ordsetfocus" => if args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {None} else {Some("ordSetFocus(cTag) with a string tag name")},
            _ => {
                if matches!(&args[1], Expr::Str(m) if m=="\u{1}bare") {
                    let f=match &args[0] {Expr::Str(f)=>f.to_ascii_uppercase(),_=>String::new()};
                    return Err(format!("line {}: --harbour-rdd: `{} := ...` assigns an undeclared name; Harbour 3.2 stores that in a memvar, not in the field (measured), and hbc does not create memvars implicitly: write FIELD->{} := ... or ALIAS->{} := ... to store the field",n,f,f,f));
                }
                if args.len()==3 && lit(&args[0]) && lit(&args[1]) && scalar(type_expr(&args[2],env,sigs,n)?) {None} else {Some("a C/N/D/L value")}
            }
        };
        if let Some(w)=why {return Err(format!("line {}: --harbour-rdd: {} expects {}",n,id,w));}
        return Ok(ty);
    }
    if matches!(id.as_str(), "fieldname" | "fieldtype" | "fieldlen" | "fielddec" |
                             "hb_fieldtype" | "hb_fieldlen" | "hb_fielddec") {
        if args.len() != 1 || type_expr(&args[0], env, sigs, n)? != Ty::I64 {
            return Err(format!("line {}: {} expects one integer field position", n, id));
        }
        return Ok(ty);
    }
    if id=="hrdbdisplay" {
        if hb_rdd() || args.len()!=1 || !matches!(&args[0], Expr::Var(_)) || type_expr(&args[0],env,sigs,n)?!=Ty::Dyn {
            return Err(format!("line {}: HrDbDisplay expects a native DBF scalar local",n));
        }
        return Ok(ty);
    }
    if id=="fieldpos" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn) {
            return Err(format!("line {}: FieldPos expects one string field name",n));
        }
        return Ok(ty);
    }
    if id=="ordlistadd" || id=="dbsetindex" || id=="dbseek" {
        if (id!="dbseek"&&args.len()!=1)||(id=="dbseek"&&(args.is_empty()||args.len()>3)){return Err(format!("line {}: {} expects {}",n,id,if id!="dbseek"{"one filename string"}else{"one key string and up to two logical flags"}));}
        if id=="dbseek" {
            if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn|Ty::I64|Ty::F64|Ty::Bool|Ty::Date){return Err(format!("line {}: NTX dbseek expects a statically typed string or a scalar Dyn value",n));}
        } else if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: NTX {} expects a statically typed string (Dyn queries are outside this increment)",n,id));}
        for a in &args[1..]{if type_expr(a,env,sigs,n)?!=Ty::Bool{return Err(format!("line {}: NTX seek flags must be logical",n));}}
    } else if id=="@dbcreate_rows" {
        if super::MACHO_MODE.with(|v|v.get()) || super::MACHO_ARM64.with(|v|v.get()) {
            return Err(format!("line {}: dbCreate with arrays requires Windows or Linux x64",n));
        }
        if args.len()!=3 || !matches!(&args[2],Expr::Int(v) if matches!(v.as_str(),"0"|"1"|"2")) {
            return Err(format!("line {}: invalid internal dbCreate RDD", n));
        }
        if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)
            || !matches!(type_expr(&args[1],env,sigs,n)?,Ty::DArr2|Ty::DArrRef2|Ty::Dyn) {
            return Err(format!("line {}: dbCreate expects a typed path and an array of field rows",n));
        }
        if !DBF_WINDOWS.with(|v|v.get()) && !hb_rdd() && matches!(&args[2],Expr::Int(v) if v=="1") {
            return Err(format!("line {}: explicit DBFCDX creation requires Windows", n));
        }
        if DBF_WINDOWS.with(|v|v.get()) {
            if let Expr::Str(p)=&args[0] {
                if !dbf_windows_literal_path(p) {return Err(format!("line {}: invalid Windows DBF path",n));}
            }
        }
    } else if id=="dbfcreatewin" {
        if !DBF_WINDOWS.with(|v|v.get()) || hb_rdd() { return Err(format!("line {}: dbCreate requires native Windows", n)); }
        if args.len()!=2 || !matches!(&args[1], Expr::Str(h) if h.len() >= 134 && h.len() <= 6470 && h.len()%2==0 && h.bytes().all(|b| b.is_ascii_hexdigit())) { return Err(format!("line {}: invalid Windows DBF creation header", n)); }
        match &args[0] {
            Expr::Str(p) if dbf_windows_literal_path(p) => {},
            Expr::Var(_) if matches!(type_expr(&args[0],env,sigs,n)?, Ty::Str|Ty::StrOwn) => {},
            _ => return Err(format!("line {}: invalid Windows DBF creation path", n)),
        }
    } else if id=="dbfcreatememo" {
        if DBF_WINDOWS.with(|v|v.get()) || hb_rdd() {return Err(format!("line {}: dbCreate M(4,0) requires ordinary Linux", n));}
        if args.len()!=2 {return Err(format!("line {}: internal memo creation expects a path and header", n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: memo creation requires a typed string path and header", n));}}
    } else if id=="dbfindextagopts" || id=="dbfindexonopts" {
        if hb_rdd() || !matches!(args.as_slice(), [Expr::Str(_), Expr::Str(_), Expr::Str(_)]) {return Err(format!("line {}: native index options require three literals",n));}
    } else if id=="dbfindextag" {
        if hb_rdd() {return Err(format!("line {}: structural INDEX ON TAG requires the native DBF runtime", n));}
        if !matches!(args.as_slice(), [Expr::Str(_), Expr::Str(_), Expr::Log(_)]) {return Err(format!("line {}: INDEX ON TAG expects a literal field and tag", n));}
    } else if id=="dbfindexon" {
        // TYPES-10: desugared INDEX ON target; a hand-written call follows the same shape.
        if args.len()!=3 || !matches!(&args[0],Expr::Str(_)) || !matches!(&args[1],Expr::Str(_)) || !matches!(&args[2],Expr::Log(_)) {return Err(format!("line {}: internal index creation expects a literal field name, filename and descending flag",n));}
    } else if id=="dbskip" || id=="fieldget" {
        if args.len()>1 || (id=="fieldget"&&args.is_empty()) {return Err(format!("line {}: {} expects {} integer argument",n,id,if id=="dbskip" {"zero or one"} else {"one"}));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::I64|Ty::Dyn){return Err(format!("line {}: {} expects integer position",n,id));}}
    } else if id=="dbffieldref" {
        if args.is_empty() || args.len()>2 || !args.iter().all(|a|matches!(a,Expr::Str(_))) {return Err(format!("line {}: internal field reference expects a literal field name and optional alias",n));}
    } else if id=="fieldput" {
        if args.len()!=2 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: FieldPut expects an integer field position and a C/N/D/L value",n));}
        if !matches!(type_expr(&args[1],env,sigs,n)?,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn) {return Err(format!("line {}: FieldPut value must be a C/N/D/L scalar",n));}
    } else if id=="dbffieldput" {
        if args.len()!=3 || !matches!(&args[0],Expr::Str(_)) || !matches!(&args[1],Expr::Str(_)) {return Err(format!("line {}: internal field store expects a literal field name, alias and value",n));}
        if matches!(&args[1], Expr::Str(m) if m=="\u{1}bare") {
            let f=match &args[0] {Expr::Str(f)=>f.to_ascii_uppercase(),_=>String::new()};
            return Err(format!("line {}: `{} := ...` assigns an undeclared name; Harbour 3.2 stores that in a memvar, not in the field (measured), and hbc does not create memvars implicitly: write FIELD->{} := ... or ALIAS->{} := ... to store the field",n,f,f,f));
        }
        if !matches!(type_expr(&args[2],env,sigs,n)?,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn) {return Err(format!("line {}: DBF field store expects a C/N/D/L value",n));}
    } else if id=="ordsetfocus" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn) {return Err(format!("line {}: ordSetFocus expects one tag name string",n));}
    } else if id=="ordcreate" {
        if DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_B16B4_ORDCREATE") {
            return Err(format!("line {}: B16B4 Windows DBF blob needs regeneration: python tests/generate_windows_asm.py, then cargo build --release",n));
        }
        if args.len()!=3 && !(args.len()==4&&matches!(args[3],Expr::Log(true))) {return Err(format!("line {}: OrdCreate expects cBag, cTag, cKeyExpr and optional literal .T. to replace",n));}
        if args.len()==4&&DBF_WINDOWS.with(|v|v.get())&&!include_str!("../generated/hrdbf_windows.s").contains("# HRDBF_V0052B_ORDERS"){return Err(format!("line {}: regenerate Windows DBF ASM before OrdCreate replacement",n));}
        for a in args.iter().take(3) {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: OrdCreate expects three typed strings",n));}}
    } else if id=="dbdelete" || id=="dbrecall" {
        // D6 (oracle-measured 2026-11-24): marks/unmarks the current
        // record's delete flag with the immediate-commit contract;
        // silent no-op at EOF (d6_eof), named rejection on a
        // readonly open (oracle 1025 at a positioned record).
        if !args.is_empty() {return Err(format!("line {}: {} takes no arguments",n,id));}
    } else if id=="dbcommit" {
        // D6 (oracle-measured 2026-11-24): named no-op. The oracle
        // accepts dbCommit() and dbCommit(1) on a writable
        // exclusive open (d6_sem/d6_commit); the optional integer
        // workarea argument is admitted and ignored (one
        // workarea adapter).
        if args.len()>1 || (args.len()==1 && type_expr(&args[0],env,sigs,n)?!=Ty::I64) {return Err(format!("line {}: dbCommit takes an optional integer workarea argument",n));}
    } else if id=="dbsetfound" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Bool) {return Err(format!("line {}: internal dbSetFound expects a logical",n));}
    } else if id=="dbaliasexpr" {
        if args.len()!=2 || !matches!(&args[0],Expr::Str(_)) {return Err(format!("line {}: internal alias->(expr) expects an alias and an expression",n));}
        type_expr(&args[1],env,sigs,n)?;
    } else if id=="dbselectarea" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64|Ty::Str|Ty::StrOwn|Ty::Dyn) {
            return Err(format!("line {}: dbSelectArea expects an integer area or alias string",n));
        }
    } else if matches!(id.as_str(),"dbselect"|"dbselectalias"|"dbselectfn"|"dbaliasfn"|"dbusedfn"|"dbcloseall") {
        // D6a: work-area table in the Linux and Windows runtime blobs.
        match id.as_str() {
            "dbselect" => if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: SELECT expects an integer area number, an alias name or a parenthesized integer expression",n));},
            "dbselectalias" => if args.len()!=1 || !matches!(&args[0],Expr::Str(_)) {return Err(format!("line {}: internal SELECT alias expects a literal alias",n));},
            "dbselectfn" => {
                let valid = match args.as_slice() {
                    [] => true,
                    [arg] => match type_expr(arg,env,sigs,n)? {
                        Ty::Str | Ty::StrOwn => true,
                        Ty::Dyn => true,
                        _ => false,
                    },
                    _ => false,
                };
                if !valid { return Err(format!("line {}: Select() takes no argument or one alias string",n)); }
            },
            "dbaliasfn" => if args.len()>1 || (args.len()==1 && type_expr(&args[0],env,sigs,n)?!=Ty::I64) {return Err(format!("line {}: Alias() takes no argument or one integer area number",n));},
            "dbcloseall" => if !args.is_empty() {return Err(format!("line {}: CLOSE DATABASES takes no arguments",n));},
            _ => if !args.is_empty() {return Err(format!("line {}: Used() without an alias argument is the only form in this increment",n));},
        }
    } else if id=="dbgoto" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: dbGoto expects one integer record number",n));}
    } else if id=="dbsetorder" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: dbSetOrder expects one integer order position",n));}
    } else if !args.is_empty(){return Err(format!("line {}: {} takes no arguments",n,id));}
    return Ok(ty);
}
