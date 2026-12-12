#[path="group_plan.rs"]
mod group_plan;
#[path="pp/hdr_builtin.rs"]
mod hdr_builtin;
// pp - HarbourRust preprocessor engine (PoC, MIT, written from scratch).
// Shared module: hbc runs it automatically on every compile; the hpp
// binary is a thin standalone frontend over this same code.
//
// Behavioural basis: docs/PP-F0.md (black-box probes against the Harbour
// toolchain; probes are our own programs, no Harbour code copied or
// translated into this file). During the earlier licence evaluation the
// GPL notices of Harbour's src/pp files were read - disclosed in PP-F0.
//
// Scope: object-like and function-like #define / #undef, #ifdef / #ifndef /
// #else / #elif / #endif, #if over integer constants (==, !=, <, <=, >, >=,
// .and./.or./.not., parentheses, defined()), #include, #error. Directive
// names are case-insensitive. Redefinition is allowed, last wins.

use std::collections::HashMap;
use std::fs;

#[derive(Clone)]
pub(crate) struct Def {
    params: Vec<String>,
    // true: function-like (the `(` touched the name at define time);
    // false: object-like. Distinct even with zero params (probe b42:
    // `#define PI2() 6` expands only as `PI2()`).
    funclike: bool,
    body: String,
}

pub struct Pp {
    pub has_bare_text: bool, // active source TEXT; LLVM presentation is not yet equivalent
    pub defs: HashMap<String, Def>, // key: exact name (macro names are case-sensitive)
    pub cmds: Vec<Cmd>,             // #command / #xcommand / #translate rules, in order
    call_rules: Vec<Cmd>,
    next_rule_id:u64, // call-form translations, distinct from #define
    pub incdirs: Vec<String>,
    pub end_lines: Vec<usize>, // emitted statement -> final source line (ProcLine)
    pub origins: Vec<(String, usize)>, // emitted line -> original path/line (diagnostics)
}

// A command rule: pattern tokens (literal words or <param>) => result template.
// Scoped F3a: no optional [...] clauses, no <x,...> lists, no match markers.
pub struct Cmd {
    rule_id:u64,
    pattern: Vec<String>, // tokens; "<name>" marks a capture
    result: String,
    translation: bool, // non-call translate retains identity/order alongside commands
    group_plan: Option<group_plan::Plan>,
    restricted_exact: bool, // X directives disallow abbreviation in new lists
}

impl Pp {
    // CLI object-like definitions precede the source, which may redefine or
    // undefine them. No synthetic source lines: diagnostic origins stay intact.
    pub fn define_cli(&mut self, arg: &str) -> Result<(),String> {
        let (name,body)=arg.split_once('=').unwrap_or((arg,""));
        let mut chars=name.bytes();
        if !matches!(chars.next(),Some(b'a'..=b'z'|b'A'..=b'Z'|b'_')) || !chars.all(|b|b.is_ascii_alphanumeric()||b==b'_') || body.contains(['\n','\r','\0']) {
            return Err("-D expects an object-like ASCII identifier optionally followed by =value (one line)".into());
        }
        self.defs.insert(name.into(),Def{params:Vec::new(),funclike:false,body:body.into()});
        Ok(())
    }
    pub fn new(incdirs: Vec<String>, windows: bool) -> Self {
        let mut defs = HashMap::new();
        // Predefined macros, measured on the pinned Harbour (oracle hk248):
        // __HARBOUR__ expands to 197121 (0x030201) and __PLATFORM__UNIX is
        // defined (empty body, like Harbour's own - it exists for
        // defined()/#ifdef checks; `? __PLATFORM__UNIX` expands to
        // nothing, same as Harbour).
        // Keys are exact-case (this pp is case-sensitive for macro names);
        // the ecosystem writes both in upper case.
        // __HARBOUR__ is a VERSION STAMP ONLY (197121 = 0x030201, Harbour
        // 3.2.0dev, measured on the pinned harbour-core, oracle hk248): it
        // lets conditional compilation take Harbour branches. It is not a
        // claim of Harbour runtime completeness.
        // Public epoch selector exposed by Harbour's implicit standard header.
        // User #define/#undef keeps ordinary macro precedence.
        defs.insert("_SET_DATEFORMAT".to_string(), Def {params:Vec::new(),funclike:false,body:"4".to_string()});
        defs.insert("_SET_FIXED".to_string(), Def {params:Vec::new(),funclike:false,body:"2".to_string()});
        defs.insert("_SET_EPOCH".to_string(), Def {params:Vec::new(),funclike:false,body:"5".to_string()});
        defs.insert("__HARBOUR__".to_string(), Def { params: Vec::new(), funclike: false, body: "197121".to_string() });
        // PP-F2: further standard-header symbols, each measured on the pinned Harbour with
        // `#ifdef` and `? <name>` probes (tests/ppf2): the Set() index constants (object-like, numeric
        // body) and the compatibility switches (defined, empty body). Platform-dependent symbols
        // (__PLATFORM__LINUX, __ARCH64BIT__, __LITTLE_ENDIAN__) are NOT added: they were only
        // measured on the Linux oracle and this table is shared by every target.
        for (name, body) in [
            ("_SET_EXACT", "1"),
            ("_SET_DECIMALS", "3"),
            ("_SET_PATH", "6"),
            ("_SET_DEFAULT", "7"),
            ("_SET_EXCLUSIVE", "8"),
            ("_SET_SOFTSEEK", "9"),
            ("_SET_UNIQUE", "10"),
            ("_SET_DELETED", "11"),
            ("_SET_CANCEL", "12"),
            ("_SET_DEBUG", "13"),
            ("_SET_TYPEAHEAD", "14"),
            ("_SET_COLOR", "15"),
            ("_SET_CURSOR", "16"),
            ("_SET_CONSOLE", "17"),
            ("_SET_ALTERNATE", "18"),
            ("_SET_ALTFILE", "19"),
            ("_SET_DEVICE", "20"),
            ("_SET_EXTRA", "21"),
            ("_SET_EXTRAFILE", "22"),
            ("_SET_PRINTER", "23"),
            ("_SET_PRINTFILE", "24"),
            ("_SET_MARGIN", "25"),
            ("_SET_BELL", "26"),
            ("_SET_CONFIRM", "27"),
            ("_SET_ESCAPE", "28"),
            ("_SET_INSERT", "29"),
            ("_SET_EXIT", "30"),
            ("_SET_INTENSITY", "31"),
            ("_SET_SCOREBOARD", "32"),
            ("_SET_DELIMITERS", "33"),
            ("_SET_DELIMCHARS", "34"),
            ("_SET_WRAP", "35"),
            ("_SET_MESSAGE", "36"),
            ("_SET_MCENTER", "37"),
            ("_SET_SCROLLBREAK", "38"),
            ("_SET_EVENTMASK", "39"),
            ("_SET_VIDEOMODE", "40"),
            ("_SET_MBLOCKSIZE", "41"),
            ("_SET_MFILEEXT", "42"),
            ("_SET_STRICTREAD", "43"),
            ("_SET_OPTIMIZE", "44"),
            ("_SET_AUTOPEN", "45"),
            ("_SET_AUTORDER", "46"),
            ("_SET_AUTOSHARE", "47"),
            ("_SET_LANGUAGE", "100"),
            ("_SET_IDLEREPEAT", "101"),
            ("_SET_FILECASE", "102"),
            ("_SET_DIRCASE", "103"),
            ("_SET_DIRSEPARATOR", "104"),
            ("_SET_DBFLOCKSCHEME", "108"),
            ("_SET_CODEPAGE", "114"),
            ("_SET_HARDCOMMIT", "106"),
            ("_SET_FORCEOPT", "107"),
            ("_SET_EOF", "105"),
            ("_SET_DEFEXTENSIONS", "109"),
            ("_SET_EOL", "110"),
            ("_SET_TRIMFILENAME", "111"),
            ("_SET_HBOUTLOG", "112"),
            ("_SET_HBOUTLOGINFO", "113"),
            ("_SET_TIMEFORMAT", "116"),
            ("_SET_COUNT", "47")
        ] {
            defs.insert(name.to_string(), Def { params: Vec::new(), funclike: false, body: body.to_string() });
        }
        for name in ["HB_COMPAT_C53", "HB_LEGACY_LEVEL4", "HB_LEGACY_LEVEL5", "HB_CLP_UNDOC"] {
            defs.insert(name.to_string(), Def { params: Vec::new(), funclike: false, body: String::new() });
        }
        defs.insert("HB_VER_REVID".to_string(), Def { params: Vec::new(), funclike: false, body: "2610242111".to_string() });
        // The platform macro follows the COMPILE TARGET, not the host:
        // hk248 measured the Linux target (defines __PLATFORM__UNIX, not
        // __PLATFORM__WINDOWS); the Windows target mirrors it. Hardcoding
        // UNIX here would make --target=windows take Unix branches.
        if windows {
            defs.insert("__PLATFORM__WINDOWS".to_string(), Def { params: Vec::new(), funclike: false, body: String::new() });
        } else {
            defs.insert("__PLATFORM__UNIX".to_string(), Def { params: Vec::new(), funclike: false, body: String::new() });
        }
        // Scoped default standard macro (measured hk458):
        // only this exact function-like definition, NOT the whole standard command header
        // command set. Existing #undef/redefinition remain authoritative.
        defs.insert("HB_SYMBOL_UNUSED".to_string(), Def {
            params: vec!["symbol".to_string()], funclike: true,
            body: "( ( symbol ) )".to_string(),
        });
        Pp { has_bare_text: false, defs, cmds: Vec::new(), call_rules: Vec::new(), next_rule_id:1, incdirs, origins: Vec::new(), end_lines: Vec::new() }
    }
}

// A conditional stack entry: whether the current branch is emitting and
// whether any earlier branch of this conditional already emitted.
struct Cond {
    active: bool,
    taken: bool,
}

// #if hexadecimal tokens are 64-bit bit patterns, not decimal signed parses.
// Accumulate with wrapping arithmetic, measured at bit63/64 and above.
fn if_hex_number(token:&str)->Option<i64> {
    let digits=token.strip_prefix("0x").or_else(||token.strip_prefix("0X"))?;
    if digits.is_empty()||!digits.bytes().all(|b|b.is_ascii_hexdigit()){return None;}
    let mut n=0u64;
    for b in digits.bytes(){n=n.wrapping_mul(16).wrapping_add((b as char).to_digit(16)? as u64);}
    Some(n as i64)
}

pub fn eval_if(expr: &str, defs: &HashMap<String, Def>, line: usize) -> Result<bool, String> {
    // defined's operand is a macro NAME, not a macro expansion. Resolve it
    // before ordinary replacement; then retain textual expression precedence.
    let bytes=expr.as_bytes();let mut at=0;let mut protected=String::new();
    while at<bytes.len() {
        if bytes[at].is_ascii_alphabetic()||bytes[at]==b'_' {
            let start=at;at+=1;while at<bytes.len()&&(bytes[at].is_ascii_alphanumeric()||bytes[at]==b'_'){at+=1;}
            let word=&expr[start..at];
            if matches!(word,"d"|"de"|"def"|"defi"|"defin"|"define"|"defined") {
                while at<bytes.len()&&bytes[at].is_ascii_whitespace(){at+=1;}
                if bytes.get(at)!=Some(&b'('){return Err(format!("line {}: expected ( after defined",line));}at+=1;
                while at<bytes.len()&&bytes[at].is_ascii_whitespace(){at+=1;}
                let start=at;while at<bytes.len()&&(bytes[at].is_ascii_alphanumeric()||bytes[at]==b'_'){at+=1;}
                let name=&expr[start..at];
                while at<bytes.len()&&bytes[at].is_ascii_whitespace(){at+=1;}
                if name.is_empty()||bytes.get(at)!=Some(&b')'){return Err(format!("line {}: expected ) after defined name",line));}at+=1;
                protected.push_str(if defs.contains_key(name){" 1 "}else{" 0 "});
            }else{protected.push_str(word);}
        }else{let ch=expr[at..].chars().next().unwrap();protected.push(ch);at+=ch.len_utf8();}
    }
    let expanded=expand_depth(&protected,defs,line,0,false)?;
    let expr=expanded.as_str();

    // Tokens: identifiers, integer literals, operators, defined(...).
    #[derive(Debug, Clone, PartialEq)]
    enum T {
        Num(i64),
        Op(String),
        Arith(String),
        LP,
        RP,
        Not,
        And,
        Or,
    }
    let b = expr.as_bytes();
    let mut i = 0usize;
    let mut toks: Vec<T> = Vec::new();
    while i < b.len() {
        let c = b[i] as char;
        if c.is_whitespace() { i += 1; continue; }
        if c == '(' { toks.push(T::LP); i += 1; continue; }
        if c == ')' { toks.push(T::RP); i += 1; continue; }
        if c.is_ascii_digit() {
            if c=='0' && i+1<b.len() && matches!(b[i+1],b'x'|b'X') {
                let mut j=i+2;
                while j<b.len() && (b[j].is_ascii_alphanumeric()||b[j]==b'_'){j+=1;}
                let v=if_hex_number(&expr[i..j]).ok_or_else(||format!("line {}: bad hexadecimal number in #if",line))?;
                toks.push(T::Num(v));i=j;continue;
            }
            let mut j = i;
            while j < b.len() && (b[j] as char).is_ascii_digit() { j += 1; }
            let v: i64 = expr[i..j].parse().map_err(|_| format!("line {}: bad number in #if", line))?;
            toks.push(T::Num(v));
            i = j;
            continue;
        }
        if c.is_ascii_alphabetic() || c == '_' || c == '.' {
            if c=='.' {
                let mut j=i+1;
                while j<b.len() && b[j].is_ascii_alphabetic(){j+=1;}
                if b.get(j)==Some(&b'.') {
                    match expr[i..=j].to_ascii_uppercase().as_str() {
                        ".T."=>{toks.push(T::Num(1));i=j+1;continue;},
                        ".F."=>{toks.push(T::Num(0));i=j+1;continue;},
                        ".AND."=>{toks.push(T::And);i=j+1;continue;},
                        ".OR."=>{toks.push(T::Or);i=j+1;continue;},
                        ".NOT."=>{toks.push(T::Not);i=j+1;continue;},
                        _=>{}
                    }
                }
            }
            let mut j = i;
            while j < b.len() && ((b[j] as char).is_ascii_alphanumeric() || b[j] == b'_' || b[j] == b'.') { j += 1; }
            let w = &expr[i..j];
            i = j;
            match w.to_uppercase().as_str() {
                ".AND." => toks.push(T::And),
                ".OR." => toks.push(T::Or),
                ".NOT." => toks.push(T::Not),
                "__PRAGMA" => {
                    // Harbour pp built-in (oracle hk320: hbmk2 with no -w
                    // flag defaults WARNINGLEVEL to 0). WARNINGLEVEL is the
                    // only selector the stock headers use (hbclass.ch);
                    // anything else stays a named rejection.
                    while i < b.len() && (b[i] as char).is_whitespace() { i += 1; }
                    if i >= b.len() || b[i] != b'(' { return Err(format!("line {}: expected ( after __pragma", line)); }
                    i += 1;
                    while i < b.len() && (b[i] as char).is_whitespace() { i += 1; }
                    let k = i;
                    while i < b.len() && ((b[i] as char).is_ascii_alphanumeric() || b[i] == b'_') { i += 1; }
                    let sel = &expr[k..i].to_string();
                    while i < b.len() && (b[i] as char).is_whitespace() { i += 1; }
                    if i >= b.len() || b[i] != b')' { return Err(format!("line {}: expected ) after __pragma selector", line)); }
                    i += 1;
                    if !sel.eq_ignore_ascii_case("warninglevel") {
                        return Err(format!("line {}: __pragma({}) is not in this increment (only WARNINGLEVEL - oracle hk320)", line, sel));
                    }
                    toks.push(T::Num(0));
                }
                _ => {
                    // After ordinary expansion, an unresolved word is not zero.
                    return Err(format!("line {}: unresolved identifier `{}` in #if expression",line,w));
                }
            }
            continue;
        }
        // Comparison aliases <> and # share the existing != semantics.
        if i + 1 < b.len() {
            let two = &expr[i..i + 2];
            if matches!(two,"<<"|">>") {toks.push(T::Arith(two.into()));i+=2;continue;}
            if ["==", "!=", "<>", ">=", "<="].contains(&two) {
                toks.push(T::Op(two.to_string()));
                i += 2;
                continue;
            }
        }
        if c == '#' { toks.push(T::Op("!=".into())); i += 1; continue; }
        if c == '>' || c == '<' {
            toks.push(T::Op(c.to_string()));
            i += 1;
            continue;
        }
        if c == '+' || c == '-' || c == '*' || c == '/' || c == '%' {
            toks.push(T::Arith(c.to_string()));
            i += 1;
            continue;
        }
        if matches!(c,'&'|'|'|'^') { toks.push(T::Arith(c.to_string()));i+=1;continue; }
        if c == '!' { toks.push(T::Not); i += 1; continue; }
        return Err(format!("line {}: error in #if expression (use ==, not =)", line));
    }
    // Recursive descent: or := and (.or.); and := not (.and.); comparison.
    fn parse_or(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        let mut l = parse_and(t, p, line)?;
        while *p < t.len() && t[*p] == T::Or {
            *p += 1;
            let r = parse_and(t, p, line)?;
            l = if l != 0 || r != 0 { 1 } else { 0 };
        }
        Ok(l)
    }
    fn parse_and(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        let mut l = parse_not(t, p, line)?;
        while *p < t.len() && t[*p] == T::And {
            *p += 1;
            let r = parse_not(t, p, line)?;
            l = if l != 0 && r != 0 { 1 } else { 0 };
        }
        Ok(l)
    }
    fn parse_not(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        if *p < t.len() && t[*p] == T::Not {
            *p += 1;
            let v = parse_not(t, p, line)?;
            return Ok(if v == 0 { 1 } else { 0 });
        }
        parse_cmp(t, p, line)
    }
    fn parse_expr(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        let mut l = parse_term(t, p, line)?;
        while *p < t.len() {
            if let T::Arith(op) = &t[*p] {
                if op != "+" && op != "-" { break; }
                let op = op.clone();
                *p += 1;
                let r = parse_term(t, p, line)?;
                l = if op == "+" { l.wrapping_add(r) } else { l.wrapping_sub(r) };
            } else { break; }
        }
        Ok(l)
    }
    fn parse_term(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        let mut l = parse_atom(t, p, line)?;
        while *p < t.len() {
            if let T::Arith(op) = &t[*p] {
                if op != "*" && op != "/" && op != "%" { break; }
                let op = op.clone();
                *p += 1;
                let r = parse_atom(t, p, line)?;
                l = match op.as_str() {
                    "*" => l.wrapping_mul(r),
                    "/" => if r == 0 { return Err(format!("line {}: division by zero in #if", line)); } else { l.wrapping_div(r) },
                    _ => if r == 0 { return Err(format!("line {}: division by zero in #if", line)); } else { l.wrapping_rem(r) },
                };
            } else { break; }
        }
        Ok(l)
    }
    fn parse_bitwise(t:&[T],p:&mut usize,line:usize)->Result<i64,String> {
        let mut l=parse_expr(t,p,line)?;
        while let Some(T::Arith(op))=t.get(*p) {
            if !matches!(op.as_str(),"&"|"|"|"^"|"<<"|">>"){break;}
            let op=op.clone();*p+=1;let rhs=parse_expr(t,p,line)?;
            l=match op.as_str(){"&"=>l&rhs,"|"=>l|rhs,"^"=>l^rhs,"<<"=>l.wrapping_shl((rhs as u32)&63),_=>l.wrapping_shr((rhs as u32)&63)};
        }
        Ok(l)
    }
    fn parse_cmp(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        let mut l = parse_bitwise(t, p, line)?;
        while *p < t.len() {
            if let T::Op(op) = &t[*p] {
                *p += 1;
                let r = parse_bitwise(t, p, line)?;
                l = match op.as_str() {
                    "==" => (l == r) as i64,
                    "!=" | "<>" => (l != r) as i64,
                    ">" => (l > r) as i64,
                    "<" => (l < r) as i64,
                    ">=" => (l >= r) as i64,
                    "<=" => (l <= r) as i64,
                    _ => return Err(format!("line {}: error in #if expression", line)),
                };
            } else { break; }
        }
        Ok(l)
    }
    fn parse_atom(t: &[T], p: &mut usize, line: usize) -> Result<i64, String> {
        if *p >= t.len() { return Err(format!("line {}: error in #if expression", line)); }
        match &t[*p] {
            T::Arith(op) if op=="+" || op=="-" => {
                let neg=op=="-";*p+=1;let v=parse_atom(t,p,line)?;
                Ok(if neg{v.wrapping_neg()}else{v})
            }
            T::Num(v) => { *p += 1; Ok(*v) }
            T::LP => {
                *p += 1;
                let v = parse_or(t, p, line)?;
                if *p >= t.len() || t[*p] != T::RP { return Err(format!("line {}: missing ) in #if", line)); }
                *p += 1;
                Ok(v)
            }
            _ => Err(format!("line {}: error in #if expression", line)),
        }
    }
    let mut p = 0usize;
    let v = parse_or(&toks, &mut p, line)?;
    if p != toks.len() { return Err(format!("line {}: error in #if expression", line)); }
    Ok(v != 0)
}

