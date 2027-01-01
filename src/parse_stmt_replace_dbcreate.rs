// parse_stmt_replace_dbcreate, extracted from hbc.rs
// in round 243 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-242: the code moved verbatim,
// modulo a uniform four-space dedent of all 205 lines
// (the match sits inside the parse_stmts while loop,
// so it is one level shallower here); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no odd-quote line),
// so the dedent cannot touch string content. The
// inverse check in move243.py re-indents and compares
// 0 lines different, before writing hbc.rs. Fifth arm
// extraction from parse_stmts, the statement parser:
// the replace, alias->field assignment, memvar and
// dbcreate arms (four match arms, every one a guarded
// Ident arm), the cluster right after the round-242
// go..delete/recall cluster and right before the
// generic Ident arm, whose position is unchanged.
// Four replacement arms preserve match order and
// every guard exactly: each arm reproduces its own
// Ident(id) guard verbatim in its own position (the
// alias->field guard spans three lines, the memvar
// guard two, replace and dbcreate one each) before
// dispatching to this fn -- an or-pattern would apply
// one guard to the whole arm, so it is not used. The
// span carries 22 return statements, all of them
// return Err, no break and 3 standalone continues
// (replace, alias->field, and the dbcreate memo
// path, which keeps its trailing comment), every one
// targeting the parse_stmts while loop (each arm
// finishing after advancing i) and becoming return
// Ok(()) here, which is equivalent because nothing
// follows the match inside that loop, so falling out
// of the replacement arm reaches the next iteration
// exactly as continue did. Those 3 tokens are the
// only rewritten tokens in the span; the inverse
// check un-rewrites them. The memvar arm and the
// non-memo dbcreate path fall out of the match, so
// the fn ends with a trailing Ok(()) after the match
// (not unreachable, unlike rounds 239-242). The Err
// returns are equivalent because every replacement
// arm propagates this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters i/out plus the per-line n
// (Copy) and toks (the current line's &Vec<Tok>,
// borrowed from lines, kept as &Vec to match the
// round-239/240/241/242 dispatcher signature; toks is
// a shared borrow, i and out mutable). lines is not
// used and the memvar arm shadows depth with its own
// bracket-depth counter, so both carry an underscore
// prefix to keep the dispatcher signature. The arms
// desugar onto runtime calls and declarations:
// REPLACE field/alias->field/FIELD-> WITH expr (the
// multi-field comma form split at top level) and the
// alias->name := expr field store onto dbffieldput,
// bare MEMVAR declarations onto MemvarUse statements
// registering the memvar-resolution sets, and literal
// dbCreate(cFile, aStruct) onto the DBF header bytes
// written with fcreate/fwrite/fclose (or the paired
// dbfcreatememo for memo tables), with the nested
// path_shape fn and the push_e/chr/dt closures moved
// verbatim inside the dbcreate arm.
// FREE NAMES: types Expr, Stmt, Tok; fns
// parse_expr_tokens, check_global_ident; module
// tok_shape; thread-locals MACRO_CONTEXT (set by the
// memvar arm), PARSE_MEMVARS and AMP_MEMVARS (inserted
// into by the memvar arm). All resolve via super::.
// Closures capture only arm parameters and locals
// (the scope-word and field-name closures capture
// nothing beyond their parameters; the thread-local
// closures capture the memvar name by reference; the
// dbcreate push_e/chr/dt/rsplit closures capture
// nothing). The extracted match closes with a
// wildcard unreachable arm (round-226 precedent):
// the four arms were exhaustive only together with
// the rest of the parse_stmts match, and the four
// replacement arms dispatch exactly those guarded
// Idents (every guard checked in both places, so no
// other Ident reaches here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    check_global_ident, parse_expr_tokens, tok_shape, Expr,
    Stmt, Tok, AMP_MEMVARS, MACRO_CONTEXT, PARSE_MEMVARS,
};

