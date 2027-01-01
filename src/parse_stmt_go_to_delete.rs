// parse_stmt_go_to_delete, extracted from hbc.rs
// in round 242 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-241: the code moved verbatim,
// modulo a uniform four-space dedent of all 203 lines
// (the match sits inside the parse_stmts while loop,
// so it is one level shallower here); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no odd-quote line),
// so the dedent cannot touch string content. The
// inverse check in move242.py re-indents and compares
// 0 lines different, before writing hbc.rs. Fourth arm
// extraction from parse_stmts, the statement parser:
// the go/goto, skip, request, set index, set order,
// index on, seek, close (bare, alias and databases/
// all), count/sum/locate/continue, select, append
// blank and delete/recall arms (fourteen match arms,
// every one a guarded Ident arm), the first 203 lines
// of the go..memvar cluster right after the round-241
// break/begin/try/field/use cluster; replace, the
// alias->field assignment and memvar stay for later.
// Fourteen replacement arms preserve match order and
// every guard exactly: each arm reproduces its own
// Ident(id) guard verbatim in its own position (the
// request and select guards span three lines, the
// other eleven span two, close-bare spans one) before
// dispatching to this fn -- an or-pattern would apply
// one guard to the whole arm, so it is not used. The
// span carries 13 return statements, all of them
// return Err, no break and 17 standalone continues,
// every one targeting the parse_stmts while loop
// (each arm finishing after advancing i; the index-on
// tag and finishing continues keep their trailing
// comments) and becoming return Ok(()) here, which is
// equivalent because nothing follows the match inside
// that loop, so falling out of the replacement arm
// reaches the next iteration exactly as continue did.
// Those 17 tokens are the only rewritten tokens in
// the span; the inverse check un-rewrites them. The
// Err returns are equivalent because every replacement
// arm propagates this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters lines/i/out/depth plus the
// per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec to
// match the round-239/240/241 dispatcher signature;
// lines and toks are shared borrows, i and out
// mutable). The arms desugar the DBF command surface
// onto runtime calls: GO/GOTO TOP/BOTTOM/<expr> onto
// dbgotop/dbgobottom/dbgoto, SKIP onto dbskip, inert
// REQUEST of an allowlisted RDD/GT name, SET INDEX TO
// onto ordlistclear/ordlistadd, SET ORDER TO onto
// dbsetorder, INDEX ON <field> TO <file> [DESCENDING]
// and the TAG form onto dbfindexon/dbfindextag, SEEK
// [SOFTSEEK] onto dbseek, CLOSE/CLOSE <alias>/CLOSE
// DATABASES|ALL onto dbclosearea (via a synthesized
// alias send for the alias form) and dbcloseall,
// COUNT/SUM/LOCATE/CONTINUE expanded by dbf_scan_expand
// into synthesized statements reparsed here, SELECT
// <n>/<alias>/(<expr>) onto dbselect/dbselectalias/
// dbselectparen, APPEND BLANK onto dbappend and
// DELETE/RECALL [RECORD <n>] onto dbdelete/dbrecall
// (with a dbgoto first for the RECORD form).
// FREE NAMES: types Expr, Stmt, Tok; fns
// dbf_scan_expand, parse_expr_tokens, parse_stmts;
// thread-local DYN_SEND_LINUX (read once, in the
// index-on arm, to pick the field-name casing). All
// resolve via super::. Closures capture only arm
// parameters and locals (the guard closures capture
// toks/n by reference; the request allowlist and
// close/delete word-list closures capture nothing
// beyond their parameters; the index-on rsplit closure
// captures nothing). Five of the six dispatcher
// parameters are used; lines is not (the close-alias
// and count arms reparse synthesized statements, not
// the input lines), so it carries an underscore prefix
// to keep the round-239/240/241 dispatcher signature.
// Every arm returns (the rewritten continues, or an
// Err), so the match is the fn's tail expression with
// no trailing Ok(()) -- it would be unreachable.
// The extracted match closes with a wildcard
// unreachable arm (round-226 precedent): the fourteen
// arms were exhaustive only together with the rest of
// the parse_stmts match, and the fourteen replacement
// arms dispatch exactly those guarded Idents (every
// guard checked in both places, so no other Ident
// reaches here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    dbf_scan_expand, parse_expr_tokens, parse_stmts, Expr,
    Stmt, Tok, DYN_SEND_LINUX,
};