// Expand defines in a source line: word boundaries, never inside string
// literals. Function-like defines expand only in call form NAME(args...);
// expansion recurses (nested calls like F(F(2))) with a depth cap.
pub fn expand(line: &str, defs: &HashMap<String, Def>, line_no: usize) -> Result<String, String> {
    expand_depth(line, defs, line_no, 0, true)
}

// Early command rescans admit only object-like identifier-alias chains.
// Chains ending at a function macro or a non-identifier body stay late.
// Cycles remain eligible so expand's existing recursion bound rejects them.
fn identifier_aliases(defs: &HashMap<String, Def>) -> HashMap<String, Def> {
    fn ident(text: &str) -> bool {
        let bytes = text.as_bytes();
        !bytes.is_empty()
            && (bytes[0].is_ascii_alphabetic() || bytes[0] == b'_')
            && bytes.iter().all(|c| c.is_ascii_alphanumeric() || *c == b'_')
    }
    defs.iter().filter(|(name, _)| {
        let mut key = name.as_str();
        let mut seen = std::collections::HashSet::new();
        loop {
            if !seen.insert(key) { return true; }
            match defs.get(key) {
                None => return true,
                Some(d) if !d.funclike && ident(d.body.trim()) => key = d.body.trim(),
                _ => return false,
            }
        }
    }).map(|(name, def)| (name.clone(), def.clone())).collect()
}

// A macro replacement is a token boundary, not textual token pasting.
// Preserve only the measured ++/-- distinction here; other joins are unchanged.
fn append_sign_boundary(out:&mut Vec<u8>, value:&str, next:Option<u8>) {
    let sign_pair=|a:Option<u8>,b:Option<u8>|matches!((a,b),(Some(b'+'),Some(b'+'))|(Some(b'-'),Some(b'-')));
    let bytes=value.as_bytes();
    if bytes.is_empty() {
        if sign_pair(out.last().copied(),next){out.push(b' ');}
    } else {
        if sign_pair(out.last().copied(),bytes.first().copied()){out.push(b' ');}
        out.extend_from_slice(bytes);
        if sign_pair(bytes.last().copied(),next){out.push(b' ');}
    }
}

fn expand_depth(line: &str, defs: &HashMap<String, Def>, line_no: usize, depth: usize, source_brackets: bool) -> Result<String, String> {
    if depth > 16 { return Err(format!("line {}: macro expansion too deep (recursive define?)", line_no)); }
    let b = line.as_bytes();
    let mut outb: Vec<u8> = Vec::with_capacity(line.len());
    let mut i = 0usize;
    let mut in_str: Option<u8> = None;
    while i < b.len() {
        let c = b[i];
        if in_str.is_none() {if let Some(end)=escape_literal_end(line,i) {outb.extend_from_slice(&b[i..end]);i=end;continue;}}
        if !c.is_ascii() {
            // UTF-8 lead/continuation byte: never a delimiter, copy through
            outb.push(c);
            i += 1;
            continue;
        }
        if source_brackets && in_str.is_none() && c==b'[' && bracket_literal_start(line,i) {
            let end=line[i+1..].find(']').map(|n|i+2+n).ok_or_else(||format!("line {}: unterminated bracket string",line_no))?;
            outb.extend_from_slice(&b[i..end]);i=end;continue;
        }
        if in_str.is_none() && (c == b'"' || c == b'\'') {
            in_str = Some(c);
            outb.push(c);
            i += 1;
            continue;
        }
        if in_str == Some(c) { in_str = None; outb.push(c); i += 1; continue; }
        if in_str.is_none() && ((c as char).is_ascii_alphabetic() || c == b'_') {
            let mut j = i;
            while j < b.len() && ((b[j] as char).is_ascii_alphanumeric() || b[j] == b'_') { j += 1; }
            let word = &line[i..j];
            match defs.get(word) {
                Some(d) if !d.funclike => {
                    // object-like: the body itself may contain macro calls
                    let expanded=expand_depth(&d.body.clone(), defs, line_no, depth + 1, false)?;
                    append_sign_boundary(&mut outb,&expanded,b.get(j).copied());
                }
                Some(d) => {
                    // function-like: only expands in call form
                    let mut k = j;
                    while k < b.len() && (b[k] as char).is_whitespace() { k += 1; }
                    if k >= b.len() || b[k] != b'(' {
                        outb.extend_from_slice(word.as_bytes()); // bare use: not a call, left as-is
                        i = j;
                        continue;
                    }
                    // collect balanced arguments (nesting + strings)
                    let mut args: Vec<String> = Vec::new();
                    let mut curb: Vec<u8> = Vec::new();
                    let mut delimiters: Vec<u8> = Vec::new();
                    let mut q: Option<u8> = None;
                    let mut m = k + 1;
                    while m < b.len() {
                        let ch = b[m];
                        if q.is_none() {if let Some(end)=escape_literal_end(line,m) {curb.extend_from_slice(&b[m..end]);m=end;continue;}}
                        curb.push(ch);
                        if q.is_none() && (ch == b'"' || ch == b'\'') { q = Some(ch); m += 1; continue; }
                        if q == Some(ch) { q = None; m += 1; continue; }
                        if q.is_none() && ch==b'[' && bracket_literal_start(line,m) {
                            let end=line[m+1..].find(']').map(|n|m+1+n).ok_or_else(||format!("line {}: unterminated bracket string",line_no))?;
                            let inner=&line[m+1..end];
                            let quote=if !inner.contains('"') {'"'}else if !inner.contains('\'') {'\''}else{return Err(format!("line {}: macro bracket argument requiring both quotes is outside this increment",line_no));};
                            curb.pop();curb.push(quote as u8);curb.extend_from_slice(inner.as_bytes());curb.push(quote as u8);m=end+1;continue;
                        }
                        if q.is_none() && (ch == b'(' || ch == b'{' || ch == b'[') {delimiters.push(ch);m+=1;continue;}
                        if q.is_none() && ch == b')' {
                            if delimiters.is_empty() { curb.pop(); break; }
                            if delimiters.pop() != Some(b'(') { return Err(format!("line {}: mismatched delimiters in macro call {}",line_no,word)); }
                            m += 1; continue;
                        }
                        if q.is_none() && (ch == b'}' || ch == b']') {
                            if delimiters.pop() != Some(if ch == b'}' {b'{'}else{b'['}) { return Err(format!("line {}: mismatched delimiters in macro call {}",line_no,word)); }
                            m += 1; continue;
                        }
                        if q.is_none() && delimiters.is_empty() && ch == b',' {
                            curb.pop();
                            args.push(String::from_utf8_lossy(&curb).trim().to_string());
                            curb.clear();
                            m += 1;
                            continue;
                        }
                        m += 1;
                    }
                    if m >= b.len() { return Err(format!("line {}: unterminated macro call {}", line_no, word)); }
                    args.push(String::from_utf8_lossy(&curb).trim().to_string());
                    if d.params.is_empty() && args.len() == 1 && args[0].is_empty() { args.clear(); }
                    if args.len() != d.params.len() {
                        return Err(format!("line {}: macro {} takes {} argument(s), got {}", line_no, word, d.params.len(), args.len()));
                    }
                    // substitute params (word-boundary, outside strings) in the body
                    let body = subst_params(&d.body, &d.params, &args);
                    let expanded=expand_depth(&body, defs, line_no, depth + 1, false)?;
                    append_sign_boundary(&mut outb,&expanded,b.get(m+1).copied());
                    i = m + 1;
                    continue;
                }
                None => outb.extend_from_slice(word.as_bytes()),
            }
            i = j;
            continue;
        }
        outb.push(c);
        i += 1;
    }
    Ok(String::from_utf8_lossy(&outb).into_owned())
}

// Replace whole-word occurrences of `name` in `text`, skipping string
// literals (a parameter inside a quoted string is text, not an argument).
fn subst_params(text: &str, names: &[String], values: &[String]) -> String {
    let b=text.as_bytes(); let mut out=Vec::with_capacity(b.len()); let mut i=0; let mut quote=None;
    while i<b.len() {
        if quote.is_none() {if let Some(end)=escape_literal_end(text,i) {out.extend_from_slice(&b[i..end]);i=end;continue;}}
        if quote.is_none() && (b[i]==b'"' || b[i]==b'\'') {quote=Some(b[i]);out.push(b[i]);i+=1;continue;}
        if quote==Some(b[i]) {quote=None;out.push(b[i]);i+=1;continue;}
        if quote.is_none() && (b[i].is_ascii_alphabetic() || b[i]==b'_') {
            let start=i; i+=1;
            while i<b.len() && (b[i].is_ascii_alphanumeric() || b[i]==b'_') {i+=1;}
            let word=&text[start..i];
            if let Some(k)=names.iter().position(|n|n==word) {
                // Nonempty argument tokens do not paste with surrounding
                // replacement-list signs. Empty argument semantics unchanged.
                if values[k].is_empty() {} else {append_sign_boundary(&mut out,&values[k],b.get(i).copied());}
            }
            else {out.extend_from_slice(&b[start..i]);}
        } else {out.push(b[i]);i+=1;}
    }
    String::from_utf8_lossy(&out).into_owned()
}

// The pp reader recognizes raw bracket strings only where a token expression
// can start. An identifier (even RETURN/IF before grammar parsing) keeps [ as
// indexing. The compiler lexer can later use its keyword tokens as context.
pub fn escape_literal_end(text: &str, start: usize) -> Option<usize> {
    let b=text.as_bytes();
    if start+1>=b.len() || !b[start].eq_ignore_ascii_case(&b'e') || b[start+1]!=b'"' {return None;}
    if start>0 && (b[start-1].is_ascii_alphanumeric() || b[start-1]==b'_') {return None;}
    let mut i=start+2;
    while i<b.len() {if b[i]==b'\\' {i+=2;}else if b[i]==b'"' {return Some(i+1);}else{i+=1;}}
    None
}
pub fn decode_escape_literal(text: &str) -> Result<String,String> {
    decode_escaped_text(text, false)
}

pub fn decode_lexed_escape_literal(text: &str) -> Result<String,String> {
    decode_escaped_text(text, true)
}

fn decode_escaped_text(text: &str, octal: bool) -> Result<String,String> {
    let b=text.as_bytes();let mut out=Vec::new();let mut i=2;
    while i+1<b.len() {
        if b[i]!=b'\\' {out.push(b[i]);i+=1;continue;}
        i+=1;if i+1>=b.len(){return Err("unterminated escape string".into());}
        if octal && matches!(b[i], b'0'..=b'3') {
            if let Some(tail) = b.get(i+1..i+3) {
                if tail.iter().all(|digit| matches!(digit, b'0'..=b'7')) {
                    out.push((b[i]-b'0')*64 + (tail[0]-b'0')*8 + (tail[1]-b'0'));
                    i += 3;
                    continue;
                }
            }
        }
        let c=match b[i] {b'n'=>10,b'r'=>13,b't'=>9,b'a'=>7,b'b'=>8,b'f'=>12,b'v'=>11,
            b'0'..=b'7'|b'x'|b'X'=>return Err("numeric string escapes are outside this ASCII escape increment".into()),c=>c};
        out.push(c);i+=1;
    }
    String::from_utf8(out).map_err(|_|"escape string bytes are not valid UTF-8".into())
}
fn quote_literal(text:&str)->String {
    if !text.chars().any(|c|c.is_control()) && !text.contains('"') {format!("\"{}\"",text)}
    else if !text.chars().any(|c|c.is_control()) && !text.contains('\'') {format!("'{}'",text)}
    else if !text.chars().any(|c|c.is_control()) && !text.contains(']') {format!("[{}]",text)}
    else {let mut s=String::from("e\"");for c in text.chars(){match c {'\\'=>s.push_str("\\\\"),'"'=>s.push_str("\\\""),'\n'=>s.push_str("\\n"),'\r'=>s.push_str("\\r"),'\t'=>s.push_str("\\t"),'\u{7}'=>s.push_str("\\a"),'\u{8}'=>s.push_str("\\b"),'\u{c}'=>s.push_str("\\f"),'\u{b}'=>s.push_str("\\v"),c=>s.push(c)}}s.push('"');s}
}

