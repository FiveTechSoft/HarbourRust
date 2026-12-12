// Lexer: tokenize, extracted from hbc.rs in round 20 (2026-12-08).
// Seventh split of src/hbc.rs, same method as rounds 14-19 (float_lit,
// num_fold, block_ret, visit, tok_shape): moved verbatim, comments
// included, as pub(crate). Free variables are only Tok (defined in
// hbc.rs) and the pp escape-literal helpers (pp::escape_literal_end,
// pp::decode_escape_literal); no Ty, no Expr, no compiler-global state.
// The recursive SET-path call moves with it. Callers use the qualified
// path tokenizer::... (repo convention).
// Round 21 (2026-12-08) moved the Tok enum here from hbc.rs, as
// pub(crate), with a crate-root re-export (pub(crate) use tokenizer::Tok;
// in hbc.rs) so the ~1,640 uses across 8 files (hbc.rs, atsay.rs,
// class_var.rs, macro_m1.rs, prelude.rs, setcolor.rs, tok_shape.rs and
// this file) keep their existing `use crate::Tok` / `use super::Tok`
// imports untouched. This closes the tokenizer cluster.
#[derive(Clone, PartialEq, Debug)]
pub(crate) enum Tok {
    Ident(String),
    Int(String),
    Date(String), // validated 0dYYYYMMDD source literal
    Str(String), // already unescaped content
    IncTok, DecTok, Plus, Minus, Star, Slash, Pct, Dollar, Caret,
    LParen, RParen, Comma,
    LBrace, RBrace, LBracket, RBracket, Pipe,
    Assign,   // :=
    Float(String, u8), // float literal: normalized text, written decimals
    Question, // ?
    QuestionQ, // ?? (QOut without the leading newline)
    At,       // @ by-reference call argument (hk216 family)
    Eq,       // =
    FatArrow, // =>
    Macro,    // & (macro operator); M1 admits closed literal rvalues
    Ne,       // <> or !=
    Lt, Le, Gt, Ge,
    KwFunction, KwLocal, KwReturn, KwNil, KwIf, KwElseif, KwElse, KwEndif, KwWhile, KwEnddo, KwExit, KwLoop,
    KwPrivate, KwPublic,
    KwFor, KwTo, KwStep, KwNext, KwEach, KwIn, KwSwitch, KwEndswitch,
    Ellipsis, // own black-box variadic-header increment
    EqEq,       // == (measured: integers hk124, DArr identity hk126; object identity cl7/cl19 class-gated)
    Colon,      // : (message send, o:name)
    ColonColon, // :: (self member, inside a method)
    KwCreate, KwClass, KwEndclass, KwMethod, KwData, KwInherit, KwConstructor, KwInit, KwSelfTok,
    LogT, LogF, LogAnd, LogOr, LogNot, // dotted logical words (hk197-hk200)
}
use super::pp;
use super::DYN_SEND_LINUX;

pub(crate) fn tokenize(line: &str, n: usize) -> Result<Vec<Tok>, String> {
    tokenize_impl(line, n, true)
}

pub(crate) fn tokenize_macro_text(line: &str, n: usize) -> Result<Vec<Tok>, String> {
    tokenize_impl(line, n, false)
}