// V0057: parse top-level options in native text transfer commands. Nested
// expressions are never split on clause words; preserve plain DBF APPEND.
fn native_transfer(toks:&[Tok],n:usize,import:bool)->Result<Expr,String>{
    fn clause(t:&Tok)->Option<usize>{
        match t {
            Tok::KwFor=>Some(2), Tok::KwWhile=>Some(3), Tok::KwNext=>Some(4),
            Tok::Ident(w)=>match w.to_ascii_lowercase().as_str(){
                "delimited"|"sdf"=>Some(0),"fields"=>Some(1),"record"=>Some(5),"rest"=>Some(6),_=>None},
            _=>None
        }
    }
    let err=|msg:&str|format!("line {}: {} {}",n,if import{"APPEND FROM"}else{"COPY TO"},msg);
    let mut d=0i32; let mut path=Vec::new();
    let mut parts:[Option<Vec<Tok>>;7]=Default::default();
    let mut active=None;
    // Path must be a literal, identifier, or parenthesized expression. Take
    // its first token before recognizing clause words (bare 'fields' etc.).
    for (i,t) in toks.iter().enumerate(){
        if i>0&&d==0 {
            if let Some(k)=clause(t){
                if parts[k].is_some(){return Err(err("duplicate transfer clause"));}
                parts[k]=Some(if k==0{vec![t.clone()]}else{vec![]}); active=Some(k); continue;
            }
        }
        match t{Tok::LParen|Tok::LBrace|Tok::LBracket=>d+=1,Tok::RParen|Tok::RBrace|Tok::RBracket=>d-=1,_=>{}}
        if d<0{return Err(err("unbalanced transfer expression"));}
        if let Some(k)=active {parts[k].as_mut().unwrap().push(t.clone());}else{path.push(t.clone());}
    }
    if d!=0{return Err(err("unbalanced transfer expression"));}
    let path=match path.as_slice(){
        [Tok::Str(v)]|[Tok::Ident(v)]=>Expr::Str(v.clone()),
        rest if matches!(rest.first(),Some(Tok::LParen))&&matches!(rest.last(),Some(Tok::RParen))=>parse_expr_tokens(rest.to_vec(),n)?,
        _=>return Err(err("requires quoted path, bare stem or parenthesized expression"))
    };
    let Some(fmt)=parts[0].as_ref() else {
        if import&&parts[1..].iter().all(Option::is_none){return Ok(Expr::Call("__hrdbappendfrom".into(),vec![path]));}
        return Err(err("V0057 clauses require DELIMITED or SDF"));
    };
    let [Tok::Ident(format)]=fmt.as_slice() else{return Err(err("DELIMITED/SDF options unsupported"));};
    let sdf=format.eq_ignore_ascii_case("sdf");
    if parts[1..].iter().all(Option::is_none){
        return Ok(Expr::Call(match (import,sdf){(false,false)=>"__hrdbexportcsv",(false,true)=>"__hrdbexportsdf",(true,false)=>"__hrdbimportcsv",(true,true)=>"__hrdbimportsdf"}.into(),vec![path]));
    }
    let mut fields=Vec::new();
    if let Some(xs)=parts[1].as_ref(){
        if xs.is_empty()||xs.len()%2==0{return Err(err("FIELDS expects comma-separated identifiers"));}
        for (i,t) in xs.iter().enumerate(){
            match (i%2,t){
                (0,Tok::Ident(w))=>{let w=w.to_ascii_uppercase();if fields.contains(&w){return Err(err("duplicate FIELDS name"));}fields.push(w);},
                (1,Tok::Comma)=>{},
                _=>return Err(err("FIELDS expects comma-separated identifiers"))
            }
        }
    }
    let predicate=|k:usize|->Result<Expr,String>{
        let Some(x)=parts[k].as_ref() else{return Ok(Expr::Nil);};
        if x.is_empty(){return Err(err("predicate is empty"));}
        let mut block=vec![Tok::LBrace,Tok::Pipe,Tok::Pipe];block.extend_from_slice(x);block.push(Tok::RBrace);
        parse_expr_tokens(block,n)
    };
    if parts[4..].iter().filter(|p|p.is_some()).count()>1{return Err(err("NEXT, RECORD and REST are mutually exclusive"));}
    if parts[5].is_some()&&parts[3].is_some(){return Err(err("RECORD with WHILE is unsupported"));}
    let (scope,count)=if let Some(x)=parts[4].as_ref(){(1,parse_expr_tokens(x.clone(),n)?)}else if let Some(x)=parts[5].as_ref(){(2,parse_expr_tokens(x.clone(),n)?)}else if let Some(x)=parts[6].as_ref(){if !x.is_empty(){return Err(err("REST takes no argument"));}(3,Expr::Int("0".into()))}else{(0,Expr::Int("0".into()))};
    Ok(Expr::Call(if import{"__hrdbimporttextscope"}else{"__hrdbexporttextscope"}.into(),vec![path,Expr::Str(fields.join(",")),predicate(2)?,predicate(3)?,Expr::Int(scope.to_string()),count,Expr::Int((sdf as u8).to_string())]))
}

// Serialize the explicitly bounded fixed-width expression for the native index codec.
// Runtime validates field types, function arity, and final key width.
fn native_index_key(toks:&[Tok],n:usize)->Result<String,String>{
    let mut key=String::new();
    let mut word=false;
    for t in toks {
        let next_word=matches!(t,Tok::Ident(_)|Tok::Int(_));
        if word&&next_word{return Err(format!("line {}: adjacent index key operands",n));}
        word=next_word;
        let part=match t {
            Tok::Ident(w)=>w.to_ascii_uppercase(), Tok::Int(w)=>w.clone(),
            Tok::Plus=>"+".into(), Tok::LParen=>"(".into(), Tok::RParen=>")".into(),
            Tok::Comma=>",".into(),
            _=>return Err(format!("line {}: unsupported native index key token",n)),
        };
        key.push_str(&part);
    }
    if key.is_empty()||key.len()>200{return Err(format!("line {}: invalid native index key length",n));}
    Ok(key)
}