pub fn bracket_literal_start(text: &str, at: usize) -> bool {
    // Directive brackets are pattern/result syntax,not source literals.
    if text.trim_start().starts_with('#') {return false;}
    let before=text[..at].trim_end().to_ascii_uppercase();
    if [".AND.",".OR.",".NOT."].iter().any(|op|before.ends_with(op)) {return true;}
    match text[..at].bytes().rev().find(|c|!c.is_ascii_whitespace()) {
        None => true,
        Some(c) => !(!c.is_ascii() || c.is_ascii_alphanumeric() || c==b'_' || c==b')' || c==b']' || c==b'}' || c==b'"' || c==b'\'' || c==b'.'),
    }
}
fn source_tokens(text: &str) -> Vec<String> { cmd_tokens_mode(text,true) }

// Tokenize a command pattern or source line: words, <param> markers, and
// single non-word characters (parens, commas) as separate tokens. Keywords
// match case-insensitively (probe c05); captures keep their original text.
fn cmd_tokens(text: &str) -> Vec<String> { cmd_tokens_mode(text,false) }
fn cmd_tokens_mode(text: &str, source: bool) -> Vec<String> {
    let b = text.as_bytes();
    let mut out: Vec<String> = Vec::new();
    let mut i = 0usize;
    while i < b.len() {
        let c = b[i] as char;
        if source {if let Some(end)=escape_literal_end(text,i) {out.push(text[i..end].to_string());i=end;continue;}}
        if c.is_whitespace() { i += 1; continue; }
        if source && c=='[' && bracket_literal_start(text,i) {
            let end=text[i+1..].find(']').map(|n|i+2+n).unwrap_or(text.len());
            out.push(text[i..end].to_string());i=end;continue;
        }
        // Preserve only compound atoms already recognized by the source
        // lexer. Whitespace-separated punctuation must never be fused.
        if c == '.' {
            if let Some(end) = text[i+1..].find('.') {
                let end = i + 1 + end;
                let word = &text[i+1..end];
                if ["T","F","AND","OR","NOT"].iter().any(|w| word.eq_ignore_ascii_case(w)) {
                    out.push(text[i..=end].to_string()); i = end + 1; continue;
                }
            }
        }
        if i + 1 < b.len() {
            let pair = &b[i..i+2];
            if [b":=",b"::",b"++",b"--",b"**",b"==",b"=>",b"!=",b"<=",b">=",b"<>",b"??"].iter().any(|p| pair == *p) {
                out.push(text[i..i+2].to_string()); i += 2; continue;
            }
        }
        if c == '<' && !source {
            let mut j = i;
            while j < b.len() && b[j] != b'>' { j += 1; }
            if j < b.len() { out.push(text[i..=j].to_string()); i = j + 1; } else { out.push("<".to_string()); i += 1; }
            continue;
        }
        if c == '"' || c == '\'' {
            let mut j = i + 1;
            while j < b.len() && b[j] != c as u8 { j += 1; }
            let end = if j < b.len() { j + 1 } else { j };
            out.push(text[i..end].to_string());
            i = end;
            continue;
        }
        if !((c as u8).is_ascii()) {
            // UTF-8 lead byte: copy the whole sequence into a word token
            let mut j = i + 1;
            while j < b.len() && !b[j].is_ascii() { j += 1; }
            out.push(text[i..j].to_string());
            i = j;
            continue;
        }
        if c.is_ascii_alphanumeric() || c == '_' {
            let mut j = i;
            while j < b.len() && ((b[j] as char).is_ascii_alphanumeric() || b[j] == b'_' || !b[j].is_ascii()) { j += 1; }
            out.push(text[i..j].to_string());
            i = j;
            continue;
        }
        out.push(text[i..i + 1].to_string());
        i += 1;
    }
    out
}

// Try to match source tokens against a command pattern. On success returns
// the captured params (pattern order; optionals that did not fire capture
// as empty). A <param> captures tokens up to the next literal (at paren
// depth 0), or the rest of the input when no literal follows. Supported
// markers (all probed against Harbour first): <x>, <x,...> list captures,
// <(x)> parenthesized-expression captures, and [ ... ] optional groups
// including nesting (probe b18).

// Own black-box marker probes: plain/list/paren plus ASCII identifier <!x!>
// and rest-of-line <*x*>, plus restricted literal alternatives <x: A, B>.
// This is not the full Harbour marker grammar.
fn marker_name(inner: &str) -> &str {
    if inner.len()>=2 && ((inner.starts_with('(') && inner.ends_with(')'))
        || (inner.starts_with('!') && inner.ends_with('!'))
        || (inner.starts_with('*') && inner.ends_with('*'))) {
        &inner[1..inner.len()-1]
    } else if let Some((name, _)) = inner.split_once(':') { name.trim() }
    else { inner.strip_suffix(",...").unwrap_or(inner) }
}
fn marker_ident(s: &str) -> bool {
    let b=s.as_bytes();
    !b.is_empty() && (b[0].is_ascii_alphabetic() || b[0]==b'_')
        && b[1..].iter().all(|c|c.is_ascii_alphanumeric() || *c==b'_')
}
// Restricted literal alternatives are case-insensitive token sequences. X directives
// require exact words; ordinary directives permit four-character abbreviations.
// Empty alternatives and macro ampersand restrictions stay fail-closed.
fn restricted_alternatives(inner: &str) -> Option<Vec<Vec<String>>> {
    let (_, choices) = inner.split_once(':')?;
    Some(choices.split(',').map(|s| cmd_tokens(s.trim())).collect())
}
fn repeated_single_marker(t: &str) -> bool {
    (t.starts_with("<!") && t.ends_with("!>"))
        || (t.starts_with('<') && t.ends_with('>') && t.contains(':'))
}
fn validate_markers(pattern: &[String], line: usize) -> Result<(), String> {
    for t in pattern {
        if t.starts_with('<') && t.ends_with('>') && t.len()>2 {
            let inner = &t[1..t.len()-1];
            // Macro restrictions (&) and malformed/empty alternatives are
            // outside this literal-list increment and stay fail-closed.
            let valid_choices = restricted_alternatives(inner).map(|choices|
                !choices.is_empty() && choices.iter().all(|seq| !seq.is_empty()
                    && seq.iter().all(|t| marker_ident(t)
                        || t.bytes().all(|b| b.is_ascii_digit()) || t == "(" || t == ")"))
            ).unwrap_or(true);
            if !marker_ident(marker_name(inner)) || !valid_choices {
                return Err(format!("line {}: bad match marker {} in #command/#translate (Harbour: E0010)",line,t));
            }
        }
    }
    Ok(())
}

// Harbour keyword abbreviation (probes b45/b45b/b45c/b45d/b45e): a source
// word matches a pattern literal when it is EQUAL (case-insensitive) or a
// PREFIX of at least 4 characters; shorter prefixes and longer words do
// not match (DIS fails against DISPLAY; BYE matches only exactly).
fn lit_match(src: &str, lit: &str) -> bool {
    if src.eq_ignore_ascii_case(lit) { return true; }
    src.len() >= 4
        && lit.len() > src.len()
        && src.is_ascii() && lit.is_ascii()
        && lit[..src.len()].eq_ignore_ascii_case(src)
}


// Hide one generation of escaped result syntax while binding/substitution
// runs. Sentinels are chosen outside the source text and restored before output.
fn staged_result(text: &str, avoid: &str) -> Result<(String, Vec<(char, String)>), String> {
    fn save(text: &str, avoid: &str, value: String, saved: &mut Vec<(char, String)>) -> Result<char, String> {
        let c = (0xe000..=0xf8ff).filter_map(char::from_u32)
            .find(|c| !text.contains(*c) && !avoid.contains(*c) && !saved.iter().any(|(used, _)| used == c))
            .ok_or("too many staged tokens")?;
        saved.push((c, value));
        Ok(c)
    }
    let b: Vec<char> = text.chars().collect();
    let mut out = String::new();
    let mut saved = Vec::new();
    let mut brackets = Vec::new();
    let mut i = 0;
    while i < b.len() {
        if b[i] == '\\' && i + 1 < b.len() && (b[i+1] == '<' || b[i+1] == '[') {
            let c = b[i+1];
            if c == '<' {
                let mut j = i + 2;
                while j < b.len() && b[j] != '>' { j += 1; }
                if j == b.len() { return Err("unterminated escaped result marker".to_string()); }
                out.push(save(text, avoid, b[i+1..=j].iter().collect(), &mut saved)?);
                i = j + 1; continue;
            }
            brackets.push(true);
            out.push(save(text, avoid, "[".to_string(), &mut saved)?);
            i += 2; continue;
        }
        if b[i] == '[' { brackets.push(false); }
        if b[i] == ']' && brackets.pop() == Some(true) {
            out.push(save(text, avoid, "]".to_string(), &mut saved)?);
        } else { out.push(b[i]); }
        i += 1;
    }
    Ok((out, saved))
}
fn unstage_result(text: &str, saved: &[(char, String)]) -> String {
    let mut out = String::new();
    for c in text.chars() {
        if let Some((_, value)) = saved.iter().find(|(token, _)| *token == c) { out.push_str(value); }
        else { out.push(c); }
    }
    out
}
fn register_command(text: &str, pp: &mut Pp, line: usize) -> Result<bool, String> {
    let t = text.trim();
    if !t.starts_with('#') { return Ok(false); }
    let rest = t[1..].trim_start();
    let end = rest.find(char::is_whitespace).unwrap_or(rest.len());
    let dir = rest[..end].to_uppercase();
    if dir != "COMMAND" && dir != "XCOMMAND" { return Ok(false); }
    let arg = rest[end..].trim();
    let arrow = arg.find("=>").ok_or_else(|| format!("line {}: #{} needs `pattern => result`", line, dir.to_lowercase()))?;
    let pattern = cmd_tokens(arg[..arrow].trim());
    if pattern.is_empty() { return Err(format!("line {}: empty command pattern", line)); }
    validate_markers(&pattern, line)?;
    let result = arg[arrow+2..].trim().to_string();
    validate_result_markers(&pattern, &result, line, true)?;
    let rule_id=pp.next_rule_id;pp.next_rule_id+=1;pp.cmds.push(Cmd {rule_id, group_plan:group_plan::Plan::parse(&pattern), pattern, result, translation: false, restricted_exact: dir.starts_with('X') });
    Ok(true)
}

// Harbour E0008 (probe b46): a <marker> in the RESULT that does not exist
// in the pattern is an error at define time.
fn validate_result_markers(pattern: &[String], result: &str, line: usize, exact_plain: bool) -> Result<(), String> {
    let mut names: Vec<String> = Vec::new();
    let mut exact_names: Vec<String> = Vec::new();
    for t in pattern {
        if t.starts_with('<') && t.ends_with('>') && t.len() > 2 {
            let inner = &t[1..t.len() - 1];
            let base = marker_name(inner);
            names.push(base.to_lowercase());
            exact_names.push(base.to_string());
        }
    }
    let (staged, _) = staged_result(result, "").map_err(|e| format!("line {}: {}", line, e))?;
    let rc: Vec<char> = staged.chars().collect();
    let mut k = 0usize;
    while k < rc.len() {
        if rc[k] == '<' {
            if let Some(rel) = rc[k..].iter().position(|&c| c == '>') {
                let inner: String = rc[k + 1..k + rel].iter().collect();
                let base: &str = if inner.starts_with('(') && inner.ends_with(')') {
                    &inner[1..inner.len() - 1]
                } else {
                    &inner
                };
                let logical = inner.len() >= 2 && inner.starts_with('.') && inner.ends_with('.');
                let null_result = inner.len() >= 2 && inner.starts_with('-') && inner.ends_with('-');
                let normal_stringify = inner.len() >= 2 && inner.starts_with('"') && inner.ends_with('"');
                let valid = if logical || null_result || normal_stringify {
                    exact_names.contains(&inner[1..inner.len()-1].to_string())
                } else if exact_plain { exact_names.contains(&base.to_string()) }
                else { names.contains(&base.to_lowercase()) };
                if !valid {
                    return Err(format!("line {}: unknown result marker <{}> (Harbour: E0008)", line, inner));
                }
                k += rel + 1;
                continue;
            }
        }
        k += 1;
    }
    Ok(())
}

// Each capture keeps matcher tokens plus their identity in the source token
// array. The owning render call maps these to byte spans in original text.
#[derive(Clone)]
struct Capture { text: String, parts: Vec<(usize, usize)> }
impl Capture {
    fn empty() -> Self { Self { text: String::new(), parts: Vec::new() } }
    fn from_tokens(tokens: &[String]) -> Self {
        Self { text: tokens.join(" "), parts: tokens.iter().map(|t| (t.as_ptr() as usize, t.len())).collect() }
    }
    fn is_empty(&self) -> bool { self.text.is_empty() }
}
impl std::fmt::Display for Capture {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result { self.text.fmt(f) }
}
fn source_spans(text: &str, tokens: &[String]) -> Result<HashMap<usize, (usize, usize)>, String> {
    let mut at = 0; let mut spans = HashMap::new();
    for token in tokens {
        let start = at + text[at..].find(token.as_str()).ok_or("capture source span unavailable")?;
        let end = start + token.len(); spans.insert(token.as_ptr() as usize, (start, end)); at = end;
    }
    Ok(spans)
}
fn stringify_capture(capture: &Capture, source: &str, spans: &HashMap<usize, (usize, usize)>) -> Result<String, String> {
    if capture.parts.is_empty() { return Ok("\"\"".to_string()); }
    let mut text = String::new(); let mut previous = None;
    for &(id, _) in &capture.parts {
        let &(start, end) = spans.get(&id).ok_or("capture source span unavailable")?;
        if let Some(prev) = previous {
            // Repeated disjoint captures need their own stringify contract.
            if prev > start || !source[prev..start].chars().all(char::is_whitespace) {
                return Err("stringify of repeated/disjoint captures is outside this increment".to_string());
            }
            text.push_str(&source[prev..start]);
        }
        let token = &source[start..end];
        if token.len()>1 && token.starts_with('[') && token.ends_with(']') {text.push_str(&quote_literal(&token[1..token.len()-1]));previous=Some(end);continue;}
        if escape_literal_end(token,0)==Some(token.len()) {let decoded=decode_escape_literal(token)?;
            if decoded.chars().any(|c|c.is_control()) {text.push('[');text.push_str(&decoded);text.push(']');}
            else {text.push_str(&quote_literal(&decoded));}
            previous=Some(end);continue;}
        if token.starts_with('\'') && token.ends_with('\'') {
            let inner = &token[1..token.len()-1];
            text.push_str(&quote_literal(inner));
        } else { text.push_str(token); }
        previous = Some(end);
    }
    Ok(quote_literal(&text))
}