fn tokenize_impl(line: &str, n: usize, octal: bool) -> Result<Vec<Tok>, String> {
    // SET command <(path)> syntax keeps bare paths as text, including
    // separators that are operators in ordinary expressions.
    let text=line.trim();let mut words=text.splitn(2,char::is_whitespace);
    if words.next().map(|x|x.eq_ignore_ascii_case("set")).unwrap_or(false) {
        let rem=words.next().unwrap_or("").trim_start();let mut w=rem.splitn(2,char::is_whitespace);
        let kind=w.next().unwrap_or("");
        if kind.eq_ignore_ascii_case("default")||kind.eq_ignore_ascii_case("path") {
            let rem=w.next().unwrap_or("").trim_start();let mut w=rem.splitn(2,char::is_whitespace);
            if !w.next().map(|x|x.eq_ignore_ascii_case("to")).unwrap_or(false) {return Err(format!("line {}: SET DEFAULT/PATH require TO",n));}
            let value=w.next().unwrap_or("").trim();
            let mut toks=vec![Tok::Ident("set".into()),Tok::Ident(kind.into()),Tok::KwTo];
            if value.starts_with('(')||value.starts_with('\"')||value.starts_with('\'')||value.starts_with('[')||value.starts_with("e\"")||value.starts_with("E\"") {
                toks.extend(tokenize_impl(value,n,octal)?);
            } else if value.starts_with('&') {return Err(format!("line {}: macro SET paths are outside this increment; use a parenthesized string expression",n));}
            else if !value.is_empty(){toks.push(Tok::Str(value.into()));}
            return Ok(toks);
        }
    }

    let mut toks = Vec::new();
    let mut index_field_spelling = None;
    let mut it = line.char_indices().peekable();
    while let Some(&(i, c)) = it.peek() {
        if let Some(end)=pp::escape_literal_end(line,i) {
            let decode = if octal { pp::decode_lexed_escape_literal } else { pp::decode_escape_literal };
            let value=decode(&line[i..end]).map_err(|e|format!("line {}: {}",n,e))?;
            while it.peek().map(|(at,_)|*at<end).unwrap_or(false){it.next();}
            toks.push(Tok::Str(value));continue;
        }
        match c {
            ' ' | '\t' => { it.next(); }
            '/' => {
                let mut look = it.clone();
                look.next();
                if look.peek().map(|&(_, c2)| c2) == Some('/') { break; } // comment
                toks.push(Tok::Slash);
                it.next();
            }
            '+' => { it.next(); if it.peek().map(|&(_,c)|c) == Some('+') { it.next(); toks.push(Tok::IncTok); } else { toks.push(Tok::Plus); } }
            '-' => { it.next(); if it.peek().map(|&(_,c)|c) == Some('-') { it.next(); toks.push(Tok::DecTok); } else { toks.push(Tok::Minus); } }
            '*' => {
                // Harbour `**` is the same power operator as `^` (hk356).
                it.next();
                if it.peek().map(|&(_, c2)| c2) == Some('*') { toks.push(Tok::Caret); it.next(); } else { toks.push(Tok::Star); }
            }
            '%' => { toks.push(Tok::Pct); it.next(); }
            '^' => { toks.push(Tok::Caret); it.next(); }
            '$' => { toks.push(Tok::Dollar); it.next(); }
            // Keep the token distinct: literal macros are parsed in a
            // closed scope; dynamic forms retain a named capacity limit.
            // hrmacro runtime sources are not wired into this M1 path.
            '&' => {
                // MACRO-N3I: `&name.` (the dot ends the macro name) and
                // `prefix&name` (text substitution, same as &("prefix"+name)).
                let isid=|c:u8|c.is_ascii_alphanumeric()||c==b'_';
                let bytes=line.as_bytes();
                let mut e=i+1;
                if e<bytes.len() && (bytes[e].is_ascii_alphabetic()||bytes[e]==b'_') { while e<bytes.len() && isid(bytes[e]) { e+=1; } } else { e=i+1; }
                let has_name=e>i+1;
                let name=if has_name {line[i+1..e].to_ascii_lowercase()} else {String::new()};
                let dot=has_name && bytes.get(e)==Some(&b'.') && !bytes.get(e+1).map_or(false,|&c|isid(c)||c==b'.');
                let sfx_end={let mut k=e+1; if has_name && bytes.get(e)==Some(&b'.') { while k<bytes.len() && isid(bytes[k]) { k+=1; } } k};
                let sfx=has_name && bytes.get(e)==Some(&b'.') && sfx_end>e+1;
                let prev_ident=has_name && i>0 && isid(bytes[i-1]) && matches!(toks.last(),Some(Tok::Ident(_)));
                if sfx && !prev_ident {
                    toks.extend([Tok::Macro,Tok::LParen,Tok::Ident(name),Tok::Plus,Tok::Str(line[e+1..sfx_end].to_string()),Tok::RParen]);
                    while it.peek().map_or(false,|&(k,_)|k<sfx_end) { it.next(); }
                } else if prev_ident {
                    let Some(Tok::Ident(v))=toks.pop() else {unreachable!()};
                    toks.extend([Tok::Macro,Tok::LParen,Tok::Str(v),Tok::Plus,Tok::Ident(name),Tok::RParen]);
                    while it.peek().map_or(false,|&(k,_)|k<e) { it.next(); }
                    if dot { it.next(); }
                } else if dot {
                    toks.extend([Tok::Macro,Tok::Ident(name)]);
                    while it.peek().map_or(false,|&(k,_)|k<e) { it.next(); }
                    it.next();
                } else { toks.push(Tok::Macro); it.next(); }
            }
            '(' => { toks.push(Tok::LParen); it.next(); }
            ')' => { toks.push(Tok::RParen); it.next(); }
            ',' => { toks.push(Tok::Comma); it.next(); }
            '?' => {
                it.next();
                if it.peek().map(|&(_, c2)| c2) == Some('?') { toks.push(Tok::QuestionQ); it.next(); } else { toks.push(Tok::Question); }
            }
            ':' => {
                it.next();
                match it.peek() {
                    Some(&(_, '=')) => { toks.push(Tok::Assign); it.next(); }
                    Some(&(_, ':')) => { toks.push(Tok::ColonColon); it.next(); }
                    _ => toks.push(Tok::Colon),
                }
            }
            '"' => {
                it.next();
                let mut s = String::new();
                let mut closed = false;
                while let Some(&(_, c2)) = it.peek() {
                    it.next();
                    match c2 {
                        '"' => { closed = true; break; }
                        // Ordinary Harbour quotes are raw, including a
                        // backslash directly before the closing quote.
                        // Escape strings e"..." are a separate syntax.
                        c3 => s.push(c3),
                    }
                }
                if !closed { return Err(format!("line {}: unterminated string", n)); }
                toks.push(Tok::Str(s));
            }
            '\'' => {
                // Single-quoted strings (oracle hk213): same string type,
                // the other quote nests freely. NO escapes (hk213b: a
                // backslash is a literal character), like ordinary double quotes.
                it.next();
                let mut s = String::new();
                let mut closed = false;
                while let Some(&(_, c2)) = it.peek() {
                    it.next();
                    if c2 == '\'' { closed = true; break; }
                    s.push(c2);
                }
                if !closed { return Err(format!("line {}: unterminated string", n)); }
                toks.push(Tok::Str(s));
            }
            c if c.is_ascii_digit() => {
                let mut num = String::new();
                while let Some(&(_, c2)) = it.peek() {
                    if c2.is_ascii_digit() { num.push(c2); it.next(); } else { break; }
                }
                if num=="0" && matches!(it.peek(),Some(&(_, 'd'))|Some(&(_, 'D'))) {
                    it.next();let mut text=String::new();
                    while let Some(&(_,c))=it.peek(){if !c.is_ascii_digit(){break;}text.push(c);it.next();}
                    if text=="0" {text="00000000".to_string();}
                    let valid=if text.len()==8 {
                        let y=text[..4].parse::<u32>().unwrap();let m=text[4..6].parse::<u32>().unwrap();let d=text[6..].parse::<u32>().unwrap();
                        if y==0&&m==0&&d==0{true}else if (1..=12).contains(&m){let max=match m{4|6|9|11=>30,2=>if y%4==0&&(y%100!=0||y%400==0){29}else{28},_=>31};d>=1&&d<=max}else{false}
                    }else{false};
                    if !valid||it.peek().map_or(false,|&(_,c)|c.is_ascii_alphanumeric()||c=='_'||c=='.'){return Err(format!("line {}: invalid date constant 0d{}",n,text));}
                    if text.starts_with("0000") && text!="00000000" {return Err(format!("line {}: nonempty year-zero date literals are not measured in this increment",n));}
                    toks.push(Tok::Date(text));continue;
                }
                if num=="0" && matches!(it.peek(),Some(&(_, 'b'))|Some(&(_, 'B'))) {
                    it.next();let mut value=0u64;let mut count=0usize;
                    while let Some(&(_,c))=it.peek() {if c!='0'&&c!='1'{break;}value=value.wrapping_mul(2).wrapping_add((c as u8-b'0') as u64);count+=1;it.next();}
                    if count==0 || count>4096 || it.peek().map_or(false,|&(_,c)|c.is_ascii_alphanumeric()||c=='_'||c=='.') {return Err(format!("line {}: invalid or oversized binary literal (1..4096 bits)",n));}
                    toks.push(Tok::Int((value as i64).to_string()));continue;
                }
                // Hex literal 0xABAB (oracle hk281: prints as a plain
                // integer, 43947, 10-column field).
                if num == "0" && matches!(it.peek(), Some(&(_, 'x')) | Some(&(_, 'X'))) {
                    it.next();
                    let mut hx = String::new();
                    while let Some(&(_, c2)) = it.peek() {
                        if c2.is_ascii_hexdigit() { hx.push(c2); it.next(); } else { break; }
                    }
                    if hx.is_empty() { return Err(format!("line {}: `0x` needs at least one hex digit", n)); }
                    let v = u128::from_str_radix(&hx, 16).map_err(|_| format!("line {}: bad hex literal", n))?;
                    toks.push(Tok::Int(v.to_string()));
                    continue;
                }
                // Float literal digits.digits (the dot joins only when a
                // digit follows; otherwise it starts a dotted word).
                if it.peek().map(|&(_, c2)| c2) == Some('.') {
                    let mut look = it.clone();
                    look.next();
                    if look.peek().map(|&(_, c2)| c2).map(|c| c.is_ascii_digit()) == Some(true) {
                        it.next();
                        let mut frac = String::new();
                        while let Some(&(_, c2)) = it.peek() {
                            if c2.is_ascii_digit() { frac.push(c2); it.next(); } else { break; }
                        }
                        // Clean-room Round increment: long decimal literals admitted
                        // (spec G: 300 written decimals). Stored dec saturates at 255;
                        // the value is parsed from the full digit string.
                        let d = frac.len().min(255) as u8;
                        toks.push(Tok::Float(format!("{}.{}", num, frac), d));
                        continue;
                    }
                }
                toks.push(Tok::Int(num));
            }
            c if c.is_ascii_alphabetic() || c == '_' => {
                let mut id = String::new();
                while let Some(&(_, c2)) = it.peek() {
                    if c2.is_ascii_alphanumeric() || c2 == '_' { id.push(c2); it.next(); } else { break; }
                }
                // A keyword word in MEMBER-NAME position is an ordinary name (C15; oracle:
                // `o:loop`, `::exit`, `VAR next`, `METHOD while()` all compile and run in
                // Harbour). Member-name positions: right after `:` / `::`, and the name of
                // a class-body `VAR` / `DATA` / `METHOD` line (first token of the line).
                // `class` and `nil` stay keywords (Harbour rejects them as names), and so
                // does `if` as a METHOD name. `METHOD Init()` stays a rejection too: Harbour calls Init from :New(),
                // which this compiler does not do yet (C11); accepting the name would compile it silently
                // without that call.
                if matches!(toks.as_slice(), [Tok::Ident(cmd), Tok::Ident(on)] if cmd == "index" && on == "on") {
                    index_field_spelling = Some(id.clone());
                }
                let lw = id.to_ascii_lowercase();
                let member_pos = match toks.last() {
                    Some(Tok::Colon) | Some(Tok::ColonColon) => !matches!(lw.as_str(), "class" | "nil"),
                    Some(Tok::KwData) if toks.len() == 1 => !matches!(lw.as_str(), "class" | "nil"),
                    Some(Tok::KwMethod) if toks.len() == 1 => !matches!(lw.as_str(), "class" | "nil" | "if"),
                    Some(Tok::Ident(v)) if toks.len() == 1 && v == "var" => !matches!(lw.as_str(), "class" | "nil"),
                    // SETGET: the member name of a class-body ACCESS/ASSIGN line.
                    Some(Tok::Ident(v)) if toks.len() == 1 && (v == "access" || v == "assign") => !matches!(lw.as_str(), "class" | "nil" | "if"),
                    _ => false,
                };
                if member_pos { toks.push(Tok::Ident(lw)); continue; }
                toks.push(match id.to_ascii_lowercase().as_str() {
                    "function" => Tok::KwFunction,
                    "func" => Tok::KwFunction, // 4-letter abbreviation (hk249)
                    // Harbour PROCEDURE: a function without an explicit
                    // return value (it answers NIL in expression context;
                    // a RETURN <expr> inside one is a registered
                    // difference, not oracle-measured yet).
                    "procedure" => Tok::KwFunction,
                    "proc" => Tok::KwFunction, // 4-letter abbreviation (hk249)
                    "local" => Tok::KwLocal,
                    "private" => Tok::KwPrivate,
                    "public" => Tok::KwPublic,
                    "return" => Tok::KwReturn,
                    "nil" => Tok::KwNil,
                    "if" => Tok::KwIf,
                    "elseif" => Tok::KwElseif,
                    "else" => Tok::KwElse,
                    "endif" => Tok::KwEndif,
                    "while" => Tok::KwWhile,
                    "enddo" => Tok::KwEnddo,
                    "exit" => Tok::KwExit,
                    "loop" => Tok::KwLoop,
                    "for" => Tok::KwFor,
                    "each" => Tok::KwEach,
                    "in" => Tok::KwIn,
                    "to" => Tok::KwTo,
                    "step" => Tok::KwStep,
                    "next" => Tok::KwNext,
                    "switch" => Tok::KwSwitch,
                    "endswitch" => Tok::KwEndswitch,
                    "create" => Tok::KwCreate,
                    "class" => Tok::KwClass,
                    "endclass" => Tok::KwEndclass,
                    "method" => Tok::KwMethod,
                    "data" => Tok::KwData,
                    "inherit" => Tok::KwInherit,
                    "constructor" => Tok::KwConstructor,
                    "init" => Tok::KwInit,
                    "self" => Tok::KwSelfTok,
                    // Harbour identifiers are case-insensitive: MAIN/main,
                    // QOut/qout and locals in any casing are the same name.
                    // Normalize at the token level so every later pass
                    // (defs, calls, locals) compares one canonical form.
                    _ => Tok::Ident(id.to_ascii_lowercase()),
                });
            }
            '=' => {
                it.next();
                match it.peek() {
                    Some(&(_, '>')) => { toks.push(Tok::FatArrow); it.next(); }
                    Some(&(_, '=')) => { toks.push(Tok::EqEq); it.next(); }
                    _ => toks.push(Tok::Eq),
                }
            }
            '!' => {
                // Harbour `!` is the prefix .NOT. (oracle hk212: same
                // operand and precedence as the dotted word); `!=` stays
                // the not-equal comparison.
                it.next();
                match it.peek() {
                    Some(&(_, '=')) => { toks.push(Tok::Ne); it.next(); }
                    _ => toks.push(Tok::LogNot),
                }
            }
            '<' => {
                it.next();
                match it.peek() {
                    Some(&(_, '=')) => { toks.push(Tok::Le); it.next(); }
                    Some(&(_, '>')) => { toks.push(Tok::Ne); it.next(); }
                    _ => toks.push(Tok::Lt),
                }
            }
            '>' => {
                it.next();
                match it.peek() {
                    Some(&(_, '=')) => { toks.push(Tok::Ge); it.next(); }
                    _ => toks.push(Tok::Gt),
                }
            }
            // Harbour alternate not-equal spelling, measured against !=/<>.
            '#' => { toks.push(Tok::Ne); it.next(); }
            '@' => { toks.push(Tok::At); it.next(); }
            '{' => { toks.push(Tok::LBrace); it.next(); }
            '}' => { toks.push(Tok::RBrace); it.next(); }
            '[' => {
                let expression_end=matches!(toks.last(),Some(Tok::Ident(_)|Tok::Int(_)|Tok::Date(_)|Tok::Float(_,_)|Tok::Str(_)|Tok::KwNil|Tok::LogT|Tok::LogF|Tok::KwSelfTok|Tok::RParen|Tok::RBracket|Tok::RBrace|Tok::IncTok|Tok::DecTok));
                if expression_end {toks.push(Tok::LBracket);it.next();}
                else {
                    it.next();let mut value=String::new();let mut closed=false;
                    while let Some((_,c))=it.next() {if c==']' {closed=true;break;}value.push(c);}
                    if !closed {return Err(format!("line {}: unterminated bracket string",n));}
                    toks.push(Tok::Str(value));
                }
            }
            '|' => { toks.push(Tok::Pipe); it.next(); }
            ']' => { toks.push(Tok::RBracket); it.next(); }
            '.' => {
                if it.clone().take(3).map(|(_,c)|c).eq(['.','.','.']) {
                    for _ in 0..3 {it.next();}
                    toks.push(Tok::Ellipsis);continue;
                }
                // Leading-dot float literal `.12` (oracle hk278: prints
                // exactly like `0.12`).
                if it.clone().nth(1).map(|(_, c2)| c2.is_ascii_digit()) == Some(true) {
                    it.next();
                    let mut frac = String::new();
                    while let Some(&(_, c2)) = it.peek() {
                        if c2.is_ascii_digit() { frac.push(c2); it.next(); } else { break; }
                    }
                    // Same admission as the dotted form above; dec saturates at 255.
                    let d = frac.len().min(255) as u8;
                    toks.push(Tok::Float(format!("0.{}", frac), d));
                    continue;
                }
                // Dotted logical words (hk197-hk200): .T. .F. .AND. .OR.
                // .NOT. - case-insensitive, no inner spaces, closing dot
                // required (hk199c: .NOT..F. is valid).
                it.next();
                let mut w = String::new();
                while let Some(&(_, c2)) = it.peek() {
                    if c2.is_ascii_alphabetic() { w.push(c2); it.next(); } else { break; }
                }
                match it.peek() {
                    Some(&(_, '.')) => { it.next(); }
                    _ => return Err(format!("line {}: unterminated dotted word `.{}` (Harbour logical tokens need a closing dot)", n, w)),
                }
                toks.push(match w.to_ascii_lowercase().as_str() {
                    "t" => Tok::LogT,
                    "f" => Tok::LogF,
                    "and" => Tok::LogAnd,
                    "or" => Tok::LogOr,
                    "not" => Tok::LogNot,
                    _ => return Err(format!("line {}: unknown dotted word `.{}.` (only .T. .F. .AND. .OR. .NOT. measured, hk197-hk200)", n, w)),
                });
            }
            o => return Err(format!("line {}: character not allowed `{}` (U+{:04X})", n, o, o as u32)),
        }
    }
    // Mixed comma/chained groups describe one nested path. Normalize only
    // such paths, leaving existing single-group and pure-chain contracts intact.
    let mut at=0usize;
    while at+1<toks.len() {
        if !matches!(toks[at],Tok::Ident(_)) || toks[at+1]!=Tok::LBracket {at+=1;continue;}
        let mut pos=at+1;let mut groups=0;let mut comma=false;let mut ends=Vec::new();
        loop {
            if toks.get(pos)!=Some(&Tok::LBracket){break;}
            groups+=1;let mut depth=1i32;let mut k=pos+1;
            while k<toks.len()&&depth>0 {
                match toks[k]{Tok::LBracket|Tok::LParen|Tok::LBrace=>depth+=1,Tok::RBracket|Tok::RParen|Tok::RBrace=>depth-=1,Tok::Comma if depth==1=>comma=true,_=>{}}
                if depth==0{break;}k+=1;
            }
            if depth!=0{break;}ends.push(k);pos=k+1;
        }
        if groups>1&&comma&&ends.len()==groups {
            for &end in ends[..ends.len()-1].iter().rev(){toks.splice(end..end+2,[Tok::Comma]);}
        }
        at+=1;
    }
    // `METHOD FUNCTION name() CLASS C` / `METHOD PROCEDURE name() ...` (two-word
    // spelling): the word after METHOD is the keyword here, not a member name. A
    // member named `function` is followed by `(`; the two-word form is followed by
    // another identifier.
    if toks.len() >= 3 && toks[0] == Tok::KwMethod {
        if let Tok::Ident(w) = &toks[1] {
            if matches!(w.as_str(), "function" | "func" | "procedure" | "proc") && toks[2] != Tok::LParen { toks[1] = Tok::KwFunction; }
        }
    }
    // Only the existing bare-field NTX command stores source spelling.
    // Its field is a disk expression, not an identifier resolved by hbc.
    if DYN_SEND_LINUX.with(|native| native.get()) {
        if let (Some(spelling), [_, _, Tok::Ident(field), Tok::KwTo, ..]) =
            (index_field_spelling, toks.as_mut_slice()) {
            *field = spelling;
        }
    }

    Ok(toks)
}