// Shared grammar for native INDEX ON TAG and TO clauses.
fn native_index_options(toks:&[Tok],n:usize,mut k:usize)->Result<(bool,bool,String),String>{
    let (mut desc,mut unique,mut filter)=(false,false,String::new());
    while k<toks.len() {
        match &toks[k] {
            Tok::Ident(w) if w.eq_ignore_ascii_case("descending") && !desc => {desc=true;k+=1;}
            Tok::Ident(w) if w.eq_ignore_ascii_case("unique") && !unique => {unique=true;k+=1;}
            Tok::KwFor if filter.is_empty() => {
                k+=1;
                let (mut depth,mut operand)=(0usize,true);
                while k<toks.len() {
                    if depth==0&&!operand&&matches!(&toks[k],Tok::Ident(w) if w.eq_ignore_ascii_case("descending")||w.eq_ignore_ascii_case("unique")) {break;}
                    let piece=match &toks[k] {
                        Tok::Ident(w) => w.to_ascii_uppercase(),
                        Tok::LogT => ".T.".into(), Tok::LogF => ".F.".into(),
                        Tok::LogAnd => ".AND.".into(), Tok::LogOr => ".OR.".into(),
                        Tok::LogNot => ".NOT.".into(),
                        Tok::Int(v)|Tok::Float(v,_)=>v.clone(),
                        Tok::Eq=>"=".into(),Tok::EqEq=>"==".into(),Tok::Ne=>"<>".into(),
                        Tok::Lt=>"<".into(),Tok::Le=>"<=".into(),Tok::Gt=>">".into(),Tok::Ge=>">=".into(),
                        Tok::Minus=>"-".into(),Tok::Plus=>"+".into(),
                        Tok::Str(v) if v.bytes().all(|b|(32..=126).contains(&b))&&!v.contains('"')=>format!("\"{}\"",v),
                        Tok::LParen => "(".into(), Tok::RParen => ")".into(),
                        _ => return Err(format!("line {}: unsupported INDEX FOR token",n)),
                    };
                    match &toks[k] {
                        Tok::LParen => {depth+=1;operand=true;}
                        Tok::RParen => {if depth==0{return Err(format!("line {}: unmatched INDEX FOR parenthesis",n));}depth-=1;operand=false;}
                        Tok::LogAnd|Tok::LogOr|Tok::LogNot|Tok::Eq|Tok::EqEq|Tok::Ne|Tok::Lt|Tok::Le|Tok::Gt|Tok::Ge|Tok::Minus|Tok::Plus => operand=true,
                        _=>operand=false,
                    }
                    if !filter.is_empty(){filter.push(' ');}
                    filter.push_str(&piece);k+=1;
                }
                if filter.is_empty()||filter.len()>200||depth!=0||operand{return Err(format!("line {}: INDEX FOR requires a bounded boolean expression",n));}
            }
            _ => return Err(format!("line {}: unsupported or repeated INDEX clause",n)),
        }
    }
    Ok((desc,unique,filter))
}

// B12C: split command operands at top-level commas only. Nested function,
// array and parenthesized expressions are parsed by the normal expression parser.
fn dbf_command_operands(toks: &[Tok], n: usize) -> Result<Vec<&[Tok]>, String> {
    let mut stack = Vec::new();
    let mut operands = Vec::new();
    let mut start = 0;
    for (i, tok) in toks.iter().enumerate() {
        match tok {
            Tok::LParen => stack.push(Tok::RParen),
            Tok::LBracket => stack.push(Tok::RBracket),
            Tok::LBrace => stack.push(Tok::RBrace),
            Tok::RParen | Tok::RBracket | Tok::RBrace => {
                if stack.pop().as_ref() != Some(tok) {
                    return Err(format!("line {}: mismatched DBF command delimiter", n));
                }
            }
            Tok::Comma if stack.is_empty() => {
                operands.push(&toks[start..i]);
                start = i + 1;
            }
            _ => {}
        }
    }
    if !stack.is_empty() {
        return Err(format!("line {}: unclosed DBF command delimiter", n));
    }
    operands.push(&toks[start..]);
    Ok(operands)
}

// Harbour's command-name operand: a single bare name denotes text;
// a parenthesized operand is evaluated at runtime.
fn dbf_command_name(toks: &[Tok], n: usize) -> Result<Expr, String> {
    match toks {
        [Tok::Ident(s)] | [Tok::Str(s)] => Ok(Expr::Str(s.clone())),
        [Tok::LParen, inner @ .., Tok::RParen] if !inner.is_empty() =>
            parse_expr_tokens(toks.to_vec(), n),
        _ => Err(format!("line {}: expected literal name or parenthesized string expression", n)),
    }
}