// Normal stringify leaves a single macro expression unquoted; dumb #<x>
// still quotes it. Source adjacency is part of the macro spelling.
fn normal_stringify_macro(capture:&Capture,source:&str,spans:&HashMap<usize,(usize,usize)>)->Option<String>{
    let start=spans.get(&capture.parts.first()?.0)?.0;
    let end=spans.get(&capture.parts.last()?.0)?.1;
    let text=&source[start..end];let tail=text.strip_prefix('&')?;
    if marker_ident(tail.strip_suffix('.').unwrap_or(tail)){return Some(tail.strip_suffix('.').unwrap_or(tail).into());}
    if tail.trim_start().starts_with('('){return Some(tail.trim_start().into());}
    None
}
// Result-side smart stringify uses source syntax, not the match marker spelling.
fn smart_stringify_capture(capture: &Capture, source: &str, spans: &HashMap<usize,(usize,usize)>) -> Result<String,String> {
    if capture.parts.is_empty() { return Ok(String::new()); }
    let mut text=String::new(); let mut previous=None;
    for &(id,_) in &capture.parts {
        let &(start,end)=spans.get(&id).ok_or("capture source span unavailable")?;
        if let Some(prev)=previous {
            if prev>start || !source[prev..start].chars().all(char::is_whitespace) {
                return Err("smart stringify of repeated/disjoint captures is outside this increment".into());
            }
            text.push_str(&source[prev..start]);
        }
        text.push_str(&source[start..end]);previous=Some(end);
    }
    // This is textual smart-result substitution,not runtime evaluation.
    if let Some(tail)=text.strip_prefix('&') {
        if tail.trim_start().starts_with('(') { return Ok(tail.trim_start().to_string()); }
        let ident=tail.strip_suffix('.').unwrap_or(tail);
        if marker_ident(ident) { return Ok(ident.to_string()); }
        return Ok(quote_literal(&text));
    }
    let preserve=text.starts_with('(') || text.starts_with('\"') || text.starts_with('\'') || escape_literal_end(&text,0).is_some();
    if !preserve { return Ok(quote_literal(&text)); }
    // Source quotes are data. Normalize ordinary single-quoted and escape strings
    // while leaving surrounding expression bytes and parentheses untouched.
    let mut out=String::new();let mut i=0;
    while i<text.len() {
        if let Some(end)=escape_literal_end(&text,i) { out.push_str(&quote_literal(&decode_escape_literal(&text[i..end])?));i=end;continue; }
        let c=text.as_bytes()[i];
        if c==b'[' && bracket_literal_start(&text,i) {
            let end=i+1+text[i+1..].find(']').ok_or("unterminated smart stringify bracket data")?+1;
            out.push_str(&text[i..end]);i=end;continue;
        }
        if c==b'\'' || c==b'\"' {
            let end=i+1+text[i+1..].find(c as char).ok_or("unterminated smart stringify source string")?+1;
            out.push_str(&quote_literal(&text[i+1..end-1]));i=end;continue;
        }
        let ch=text[i..].chars().next().unwrap();out.push(ch);i+=ch.len_utf8();
    }
    Ok(out)
}
fn stringify_list_mode(capture: &Capture, source: &str, spans: &HashMap<usize,(usize,usize)>,smart:bool) -> Result<String,String> {
    if capture.parts.is_empty() { return Ok(String::new()); }
    let mut chunks = Vec::new(); let mut start = 0; let mut stack = Vec::new();
    for (i,&(id,_)) in capture.parts.iter().enumerate() {
        let &(a,b) = spans.get(&id).ok_or("capture source span unavailable")?;
        let token = &source[a..b];
        if token == "(" || token == "{" || token == "[" { stack.push(token); }
        if token == ")" || token == "}" || token == "]" {
            if stack.pop() != Some(if token == ")" {"("}else if token == "}" {"{"}else{"["}) { return Err("list stringify with unbalanced delimiters is outside this increment".into()); }
        }
        if token == "," && stack.is_empty() { chunks.push((start,i)); start=i+1; }
    }
    if !stack.is_empty() { return Err("list stringify with unbalanced delimiters is outside this increment".into()); }
    chunks.push((start,capture.parts.len()));
    let mut cursor=spans[&capture.parts[0].0].0; let end=spans[&capture.parts.last().unwrap().0].1;
    let mut out=String::new();
    for (a,b) in chunks {
        if a==b {continue;}
        let first=spans[&capture.parts[a].0].0; let last=spans[&capture.parts[b-1].0].1;
        out.push_str(&source[cursor..first]);
        let part=Capture{text:String::new(),parts:capture.parts[a..b].to_vec()};
        out.push_str(&if smart {smart_stringify_capture(&part,source,spans)?}else{stringify_capture(&part,source,spans)?}); cursor=last;
    }
    out.push_str(&source[cursor..end]); Ok(out)
}

fn stringify_list(capture: &Capture, source: &str, spans: &HashMap<usize,(usize,usize)>) -> Result<String,String> {
    stringify_list_mode(capture,source,spans,false)
}

fn cmd_match(pat: &[String], src: &[String], restricted_exact: bool) -> Option<Vec<Capture>> {
    // First literal token at or after pat[i], looking through markers and
    // group brackets; used as the terminator for captures.
    fn next_lit(pat: &[String], i: usize) -> Option<&str> {
        pat[i..].iter().find(|t| {
            !(t.starts_with('<') && t.ends_with('>')) && t.as_str() != "[" && t.as_str() != "]"
        }).map(|s| s.as_str())
    }
    // Capture src[start..] up to `lit` at paren depth 0; when `lit` is
    // None, or absent from src while stemming from an optional
    // continuation, capture the rest.
    fn capture_to(src: &[String], start: usize, lit: Option<&str>) -> Option<usize> {
        match lit {
            None => Some(src.len()),
            Some(l) => {
                let mut depth = 0i32;
                let mut k = start;
                while k < src.len() {
                    let t = &src[k];
                    // the terminating literal is compared BEFORE it can
                    // change the depth (a ")" at depth 0 ends the capture)
                    if depth == 0 && lit_match(t, l) { return Some(k); }
                    if t == "(" { depth += 1; } else if t == ")" { depth -= 1; }
                    k += 1;
                }
                Some(src.len()) // terminator absent: capture the rest
            }
        }
    }
    // Match a pattern slice (with balanced groups) against src, returning
    // tokens consumed. Captures are pushed in pattern order.
    fn match_seq(pat: &[String], src: &[String], caps: &mut Vec<Capture>, restricted_exact: bool) -> Option<usize> {
        let mut si = 0usize;
        let mut pi = 0usize;
        while pi < pat.len() {
            let p = &pat[pi];
            if p == "[" {
                // balanced group
                let mut depth = 1;
                let mut j = pi + 1;
                while j < pat.len() && depth > 0 {
                    if pat[j] == "[" { depth += 1; } else if pat[j] == "]" { depth -= 1; }
                    j += 1;
                }
                if depth != 0 { return None; } // unbalanced pattern
                let inner = &pat[pi + 1..j - 1];
                // A lone optional identifier marker repeats over adjacent
                // identifiers (own oracle probes), collecting in one capture.
                if inner.len()==1 && inner[0].starts_with("<!") && inner[0].ends_with("!>") {
                    let start=si;
                    while si<src.len() && marker_ident(&src[si]) {si+=1;}
                    caps.push(Capture::from_tokens(&src[start..si]));pi=j;continue;
                }
                let mut gcaps: Vec<Capture> = Vec::new();
                match match_seq(inner, &src[si..], &mut gcaps, restricted_exact) {
                    Some(consumed) => {
                        si += consumed;
                        // Optional groups containing identifier/restricted markers
                        // repeat greedily, appending each marker capture in order.
                        if consumed>0 && inner.iter().any(|t|repeated_single_marker(t)) {
                            loop {
                                let mut more=Vec::new();
                                match match_seq(inner,&src[si..],&mut more, restricted_exact) {
                                    Some(n) if n>0 && more.len()==gcaps.len()=>{
                                        for (dst,value) in gcaps.iter_mut().zip(more) {
                                            if !value.is_empty(){if !dst.is_empty(){dst.text.push(' ');}dst.text.push_str(&value.text);dst.parts.extend(value.parts);}
                                        }
                                        si+=n;
                                    }
                                    _=>break,
                                }
                            }
                        }
                        caps.extend(gcaps);
                    }
                    None => {
                        // optional group absent: its markers capture as empty
                        fn markers(pat: &[String], caps: &mut Vec<Capture>) {
                            for t in pat {
                                if t == "[" || t == "]" { continue; }
                                if t.starts_with('<') && t.ends_with('>') { caps.push(Capture::empty()); }
                            }
                        }
                        markers(inner, caps);
                    }
                }
                pi = j;
            } else if p.starts_with('<') && p.ends_with('>') && p.contains(':') {
                let choices = restricted_alternatives(&p[1..p.len()-1])?;
                let choice = choices.iter().find(|tokens| !tokens.is_empty()
                    && si + tokens.len() <= src.len()
                    && tokens.iter().zip(&src[si..]).all(|(lit, word)| if restricted_exact { word.eq_ignore_ascii_case(lit) } else { lit_match(word, lit) }))?;
                caps.push(Capture::from_tokens(&src[si..si+choice.len()]));
                si += choice.len(); pi += 1;
            } else if p.starts_with("<!") && p.ends_with("!>") {
                if si>=src.len() || !marker_ident(&src[si]) {return None;}
                caps.push(Capture::from_tokens(&src[si..si+1]));si+=1;pi+=1;
            } else if p.starts_with("<*") && p.ends_with("*>") {
                // Wildcard consumes ALL remaining tokens, not up to a later
                // literal. A following required literal therefore cannot match.
                if si>=src.len(){return None;}
                caps.push(Capture::from_tokens(&src[si..]));si=src.len();pi+=1;
            } else if p.starts_with("<(") && p.ends_with(")>") {
                // <(x)> match marker: source must be a parenthesized
                // expression (probes b14/b16); capture the inner tokens
                if si >= src.len() || src[si] != "(" { return None; }
                let mut depth = 0i32;
                let mut k = si;
                while k < src.len() {
                    if src[k] == "(" { depth += 1; } else if src[k] == ")" { depth -= 1; if depth == 0 { break; } }
                    k += 1;
                }
                if k >= src.len() { return None; } // unbalanced
                caps.push(Capture::from_tokens(&src[si+1..k]));
                if caps.last().map(|c| c.is_empty()).unwrap_or(true) { return None; }
                si = k + 1;
                pi += 1;
            } else if p.starts_with('<') && p.ends_with('>') {
                // <x> or <x,...>: capture up to the next literal anywhere
                // ahead in the pattern (group brackets included)
                let lit = next_lit(pat, pi + 1);
                let end = capture_to(src, si, lit)?;
                caps.push(Capture::from_tokens(&src[si..end]));
                if caps.last().map(|c| c.is_empty()).unwrap_or(true) { return None; } // empty capture: no match
                si = end;
                pi += 1;
            } else {
                if si >= src.len() || !lit_match(&src[si], p) { return None; }
                si += 1;
                pi += 1;
            }
        }
        Some(si)
    }
    let mut caps: Vec<Capture> = Vec::new();
    let consumed = match_seq(pat, src, &mut caps, restricted_exact)?;
    if consumed != src.len() { return None; } // trailing tokens: no match
    Some(caps)
}


// Harbour result-side `[ ... ]` (e.g. the standard header's optional-color form): the bracketed
// part is emitted only when EVERY marker inside it is bound (its optional
// pattern clause matched); otherwise the whole group is dropped (probe
// b35). `bound` holds the lowercase result needles (`<x>`, `<(x)>`) of
// markers whose capture is non-empty.
// Harbour result-side `[ ... ]` (probes b35, b36a-d):
// - if the bracket contains at least one BOUND marker, the content is kept
//   and any UNBOUND markers inside it are individually removed (which can
//   leave syntax both compilers then reject, e.g. b36c: `+ <x> + <y>` with
//   <y> absent yields `+ 5 +`; Harbour E0030, our parse error);
// - if it contains NO bound marker (only unbound markers and/or literal
//   text), the whole bracket is dropped (b36b/b36d, the standard header's optional-color form
//   with the optional clause absent -> nothing, not even the comma).
// `bound` holds lowercase result needles (`<x>`, `<(x)>`, `<.x.>`) of markers
// whose capture is non-empty.
fn resolve_result_brackets(text: &str, bound: &std::collections::HashSet<String>) -> String {
    fn markers_of(s: &str) -> Vec<String> {
        let ic: Vec<char> = s.chars().collect();
        let mut v = Vec::new();
        let mut k = 0usize;
        while k < ic.len() {
            if ic[k] == '<' {
                if let Some(rel) = ic[k..].iter().position(|&c| c == '>') {
                    v.push(ic[k..=k + rel].iter().collect::<String>().to_lowercase());
                    k += rel + 1;
                    continue;
                }
            }
            k += 1;
        }
        v
    }
    let b: Vec<char> = text.chars().collect();
    let mut out = String::new();
    let mut i = 0usize;
    while i < b.len() {
        if b[i] == '[' {
            let mut depth = 1;
            let mut j = i + 1;
            while j < b.len() && depth > 0 {
                if b[j] == '[' { depth += 1; } else if b[j] == ']' { depth -= 1; }
                j += 1;
            }
            if depth != 0 {
                // unbalanced: leave untouched; downstream parsing reports it
                out.push('[');
                i += 1;
                continue;
            }
            let inner: String = b[i + 1..j - 1].iter().collect();
            let inner = resolve_result_brackets(&inner, bound);
            let ms = markers_of(&inner);
            if ms.iter().any(|m| bound.contains(m)) {
                // keep content; strip unbound markers individually
                let mut kept = inner.clone();
                for m in ms {
                    if !bound.contains(&m) {
                        // markers are matched case-insensitively
                        while let Some(p) = kept.to_lowercase().find(&m) {
                            kept = format!("{}{}", &kept[..p], &kept[p + m.len()..]);
                        }
                    }
                }
                out.push_str(&kept);
            }
            // else: no bound marker -> drop the whole bracket
            i = j;
        } else {
            out.push(b[i]);
            i += 1;
        }
    }
    out
}


// Exact-match rule removal for #uncommand / #untranslate (probes b37a-f):
// the pattern must match token by token (literal words case-insensitively,
// markers exactly) AND the result text must be identical (b37b: a
// different result removes nothing); one directive removes ONE instance of
// a duplicated rule (b37f); removing a never-defined rule is silent
// (b37e). Returns true when a rule was removed.
fn remove_rule_kind(cmds: &mut Vec<Cmd>, pattern: &[String], result: &str, translation: bool, exact: Option<bool>) -> bool {
    if let Some(pos) = cmds.iter().rposition(|c| {
        c.translation == translation && exact.map(|e|c.restricted_exact == e).unwrap_or(true) && c.pattern.len() == pattern.len()
            && c.pattern.iter().zip(pattern.iter()).all(|(a, b)| {
                let am = a.starts_with('<') && a.ends_with('>');
                let bm = b.starts_with('<') && b.ends_with('>');
                if am || bm { a == b } else { a.eq_ignore_ascii_case(b) }
            })
            && c.result == result
    }) {
        cmds.remove(pos);
        true
    } else {
        false
    }
}