pub(crate) fn parse_stmt_replace_dbcreate(_lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::Ident(id) if id.eq_ignore_ascii_case("replace") => {
            // REPLACE field WITH expr (D2 write increment): the unscoped
            // single-field form over the current record, lowered to the
            // same dbffieldput(name, alias, expr) call the assignment
            // lowering emits. The multi-field form and the FOR/WHILE/
            // NEXT/REST/ALL/RECORD scopes are outside this increment.
            // D5: several fields (`REPLACE a WITH x, b WITH y`) are split at the
            // top-level commas and lowered to one dbffieldput each, in order
            // (measured: later fields see earlier writes, probe d5_replace_multi).
            let mut segs: Vec<Vec<Tok>> = vec![Vec::new()];
            let mut sd = 0i32;
            for t in toks[1..].iter() {
                match t { Tok::LParen | Tok::LBrace | Tok::LBracket => sd += 1, Tok::RParen | Tok::RBrace | Tok::RBracket => sd -= 1, _ => {} }
                if sd == 0 && matches!(t, Tok::Comma) { segs.push(Vec::new()); } else { segs.last_mut().unwrap().push(t.clone()); }
            }
            for seg in segs.iter() {
            let rest: &[Tok] = &seg[..];
            let (f,alias,et) = if rest.len() >= 6 && matches!(&rest[1],Tok::Minus) && matches!(&rest[2],Tok::Gt) {
                let a=match &rest[0] {Tok::Ident(a)=>a.clone(),_=>return Err(format!("line {}: REPLACE expects a field or alias->field name",n))};
                let f=match &rest[3] {Tok::Ident(f)=>f.clone(),_=>return Err(format!("line {}: REPLACE expects a field name after ->",n))};
                if !matches!(&rest[4],Tok::Ident(w) if w.eq_ignore_ascii_case("with")) {return Err(format!("line {}: REPLACE expects WITH",n));}
                (f, if a.eq_ignore_ascii_case("field")||a.eq_ignore_ascii_case("_field") {String::new()} else {a.to_ascii_uppercase()}, &rest[5..])
            } else {
                let f=match rest.first() {Some(Tok::Ident(f))=>f.clone(),_=>return Err(format!("line {}: REPLACE expects a field or alias->field name",n))};
                if !matches!(rest.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("with")) {return Err(format!("line {}: REPLACE expects WITH",n));}
                (f, String::new(), &rest[2..])
            };
            // A scope keyword at top level ends the expression: scopes
            // are outside this increment, named so the fix is obvious.
            let mut dep=0i32;
            for t in et.iter() {
                match t { Tok::LParen => dep+=1, Tok::RParen => dep-=1,
                    Tok::KwFor | Tok::KwWhile | Tok::KwNext => {
                        return Err(format!("line {}: REPLACE with a FOR/WHILE/NEXT/REST/ALL/RECORD scope is outside this increment (it writes the current record only)", n));
                    },
                    Tok::Ident(w) if dep==0 && ["rest","all","record"].iter().any(|k| w.eq_ignore_ascii_case(k)) => {
                        return Err(format!("line {}: REPLACE with a FOR/WHILE/NEXT/REST/ALL/RECORD scope is outside this increment (it writes the current record only)", n));
                    }, _ => {} }
            }
            let e = parse_expr_tokens(et.to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(f), Expr::Str(alias), e])));
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if toks.len() >= 6 && toks[1] == Tok::Minus && toks[2] == Tok::Gt
            && matches!(&toks[3], Tok::Ident(_)) && matches!(toks[4], Tok::Assign | Tok::Eq)
            && !id.eq_ignore_ascii_case("m") && !id.eq_ignore_ascii_case("memvar") => {
            // --harbour-rdd field store: alias->name := e (FIELD-> / _FIELD-> mean
            // the current work area), lowered to dbffieldput(name, alias, e).
            let f = match &toks[3] { Tok::Ident(f) => f.clone(), _ => unreachable!() };
            let alias = if id.eq_ignore_ascii_case("field") || id.eq_ignore_ascii_case("_field") { String::new() } else { id.to_ascii_uppercase() };
            let e = parse_expr_tokens(toks[5..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(f), Expr::Str(alias), e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("memvar")
            && (tok_shape::bare_memvar_decl_shape(&toks) || matches!(toks.get(1), Some(Tok::Ident(_)))) => {
            // Bare `MEMVAR a, b, c` declaration statement (S13; census:
            // codebl2/get/getblock/menuto/omacro/speedstr/switch).
            // Routing: `memvar` followed by an identifier is always an
            // attempted declaration - a well-formed list declares, a
            // malformed one (`MEMVAR m_c := 5`) takes the named
            // rejection below. Any other second token (`memvar := 1`,
            // `memvar[1] := x`, `memvar()`, `memvar++`, `MEMVAR ,`,
            // bare `MEMVAR`) is the ordinary identifier `memvar` and
            // belongs to the generic ident arm (oracle mm1-mm4,mm9,mm10).
            // Declaration only - no privatization, no initializer;
            // names join the same memvar-resolution set PRIVATE uses.
            // MACRO_CONTEXT matches the PRIVATE arm: it pulls the
            // memvar runtime support (hrmacro_declare et al.) into
            // the emitted binary.
            // FIELD is a declaration, even while carried as a parser-only call.
            // A source call, PRIVATE, or PUBLIC still ends this prefix.
            if out.iter().any(|s| match s {
                Stmt::Local(..) | Stmt::Static(..) | Stmt::MemvarUse(..) => false,
                Stmt::CallStmt(_, Expr::Call(id, _)) if depth == 0 && id == super::builtin_names::INTERNAL_FIELD_DECL => false,
                _ => true,
            }) {
                return Err(format!("line {}: MEMVAR declaration follows executable statement (Harbour E0004; oracle mm8/mb1-mb3)", n));
            }
            MACRO_CONTEXT.with(|c|c.set(true));
            let rest=&toks[1..];let mut depth=0i32;let mut start=0;let mut spans=Vec::new();
            for(k,t)in rest.iter().enumerate(){match t {Tok::LParen|Tok::LBracket|Tok::LBrace=>depth+=1,Tok::RParen|Tok::RBracket|Tok::RBrace=>depth-=1,Tok::Comma if depth==0=>{spans.push(&rest[start..k]);start=k+1;},_=>{}}}spans.push(&rest[start..]);
            for it in spans {
                let id=match it {[Tok::Ident(id)]=>{check_global_ident(id,n)?;id.clone()},_=>return Err(format!("line {}: MEMVAR declaration expects an identifier",n))};
                { PARSE_MEMVARS.with(|c| c.borrow_mut().insert(id.to_ascii_uppercase())); AMP_MEMVARS.with(|c| c.borrow_mut().insert(id.to_ascii_uppercase())); }
                // MemvarUse registers the name as a runtime memvar
                // slot but CREATES nothing (oracle mm6: reading a
                // never-created name raises BASE/1003 at runtime;
                // oracle ma1/ma2: a name another function created
                // with PRIVATE/PUBLIC resolves through the dynamic
                // memvar scope - that is the real MEMVAR pattern).
                out.push(Stmt::MemvarUse(n, id.clone()));
            }
            *i+=1;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("dbcreate") && toks.get(1) == Some(&Tok::LParen) && toks.last() == Some(&Tok::RParen) => {
            // DBC-1: `dbCreate("name", { {"F","C",n,d}, ... })` with literal arguments, as a
            // statement, writes the DBF header with the ordinary file calls (the oracle's
            // bytes: version 3, date, 0 records, 32-byte field entries, 0D 00, 1A).
            let e = parse_expr_tokens(toks.clone(), n)?;
            let Expr::Call(_, args) = &e else { return Err(format!("line {}: dbCreate expects (cFile, aStruct)", n)) };
            if !(2..=3).contains(&args.len()) {
                return Err(format!("line {}: dbCreate expects (cFile, aStruct [, cRDD])", n));
            }
            let literal_rows = matches!(&args[1], Expr::ArrLit(rows) if rows.iter().all(|r|
                matches!(r, Expr::ArrLit(f) if matches!(f.as_slice(), [Expr::Str(_), Expr::Str(_), Expr::Int(_), Expr::Int(_)]))));
            let driver = match args.get(2) {
                None => 0,
                Some(Expr::Str(s)) if s.eq_ignore_ascii_case("DBFCDX") => 1,
                Some(Expr::Str(s)) if s.eq_ignore_ascii_case("DBFNTX") => 2,
                _ => return Err(format!("line {}: dbCreate RDD must be DBFNTX or DBFCDX", n)),
            };
            // Preserve the native literal fast path. All runtime matrices,
            // and external RDD creation, use the checked descriptor adapter.
            let extended = matches!(&args[1], Expr::ArrLit(rows) if rows.iter().any(|r|
                matches!(r, Expr::ArrLit(f) if matches!(f.get(1), Some(Expr::Str(t)) if
                    matches!(t.to_ascii_uppercase().as_str(),"F"|"I"|"B"|"@"|"T")))));
            if super::hb_rdd() || !literal_rows || extended || driver == 2
                || (super::DBF_WINDOWS.with(|v|v.get()) && !matches!(&args[0], Expr::Str(_) | Expr::Var(_)))
                || !matches!(&args[0], Expr::Str(_) | Expr::Var(_) | Expr::Bin('+',_,_)) {
                out.push(Stmt::CallStmt(n, Expr::Call("@dbcreate_rows".into(),
                    vec![args[0].clone(), args[1].clone(), Expr::Int(driver.to_string())])));
                *i += 1;
                return Ok(());
            }
            // Explicit DBFCDX selects FoxPro memo format for literal Windows structures.
            let fpt = args.len() == 3 && matches!(&args[2], Expr::Str(v) if v.eq_ignore_ascii_case("DBFCDX"));
            if fpt && !super::DBF_WINDOWS.with(|v| v.get()) && !super::DYN_SEND_LINUX.with(|v| v.get()) { return Err(format!("line {}: FPT creation requires native Linux/Windows x86-64", n)); }
            let args = if fpt { &args[..2] } else { &args[..] };
            let (Some(name), Some(Expr::ArrLit(rows)), 2) = (args.first(), args.get(1), args.len()) else {
                return Err(format!("line {}: dbCreate takes a file name and a literal array of {{name, type, len, dec}} rows in this increment", n));
            }; // limited to the two-argument statement
            // Restrict computed paths to typed strings assembled from variables and literals.
            fn path_shape(e: &Expr) -> bool {
                match e {
                    Expr::Str(_) | Expr::Var(_) => true,
                    Expr::Bin('+', l, r) => path_shape(l) && path_shape(r),
                    _ => false, // no calls or dynamic field expressions
                } // end of path shape match
            } // end of path shape check
            if !path_shape(name) {
                return Err(format!("line {}: dbCreate file name requires a literal, a string variable or their concatenation in this increment", n));
            } // reject unmeasured path forms
            if rows.is_empty() || rows.len() > 100 { return Err(format!("line {}: dbCreate takes 1 to 100 literal field rows in this increment", n)); }
            let mut desc: Vec<u8> = Vec::new();
            let mut reclen: usize = 1;
            let mut memo = false;
            for r in rows {
                let Expr::ArrLit(f) = r else { return Err(format!("line {}: dbCreate field rows must be literal {{name, type, len, dec}} arrays in this increment", n)) };
                let (Some(Expr::Str(fname)), Some(Expr::Str(fty)), Some(Expr::Int(fl)), Some(Expr::Int(fd)), 4) = (f.first(), f.get(1), f.get(2), f.get(3), f.len()) else {
                    return Err(format!("line {}: dbCreate field rows must be {{\"NAME\", \"C|N|D|L|=|M\", len, dec}} literals in this increment", n));
                };
                let (Ok(mut fl), Ok(fd)) = (fl.parse::<usize>(), fd.parse::<usize>()) else { return Err(format!("line {}: dbCreate length and decimals must be small non-negative integers", n)) };
                let ty = fty.to_ascii_uppercase();
                let fname = fname.to_ascii_uppercase();
                if fname.is_empty() || fname.len() > 10 || !fname.bytes().all(|b| b.is_ascii_uppercase() || b.is_ascii_digit() || b == b'_') || fname.as_bytes()[0].is_ascii_digit() {
                    return Err(format!("line {}: dbCreate field names are 1 to 10 letters, digits or underscores, not starting with a digit, in this increment", n));
                }
                let lo: u8;
                let mut hi = 0u8;
                let mut flags = 0u8;
                match ty.as_str() {
                    "C" => { if fd != 0 || fl == 0 || fl > 65535 { return Err(format!("line {}: dbCreate C fields take length 1..65535 and decimals 0 in this increment", n)); } lo = (fl % 256) as u8; hi = (fl / 256) as u8; }
                    "N" => { if fl == 0 || fl > 20 || fd > 15 || (fd > 0 && fd + 1 >= fl) { return Err(format!("line {}: dbCreate N fields take length 1..20 and decimals below length-1 in this increment", n)); } lo = fl as u8; hi = fd as u8; }
                    "D" => { fl = 8; lo = 8; }
                    "L" => { fl = 1; lo = 1; }
                    "=" => { fl = 8; lo = 8; flags = 4; } // measured DBFNTX modification stamp descriptor
                    "M" if fpt && fl == 4 && fd == 0 => { lo = 4; memo = true; }
                    "M" if !fpt && fl == 10 && fd == 0 => { fl = 10; lo = 10; memo = true; }
                    "M" if !super::DBF_WINDOWS.with(|v| v.get()) && fl == 4 && fd == 0 => { lo = 4; memo = true; } // measured compact memo descriptor
                    "M" => return Err(format!("line {}: dbCreate memo requires width 4 for explicit DBFCDX or Linux, width 10 for default DBT, decimals 0", n)),
                    _ => return Err(format!("line {}: dbCreate field types C, N, D, L, = and M only in this increment", n)),
                }
                let mut e32 = [0u8; 32];
                e32[..fname.len()].copy_from_slice(fname.as_bytes());
                e32[11] = ty.as_bytes()[0]; e32[16] = lo; e32[17] = hi; e32[18] = flags;
                desc.extend_from_slice(&e32);
                reclen += fl;
            }
            if reclen > 65535 { return Err(format!("line {}: dbCreate record length over 65535", n)); }
            let hlen = 32 + desc.len() + 2;
            let mut rest: Vec<u8> = vec![0, 0, 0, 0, (hlen % 256) as u8, (hlen / 256) as u8, (reclen % 256) as u8, (reclen / 256) as u8];
            rest.extend_from_slice(&[0u8; 20]);
            rest.extend_from_slice(&desc);
            rest.extend_from_slice(&[0x0d, 0]);
            if super::DBF_WINDOWS.with(|v| v.get()) {
                let path = if let Expr::Str(name) = name {
                    let leaf = name.rsplit(|c| c == '/' || c == '\\').next().unwrap_or("");
                    Expr::Str(if leaf.contains('.') { name.clone() } else { format!("{}.dbf", name) })
                } else if matches!(name, Expr::Var(_)) { name.clone() } else {
                    return Err(format!("line {}: Windows dbCreate requires a literal or typed filename variable", n));
                };
                let mut image = vec![if memo { if fpt { 0xf5u8 } else { 0x83u8 } } else { 3u8 }, 0, 0, 0];
                image.extend_from_slice(&rest);
                image.push(26);
                let hex = image.iter().map(|b| format!("{:02x}", b)).collect::<Vec<_>>().join("");
                out.push(Stmt::CallStmt(n, Expr::Call("dbfcreatewin".to_string(), vec![path, Expr::Str(hex)])));
                *i += 1;
                return Ok(());
            }
            // bytes >= 0x80 cannot ride a string literal (it is UTF-8): they go through Chr()
            let mut rest_e: Option<Expr> = None;
            let mut run = String::new();
            let push_e = |acc: &mut Option<Expr>, x: Expr| { *acc = Some(match acc.take() { None => x, Some(p) => Expr::Bin('+', Box::new(p), Box::new(x)) }); };
            for &b in &rest {
                if b < 0x80 { run.push(b as char); } else {
                    if !run.is_empty() { push_e(&mut rest_e, Expr::Str(std::mem::take(&mut run))); }
                    push_e(&mut rest_e, Expr::Call("chr".to_string(), vec![Expr::Int(b.to_string())]));
                }
            }
            if !run.is_empty() { push_e(&mut rest_e, Expr::Str(run)); }
            let rest_x = rest_e.unwrap();
            let h = format!("hbc_dbc_h_{}_{}", n, out.len());
            let path = if let Expr::Str(name) = name {
                // Keep the existing literal lowering, including its target coverage.
                let last_seg = name.rsplit(|c| c == '/' || c == '\\').next().unwrap_or("");
                Expr::Str(if last_seg.contains('.') { name.clone() } else { format!("{}.dbf", name) })
            } else { // the path is determined at run time
                // Borrow a named path, or evaluate a concatenation once into a temporary.
                let leaf = if matches!(name, Expr::Var(_)) {
                    name.clone()
                } else { // store the concatenation in an owned local
                    let path_local = format!("{}_path", h);
                    out.push(Stmt::Local(n, path_local.clone(), name.clone()));
                    Expr::Var(path_local)
                }; // the file-name helper borrows this leaf
                Expr::Call("hb_fnameextsetdef".to_string(), vec![leaf, Expr::Str(".dbf".to_string())])
            }; // finished the file-name lowering
            let chr = |x: Expr| Expr::Call("chr".to_string(), vec![x]);
            let dt = || Expr::Call("date".to_string(), vec![]);
            let head = Expr::Bin('+', Box::new(Expr::Bin('+', Box::new(Expr::Bin('+', Box::new(if memo { chr(Expr::Int((if fpt { "245" } else { "131" }).to_string())) } else { Expr::Str("\u{3}".to_string()) }),
                Box::new(chr(Expr::Bin('-', Box::new(Expr::Call("year".to_string(), vec![dt()])), Box::new(Expr::Int("1900".to_string()))))))),
                Box::new(chr(Expr::Call("month".to_string(), vec![dt()]))))), Box::new(chr(Expr::Call("day".to_string(), vec![dt()]))));
            if memo {
                let bytes = Expr::Bin('+', Box::new(Expr::Bin('+', Box::new(head), Box::new(rest_x))), Box::new(Expr::Str("\u{1a}".to_string())));
                out.push(Stmt::CallStmt(n, Expr::Call("dbfcreatememo".to_string(), vec![path, bytes])));
                *i += 1;
                return Ok(()); // The paired-file runtime owns all writes for this table.
            } // Non-memo creation keeps its existing lowering.
            out.push(Stmt::Local(n, h.clone(), Expr::Call("fcreate".to_string(), vec![path])));
            out.push(Stmt::CallStmt(n, Expr::Call("fwrite".to_string(), vec![Expr::Var(h.clone()), head])));
            out.push(Stmt::CallStmt(n, Expr::Call("fwrite".to_string(), vec![Expr::Var(h.clone()), rest_x])));
            out.push(Stmt::CallStmt(n, Expr::Call("fwrite".to_string(), vec![Expr::Var(h.clone()), Expr::Str("\u{1a}".to_string())])));
            out.push(Stmt::CallStmt(n, Expr::Call("fclose".to_string(), vec![Expr::Var(h)])));
            *i += 1;
        }
        _ => unreachable!("parse_stmt_replace_dbcreate: only replace/alias-field/memvar/dbcreate reach here"),
    }
    Ok(())
}