fn dbf_scope_command(kind: &str, toks: &[Tok], n: usize) -> Result<Vec<Stmt>, String> {
    let bound = |t: &[Tok]| if t.is_empty() { Ok(Expr::Nil) } else { parse_expr_tokens(t.to_vec(), n) };
    let edge = |side: &str, e: Expr| Stmt::CallStmt(n,
        Expr::Call("ordscope".into(), vec![Expr::Int(side.into()), e]));
    let operands = dbf_command_operands(toks, n)?;
    match (kind, operands.as_slice()) {
        ("scopetop", [x]) => Ok(vec![edge("0", bound(x)?)]),
        ("scopebottom", [x]) => Ok(vec![edge("1", bound(x)?)]),
        ("scope", [x]) => {
            // std.ch expands a single expression into two evaluations.
            // Parse each separately, just as the equivalent two statements.
            Ok(vec![edge("0", bound(x)?), edge("1", bound(x)?)])
        }
        ("scope", [x, y]) if !y.is_empty() => {
            if x.is_empty() { Ok(vec![edge("1", bound(y)?)]) }
            else { Ok(vec![edge("0", bound(x)?), edge("1", bound(y)?)]) }
        }
        _ => Err(format!("line {}: invalid SET SCOPE bounds", n)),
    }
}