fn plain_tail_translation(c:&Cmd)->bool{
 if !c.translation || c.pattern.len()!=3 || !marker_ident(&c.pattern[0]){return false;}
 let(a,b)=(&c.pattern[1],&c.pattern[2]);
 a.starts_with("<!") && a.ends_with("!>") && b.starts_with('<') && b.ends_with('>')
 && marker_ident(&b[1..b.len()-1])
 && c.result.trim()==format!("<{}>_<{}>",marker_name(&a[1..a.len()-1]),&b[1..b.len()-1])
}
fn plain_tail_prefix(t:&[String])->Option<usize>{
 fn expr(t:&[String],p:&mut usize,d:usize)->bool{
  if d>64 || !atom(t,p,d+1){return false;}
  while t.get(*p).map(|s|matches!(s.as_str(),"+"|"-"|"*"|"/"|"%"|"^"|"**")).unwrap_or(false){*p+=1;if !atom(t,p,d+1){return false;}}
  true
 }
 fn atom(t:&[String],p:&mut usize,d:usize)->bool{
  if d>64{return false;}let s=match t.get(*p){Some(s)=>s,None=>return false};
  if s=="+"||s=="-"{*p+=1;return atom(t,p,d+1);}
  if s=="("{*p+=1;if !expr(t,p,d+1)||t.get(*p).map(String::as_str)!=Some(")"){return false;}*p+=1;return true;}
  let id=marker_ident(s);if !id&&!s.bytes().all(|c|c.is_ascii_digit())&&!(s.len()>1&&((s.starts_with('"')&&s.ends_with('"'))||(s.starts_with('\'')&&s.ends_with('\'')))){return false;}
  *p+=1;
  if id&&t.get(*p).map(String::as_str)==Some("("){
   *p+=1;if t.get(*p).map(String::as_str)!=Some(")"){loop{if !expr(t,p,d+1){return false;}if t.get(*p).map(String::as_str)!=Some(","){break;}*p+=1;}}
   if t.get(*p).map(String::as_str)!=Some(")"){return false;}*p+=1;
  }true
 }
 let mut p=0;if !expr(t,&mut p,0){return None;}
 if let Some(next)=t.get(p){if !(marker_ident(next)||matches!(next.as_str(),","|")"|";")){return None;}}
 Some(p)
}
fn identifier_translation(c:&Cmd)->bool{
    c.translation && c.pattern.first().map(|t|!t.starts_with('<')).unwrap_or(false)
        && c.pattern.iter().skip(1).any(|t|t.starts_with("<!"))
        && c.pattern.iter().skip(1).all(|t|(t.starts_with("<!")&&t.ends_with("!>")) || marker_ident(t))
}
fn fixed_translation(c: &Cmd) -> bool {
    c.translation && c.pattern.iter().all(|p| p != "[" && p != "]" && !(p.starts_with('<') && p.ends_with('>')))
}
// New identifier captures enter inline mode only with no related rules.
fn active_fixed_translation(c: &Cmd, rules: &[Cmd], calls: &[Cmd]) -> bool {
    if identifier_translation(c)||plain_tail_translation(c){return !rules.iter().any(|other|other.rule_id!=c.rule_id&&c.pattern.first().zip(other.pattern.first()).map(|(a,b)|lit_match(a,b)||lit_match(b,a)).unwrap_or(false))&&!calls.iter().any(|other|c.pattern.first().zip(other.pattern.first()).map(|(a,b)|lit_match(a,b)||lit_match(b,a)).unwrap_or(false));}
    fixed_translation(c) && !rules.iter().filter(|other| other.translation && !fixed_translation(other)).chain(calls.iter()).any(|other| c.pattern.first().zip(other.pattern.first()).map(|(a,b)|lit_match(a,b)||lit_match(b,a)).unwrap_or(false))
}
fn expand_fixed_translations(text: &str, rules: &[Cmd], calls: &[Cmd], defs:&HashMap<String,Def>, allow_fixed:bool, line: usize) -> Result<String, String> {
    if !rules.iter().any(|c|active_fixed_translation(c,rules,calls)) { return Ok(text.to_string()); }
    let mut current = text.to_string(); let mut replacements = 0usize;
    for _ in 0..16 {
        if current.len() > 1_048_576 { return Err(format!("line {}: fixed translation output limit exceeded",line)); }
        let tokens = source_tokens(&current);
        let spans = source_spans(&current, &tokens).map_err(|e|format!("line {}: {}",line,e))?;
        let mut out = String::new(); let mut at = 0; let mut i = 0; let mut changed = false;
        while i < tokens.len() {
            let token = &tokens[i];
            if escape_literal_end(token,0)==Some(token.len()) || token.starts_with('"') || token.starts_with('\'') || (token.starts_with('[') && token.ends_with(']')) { i += 1; continue; }
            for c in rules.iter().filter(|c|plain_tail_translation(c)&&active_fixed_translation(c,rules,calls)){
                let head=if c.restricted_exact {tokens[i].eq_ignore_ascii_case(&c.pattern[0])}else{lit_match(&tokens[i],&c.pattern[0])};
                if !allow_fixed {continue;}
                if head && tokens.get(i+1).map(|t|marker_ident(t)).unwrap_or(false) && plain_tail_prefix(&tokens[i+2..]).is_none(){
                    return Err(format!("line {}: inline plain-tail expression outside bounded contract",line));
                }
            }
            let found = rules.iter().rev().find_map(|c|{
                if !active_fixed_translation(c,rules,calls)||(fixed_translation(c)&&!allow_fixed){return None;}
                if plain_tail_translation(c){
                    if i+2>=tokens.len() || !(if c.restricted_exact {tokens[i].eq_ignore_ascii_case(&c.pattern[0])}else{lit_match(&tokens[i],&c.pattern[0])}) || !marker_ident(&tokens[i+1]){return None;}
                    let n=plain_tail_prefix(&tokens[i+2..])?;
                    let slice=&tokens[i..i+2+n];
                    if !allow_fixed && slice.iter().any(|t|defs.contains_key(t)){return None;}
                    return Some((c,n+2,vec![Capture::from_tokens(&tokens[i+1..i+2]),Capture::from_tokens(&tokens[i+2..i+2+n])]));
                }
                if i+c.pattern.len()>tokens.len()||!c.pattern.iter().zip(&tokens[i..]).all(|(p,t)|if p.starts_with("<!")&&p.ends_with("!>"){marker_ident(t)}else if c.restricted_exact {t.eq_ignore_ascii_case(p)} else {lit_match(t,p)}){return None;}
                if !allow_fixed && tokens[i..i+c.pattern.len()].iter().any(|t|defs.contains_key(t)){return None;}
                let caps=c.pattern.iter().zip(&tokens[i..]).filter(|(p,_)|p.starts_with("<!")).map(|(_,t)|Capture::from_tokens(std::slice::from_ref(t))).collect();Some((c,c.pattern.len(),caps))
            });
            if let Some((rule,consumed,caps)) = found {
                replacements += 1;
                if replacements > 10000 { return Err(format!("line {}: fixed translation replacement limit exceeded",line)); }
                let (start,_) = spans[&(tokens[i].as_ptr() as usize)];
                let (_,end) = spans[&(tokens[i+consumed-1].as_ptr() as usize)];
                out.push_str(&current[at..start]);
                out.push_str(&render_command(rule,&caps,&current,&tokens,line)?);
                at=end; i+=consumed; changed=true;
            } else { i+=1; }
        }
        if !changed { return Ok(current); }
        out.push_str(&current[at..]); current=out;
    }
    Err(format!("line {}: fixed translation expansion too deep (recursive translate?)",line))
}


// Isolated identifier group or reduced VAR topology; never a global matcher.
fn single_identifier_group(c:&Cmd,source:&str,tokens:&[String],line:usize)->Option<Result<Option<String>,String>> {
    let plan=c.group_plan.as_ref()?;
    let identifier_only=c.pattern.len()==4&&c.pattern[1]=="["&&c.pattern[3]=="]"&&c.pattern[2].starts_with("<!");
    if !identifier_only&&(!(plan.reduced_var()||plan.var_variant()||plan.expression_root())||c.translation){return None;}
    if !plan.nodes.iter().any(|n|matches!(n,group_plan::Node::Optional{..})){return None;}
    if !tokens.first().map(|t|lit_match(t,&c.pattern[0])).unwrap_or(false){return None;}
    // Nested result groups stay wholly on the historical path.
    let mut depth=0;let mut q=None;let mut at=0;
    while at<c.result.len(){
        if q.is_none(){if let Some(end)=escape_literal_end(&c.result,at){at=end;continue;}}
        let ch=c.result.as_bytes()[at];
        if q==Some(ch){q=None;}else if q.is_none(){
            if ch==b'"'||ch==b'\''{q=Some(ch);}
            else if ch==b'['{depth+=1;if depth>1{return None;}}
            else if ch==b']'{depth-=1;}
        }
        at+=1;
    }

    let work=|| -> Result<Option<String>,String> {
        let spans=source_spans(source,tokens)?;
        let adjacent:Vec<bool>=tokens.iter().enumerate().map(|(i,t)|i>0&&spans[&(tokens[i-1].as_ptr()as usize)].1==spans[&(t.as_ptr()as usize)].0).collect();
        let matched=match plan.matches_source(tokens,c.restricted_exact,c.translation,&adjacent)?{Some(m)=>m,None=>return Ok(None)};
        let (staged,mut saved)=staged_result(&c.result,source)?;
        // The historical renderer substitutes inside quotes. Shield only this
        // new iteration path's source-result literals before delegating atoms.
        let mut text=String::new();let mut at=0;
        while at<staged.len(){
            if staged.as_bytes()[at]==b'<'{if let Some(n)=staged[at..].find('>'){let end=at+n+1;text.push_str(&staged[at..end]);at=end;continue;}}
            let escaped=escape_literal_end(&staged,at);
            let ch=staged.as_bytes()[at];
            let stop=if let Some(end)=escaped{Some(end)}else if ch==b'"'||ch==b'\''{staged[at+1..].find(ch as char).map(|n|at+n+2)}else{None};
            if let Some(end)=stop{
                let token=(0xe000..=0xf8ff).filter_map(char::from_u32).find(|ch|!staged.contains(*ch)&&!source.contains(*ch)&&!saved.iter().any(|(used,_)|used==ch)).ok_or("too many staged result literals")?;
                saved.push((token,staged[at..end].to_string()));text.push(token);at=end;
            }else{let ch=staged[at..].chars().next().unwrap();text.push(ch);at+=ch.len_utf8();}
        }
        // One-level result plan: strings and staged escaped brackets are data.
        let mut pieces:Vec<(bool,&str)>=Vec::new();let bytes=text.as_bytes();let mut cursor=0;let mut start=0;let mut group_start=None;let mut q=None;
        while cursor<bytes.len(){
            if q.is_none(){if let Some(end)=escape_literal_end(&text,cursor){cursor=end;continue;}}
            let ch=bytes[cursor];
            if q==Some(ch){q=None;cursor+=1;continue;}
            if q.is_some(){cursor+=1;continue;}
            if ch==b'"'||ch==b'\''{q=Some(ch);cursor+=1;continue;}
            if ch==b'['{
                if group_start.is_some(){return Err("nested result groups are outside the identifier iteration increment".into());}
                pieces.push((false,&text[start..cursor]));group_start=Some(cursor+1);
            }else if ch==b']'{
                let begin=group_start.take().ok_or("unbalanced result group")?;
                pieces.push((true,&text[begin..cursor]));start=cursor+1;
            }
            cursor+=1;
        }
        if group_start.is_some(){return Err("unbalanced result group".into());}
        pieces.push((false,&text[start..]));
        let atom_pattern:Vec<String>=std::iter::once(c.pattern[0].clone()).chain(plan.markers.iter().map(|(name,_)|c.pattern.iter().find(|token|token.starts_with('<')&&token.ends_with('>')&&marker_name(&token[1..token.len()-1]).eq_ignore_ascii_case(name)).unwrap().clone())).collect();
        let mut out=String::new();
        for (group,part) in pieces{
            let marker_ids:Vec<usize>=plan.markers.iter().enumerate().filter(|(_, (name,_))|[format!("<{}>",name),format!("#<{}>",name),format!("<({})>",name),format!("<\"{}\">",name),format!("<.{}.>",name),format!("<-{}->",name)].iter().any(|needle|!stringify_positions(part,needle).is_empty())).map(|(id,_)|id).collect();
            let iterations=match plan.result_iterations(&matched,&marker_ids,group){Ok(it)=>it,Err("repeated result marker outside associated group")=>return Ok(None),Err("multiple repeated result owners outside bounded plan")if plan.expression_root()=>return Ok(None),Err(e)=>return Err(e.into())};
            let flat=Cmd{rule_id:c.rule_id,group_plan:None,pattern:atom_pattern.clone(),result:part.into(),translation:false,restricted_exact:c.restricted_exact};
            for it in iterations{
                let mut caps=vec![Capture::empty();plan.markers.len()];
                for (id,(start,end)) in it.captures{caps[id]=Capture::from_tokens(&tokens[start..end]);}
                out.push_str(&render_command(&flat,&caps,source,tokens,line)?);
            }
        }
        if matched.consumed<tokens.len(){let end=spans[&(tokens[matched.consumed-1].as_ptr()as usize)].1;out.push_str(&source[end..]);}
        Ok(Some(unstage_result(&out,&saved)))
    };
    Some(work().map_err(|e|format!("line {}: {}",line,e)))
}
fn apply_commands(line: &str, cmds: &[Cmd], calls: &[Cmd], fixed_enabled: bool, line_no: usize) -> Result<Option<(String,u64)>, String> {
    let src = source_tokens(line);
    if src.is_empty() { return Ok(None); }
    // Harbour picks the MOST SPECIFIC matching rule (most literal words),
    // regardless of definition order (probes b31/b31b); ties keep the
    // LATEST definition (b47/b47b/b47c).
    let mut best: Option<(usize, usize)> = None; // (literal count, index)
    let mut best_caps: Vec<Capture> = Vec::new();
    let mut best_group: Option<Result<Option<String>,String>>=None;
    for (ci, c) in cmds.iter().enumerate() {
        if fixed_enabled && active_fixed_translation(c,cmds,calls) { continue; }
        let first = match c.pattern.first() { Some(f) => f, None => continue };
        if first.starts_with('<') { continue; }
        if !lit_match(&src[0], first) { continue; }
        let isolated=!cmds.iter().enumerate().any(|(oi,other)|oi!=ci && other.pattern.first().map(|word|lit_match(first,word)||lit_match(word,first)).unwrap_or(false))
            && !calls.iter().any(|other|other.pattern.first().map(|word|lit_match(first,word)||lit_match(word,first)).unwrap_or(false));
        let related:Vec<&Cmd>=cmds.iter().filter(|other|other.pattern.first().map(|word|lit_match(first,word)||lit_match(word,first)).unwrap_or(false)).collect();
        let family=related.len()==5&&related.iter().any(|other|other.group_plan.as_ref().map(|p|p.reduced_var()).unwrap_or(false))&&related.iter().all(|other|!other.translation&&other.group_plan.as_ref().map(|p|p.reduced_var()||p.var_variant()).unwrap_or(false))&&!calls.iter().any(|other|other.pattern.first().map(|word|lit_match(first,word)||lit_match(word,first)).unwrap_or(false));
        let family=family&&related.iter().filter(|c|c.group_plan.as_ref().map(|p|p.reduced_var()).unwrap_or(false)).count()==1&&related.iter().filter(|c|c.pattern.iter().any(|t|t=="IN")&&!c.pattern.iter().any(|t|t=="IS")).count()==1&&related.iter().filter(|c|c.pattern.iter().any(|t|t=="IS")&&!c.pattern.iter().any(|t|t=="IN"||t=="TO")).count()==1&&related.iter().filter(|c|c.pattern.iter().any(|t|t=="IS")&&c.pattern.iter().any(|t|t=="IN")).count()==1&&related.iter().filter(|c|c.pattern.iter().any(|t|t=="IS")&&c.pattern.iter().any(|t|t=="TO")).count()==1;
        if family{
            if let Some(at)=src.iter().enumerate().skip(2).find(|(_,t)|t.eq_ignore_ascii_case("AS")||t.eq_ignore_ascii_case("TYPE")).map(|(i,_)|i){
                let type_atom=src.get(at+1);
                let safe_atom=type_atom.map(|t|marker_ident(t)&&!["IN","IS","TO","AS","TYPE","INIT","ASSIGN"].iter().any(|w|t.eq_ignore_ascii_case(w))).unwrap_or(false);
                let safe_tail=src.get(at+2).map(|t|["IN","IS","TO","AS","TYPE","INIT","ASSIGN","EXPORTED","VISIBLE","PROTECTED","HIDDEN","READONLY","RO","PERSISTENT","PROPERTY","SYNC"].iter().any(|w|t.eq_ignore_ascii_case(w))).unwrap_or(true);
                if !safe_atom||!safe_tail{return Err(format!("line {}: overlapping VAR type expression outside bounded contract",line_no));}
            }
        }
        if let Some(result)=if isolated||family||c.group_plan.as_ref().map(|p|p.expression_root()).unwrap_or(false){single_identifier_group(c,line,&src,line_no)}else{None}{
            match result {Ok(None)=>continue,other=>{
                let lits=c.pattern.iter().filter(|t| !(t.starts_with('<')&&t.ends_with('>'))&&t.as_str()!="["&&t.as_str()!="]").count();
                if best.map(|(bl,_)|lits>=bl).unwrap_or(true){best=Some((lits,ci));best_group=Some(other);best_caps.clear();}
            }}
            continue;
        }
        if let Some(caps) = cmd_match(&c.pattern, &src, c.restricted_exact) {
            let lits = c.pattern.iter().filter(|t| !(t.starts_with('<') && t.ends_with('>')) && t.as_str() != "[" && t.as_str() != "]").count();
            // probes b47/b47b/b47c: equal literal counts keep the LATEST
            // definition (>= replaces the current winner with a later tie).
            if best.map(|(bl, _)| lits >= bl).unwrap_or(true) {
                best = Some((lits, ci));
                best_caps = caps;best_group=None;
            }
        }
    }
    if let Some((_, ci)) = best {
        if let Some(result)=best_group{return result.map(|value|value.map(|text|(text,cmds[ci].rule_id)));}
        let c = &cmds[ci];
        let caps = best_caps;
        return render_command(c, &caps, line, &src, line_no).map(|text|Some((text,c.rule_id)));
    }
    // A shared first keyword is not a rule match. Harbour leaves the
    // original statement for the parser when no complete pattern matches.
    Ok(None)
}

// Stringify syntax inside an existing result literal is ordinary literal data.
// Preserve its prior plain-marker substitution behavior rather than reparse it.
fn stringify_positions(text: &str, needle: &str) -> Vec<usize> {
    let b = text.as_bytes(); let n = needle.as_bytes();
    let mut quote = None; let mut positions = Vec::new(); let mut i = 0;
    while i < b.len() {
        if quote.is_none() {if let Some(end)=escape_literal_end(text,i){i=end;continue;}}
        if let Some(q) = quote { if b[i] == q { quote = None; } i += 1; continue; }
        if b[i] == b'"' || b[i] == b'\'' { quote = Some(b[i]); i += 1; continue; }
        if b[i..].len() >= n.len() && b[i..i+n.len()].eq_ignore_ascii_case(n) {
            positions.push(i); i += n.len();
        } else { i += 1; }
    }
    positions
}

fn render_command(c: &Cmd, caps: &[Capture], source: &str, tokens: &[String], line_no: usize) -> Result<String, String> {
        {
            // Resolve result-side [ ... ] groups BEFORE substituting: a
            // marker is bound exactly when its capture is non-empty (an
            // unmatched optional clause captures as empty by construction).
            let mut bound: std::collections::HashSet<String> = std::collections::HashSet::new();
            {
                let mut pi = 0usize;
                for t in &c.pattern {
                    if t.starts_with('<') && t.ends_with('>') {
                        let name = &t[1..t.len() - 1];
                        let is_paren = name.starts_with('(') && name.ends_with(')');
                        let inner = if is_paren { &name[1..name.len() - 1] } else { name };
                        let base = marker_name(inner);
                        if !caps[pi].is_empty() {
                            bound.insert(format!("<{}>", base.to_lowercase()));
                            bound.insert(format!("<({})>", base.to_lowercase()));
                            bound.insert(format!("<.{}.>", base.to_lowercase()));
                            bound.insert(format!("<-{}->", base.to_lowercase()));
                            bound.insert(format!("<\"{}\">", base.to_lowercase()));
                        }
                        pi += 1;
                    }
                }
            }
            let (staged, mut saved) = staged_result(&c.result, &caps.iter().map(|c| c.text.as_str()).collect::<Vec<_>>().join(" ")).map_err(|e| format!("line {}: {}", line_no, e))?;
            let mut out = resolve_result_brackets(&staged, &bound);
            let mut pi = 0usize;
            for t in &c.pattern {
                if t.starts_with('<') && t.ends_with('>') {
                    let name = &t[1..t.len() - 1];
                    // Harbour result-side markers use the plain name: a list
                    // captured as <x,...> is inserted via <x> (the oracle's `?` command translation); a
                    // parenthesized capture <(x)> is inserted via <x> plain or
                    // <(x)> re-parenthesized (probes b15-b17)
                    let is_paren = name.starts_with('(') && name.ends_with(')');
                    let inner = if is_paren { &name[1..name.len() - 1] } else { name };
                    let base = marker_name(inner);
                    if !is_paren {
                        let smart=format!("<({})>",base.to_lowercase());
                        let positions=stringify_positions(&out,&smart);
                        if !positions.is_empty() {
                            let mut groups:Vec<(bool,bool)>=Vec::new();let mut literal_optional=false;
                            for part in &c.pattern {
                                if part=="[" {groups.push((false,false));}
                                else if part=="]" {if let Some((literal,owns))=groups.pop(){literal_optional|=literal&&owns;}}
                                else {for (literal,owns) in &mut groups {
                                    if part==t {*owns=true;}
                                    if !(part.starts_with('<') && part.ends_with('>')) && tokens.iter().filter(|word|word.eq_ignore_ascii_case(part)).count()>1 {*literal=true;}
                                }}
                            }
                            if literal_optional {return Err(format!("line {}: smart stringify with literal-bearing optional groups is outside this increment",line_no));}
                            let fused_restricted=inner.contains(':') && !caps[pi].is_empty() && !restricted_alternatives(inner).map(|choices|
                                choices.iter().any(|choice|choice.len()==caps[pi].parts.len())).unwrap_or(false);
                            if (inner.starts_with('!') && caps[pi].parts.len()>1) || fused_restricted {
                                return Err(format!("line {}: smart stringify of repeated/disjoint captures is outside this increment",line_no));
                            }
                            let spans=source_spans(source,tokens).map_err(|e|format!("line {}: {}",line_no,e))?;
                            let value=if inner.contains(",...") || inner.starts_with('*') {
                                stringify_list_mode(&caps[pi],source,&spans,true)
                            } else {smart_stringify_capture(&caps[pi],source,&spans)}.map_err(|e|format!("line {}: {}",line_no,e))?;
                            let token=(0xe000..=0xf8ff).filter_map(char::from_u32).find(|ch|
                                !out.contains(*ch) && !source.contains(*ch) && !saved.iter().any(|(used,_)|used==ch))
                                .ok_or_else(||format!("line {}: too many staged tokens",line_no))?;
                            saved.push((token,value));let mut rebuilt=String::new();let mut at=0;
                            for k in positions {rebuilt.push_str(&out[at..k]);rebuilt.push(token);at=k+smart.len();}
                            rebuilt.push_str(&out[at..]);out=rebuilt;
                        }
                    }
                    // Stringify must run before plain substitution and retain
                    // source bytes,not the matcher's whitespace-normalized view.
                    for (stringify, normal) in [(format!("#<{}>", base.to_lowercase()), false), (format!("<\"{}\">", base), true)] {
                    let stringify_at = stringify_positions(&out, &stringify);
                    if !stringify_at.is_empty() {
                        let mut group = 0; let mut grouped_literal = false;
                        for token in &c.pattern {
                            if token == "[" { group += 1; }
                            else if token == "]" { group -= 1; }
                            else if group > 0 && !(token.starts_with('<') && token.ends_with('>')) { grouped_literal = true; }
                        }
                        if grouped_literal { return Err(format!("line {}: stringify with literal-bearing optional groups is outside this increment", line_no)); }
                        // Identifier, literal-restricted and rest-of-line captures retain
                        // source identities just like plain captures. Disjoint captures
                        // remain checked by stringify_capture below.
                        if inner.starts_with('(') {
                            return Err(format!("line {}: stringify of non-plain capture is outside this increment", line_no));
                        }
                        let spans = source_spans(source, tokens).map_err(|e| format!("line {}: {}", line_no, e))?;
                        let value = if normal && (inner.contains(",...") || inner.starts_with('*')) { stringify_list(&caps[pi],source,&spans).map_err(|e|format!("line {}: {}",line_no,e))? } else if normal && normal_stringify_macro(&caps[pi],source,&spans).is_some() { normal_stringify_macro(&caps[pi],source,&spans).unwrap() } else if normal && caps[pi].is_empty() { String::new() } else { stringify_capture(&caps[pi], source, &spans).map_err(|e| format!("line {}: {}", line_no, e))? };
                        // A resulting literal is data;later marker substitutions
                        // must not inspect marker-like text inside it.
                        let token = (0xe000..=0xf8ff).filter_map(char::from_u32).find(|ch|
                            !out.contains(*ch) && !source.contains(*ch) && !saved.iter().any(|(used, _)|used==ch))
                            .ok_or_else(|| format!("line {}: too many staged tokens", line_no))?;
                        saved.push((token, value));
                        let value = token.to_string();
                        let mut rebuilt = String::new(); let mut at = 0;
                        for k in stringify_at {
                            rebuilt.push_str(&out[at..k]); rebuilt.push_str(&value); at = k + stringify.len();
                        }
                        rebuilt.push_str(&out[at..]); out = rebuilt;
                    }
                    }
                    for (needle, insertion) in [
                        (format!("<{}>", base.to_lowercase()), caps[pi].text.clone()),
                        (format!("<({})>", base.to_lowercase()), format!("( {} )", caps[pi])),
                        // Logical result is capture presence, not evaluation.
                        // Emit one atomic dotted literal,without changing the
                        // existing general capture-token reemission path.
                        (format!("<.{}.>", base.to_lowercase()),
                         if caps[pi].is_empty() { ".F.".to_string() } else { ".T.".to_string() }),
                        // Null result contributes binding to optional groups,
                        // but contributes no bytes whether bound or absent.
                        (format!("<-{}->", base.to_lowercase()), String::new()),
                    ] {
                        let low = out.to_lowercase();
                        let mut rebuilt = String::new();
                        let mut at = 0usize;
                        while let Some(k) = low[at..].find(&needle) {
                            rebuilt.push_str(&out[at..at + k]);
                            rebuilt.push_str(&insertion);
                            at += k + needle.len();
                        }
                        rebuilt.push_str(&out[at..]);
                        out = rebuilt;
                    }
                    pi += 1;
                }
            }
            return Ok(unstage_result(&out, &saved));
        }

}

// Backtracking is bounded to call-form rules and balanced captured expressions.
// Optional groups must leave the following ')' available to the outer pattern.
fn call_match(pattern: &[String], source: &[String]) -> Option<Vec<Capture>> {
    fn seq(p: &[String], src: &[String], budget: &mut usize) -> Option<Vec<Capture>> {
        if *budget == 0 { return None; } *budget -= 1;
        if p.is_empty() { return if src.is_empty() { Some(Vec::new()) } else { None }; }
        if p[0] == "[" {
            let mut d = 1; let mut end = 1;
            while end < p.len() && d > 0 {
                if p[end] == "[" { d += 1; } if p[end] == "]" { d -= 1; } end += 1;
            }
            if d != 0 { return None; }
            for n in (0..=src.len()).rev() {
                if let Some(mut caps) = seq(&p[1..end-1], &src[..n], budget) {
                    if let Some(tail) = seq(&p[end..], &src[n..], budget) { caps.extend(tail); return Some(caps); }
                }
            }
            let mut caps: Vec<Capture> = p[1..end-1].iter().filter(|t| t.starts_with('<') && t.ends_with('>')).map(|_| Capture::empty()).collect();
            caps.extend(seq(&p[end..], src, budget)?); return Some(caps);
        }
        if p[0].starts_with('<') && p[0].ends_with('>') {
            for n in (1..=src.len()).rev() {
                let mut d = 0i32; let mut valid = true;
                for t in &src[..n] {
                    if t == "(" || t == "[" || t == "{" { d += 1; }
                    if t == ")" || t == "]" || t == "}" { d -= 1; }
                    if d < 0 || (t == "," && d == 0 && !p[0].contains(",...")) { valid = false; break; }
                }
                if valid && d == 0 {
                    // Marker restrictions keep their established semantics;
                    // only plain/list captures use the expression boundary above.
                    let marker = &p[0];
                    if (marker.starts_with("<!") && (n != 1 || !marker_ident(&src[0])))
                        || (marker.contains(':') && !restricted_alternatives(&marker[1..marker.len()-1]).map(|choices| choices.iter().any(|c| c.len()==n && c.iter().zip(src).all(|(a,b)|a.eq_ignore_ascii_case(b)))).unwrap_or(false))
                        || marker.starts_with("<*") || marker.starts_with("<(") { continue; }
                    if let Some(mut tail) = seq(&p[1..], &src[n..], budget) {
                        tail.insert(0, Capture::from_tokens(&src[..n])); return Some(tail);
                    }
                }
            }
            return None;
        }
        if src.first().map(|t| t.eq_ignore_ascii_case(&p[0])).unwrap_or(false) { seq(&p[1..], &src[1..], budget) } else { None }
    }
    seq(pattern, source, &mut 10000)
}

// Scoped balanced call-form translations. Preserve the surrounding source
// bytes; only a complete matched call is replaced. Latest matching rule wins.
fn expand_call_rules(text: &str, pp: &Pp, line: usize, depth: usize) -> Result<String, String> {
    if depth > 16 { return Err(format!("line {}: translation expansion too deep (recursive translate?)", line)); }
    let b = text.as_bytes();
    let mut out = String::new();
    let mut i = 0;
    while i < b.len() {
        if let Some(end)=escape_literal_end(text,i) {out.push_str(&text[i..end]);i=end;continue;}
        if b[i] == b'"' || b[i] == b'\'' || (b[i]==b'[' && bracket_literal_start(text,i)) {
            let q = if b[i]==b'[' {b']'}else{b[i]}; let start = i; i += 1;
            while i < b.len() && b[i] != q { i += 1; }
            if i < b.len() { i += 1; }
            out.push_str(&text[start..i]); continue;
        }
        if b[i].is_ascii_alphabetic() || b[i] == b'_' {
            let start = i; i += 1;
            while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') { i += 1; }
            let name = &text[start..i];
            let mut k = i; while k < b.len() && b[k].is_ascii_whitespace() { k += 1; }
            if k < b.len() && b[k] == b'(' {
                let mut level = 1; let mut q = None; let mut end = k + 1;
                while end < b.len() && level > 0 {
                    let c = b[end];
                    if q.is_none() {if let Some(stop)=escape_literal_end(text,end) {end=stop;continue;}}
                    if q == Some(c) { q = None; }
                    else if q.is_none() {
                        if c == b'"' || c == b'\'' { q = Some(c); }
                        else if c==b'[' && bracket_literal_start(text,end) {q=Some(b']');}
                        else if c == b'(' { level += 1; }
                        else if c == b')' { level -= 1; }
                    }
                    end += 1;
                }
                if level == 0 {
                    let call = &text[start..end]; let tokens = source_tokens(call);
                    let mut replacement = None;
                    for rule in pp.call_rules.iter().rev() {
                        if !rule.pattern.first().map(|p| p.eq_ignore_ascii_case(name)).unwrap_or(false) { continue; }
                        if let Some(caps) = call_match(&rule.pattern, &tokens) {
                            let markers: Vec<&String> = rule.pattern.iter().filter(|p| p.starts_with('<') && p.ends_with('>')).collect();
                            let valid = markers.iter().zip(caps.iter()).all(|(marker, cap)| {
                                if marker.contains(",...") { return true; }
                                let mut nesting = 0;
                                for t in source_tokens(&cap.text) {
                                    if t == "(" || t == "[" || t == "{" { nesting += 1; }
                                    if t == ")" || t == "]" || t == "}" { nesting -= 1; }
                                    if t == "," && nesting == 0 { return false; }
                                }
                                true
                            });
                            if valid { replacement = Some(render_command(rule, &caps, call, &tokens, line)?); break; }
                        }
                    }
                    if let Some(value) = replacement {
                        let value = expand(&value, &pp.defs, line)?;
                        out.push_str(&expand_call_rules(&value, pp, line, depth + 1)?);
                    } else {
                        out.push_str(&text[start..k+1]);
                        out.push_str(&expand_call_rules(&text[k+1..end-1], pp, line, depth+1)?);
                        out.push(')');
                    }
                    i = end; continue;
                }
            }
            out.push_str(name); continue;
        }
        let c = text[i..].chars().next().unwrap(); out.push(c); i += c.len_utf8();
    }
    Ok(out)
}

// `#define NAME body` or `#define NAME(p1, p2) body`; the '(' must touch the
// name to make it function-like.
pub fn parse_define(arg: &str, line: usize) -> Result<(String, Vec<String>, String, bool), String> {
    let bytes = arg.as_bytes();
    let mut i = 0usize;
    while i < bytes.len() && ((bytes[i] as char).is_ascii_alphanumeric() || bytes[i] == b'_') { i += 1; }
    if i == 0 { return Err(format!("line {}: #define needs a name", line)); }
    let name = arg[..i].to_string();
    if i < bytes.len() && bytes[i] == b'(' {
        let close = arg[i..].find(')').ok_or_else(|| format!("line {}: unterminated parameter list in #define", line))? + i;
        let plist = &arg[i + 1..close];
        let params: Vec<String> = if plist.trim().is_empty() {
            Vec::new()
        } else {
            plist.split(',').map(|p| p.trim().to_string()).collect()
        };
        if params.iter().any(|p| p.is_empty()) {
            return Err(format!("line {}: empty parameter name in #define", line));
        }
        return Ok((name, params.clone(), arg[close + 1..].trim().to_string(), true));
    }
    let body = arg[i..].trim().to_string();
    Ok((name, Vec::new(), body, false))
}


// Harbour comment forms (oracle family hk211, own probes, no Harbour code):
// `//` and `&&` run to end of line; `*` as the first non-whitespace
// character comments the whole line (leading whitespace allowed, hk211b);
// `/* ... */` blocks may sit mid-line (hk211c) and span lines (hk211f), do
// NOT nest (hk211: the first `*/` closes the block), and code may follow
// the closing `*/` on the same line (hk211g). Markers inside string
// literals are data (hk211g). An unterminated block at EOF is a compile
// error (hk211h, Harbour E0023); the line cited is the opening line.
fn strip_line(raw: &str, in_block: &mut bool, block_line: &mut usize, line: usize) -> String {
    let t = raw.trim_start();
    if !*in_block && t.starts_with('*') {
        return String::new();
    }
    let mut out = String::with_capacity(raw.len());
    let mut it = raw.chars().peekable();
    let mut in_str: Option<char> = None;
    while let Some(c) = it.next() {
        if !*in_block && in_str.is_none() && (c=='e'||c=='E') && it.peek()==Some(&'"') {
            out.push(c);out.push(it.next().unwrap());
            while let Some(ch)=it.next(){out.push(ch);if ch=='\\'{if let Some(next)=it.next(){out.push(next);}}else if ch=='"'{break;}}
            continue;
        }
        if *in_block {
            if c == '*' && it.peek() == Some(&'/') {
                it.next();
                *in_block = false;
            }
            continue;
        }
        match in_str {
            Some(q) => {
                out.push(c);
                if c == q {
                    in_str = None;
                }
            }
            None => match c {
                '[' if bracket_literal_start(&out,out.len()) => {in_str=Some(']');out.push(c);}
                '"' | '\'' => {
                    in_str = Some(c);
                    out.push(c);
                }
                '/' => {
                    if it.peek() == Some(&'/') {
                        break;
                    }
                    if it.peek() == Some(&'*') {
                        it.next();
                        *in_block = true;
                        *block_line = line;
                    } else {
                        out.push(c);
                    }
                }
                '&' => {
                    if it.peek() == Some(&'&') {
                        break;
                    }
                    out.push(c);
                }
                _ => out.push(c),
            },
        }
    }
    out
}