pub(crate) fn parse_stmt_go_to_delete(_lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && matches!(toks.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("filter")) => {
            let call=if toks.len()==3 {Expr::Call("dbclearfilter".into(),vec![])}else{
                let mut pred=vec![Tok::KwFor];pred.extend_from_slice(&toks[3..]);
                let (desc,unique,text)=native_index_options(&pred,n,0)?;
                if desc||unique{return Err(format!("line {}: invalid SET FILTER option",n));}
                Expr::Call("dbsetfilter".into(),vec![Expr::Str(text)])
            };
            out.push(Stmt::CallStmt(n,call));*i+=1;return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && matches!(toks.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("relation")) => {
            let call=match &toks[3..] {
                []=>Expr::Call("dbclearrelation".into(),vec![]),
                [Tok::Ident(field),Tok::Ident(into),Tok::Ident(alias)] if into.eq_ignore_ascii_case("into") =>
                    Expr::Call("dbsetrelation".into(),vec![Expr::Str(alias.to_ascii_uppercase()),Expr::Str(field.to_ascii_uppercase())]),
                [Tok::Ident(field),Tok::Ident(into),Tok::Ident(alias),Tok::Ident(additive)] if into.eq_ignore_ascii_case("into") && additive.eq_ignore_ascii_case("additive") =>
                    Expr::Call("dbaddrelation".into(),vec![Expr::Str(alias.to_ascii_uppercase()),Expr::Str(field.to_ascii_uppercase())]),
                _=>return Err(format!("line {}: SET RELATION TO requires a direct field INTO alias [ADDITIVE]",n)),
            };
            out.push(Stmt::CallStmt(n,call));*i+=1;return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("go") || id.eq_ignore_ascii_case("goto"))
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus) | Some(Tok::KwTo)) => {
            // GO / GOTO command (D4), desugared onto dbGoTop/dbGoBottom/dbGoto.
            // Measured on the pinned oracle (probes d4_go_forms, d4_go_empty,
            // d4_go_var_names, negative/go_to, negative/goto_to_top): the forms
            // are GO|GOTO TOP, GO|GOTO BOTTOM and GO|GOTO <expr>; a TO word is a
            // Harbour syntax error (E0030); TOP/BOTTOM as the only operand
            // wins over a variable of that name only for the keyword spelling.
            if matches!(toks.get(1), Some(Tok::KwTo)) {
                return Err(format!("line {}: GO/GOTO TO is a syntax error in Harbour (E0030; oracle probes go_to, goto_to_top); write GO <n>, GO TOP or GO BOTTOM", n));
            }
            if toks.len() == 2 {
                if let Some(Tok::Ident(w)) = toks.get(1) {
                    if w.eq_ignore_ascii_case("top") || w.eq_ignore_ascii_case("bottom") {
                        let f = if w.eq_ignore_ascii_case("top") { "dbgotop" } else { "dbgobottom" };
                        out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
                        *i += 1;
                        return Ok(());
                    }
                }
            }
            if matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("record")) {
                return Err(format!("line {}: GO RECORD is outside this increment (use GO <n>)", n));
            }
            let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbgoto".to_string(), vec![e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("skip")
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus))) => {
            // SKIP command (D4): SKIP [<expr>] over dbSkip. ALIAS/IN forms are not covered.
            if toks.len() == 1 {
                out.push(Stmt::CallStmt(n, Expr::Call("dbskip".to_string(), vec![])));
                *i += 1;
                return Ok(());
            }
            if toks.iter().skip(1).any(|t| matches!(t, Tok::Ident(w) if w.eq_ignore_ascii_case("alias") || w.eq_ignore_ascii_case("in"))) || toks.iter().skip(1).any(|t| matches!(t, Tok::KwIn)) {
                return Err(format!("line {}: SKIP ... ALIAS/IN is outside this increment (single work area)", n));
            }
            let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbskip".to_string(), vec![e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("request") && toks.len() >= 2
            && toks[1..].iter().enumerate().all(|(k, t)| if k % 2 == 0 { matches!(t, Tok::Ident(w) if ["dbf","dbfntx","dbfcdx","dbffpt","hb_gt_std","hb_gt_std_default"].iter().any(|a| w.eq_ignore_ascii_case(a))) } else { *t == Tok::Comma })
            && toks.len() % 2 == 0 => {
            // REQUEST of an incorporated RDD/GT name inside a body is inert (oracle probe r5), same allowlist as at file level.
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if ["scope","scopetop","scopebottom"].iter().any(|k|w.eq_ignore_ascii_case(k))) => {
            let Tok::Ident(kind) = &toks[1] else { unreachable!() };
            out.extend(dbf_scope_command(&kind.to_ascii_lowercase(), &toks[3..], n)?);
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("index")) => {
            // B12C: the whole list is checked before emitting calls. Without
            // ADDITIVE, closing the current bags also clears their scopes.
            let mut rest = &toks[3..];
            let additive = matches!(rest.last(), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("additive"));
            if additive { rest = &rest[..rest.len()-1]; }
            let mut names = Vec::new();
            if !rest.is_empty() {
                for operand in dbf_command_operands(rest, n)? {
                    names.push(dbf_command_name(operand, n)?);
                }
            } else if additive {
                return Err(format!("line {}: SET INDEX ADDITIVE requires an index name", n));
            }
            if !additive {
                out.push(Stmt::CallStmt(n, Expr::Call("ordlistclear".into(), vec![])));
            }
            for name in names {
                out.push(Stmt::CallStmt(n, Expr::Call("ordlistadd".into(), vec![name])));
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("order")) => {
            // Preserve numeric expressions. TAG uses the existing order-name
            // selector, and omitted operand restores natural order.
            let call = match &toks[3..] {
                [] => Expr::Call("dbsetorder".into(), vec![Expr::Int("0".into())]),
                [Tok::Ident(w), rest @ ..] if w.eq_ignore_ascii_case("tag") =>
                    Expr::Call("ordsetfocus".into(), vec![dbf_command_name(rest, n)?]),
                [Tok::Str(s)] => Expr::Call("ordsetfocus".into(), vec![Expr::Str(s.clone())]),
                rest => Expr::Call("dbsetorder".into(), vec![parse_expr_tokens(rest.to_vec(), n)?]),
            };
            out.push(Stmt::CallStmt(n, call));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("index")
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("on")) => {
            // INDEX ON <field> TO <file> [DESCENDING] (TYPES-10), desugared onto dbfindexon.
            // Measured on the pinned oracle (probes t10 c1/c2/e1/o1/o2/st2/k5/mp1): the
            // file is created or silently overwritten (open or not), any open order is
            // closed, the new order becomes the active one and the pointer moves to its
            // top. Computed keys are validated by the shared fixed-width codec.
            // Locate TAG only at expression depth zero, after a complete operand.
            let mut depth=0usize;
            let mut tag_pos=None;
            for (pos,tok) in toks.iter().enumerate().skip(2) {
                if depth==0 {
                    if matches!(tok,Tok::KwTo){break;}
                    if pos>=3 && matches!(tok,Tok::Ident(w) if w.eq_ignore_ascii_case("tag"))
                        && matches!(&toks[pos-1],Tok::Ident(_)|Tok::RParen) {
                        tag_pos=Some(pos);break;
                    }
                }
                match tok {Tok::LParen=>depth+=1,Tok::RParen=>depth=depth.saturating_sub(1),_=>{}}
            }
            if let Some(t)=tag_pos {
                let key=native_index_key(&toks[2..t],n)?;
                let tag = match toks.get(t+1) {
                    Some(Tok::Ident(w)) => w.to_ascii_uppercase(),
                    _ => return Err(format!("line {}: INDEX ON TAG requires a tag name",n)),
                };
                let (desc,unique,filter)=native_index_options(toks,n,t+2)?;
                let call=if unique||!filter.is_empty(){
                    Expr::Call("dbfindextagopts".into(),vec![Expr::Str(key),Expr::Str(tag),Expr::Str(format!("{}{}",(desc as u8)+2*(unique as u8),filter))])
                }else{Expr::Call("dbfindextag".into(),vec![Expr::Str(key),Expr::Str(tag),Expr::Log(desc)])};
                out.push(Stmt::CallStmt(n,call));*i+=1;return Ok(());
            }
            let to = match toks.iter().position(|t| matches!(t, Tok::KwTo)) {
                Some(p) => p,
                None => return Err(format!("line {}: INDEX ON expects TO <file>", n)),
            }; // TO separates the key from the target file
            let field=match &toks[2..to] {
                [Tok::Ident(f)]=>f.clone(),
                other=>native_index_key(other,n)?,
            };
            let file = match toks.get(to + 1) {
                Some(Tok::Ident(f)) | Some(Tok::Str(f)) => f.clone(),
                _ => return Err(format!("line {}: INDEX ON TO takes one index file name (identifier or string)", n)),
            }; // the target file follows the TO word
            let (desc,unique,filter)=native_index_options(toks,n,to+2)?;
            let base = file.rsplit(|c| c == '/' || c == '\\').next().unwrap_or("");
            let path = if base.contains('.') { file.clone() } else { format!("{}.ntx", file) };
            let key=if DYN_SEND_LINUX.with(|native| native.get()) {field}else{field.to_ascii_uppercase()};
            let call=if unique||!filter.is_empty(){
                Expr::Call("dbfindexonopts".into(),vec![Expr::Str(key),Expr::Str(path),Expr::Str(format!("{}{}",(desc as u8)+2*(unique as u8),filter))])
            }else{Expr::Call("dbfindexon".into(),vec![Expr::Str(key),Expr::Str(path),Expr::Log(desc)])};
            out.push(Stmt::CallStmt(n,call));
            *i += 1;
            return Ok(()); // the desugared call replaces the command line
        } // end of the INDEX ON command arm
        Tok::Ident(id) if id.eq_ignore_ascii_case("seek") && toks.len() >= 2
            && !matches!(toks.get(1), Some(Tok::Assign) | Some(Tok::LParen) | Some(Tok::Colon) | Some(Tok::Eq)) => {
            // SEEK <expr> [SOFTSEEK] -> dbSeek(expr[, .T.]); LAST stays rejected.
            let (body, soft) = match toks.last() { Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("softseek") && toks.len() >= 3 => (&toks[1..toks.len() - 1], true), _ => (&toks[1..], false) };
            if matches!(body.last(), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("last")) { return Err(format!("line {}: SEEK ... LAST is outside this increment", n)); }
            let e = parse_expr_tokens(body.to_vec(), n)?;
            let mut args = vec![e];
            if soft { args.push(Expr::Log(true)); }
            out.push(Stmt::CallStmt(n, Expr::Call("dbseek".to_string(), args)));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 1 => {
            // CLOSE: close the selected area (oracle probes q_close, w_fn1/w_fn3: same as dbCloseArea()).
            out.push(Stmt::CallStmt(n, Expr::Call("dbclosearea".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if !["databases","all","index","alternate","format","procedure","indexes","sdf","delimited"].iter().any(|k| w.eq_ignore_ascii_case(k))) => {
            // CLOSE <alias>: alias->(dbCloseArea()); an unknown alias raises BASE/1002 like the oracle (probe closeunused).
            let synth = vec![(n, vec![toks[1].clone(), Tok::Minus, Tok::Gt, Tok::LParen, Tok::Ident("dbclosearea".to_string()), Tok::LParen, Tok::RParen, Tok::RParen])];
            let mut j = 0usize;
            parse_stmts(&synth, &mut j, out, depth.max(1))?;
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("databases") || w.eq_ignore_ascii_case("all")) => {
            // CLOSE DATABASES / CLOSE ALL (D6a): close every area, then area 1 is selected (probe d6_select_basic).
            out.push(Stmt::CallStmt(n, Expr::Call("dbcloseall".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("count") || id.eq_ignore_ascii_case("sum") || id.eq_ignore_ascii_case("locate") || id.eq_ignore_ascii_case("continue"))
            && (if id.eq_ignore_ascii_case("continue") { toks.len() == 1 } else { matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::KwTo) | Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext)) }) => {
            // COUNT / SUM / LOCATE / CONTINUE (D7): expanded into DO WHILE loops over SKIP (oracle probes d7_count, d7_sum, d7_locate).
            let synth = dbf_scan_expand(&id[..], toks, n, depth)?;
            let mut j = 0usize;
            parse_stmts(&synth, &mut j, out, depth.max(1))?;
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("select") && toks.len() >= 2
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::LParen))
            && (!matches!(toks.get(1), Some(Tok::LParen)) || parse_expr_tokens(toks[1..].to_vec(), n).is_ok()) => {
            // SELECT command (D6a): SELECT <n>, SELECT <alias> (an identifier is always an alias name), SELECT (<expr>).
            // `select(` stays a call. Measured: probes d6_select_basic, d6_select_reuse.
            if matches!(toks.get(1), Some(Tok::LParen)) {
                let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
                // Marker: the post-parse pass makes it the command, or a plain call when the program defines its own `select`.
                out.push(Stmt::CallStmt(n, Expr::Call("dbselectparen".to_string(), vec![e])));
            } else if toks.len() != 2 {
                return Err(format!("line {}: SELECT expects one area number, alias name or parenthesized expression", n));
            } else if let Some(Tok::Int(v)) = toks.get(1) {
                let e = parse_expr_tokens(vec![Tok::Int(v.clone())], n)?;
                out.push(Stmt::CallStmt(n, Expr::Call("dbselect".to_string(), vec![e])));
            } else if let Some(Tok::Ident(a)) = toks.get(1) {
                out.push(Stmt::CallStmt(n, Expr::Call("dbselectalias".to_string(), vec![Expr::Str(a.to_ascii_uppercase())])));
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if ["pack","zap","reindex","commit"].iter().any(|w| id.eq_ignore_ascii_case(w)) && toks.len() == 1 => {
            let call=match id.to_ascii_lowercase().as_str() {"pack"=>"__dbpack","zap"=>"__dbzap","reindex"=>"ordlistrebuild",_=>"dbcommitall"};
            out.push(Stmt::CallStmt(n, Expr::Call(call.into(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("sort") || id.eq_ignore_ascii_case("total")) && matches!(toks.get(1),Some(Tok::KwTo)) => {
            // V0059: literal field keys; sort accepts /A, /D and /C.
            // TOTAL uses one literal field key and explicit numeric FIELDS.
            let total=id.eq_ignore_ascii_case("total");
            let invalid=||format!("line {}: expected SORT TO <path> ON <field>[/A|/D][/C][,...] or TOTAL TO <path> ON <field> FIELDS <numeric-field>[,...]; extra clauses unsupported",n);
            let on=toks.iter().enumerate().skip(2).scan(0isize,|d,(j,t)| {
                let at=*d==0 && matches!(t,Tok::Ident(w) if w.eq_ignore_ascii_case("on"));
                if matches!(t,Tok::LParen){*d+=1;}else if matches!(t,Tok::RParen){*d-=1;}
                Some((j,at))
            }).find_map(|(j,at)|at.then_some(j)).ok_or_else(invalid)?;
            let path=match &toks[2..on] {
                [Tok::Str(v)] | [Tok::Ident(v)]=>Expr::Str(v.clone()),
                rest if matches!(rest.first(),Some(Tok::LParen))&&matches!(rest.last(),Some(Tok::RParen))=>parse_expr_tokens(rest.to_vec(),n)?,
                _=>return Err(invalid()),
            };
            let ident=|t:&Tok|match t {Tok::Ident(w) if w.len()<=10 && !w.is_empty()=>Some(w.to_ascii_uppercase()),_=>None};
            let mut p=on+1;
            let mut spec=ident(toks.get(p).ok_or_else(invalid)?).ok_or_else(invalid)?;p+=1;
            if total {
                if !matches!(toks.get(p),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("fields")){return Err(invalid());}
                p+=1;spec.push('|');
                loop {
                    spec.push_str(&ident(toks.get(p).ok_or_else(invalid)?).ok_or_else(invalid)?);p+=1;
                    if p==toks.len(){break;}
                    if !matches!(toks.get(p),Some(Tok::Comma)){return Err(invalid());}
                    spec.push(',');p+=1;
                }
            }else{
                loop {
                    let mut dir=false;let mut fold=false;
                    while matches!(toks.get(p),Some(Tok::Slash)){
                        p+=1;let modifier=ident(toks.get(p).ok_or_else(invalid)?).ok_or_else(invalid)?;
                        match modifier.as_str(){"A"|"D" if !dir=>dir=true,"C" if !fold=>fold=true,_=>return Err(invalid())}
                        spec.push('/');spec.push_str(&modifier);p+=1;
                    }
                    if p==toks.len(){break;}
                    if !matches!(toks.get(p),Some(Tok::Comma)){return Err(invalid());}
                    spec.push(',');p+=1;
                    spec.push_str(&ident(toks.get(p).ok_or_else(invalid)?).ok_or_else(invalid)?);p+=1;
                }
            }
            out.push(Stmt::CallStmt(n,Expr::Call(if total{"__hrdbtotalto"}else{"__hrdbsortto"}.into(),vec![path,Expr::Str(spec)])));
            *i+=1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("copy") && matches!(toks.get(1),Some(Tok::KwTo)) => {
            out.push(Stmt::CallStmt(n,native_transfer(&toks[2..],n,false)?));
            *i+=1; return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("append")
            && matches!(toks.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("from")) => {
            out.push(Stmt::CallStmt(n,native_transfer(&toks[2..],n,true)?));
            *i+=1; return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("append")
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("blank")) && toks.len() == 2 => {
            // APPEND BLANK (D5) over dbAppend (measured: probes d5_append_blank, d5_append_empty).
            out.push(Stmt::CallStmt(n, Expr::Call("dbappend".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("delete")
            && matches!(toks.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("tag")) => {
            let literal=|t:&Tok| match t {Tok::Ident(w)|Tok::Str(w)=>Some(Expr::Str(w.clone())),_=>None};
            let tag=toks.get(2).and_then(literal).ok_or_else(||format!("line {}: DELETE TAG expects literal tag",n))?;
            let mut args=vec![tag];
            if toks.len()==5&&(matches!(&toks[3],Tok::KwIn)||matches!(&toks[3],Tok::Ident(w) if w.eq_ignore_ascii_case("in"))){
                args.push(literal(&toks[4]).ok_or_else(||format!("line {}: DELETE TAG IN expects literal bag",n))?);
            }else if toks.len()!=3{return Err(format!("line {}: DELETE TAG <tag> [IN <bag>]",n));}
            out.push(Stmt::CallStmt(n,Expr::Call("orddestroy".into(),args)));
            *i+=1;
            return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("delete") || id.eq_ignore_ascii_case("recall"))
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(w)) if ["record","next","all","rest"].iter().any(|k| w.eq_ignore_ascii_case(k))) || matches!(toks.get(1), Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext))) => {
            // DELETE / RECALL (D5): the current record, or RECORD <n> (the oracle moves to
            // that record first, probe d5_delete_scopes), over dbDelete / dbRecall.
            let f = if id.eq_ignore_ascii_case("delete") { "dbdelete" } else { "dbrecall" };
            if toks.len() == 1 {
                out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
            } else if matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("record")) && toks.len() > 2 {
                let e = parse_expr_tokens(toks[2..].to_vec(), n)?;
                out.push(Stmt::CallStmt(n, Expr::Call("dbgoto".to_string(), vec![e])));
                out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
            } else {
                return Err(format!("line {}: {} with a NEXT/ALL/REST/FOR/WHILE scope is outside this increment (current record or RECORD <n> only)", n, id.to_ascii_uppercase()));
            }
            *i += 1;
            return Ok(());
        }
        _ => unreachable!("parse_stmt_go_to_delete: only go/skip/request/set/index/seek/close/count/select/append/delete reach here"),
    }
}

#[cfg(test)]
mod b12c_commands_tests {
    use super::*;

    fn parse(line: &str) -> Result<Vec<Stmt>, String> {
        let lines = vec![(17, crate::tokenizer::tokenize(line, 17)?)];
        let mut out = Vec::new();
        let mut i = 0;
        parse_stmts(&lines, &mut i, &mut out, 0)?;
        assert_eq!(i, 1);
        Ok(out)
    }

    fn calls(stmts: &[Stmt]) -> Vec<(&str, &[Expr])> {
        stmts.iter().map(|st| match st {
            Stmt::CallStmt(17, Expr::Call(id, args)) => (id.as_str(), args.as_slice()),
            _ => panic!("expected DBF call at original source line"),
        }).collect()
    }

    #[test]
    fn b12c_commands_scope() {
        let s = parse("SET SCOPE TO SubStr(\"AB\", 1, 1), \"C\"").unwrap();
        let c = calls(&s);
        assert!(matches!(c.as_slice(), [
            ("ordscope", [Expr::Int(a), Expr::Call(_, args)]),
            ("ordscope", [Expr::Int(b), Expr::Str(v)])
        ] if a=="0" && b=="1" && args.len()==3 && v=="C"));

        let s = parse("SET SCOPE TO").unwrap();
        let c = calls(&s);
        assert!(matches!(c.as_slice(), [
            ("ordscope", [Expr::Int(a), Expr::Nil]),
            ("ordscope", [Expr::Int(b), Expr::Nil])
        ] if a=="0" && b=="1"));

        let s = parse("SET SCOPE TO , \"B\"").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordscope", [Expr::Int(a), Expr::Str(v)])] if a=="1" && v=="B"));
        let s = parse("SET SCOPE TO \"A\"").unwrap();
        assert!(matches!(calls(&s).as_slice(),[
            ("ordscope", [Expr::Int(a), Expr::Str(x)]),
            ("ordscope", [Expr::Int(b), Expr::Str(y)])
        ] if a=="0" && b=="1" && x=="A" && y=="A"));
        let s = parse("SET SCOPETOP TO").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordscope", [Expr::Int(a), Expr::Nil])] if a=="0"));
        let s = parse("SET SCOPEBOTTOM TO 3").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordscope", [Expr::Int(a), Expr::Int(x)])] if a=="1" && x=="3"));
    }

    #[test]
    fn b12c_commands_index_and_order() {
        let s = parse("SET INDEX TO main, (cPath)").unwrap();
        assert!(matches!(calls(&s).as_slice(),[
            ("ordlistclear", []),
            ("ordlistadd", [Expr::Str(a)]),
            ("ordlistadd", [Expr::Var(b)])
        ] if a=="main" && b=="cpath"));
        let s = parse("SET INDEX TO \"second.ntx\" ADDITIVE").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordlistadd", [Expr::Str(a)])] if a=="second.ntx"));
        let s = parse("SET INDEX TO").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordlistclear", [])]));
        let s = parse("SET ORDER TO TAG (cTag)").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordsetfocus", [Expr::Var(a)])] if a=="ctag"));
        let s = parse("SET ORDER TO TAG MAIN").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("ordsetfocus", [Expr::Str(a)])] if a.eq_ignore_ascii_case("MAIN")));
        let s = parse("SET ORDER TO").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("dbsetorder", [Expr::Int(a)])] if a=="0"));
        let s = parse("SET ORDER TO 2").unwrap();
        assert!(matches!(calls(&s).as_slice(),[("dbsetorder", [Expr::Int(a)])] if a=="2"));
    }

    #[test]
    fn b12c_commands_rejections() {
        for line in [
            "SET SCOPE TO 1,", "SET SCOPE TO ,", "SET SCOPE TO 1,2,3",
            "SET SCOPETOP TO 1,2", "SET SCOPEBOTTOM TO (1,2",
            "SET INDEX TO ,main", "SET INDEX TO main,", "SET INDEX TO ADDITIVE",
            "SET ORDER TO TAG", "SET ORDER TO TAG MAIN IN main"
        ] {
            assert!(parse(line).is_err(), "accepted {line}");
        }
    }
}