// Physical trailing semicolons are continuation markers, consumed earlier.
// Remaining unquoted semicolons separate statements, including macro results.
fn split_statements(text: &str) -> Vec<&str> {
    // SET PATH's standard-header wildcard capture includes a bare semicolon list.
    let mut rem=text.trim_start();let mut path_command=true;
    for keyword in ["set","path","to"] {
        let mut words=rem.splitn(2,char::is_whitespace);
        if !words.next().map(|v|v.eq_ignore_ascii_case(keyword)).unwrap_or(false){path_command=false;break;}
        rem=words.next().unwrap_or("").trim_start();
    }
    if path_command && !rem.starts_with(['(', '\"', '\'', '[']) {return vec![text];}
    let mut q = None;
    let mut start = 0;
    let mut parts = Vec::new(); let mut escape_until=0;
    for (i,c) in text.char_indices() {
        if i<escape_until {continue;}
        if q.is_none() {if let Some(end)=escape_literal_end(text,i){escape_until=end;continue;}}
        if let Some(v) = q { if c == v { q = None; } }
        else if c == '\'' || c == '"' { q = Some(c); }
        else if c=='[' && bracket_literal_start(text,i) {q=Some(']');}
        else if c == ';' { parts.push(&text[start..i]); start = i+1; }
    }
    parts.push(&text[start..]);
    parts
}

fn read_source(path: &str) -> Result<String, String> {
    if let Some(nm) = path.strip_prefix("builtin:") {
        if !std::path::Path::new(path).exists() {
            return hdr_builtin::builtin_header(nm).ok_or_else(|| format!("cannot read {}", path));
        }
    }
    fs::read_to_string(path).map_err(|e| format!("cannot read {}: {}", path, e))
}

pub fn process(path: &str, pp: &mut Pp, out: &mut String, depth: usize) -> Result<(), String> {
    if depth > 16 { return Err("too many nested #include levels".to_string()); }
    let text = read_source(path)?;
    let mut conds: Vec<Cond> = Vec::new();
    let mut emitting = true;
    // Harbour line continuation (probes b39/b39e, oracles hk357-hk368):
    // a line whose last non-whitespace character is a `;` OUTSIDE any
    // string literal joins with the next line. Only COMMENTS may follow
    // the `;` - hk362 measures `; // comment` joining (prints 3), hk367
    // measures `; /* block */` joining, even a MULTI-LINE block comment
    // with code after its close; hk368 measures CODE after the `;` as a
    // Harbour E0030 syntax error for an INCOMPLETE first expression.
    // Complete statements separated by semicolons are supported below.
    // (The old b39c probe claimed even a
    // comment blocked the join; hk362/hk367 on the pinned hbmk2 supersede
    // it - the original probe text was lost to a sandbox wipe, so the
    // fresh oracles are the record.) Comments are stripped before this
    // check, so a stripped line ending in `;` had only ws/comments after
    // it. The join inserts a space: tokens never merge across the break
    // (hk363: `ab;` + `c` is NOT `abc`). The joined statement reports its
    // first line's number.
    let raws: Vec<&str> = text.lines().collect();
    // Strip comments before any directive or continuation processing, the
    // same point Harbour's own reader drops them. Line count is preserved
    // (a stripped line keeps its newline) so reported line numbers stay put.
    let mut in_block = false;
    let mut block_line = 0usize;
    let mut stripped: Vec<String> = Vec::with_capacity(raws.len());
    // Bare source TEXT is a physical-line literal stream. Classify before
    // stripping comments: comment/directive/continuation markers in its body
    // are DATA. The mode is file-local; generated or argument forms stay
    // outside this increment. 1=open, 2=literal body, 3=close.
    let mut text_lines = vec![0u8; raws.len()];
    let mut text_start: Option<usize> = None;
    for (idx, raw) in raws.iter().enumerate() {
        if text_start.is_some() {
            let mut block = false;
            let mut opening = 0;
            let end = strip_line(raw, &mut block, &mut opening, idx + 1);
            if !block && end.trim().eq_ignore_ascii_case("ENDTEXT") {
                text_lines[idx] = 3;
                text_start = None;
            } else {
                text_lines[idx] = 2;
            }
            stripped.push(String::new());
        } else {
            let line = strip_line(raw, &mut in_block, &mut block_line, idx + 1);
            if !in_block && line.trim().eq_ignore_ascii_case("TEXT") {
                text_lines[idx] = 1;
                text_start = Some(idx + 1);
            }
            stripped.push(line);
        }
    }
    if let Some(line) = text_start {
        return Err(format!("line {}: unterminated TEXT literal stream (missing ENDTEXT in this file)", line));
    }
    if in_block {
        return Err(format!("line {}: unterminated /* */ comment", block_line));
    }
    let mut li = 0usize;
    while li < raws.len() {
        let line = li + 1;
        if text_lines[li] != 0 {
            if emitting && text_lines[li] == 1 {
                // Do not silently bypass a user replacement for the command.
                // This bounded native route owns only the default bare form.
                if pp.defs.keys().any(|key| key.eq_ignore_ascii_case("TEXT"))
                    || !pp.cmds.is_empty() || !pp.call_rules.is_empty() {
                    return Err(format!("line {}: bare TEXT with custom macro/command/translation rules is not in this increment", line));
                }
                pp.has_bare_text = true;
            }
            if emitting && text_lines[li] == 2 {
                if raws[li].chars().any(|c| c.is_control()) || raws[li].len() > 79 {
                    return Err(format!("line {}: TEXT literal lines with control bytes or more than 79 UTF-8 bytes require terminal presentation semantics outside this increment", line));
                }
                out.push_str("? ");
                out.push_str(&quote_literal(raws[li]));
                out.push('\n');
                pp.origins.push((path.to_string(), line));
                pp.end_lines.push(line);
            }
            li += 1;
            continue;
        }
        let mut joined = stripped[li].clone();
        loop {
            let mut in_str = false;
            let mut q = '"';
            let mut last_non_ws: Option<char> = None;
            let mut escape_until=0;
            for (at,ch) in joined.char_indices() {
                if at<escape_until {continue;}
                if !in_str {if let Some(end)=escape_literal_end(&joined,at){escape_until=end;last_non_ws=Some('"');continue;}}
                if in_str {
                    if ch == q { in_str = false; }
                } else if ch == '"' || ch == '\'' || (ch=='[' && bracket_literal_start(&joined,at)) {
                    in_str = true; q = if ch=='[' {']'}else{ch};
                }
                if !ch.is_whitespace() { last_non_ws = Some(ch); }
            }
            if in_str || last_non_ws != Some(';') { break; }
            if li + 1 >= raws.len() { break; } // Harbour accepts a final separator at EOF (hk482).
            // Consume exactly the final continuation marker, after whitespace.
            // Earlier semicolons remain statement separators in the result.
            while joined.ends_with(|c: char| c.is_whitespace()) { joined.pop(); }
            joined.pop();
            joined.push(' ');
            li += 1;
            if text_lines[li] != 0 {
                return Err(format!("line {}: a continuation into TEXT is not in this increment", line));
            }
            joined.push_str(stripped[li].trim_start());
        }
        let raw = joined.as_str();
        let t = raw.trim_start();
        if !t.starts_with('#') {
            if emitting {
                let mut pending:std::collections::VecDeque<(String,usize,Vec<u64>)>=split_statements(t).into_iter().map(|s|(s.to_string(),0,Vec::new())).collect();
                let mut rescan_budget=10000usize;let mut emitted_bytes=0usize;
                'work: while let Some((statement,inherited_depth,mut provenance))=pending.pop_front() {
                    if rescan_budget==0{return Err(format!("line {}: command rescan budget exceeded",line));}rescan_budget-=1;
                    // Match each source statement separately. Expansion can
                    // itself emit separators; split again only after expansion.
                    let mut cur = statement.trim().to_string();
                    let mut depth = inherited_depth;
                    loop {
                        let directive=cur.trim_start().to_ascii_uppercase();
                        if directive.starts_with("#COMMAND ")||directive.starts_with("#XCOMMAND "){break;}
                        let parts=split_statements(&cur);
                        if parts.len()>1{
                            if pending.len()+parts.len()>10000{return Err(format!("line {}: command rescan queue exceeded",line));}
                            for part in parts.into_iter().rev(){pending.push_front((part.to_string(),depth,provenance.clone()));}
                            continue 'work;
                        }
                        if cur.trim_start().starts_with('#'){break;}
                        let early_calls=expand_call_rules(&cur,pp,line,0)?;
                        if early_calls!=cur{
                            if early_calls.len()>1_048_576{return Err(format!("line {}: command output limit exceeded",line));}
                            if rescan_budget==0{return Err(format!("line {}: command rescan budget exceeded",line));}rescan_budget-=1;
                            cur=early_calls;continue;
                        }
                        let aliases=identifier_aliases(&pp.defs);
                        let expanded_macros=expand(&cur,&aliases,line)?;
                        if expanded_macros!=cur{
                            if expanded_macros.len()>1_048_576{return Err(format!("line {}: command output limit exceeded",line));}
                            cur=expanded_macros;
                            continue;
                        }
                        let fixed_enabled=expand(&cur,&pp.defs,line).map(|expanded|expanded==cur).unwrap_or(false);
                        cur = expand_fixed_translations(&cur,&pp.cmds,&pp.call_rules,&pp.defs,fixed_enabled,line)?;
                        match apply_commands(&cur, &pp.cmds, &pp.call_rules, fixed_enabled, line)? {
                            Some((x,rule_id)) => {
                                provenance.push(rule_id);
                                if x.len()>1_048_576{return Err(format!("line {}: command output limit exceeded",line));}
                                depth += 1;
                                if depth > 16 { return Err(format!("line {}: command expansion too deep (recursive command?)", line)); }
                                cur = x;
                            }
                            None => break,
                        }
                    }
                    // Generated command factories can emit several definitions.
                    // Only a doubled separator followed by another command
                    // directive ends this definition; ordinary body semicolons
                    // belong to the newly registered rule.
                    if cur.trim_start().starts_with('#') {
                        let mut pending = cur.as_str();
                        loop {
                            let mut quote = None;
                            let split = pending.char_indices().find_map(|(i, ch)| {
                                if let Some(q) = quote {
                                    if ch == q { quote = None; }
                                    return None;
                                }
                                if ch == '\'' || ch == '"' { quote = Some(ch); return None; }
                                if ch != ';' { return None; }
                                let tail = pending[i+1..].trim_start().to_ascii_uppercase();
                                if tail.starts_with("#COMMAND ") || tail.starts_with("#XCOMMAND ") { Some(i) } else { None }
                            });
                            let (part, rest) = match split {
                                Some(i) => (&pending[..i], Some(&pending[i+1..])),
                                None => (pending, None),
                            };
                            if !register_command(part, pp, line)? {
                                let rest=part.trim().strip_prefix('#').unwrap_or("").trim_start();
                                let end=rest.find(char::is_whitespace).unwrap_or(rest.len());
                                let (directive,arg)=(&rest[..end].to_ascii_uppercase(),rest[end..].trim());
                                if directive=="UNDEF"{pp.defs.remove(arg);}
                                else if directive=="DEFINE"{let(name,params,body,funclike)=parse_define(arg,line)?;pp.defs.insert(name,Def{params,funclike,body});}
                                else{return Err(format!("line {}: generated directive outside command/xcommand scope", line));}
                            }
                            if let Some(next) = rest { pending = next; } else { break; }
                        }
                        continue;
                    }
                    let expanded = expand(&cur, &pp.defs, line)?;
                    let expanded = expand_call_rules(&expanded, pp, line, 0)?;
                    for part in split_statements(&expanded) {
                        for _ in 0..part.split('\n').count() {
                            pp.origins.push((path.to_string(), line));
                            pp.end_lines.push(li + 1);
                        }
                        emitted_bytes=emitted_bytes.checked_add(part.len()).ok_or_else(||format!("line {}: command output limit exceeded",line))?;
                        if emitted_bytes>1_048_576{return Err(format!("line {}: command output limit exceeded",line));}
                        out.push_str(part);
                        out.push('\n');
                    }
                }
            }
            li += 1;
            continue;
        }
        let rest = t[1..].trim_start();
        let end = rest.find(|c: char| c.is_whitespace() || c == '(').unwrap_or(rest.len());
        let (dir, arg) = (rest[..end].to_uppercase(), rest[end..].trim().to_string());
        match dir.as_str() {
            "DEFINE" => {
                if emitting {
                    let (name, params, body, funclike) = parse_define(&arg, line)?;
                    pp.defs.insert(name, Def { params, funclike, body });
                }
            }
            "COMMAND" | "XCOMMAND" => {
                if emitting {
                    let arrow = arg.find("=>").ok_or_else(|| format!("line {}: #{} needs `pattern => result`", line, dir.to_lowercase()))?;
                    let pattern = cmd_tokens(arg[..arrow].trim());
                    // An empty RESULT is legal (probe b40: the statement is
                    // deleted); an empty pattern is not.
                    if pattern.is_empty() {
                        return Err(format!("line {}: #{} needs `pattern => result`", line, dir.to_lowercase()));
                    }
                    validate_markers(&pattern, line)?;
                    let result = arg[arrow + 2..].trim().to_string();
                    validate_result_markers(&pattern, &result, line, false)?;
                    let rule_id=pp.next_rule_id;pp.next_rule_id+=1;pp.cmds.push(Cmd {rule_id, group_plan:group_plan::Plan::parse(&pattern), pattern, result, translation: false, restricted_exact: dir.starts_with('X') });
                }
            }
            "TRANSLATE" | "XTRANSLATE" => {
                if emitting {
                    let arrow = arg.find("=>").ok_or_else(|| format!("line {}: #translate needs `pattern => result`", line))?;
                    let pat = arg[..arrow].trim();
                    let result = arg[arrow + 2..].trim().to_string();
                    match parse_define(pat, line) {
                        // Call form NAME( <p>, ... ) => body: exactly a
                        // function-like define (inline use in expressions).
                        Ok((_, params, _, _)) if !(params.is_empty() && !pat.contains('(')) => {
                            let pattern = cmd_tokens(pat);
                            validate_markers(&pattern, line)?;
                            validate_result_markers(&pattern, &result, line, true)?;
                            let rule_id=pp.next_rule_id;pp.next_rule_id+=1;pp.call_rules.push(Cmd {rule_id, group_plan:group_plan::Plan::parse(&pattern), pattern, result, translation: false, restricted_exact: dir.starts_with('X') });
                        }
                        // Non-call form: statement-start rule, same machinery
                        // as #command (probes b19-b21: Harbour applies it at
                        // statement start - and after its own `?` command via
                        // standard-header chaining, which this PoC does not emulate -
                        // but rejects it inside an expression, E0030).
                        _ => {
                            // Empty result is legal here too (probe b44).
                            let pattern = cmd_tokens(pat);
                            if pattern.is_empty() {
                                return Err(format!("line {}: #translate needs `pattern => result`", line));
                            }
                            validate_markers(&pattern, line)?;
                            validate_result_markers(&pattern, &result, line, false)?;
                            let rule_id=pp.next_rule_id;pp.next_rule_id+=1;pp.cmds.push(Cmd {rule_id, group_plan:group_plan::Plan::parse(&pattern), pattern, result, translation: true, restricted_exact: dir.starts_with('X') });
                        }
                    }
                }
            }
            "UNCOMMAND" | "UXCOMMAND" => {
                if emitting {
                    let arrow = arg.find("=>").ok_or_else(|| format!("line {}: #{} needs `pattern => result`", line, dir.to_lowercase()))?;
                    let pattern = cmd_tokens(arg[..arrow].trim());
                    let result = arg[arrow + 2..].trim().to_string();
                    remove_rule_kind(&mut pp.cmds, &pattern, &result, false, None);
                }
            }
            "UNTRANSLATE" | "UXTRANSLATE" | "XUNTRANSLATE" => {
                if emitting {
                    let arrow = arg.find("=>").ok_or_else(|| format!("line {}: #untranslate needs `pattern => result`", line))?;
                    let pat = arg[..arrow].trim();
                    let result = arg[arrow + 2..].trim().to_string();
                    match parse_define(pat, line) {
                        // Call form: the rule lives in the define table;
                        // name, parameter names and body must all match.
                        Ok((_, params, _, _)) if !(params.is_empty() && !pat.contains('(')) => {
                            let pattern = cmd_tokens(pat);
                            let exact = dir != "UNTRANSLATE";
                            if let Some(i) = pp.call_rules.iter().rposition(|c| c.restricted_exact == exact
                                && c.pattern == pattern && c.result == result) {
                                pp.call_rules.remove(i);
                            }
                        }
                        _ => {
                            let pattern = cmd_tokens(pat);
                            remove_rule_kind(&mut pp.cmds, &pattern, &result, true, if dir == "UXTRANSLATE" { None } else { Some(dir != "UNTRANSLATE") });
                        }
                    }
                }
            }
            "UNDEF" => { if emitting { pp.defs.remove(&arg); } }
            "IFDEF" | "IFNDEF" => {
                let has = pp.defs.contains_key(&arg);
                let cond = if dir == "IFDEF" { has } else { !has };
                let act = emitting && cond;
                conds.push(Cond { active: act, taken: cond });
                emitting = act;
            }
            "IF" => {
                let cond = if emitting { eval_if(&arg, &pp.defs, line)? } else { false };
                let act = emitting && cond;
                conds.push(Cond { active: act, taken: cond && emitting });
                emitting = act;
            }
            "ELIF" => {
                if conds.is_empty() { return Err(format!("line {}: #elif without #if", line)); }
                let parent = conds[..conds.len() - 1].iter().all(|x| x.active);
                let taken = conds.last().map(|c| c.taken).unwrap_or(false);
                let cond = if parent && !taken { eval_if(&arg, &pp.defs, line)? } else { false };
                let c = conds.last_mut().unwrap();
                c.active = parent && !taken && cond;
                c.taken = taken || cond;
                emitting = c.active;
            }
            "ELSE" => {
                if conds.is_empty() { return Err(format!("line {}: #else without #if", line)); }
                let parent = conds[..conds.len() - 1].iter().all(|x| x.active);
                let c = conds.last_mut().unwrap();
                c.active = parent && !c.taken;
                c.taken = true;
                emitting = c.active;
            }
            "ENDIF" => {
                conds.pop().ok_or_else(|| format!("line {}: #endif without #if", line))?;
                emitting = conds.iter().all(|c| c.active);
            }
            "INCLUDE" => {
                if emitting {
                    // Probe b38: the angle form <file> searches the -I paths
                    // ONLY (Harbour F0029 without -I, even in the same
                    // directory); the quoted form checks the including
                    // file's directory first, then the -I paths.
                    let angle = arg.starts_with('<') && arg.ends_with('>');
                    let name = if angle {
                        arg[1..arg.len() - 1].trim().to_string()
                    } else {
                        arg.trim_matches(|c| c == '"' || c == '\'').to_string()
                    };
                    // hbclass.ch declares Harbour's OWN class syntax for
                    // the preprocessor. Classes are NATIVE in this
                    // compiler, so the header is a no-op here (never read,
                    // never needed on the -I paths): the same .prg compiles
                    // against real Harbour (which needs it) and hbc.
                    // hbclass.ch declares Harbour's OWN class syntax for
                    // the preprocessor. Classes are NATIVE in this
                    // compiler, so the header is a no-op here (never read,
                    // never needed on the -I paths): the same .prg compiles
                    // against real Harbour (which needs it) and hbc.
                    let skip = name.rsplit('/').next().unwrap_or(&name).eq_ignore_ascii_case("hbclass.ch");
                    let parent_dir = std::path::Path::new(path).parent().map(|p| p.to_path_buf()).filter(|p| !p.as_os_str().is_empty()).unwrap_or_else(|| std::path::PathBuf::from("."));
                    let mut cands: Vec<String> = Vec::new();
                    if !angle { cands.push(format!("{}/{}", parent_dir.display(), name)); }
                    for d in &pp.incdirs { cands.push(format!("{}/{}", d, name)); }
                    let mut full = None;
                    for c in cands { if fs::metadata(&c).is_ok() { full = Some(c); break; } }
                    if !skip {
        // Standard headers shipped inside hbc (src/pp/hdr_builtin.rs): used only when the file is not on
                        // disk or the -I paths, so a user's own copy always wins.
                        let f = full
                            .or_else(|| hdr_builtin::builtin_header(&name).map(|_| format!("builtin:{}", name)))
                            .ok_or_else(|| format!("line {}: cannot find include {}", line, name))?;
                        process(&f, pp, out, depth + 1)?;
                    }
                }
            }
            "ERROR" => {
                if emitting { return Err(format!("line {}: #error {}", line, arg)); }
            }
            "WARNING" => {
                // Harbour accepts #warning without aborting compilation.
                // This dialect's warning level is fixed at the measured
                // default 0 (__pragma(WARNINGLEVEL), hk320/hk451): explicit
                // warnings are silent there, including unexpanded text.
                // Do not turn their payload into source or expand macros.
            }
            "PRAGMA" => {
                // Harbour's #pragma flips warning/stream switches this
                // dialect fixes at compile time. Only the inert warning
                // severity switch -es<N> is accepted (original
                // parexpr.prg's `#pragma -es0`: warnings do not exist
                // here, so the switch changes no byte of output). Every
                // other #pragma payload stays a named rejection.
                let a = arg.trim();
                // BEGINDUMP/ENDDUMP embed raw C into Harbour's .c output.
                // hbc emits x86-64 assembly with no C in the compile path,
                // so embedded C gets a named rejection with the supported
                // route: a separate .c file through the Extend bridge.
                if emitting && (a.eq_ignore_ascii_case("begindump") || a.eq_ignore_ascii_case("enddump")) {
                    return Err(format!("line {}: #pragma {} (embedded C) is not supported: hbc has no C stage; put the C in a separate file compiled with a C compiler and link it through the Extend bridge (docs/EXTEND-BRIDGE.md)", line, a));
                }
                // PRAGMA1: `-b-` (debug info off) and `linenumber=on` (the default) are inert for output
                // (oracle probes pg1/pg2: ProcLine and every printed byte equal; case-insensitive, spaces around
                // `=` accepted, any position in the file; spaces inside `- b -` are accepted by the oracle, spaces
                // inside the word `line number` are rejected by it, so only the `-b-` form ignores inner spaces). `-b+`, `linenumber=off` (ProcLine becomes 0) and the
                // rest stay named rejections.
                let norm: String = a.chars().filter(|c| !c.is_whitespace()).collect::<String>().to_ascii_lowercase();
                let inert = (a.len() > 3 && a.starts_with("-es") && a[3..].bytes().all(|b| b.is_ascii_digit()))
                    || norm == "-b-"
                    || a.split_once('=').map_or(false, |(l, r)| l.trim().eq_ignore_ascii_case("linenumber") && r.trim().eq_ignore_ascii_case("on"));
                // PRAGMA2: further switches measured inert on the oracle (probe dirs pg3/pg4: compile rc 0 and
                // every printed byte equal to a build without the pragma, apart from the one-line ProcLine shift of the
                // pragma itself; any position; names and `on`/`off` case-insensitive). Exactly the tested shapes:
                // -w0..-w3, -v-, -a-, -z- (inner spaces accepted by the oracle: `- v -`, `-w 1`, `-z -`),
                // DYNAMICMEMVAR/DEBUGINFO/TRACEPRAGMAS/PREPROCESSING = on|off, EXITSEVERITY and TEXTHIDDEN = 0..10,
                // RECURSELEVEL = 1..1000 (0 is an oracle error), WARNINGLEVEL = 0..3 (4 is an oracle error).
                // ESCAPEDSTRINGS=off is inert; ESCAPEDSTRINGS=on changes string escapes and stays a named rejection,
                // as do `-l-` and `linenumber=off` (ProcLine 0) and every untested value.
                let kv_inert = a.split_once('=').map_or(false, |(l, r)| {
                    let (l, r) = (l.trim().to_ascii_lowercase(), r.trim().to_ascii_lowercase());
                    let num = |lo: u32, hi: u32| r.len() <= 9 && !r.is_empty() && r.bytes().all(|b| b.is_ascii_digit()) && r.parse::<u32>().map_or(false, |n| n >= lo && n <= hi);
                    match l.as_str() {
                        "dynamicmemvar" | "debuginfo" | "tracepragmas" | "preprocessing" => r == "on" || r == "off",
                        "escapedstrings" => r == "off",
                        "exitseverity" | "texthidden" => num(0, 10),
                        "recurselevel" => num(1, 1000),
                        "warninglevel" => num(0, 3),
                        _ => false,
                    }
                });
                let sw_inert = matches!(norm.as_str(), "-w0" | "-w1" | "-w2" | "-w3" | "-v-" | "-a-" | "-z-");
                if emitting && !inert && !kv_inert && !sw_inert {
                    return Err(format!("line {}: #pragma `{}` is not in this PoC (accepted inert pragmas: -es<N>, -b-, linenumber=on, -w0..-w3, -v-, -a-, -z-, DYNAMICMEMVAR/DEBUGINFO/TRACEPRAGMAS/PREPROCESSING=on|off, EXITSEVERITY/TEXTHIDDEN=0..10, RECURSELEVEL=1..1000, WARNINGLEVEL=0..3, ESCAPEDSTRINGS=off)", line, a));
                }
            }
            "REQUIRE" => {}
            "" => {}
            _ => return Err(format!("line {}: unknown directive #{} in this PoC", line, dir.to_lowercase())),
        }
        li += 1;
    }
    if !conds.is_empty() { return Err(format!("{}: unterminated #if/#ifdef", path)); }
    Ok(())
}


#[cfg(test)]
mod cli_define_tests {
    use super::*;
    #[test]
    fn object_cli_order_empty_case_and_rejection() {
        let mut p=Pp::new(Vec::new(),false);
        p.define_cli("Foo=7").unwrap();
        p.define_cli("Foo=9").unwrap();
        assert_eq!(expand("Foo foo",&p.defs,1).unwrap(),"9 foo");
        p.define_cli("EMPTY").unwrap();
        assert!(p.defs.contains_key("EMPTY"));
        assert_eq!(expand("EMPTY",&p.defs,1).unwrap(),"");
        for bad in ["","9BAD=1","BAD-NAME=1","F(x)=x","BAD=1\n#error x","BAD=1\r#error x","BAD=\0"] {
            assert!(p.define_cli(bad).is_err(),"{:?}",bad);
        }
        assert!(p.origins.is_empty() && p.end_lines.is_empty());
    }
}

#[cfg(test)]
mod macro_sign_tests {
    use super::*;
    #[test]
    fn replacements_do_not_create_increment_tokens() {
        let mut p=Pp::new(Vec::new(),false);
        p.define_cli("E").unwrap();p.define_cli("P=+").unwrap();p.define_cli("M=-").unwrap();
        for (input,want) in [("2+E+3","2+ +3"),("7-E-2","7- -2"),("n P+1","n + +1"),("7-M 2","7- - 2"),("n++ +1","n++ +1"),("--n","--n"),("2++3","2++3")] {
            assert_eq!(expand(input,&p.defs,1).unwrap(),want);
        }
    }
}

#[cfg(test)]
mod parameter_sign_tests {
    use super::*;
    #[test]
    fn nonempty_argument_signs_do_not_create_mutation() {
        let names=vec!["x".into()];
        for (body,arg,want) in [("2+x 3","+","2+ + 3"),("n+x","+1","n+ +1"),("7-x 2","-","7- - 2"),("x++","n","n++"),("++x","n","++n"),("x","n++","n++"),("x","","")] {
            assert_eq!(subst_params(body,&names,&[arg.into()]),want);
        }
    }
}

#[cfg(test)]
mod if_hex_tests {
    use super::*;
    #[test]
    fn hex_if_literals_and_macro_bits() {
        let mut p=Pp::new(Vec::new(),false);p.define_cli("HEX=0xAB").unwrap();
        for text in ["0xff == 255","0XAB == 171","-0x10 == -16","HEX == 171","0x8000000000000000 < 0","0xffffffffffffffff == -1","0x10000000000000000 == 0"] {
            assert!(eval_if(text,&p.defs,1).unwrap(),"{}",text);
        }
        for text in ["0x == 0","0xGG == 0","0x1G == 1"]{assert!(eval_if(text,&p.defs,1).is_err());}
    }
}

#[cfg(test)]
mod if_expand_tests {
    use super::*;
    #[test]
    fn macro_expression_precedence_and_defined_names() {
        let mut p=Pp::new(Vec::new(),false);
        for d in ["A=B","B=7","E=2+3","P=(2+3)"]{p.define_cli(d).unwrap();}
        for e in ["A == 7","E*2 == 8","P*2 == 10","defined(A) .AND. !defined(NOPE)"]{assert!(eval_if(e,&p.defs,1).unwrap());}
        assert!(eval_if("NOPE == 0",&p.defs,1).is_err());
        p.define_cli("EMPTY").unwrap();assert!(eval_if("EMPTY == 0",&p.defs,1).is_err());
        p.define_cli("B=A").unwrap();assert!(eval_if("A == 0",&p.defs,1).is_err());
    }
}

#[cfg(test)]
mod defined_form_tests {
    use super::*;
    #[test]
    fn written_lowercase_prefix_only_and_no_generated_operator() {
        let mut p=Pp::new(Vec::new(),false);p.define_cli("X=7").unwrap();
        for prefix in ["d","de","def","defi","defin","define","defined"]{assert!(eval_if(&format!("{}(X)",prefix),&p.defs,1).unwrap());}
        assert!(eval_if(".not.defined(MISSING)",&p.defs,1).unwrap());
        for e in ["Defined(X)","DEFINED(X)","definedx(X)"]{assert!(eval_if(e,&p.defs,1).is_err());}
        p.define_cli("A=defined(X)").unwrap();assert!(eval_if("A",&p.defs,1).is_err());
    }
}

#[cfg(test)]
mod if_logical_tests {
    use super::*;
    #[test]
    fn literal_values_adjacent_operators_and_eager_errors() {
        let p=Pp::new(Vec::new(),false);
        for e in [".T.",".t.",".NOT..F.",".T..AND..T.",".F..OR..T.",".T.==1"]{assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);}
        assert!(!eval_if(".f.",&p.defs,1).unwrap());
        for e in [".F..AND.(1/0)",".T..OR.(1/0)"]{assert!(eval_if(e,&p.defs,1).is_err());}
    }
}

#[cfg(test)]
mod if_associativity_tests {
    use super::*;
    #[test]
    fn multiply_divide_remainder_are_left_associative() {
        let p=Pp::new(Vec::new(),false);
        for e in ["24/4/2==3","2*3/4==1","20%6*3==6","20/6*3==9","20%6%3==2","-24/4/2==-3","24/(4/2)==12","2*(3/4)==0"]{assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);}
        for e in ["1/0","1%0","1/(2-2)"]{assert!(eval_if(e,&p.defs,1).is_err());}
    }
}

#[cfg(test)]
mod if_bitwise_tests {
    use super::*;
    #[test]
    fn same_precedence_left_associative_between_arithmetic_and_comparison() {
        let p=Pp::new(Vec::new(),false);
        for e in ["(4|1&2)==0","(6^3&1)==1","(1|2^3)==0","(6&3+1)==4","(1+2|4)==7","6&3==2","(4|1==1)==0","(-1&255)==255","(0xffffffffffffffff^1)==-2"]{assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);}
    }
}

#[cfg(test)]
mod if_shift_tests {
    use super::*;
    #[test]
    fn masked_counts_signed_right_and_shared_left_precedence() {
        let p=Pp::new(Vec::new(),false);
        for e in ["(1<<4)==16","(-8>>2)==-2","(1<<63)==0x8000000000000000","(1<<64)==1","(1<<65)==2","(8<<-1)==0","(8>>-1)==0","(1<<-64)==1","(1|2<<1)==6","(8>>1&3)==0","(1<<2+1)==8"]{assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);}
    }
}

#[cfg(test)]
mod if_ne_alias_tests {
    use super::*;
    #[test]
    fn comparison_aliases_preserve_precedence_and_values() {
        let p=Pp::new(Vec::new(),false);
        for e in ["1<>2","1#2","-1<>1","1+2#4","1<<2#5","1<>2.AND.3#4","(1#2)==(1!=2)"] {
            assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);
        }
        for e in ["!1<>2","1<>1","1#1","-1#-1","1|2<>3","0xffffffffffffffff<>-1"] {
            assert!(!eval_if(e,&p.defs,1).unwrap(),"{}",e);
        }
        for e in ["1=1","~1","1.XOR.0"] {assert!(eval_if(e,&p.defs,1).is_err());}
    }
}

#[cfg(test)]
mod if_chain_tests {
    use super::*;
    #[test]
    fn comparisons_share_left_associative_level_below_bitwise_above_not() {
        let p=Pp::new(Vec::new(),false);
        for e in ["3<2<1","2==2>0","0<1<2<3","1<2|4<3","2>=2<=1"] {assert!(eval_if(e,&p.defs,1).unwrap(),"{}",e);}
        for e in ["3<(2<1)","2==(2>0)","4>3>2","3!=2!=1","3<>2#1","!3<2<1"] {assert!(!eval_if(e,&p.defs,1).unwrap(),"{}",e);}
        for e in ["1<2=1","1 < < 2","1<2<","1<2<(1/0)"] {assert!(eval_if(e,&p.defs,1).is_err());}
    }
}
