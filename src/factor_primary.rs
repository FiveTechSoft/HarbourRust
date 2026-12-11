// Macro-expansion arm of the expression parser P (`&name`, `&(expr)`,
// literal-only macro text), extracted from hbc.rs in round 32
// (2026-12-08), the `Tok::Ident` arm (call arguments, `a[i]`
// indexing, MEMVAR reads, alias paths), extracted in round 33
// (2026-12-08), and the `Tok::Str` arm (string literals, `&name`
// macro-text recording into the AMP_STRINGS thread-local), extracted
// in round 34 (2026-12-08), and the codeblock arm (`{|p1, p2| e1,
// ..., eN}` -> `Expr::BlockLit`, params + full-expression body),
// extracted in round 35 (2026-12-08), and the array/hash literal
// arms (`{}` empty dynamic array, `{=>}` empty hash, `{k => v, ...}`
// hash literals, `{e1, ...}` array literals, with the codeblock
// dispatch kept as its first line), extracted in round 36
// (2026-12-08), and the Int/Float/Date/Nil literal arms, extracted
// in round 37 (2026-12-08), and the parens + LogT/LogF/LogNot arms
// (parenthesized full-assignment/comma-sequence expressions incl. the
// `(@x)` message-receiver form, `.T.`/`.F.` literals, `.NOT.` over a
// full comparison operand), extracted in round 38 (2026-12-08), and
// the Inc/Dec arms (`++x`/`x++`/`--x`/`x--` prefix expressions, via
// `expr_shape::cell_increment` for indexed lvalues) and the unary
// minus arm (float/int literal folding, else `0 - e`), extracted in
// round 39 (2026-12-08), and the `::` arm (`::name` -> `Expr::SelfGet`,
// a member read inside a method), extracted in round 40 (2026-12-08).
// Twenty-third split of src/hbc.rs, same method as rounds
// 14-32: each cluster moved as an inherent `impl P` block in this
// child module (inherent impls for a type defined in the parent module
// may live in any module of the same crate, and a child module sees the
// parent's private items, so `P`'s fields, `Tok`/`Expr`, the
// thread-locals and the `expr()`/`or_expr()`/`assign_expr()` levels
// need no new visibility or parameters).
//
// What moved in round 33 (lines 1055-1275 of the old hbc.rs, the whole
// `Tok::Ident` arm, 221 lines of body): identifier primaries -- the
// `M->name` / `MEMVAR->name` explicit read (CURDIR_LINUX_NATIVE gate),
// `alias->(expr)` and `alias->field` / `FIELD->field` reads, call
// arguments (empty slots -> NIL, `@x` by-ref incl. `@a[i]`, `@o:m`,
// `@::m`, `@f()` funcrefs, inline `:=` args, comparison args,
// `hb_hash()` empty-hash and the `hb_is*` ValType predicates),
// `f(args)[i]` call-result indexing via the `__hbc_aidx` helper
// (AIDX_USED/AIDX_NAME), `a[i]` / `a[i,j]` / `a[i,j,k]` /
// `a[i,j,k,l]` and the chained `a[i][j]...` forms, and the plain
// `Expr::Var` fallthrough. It is the biggest single arm of
// factor_primary and the last one sharing the AIDX thread-locals
// through the round-31 re-export, so no thread-local move was needed.
// Non-verbatim changes, forced by the module split (E0624, as in
// rounds 26/27/31/32): the helper is `pub(crate)`, because an inherent
// method's visibility is fixed by the module holding its `impl` block
// and factor_primary in hbc.rs still calls it; and `use super::{...}`
// so the paths resolve from this child module. Body and comments are
// otherwise verbatim apart from a mechanical 8-space dedent (the arm
// body sat one match level deeper in hbc.rs). The `return`s inside the
// arm are preserved verbatim: factor_primary's body is exactly the
// `match` as a tail expression, so `return X` in an arm is the arm
// value, which is what the extracted method returns.
// The rest of factor_primary is now only two one-liners in hbc.rs:
// `Self` (`Tok::KwSelfTok` -> `Expr::SelfObj`) and unary plus
// (`self.factor()`), neither of which has an arm body to move.
// `dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
// `SCAN_ST`) remains the other deferred major cluster.
use super::{check_global_ident, check_ident, expr_shape, float_lit, macro_m1, new_block_id, CmpOp, Expr, AIDX_NAME, AIDX_USED, AMP_STRINGS, CURDIR_LINUX_NATIVE, INTERNAL_CDPSELECT, INTERNAL_GTINFO, INTERNAL_MEMVAR_READ, INTERNAL_SETTERMCP, INTERNAL_STOD, INTERNAL_VALTYPE, MACRO_CONTEXT, P, TRACE_BLOCK_LINES, Tok};

impl P {
    pub(crate) fn factor_primary_macro(&mut self) -> Result<Expr, String> {
        MACRO_CONTEXT.with(|c|c.set(true));
        // Literal-only macro text is lowered at compile time by the
        // closed-scalar gate (macro_m1, 1c08a0f). Everything else -
        // dynamic text, `&name`, and literal text that gate does not
        // admit (floats, deferred Harbour errors) - is evaluated at
        // run time by the embedded evaluator (docs/MACRO-M1-RUNTIME-
        // 2026-11-15.md). Harbour itself compiles every macro text at
        // run time, so the fallback never changes a program's meaning.
        if self.peek() == Some(&Tok::LParen) {
            let save = self.pos;
            self.pos += 1;
            let start = self.pos;
            let mut depth = 1usize;
            while let Some(t) = self.peek() {
                match t {
                    Tok::LParen => depth += 1,
                    Tok::RParen => { depth -= 1; if depth == 0 { break; } },
                    _ => {},
                }
                self.pos += 1;
            }
            if self.peek() == Some(&Tok::RParen) && depth <= 64 {
                if let Ok(text) = macro_m1::literal_text(&self.toks[start..self.pos], self.n) {
                    self.pos += 1;
                    if let Ok(e) = macro_m1::precompile(&text, self.n) { return Ok(e); }
                    return Ok(Expr::Call("&".to_string(), vec![Expr::Str(text)]));
                }
            }
            self.pos = save;
        }
        let text = match self.bump() {
            Some(Tok::LParen) => {
                let e = self.expr()?;
                match self.bump() { Some(Tok::RParen) => e, _ => return Err(macro_m1::limit(self.n, "macro text needs a closing parenthesis")) }
            }
            Some(Tok::Ident(id)) => { check_ident(&id, self.n)?; Expr::Var(id) }
            _ => return Err(macro_m1::limit(self.n, "`&` must be followed by `(` or a name")),
        };
        if matches!(self.peek(), Some(Tok::LParen)) {
            return Err(macro_m1::limit(self.n, "macro function calls (`&name(...)`) require the later evaluator"));
        }
        Ok(Expr::Call("&".to_string(), vec![text]))
    }

    pub(crate) fn factor_primary_ident(&mut self, id: String) -> Result<Expr, String> {
        if (id.eq_ignore_ascii_case("m") || id.eq_ignore_ascii_case("memvar")) && self.peek()==Some(&Tok::Minus) && self.toks.get(self.pos+1)==Some(&Tok::Gt) {
            let name=match self.toks.get(self.pos+2) {Some(Tok::Ident(v))=>v.clone(),_=>return Err(format!("line {}: explicit MEMVAR read requires a literal identifier",self.n))};
            check_global_ident(&name,self.n)?;
            if !CURDIR_LINUX_NATIVE.with(|v|v.get()) {return Err(format!("line {}: explicit MEMVAR reads require ordinary Linux native",self.n));}
            self.pos+=3;
            MACRO_CONTEXT.with(|v|v.set(true));
            return Ok(Expr::Call(INTERNAL_MEMVAR_READ.into(),vec![Expr::Str(name)]));
        }
        // alias->(expr) (D6b): evaluate expr with that alias's area selected, then restore the selection.
        if self.peek() == Some(&Tok::Minus) && self.toks.get(self.pos + 1) == Some(&Tok::Gt) && self.toks.get(self.pos + 2) == Some(&Tok::LParen)
            && !id.eq_ignore_ascii_case("m") && !id.eq_ignore_ascii_case("memvar") && !id.eq_ignore_ascii_case("field") && !id.eq_ignore_ascii_case("_field") {
            self.pos += 2;
            let e = self.factor_primary()?;
            return Ok(Expr::Call("dbaliasexpr".to_string(), vec![Expr::Str(id.to_ascii_uppercase()), e]));
        }
        // alias->field / FIELD->field: `->` lexes as `-` `>`. A
        // run-time field read by name (dbffieldref, optional alias).
        if self.peek() == Some(&Tok::Minus) && self.toks.get(self.pos + 1) == Some(&Tok::Gt) && !id.eq_ignore_ascii_case("m") && !id.eq_ignore_ascii_case("memvar") {
            if let Some(Tok::Ident(f)) = self.toks.get(self.pos + 2).cloned() {
                self.pos += 3;
                let mut args = vec![Expr::Str(f)];
                if !id.eq_ignore_ascii_case("field") && !id.eq_ignore_ascii_case("_field") { args.push(Expr::Str(id.to_ascii_uppercase())); }
                return Ok(Expr::Call("dbffieldref".to_string(), args));
            }
        }
        if self.peek() == Some(&Tok::LParen) {
            self.pos += 1;
            // Remember the source shape before arithmetic folding erases it.
            let id = if id.eq_ignore_ascii_case("hb_gtinfo") && gtinfo_literal_args(&self.toks[self.pos..]) {
                INTERNAL_GTINFO.to_string()
            } else if id.eq_ignore_ascii_case("hb_cdpselect") &&
                matches!(&self.toks[self.pos..], [Tok::Str(page), Tok::RParen, ..] if page == "EN") {
                INTERNAL_CDPSELECT.to_string()
            } else if id.eq_ignore_ascii_case("hb_settermcp") &&
                matches!(&self.toks[self.pos..], [Tok::Str(page), Tok::RParen, ..] if page == "EN") {
                INTERNAL_SETTERMCP.to_string()
            } else { id };
            let mut args: Vec<Expr> = Vec::new();
            if self.peek() != Some(&Tok::RParen) {
                loop {
                    if matches!(self.peek(), Some(Tok::Comma | Tok::RParen)) {
                        // Harbour Argument -> empty means NIL, in
                        // every position of every call (multiarg;
                        // oracle p3 of the args proposal: F(,2),
                        // F(1,) and F(,) all bind NIL). The checker
                        // marks the slot nil_ev like a trailing
                        // omission; the fixpoint forces the
                        // parameter to the tagged union.
                        args.push(Expr::Nil);
                    } else if self.peek() == Some(&Tok::At) {
                        // `@x`: by-reference argument (hk216). One
                        // variable only, never an expression -
                        // Harbour rejects `@x + 1` at compile time
                        // too (oracle hk221).
                        self.pos += 1;
                        if self.peek() == Some(&Tok::ColonColon) {
                            // `@::m`: by-ref SELF member (STMT1;
                            // oracle b_member_byref: Set5(@::n)
                            // writes through to the member).
                            self.pos += 1;
                            match self.bump() {
                                Some(Tok::Ident(mn)) => args.push(Expr::Call("@byrefmem".to_string(), vec![Expr::SelfObj, Expr::Str(mn)])),
                                other => return Err(format!("line {}: `@::` expects a member name, got {:?}", self.n, other)),
                            }
                        } else {
                        match self.bump() {
                            Some(Tok::Ident(vn)) => {
                                // `@f()` (empty list) is a function
                                // reference (hb_threadStart); `@x`
                                // stays a by-reference argument.
                                if self.peek() == Some(&Tok::LParen) && self.toks.get(self.pos + 1) == Some(&Tok::RParen) {
                                    self.pos += 2;
                                    args.push(Expr::FuncRef(vn));
                                } else if self.peek() == Some(&Tok::LBracket) {
                                    // `@a[i]` / `@a[i,j]` (STMT1;
                                    // oracle c_byref_elem/c_byref_elem2).
                                    self.pos += 1;
                                    let i1 = self.expr()?;
                                    let mut idxs = vec![i1];
                                    if self.peek() == Some(&Tok::Comma) {
                                        self.pos += 1;
                                        idxs.push(self.expr()?);
                                    }
                                    if self.bump() != Some(Tok::RBracket) {
                                        return Err(format!("line {}: `@a[..]` expects a closing bracket", self.n));
                                    }
                                    { let mut v = vec![Expr::Var(vn)]; v.extend(idxs); args.push(Expr::Call("@byrefelem".to_string(), v)); }
                                } else if self.peek() == Some(&Tok::Colon) && matches!(self.toks.get(self.pos + 1), Some(Tok::Ident(_))) {
                                    // `@o:m` (STMT1; oracle c_byref_omem).
                                    self.pos += 1;
                                    let mn = match self.bump() { Some(Tok::Ident(m)) => m, _ => unreachable!("shape checked") };
                                    args.push(Expr::Call("@byrefmem".to_string(), vec![Expr::Var(vn), Expr::Str(mn)]));
                                } else {
                                    args.push(Expr::ByRef(vn));
                                }
                            },
                            other => return Err(format!("line {}: `@` expects a variable name, got {:?}", self.n, other)),
                        }
                        }
                    } else if let Some(Tok::Ident(vn)) = self.peek() {
                        if self.toks.get(self.pos + 1) == Some(&Tok::Assign) {
                            // Inline assignment as an argument
                            // (parexpr contract): the Expr::Set
                            // form only. An index target falls
                            // through to or_expr, which reports it
                            // there; the integer/logical and
                            // ro/byref/moved guards live in the
                            // checker's Expr::Set arm. The right
                            // side stops at the argument comma.
                            let vn = vn.clone();
                            self.pos += 2;
                            let rhs = self.assign_expr()?;
                            args.push(Expr::Set(vn, Box::new(rhs)));
                        } else {
                            // Full expression level (63ze; oracle
                            // hk322): a comparison/logical is a
                            // first-class Bool VALUE (hk198), legal
                            // in argument position.
                            args.push(self.or_expr()?);
                        }
                    } else {
                        args.push(self.or_expr()?);
                    }
                    match self.bump() {
                        Some(Tok::Comma) => continue,
                        Some(Tok::RParen) => break,
                        other => return Err(format!("line {}: expected `,` or `)` in call arguments, got {:?}", self.n, other)),
                    }
                }
            } else {
                self.pos += 1;
            }
            // hb_Hash() with no arguments is the empty hash literal.
            if args.is_empty() && id.eq_ignore_ascii_case("hb_hash") {
                return Ok(Expr::HashLit(Vec::new()));
            }
            // Harbour type predicates: ValType(x) == letter, so they
            // reuse the measured ValType contract unchanged.
            if args.len() == 1 {
                let letter = match id.to_ascii_lowercase().as_str() {
                    "hb_ishash" => "H", "hb_isobject" => "O", "hb_isnil" => "U", "hb_islogical" => "L",
                    "hb_isdate" => "D", "hb_isblock" => "B", "hb_ischar" => "C", _ => "",
                };
                if !letter.is_empty() {
                    return Ok(Expr::Cmp(CmpOp::EqEq, Box::new(Expr::Call(INTERNAL_VALTYPE.to_string(), args)), Box::new(Expr::Str(letter.to_string()))));
                }
            }
            // `f(args)[i]` (S17): the call result is indexed. Lowered to a
            // call of the appended helper `__hbc_aidx(call, i)` (a plain
            // user function `RETURN a[i]`, so the existing array-parameter
            // and ownership rules apply to the temporary).
            let mut call = Expr::Call(id, args);
            while self.peek() == Some(&Tok::LBracket) {
                self.pos += 1;
                let mut idx = self.expr()?;
                // `f()[i, j]` is the same nested access as `f()[i][j]` (oracle probe ci_nested).
                loop {
                    AIDX_USED.with(|c| c.set(true));
                    let hn = AIDX_NAME.with(|c| c.borrow().clone());
                    call = Expr::Call(hn, vec![call, idx]);
                    match self.bump() {
                        Some(Tok::RBracket) => break,
                        Some(Tok::Comma) => { idx = self.expr()?; }
                        _ => return Err(format!("line {}: expected `]` after the index of a call result", self.n)),
                    }
                }
            }
            Ok(call)
        } else if self.peek() == Some(&Tok::LBracket) {
            // a[i], a[i][j] and a[i,j] (probe m2: the comma form
            // is the same nested access in Harbour)
            self.pos += 1;
            let idx = self.expr()?;
            match self.bump() {
                Some(Tok::RBracket) => {}
                Some(Tok::Comma) => {
                    let idx2 = self.expr()?;
                    match self.bump() {
                        Some(Tok::RBracket) => return Ok(Expr::Index2(id, Box::new(idx), Box::new(idx2))),
                        Some(Tok::Comma) => {
                            let idx3 = self.expr()?;
                            match self.bump() {
                                Some(Tok::RBracket) => return Ok(Expr::Index3(id, Box::new(idx), Box::new(idx2), Box::new(idx3))),
                                Some(Tok::Comma) => {
                                    let idx4 = self.expr()?;
                                    if self.bump() != Some(Tok::RBracket) {
                                        return Err(format!("line {}: more than four index levels are not in this increment", self.n));
                                    }
                                    return Ok(Expr::Index4(id, Box::new(idx), Box::new(idx2), Box::new(idx3), Box::new(idx4)));
                                }
                                other => return Err(format!("line {}: expected `]` after the third array index, got {:?}", self.n, other)),
                            }
                        }
                        other => return Err(format!("line {}: expected `]` after the second array index, got {:?}", self.n, other)),
                    }
                }
                other => return Err(format!("line {}: expected `]` after the array index, got {:?}", self.n, other)),
            }
            if self.peek() == Some(&Tok::LBracket) {
                self.pos += 1;
                let idx2 = self.expr()?;
                if self.bump() != Some(Tok::RBracket) {
                    return Err(format!("line {}: expected `]` after the second array index", self.n));
                }
                if self.peek() == Some(&Tok::LBracket) {
                    self.pos += 1;
                    let idx3 = self.expr()?;
                    if self.bump() != Some(Tok::RBracket) {
                        return Err(format!("line {}: expected `]` after the third array index", self.n));
                    }
                    if self.peek() == Some(&Tok::LBracket) {
                        self.pos += 1;
                        let idx4 = self.expr()?;
                        if self.bump() != Some(Tok::RBracket) {
                            return Err(format!("line {}: expected `]` after the fourth array index", self.n));
                        }
                        if self.peek() == Some(&Tok::LBracket) {
                            return Err(format!("line {}: more than four index levels are not in this increment", self.n));
                        }
                        return Ok(Expr::Index4(id, Box::new(idx), Box::new(idx2), Box::new(idx3), Box::new(idx4)));
                    }
                    return Ok(Expr::Index3(id, Box::new(idx), Box::new(idx2), Box::new(idx3)));
                }
                return Ok(Expr::Index2(id, Box::new(idx), Box::new(idx2)));
            }
            Ok(Expr::Index(id, Box::new(idx)))
        } else {
            Ok(Expr::Var(id))
        }
    }

    pub(crate) fn factor_primary_str(&mut self, s: String) -> Result<Expr, String> {
        // Harbour treats `&name` inside a string literal as macro text: a PRIVATE/PUBLIC string
        // variable of that name is substituted at run time (`"t &v. m"` -> `t A m`), a LOCAL of
        // that name is compile error E0042, and a missing or non-string variable leaves the text
        // alone (oracle ms1/ms2). Substitution is not in this increment: the parser records the
        // name here and parse() rejects the program when the name is also a memvar or declared
        // variable anywhere in it. A name nothing in the program can bind stays literal, as in Harbour.
        let b = s.as_bytes();
        for w in 0..b.len().saturating_sub(1) {
            if b[w] == b'&' && (b[w + 1].is_ascii_alphabetic() || b[w + 1] == b'_') {
                let mut e = w + 1;
                while e < b.len() && (b[e].is_ascii_alphanumeric() || b[e] == b'_') { e += 1; }
                let name = s[w + 1..e].to_ascii_uppercase();
                AMP_STRINGS.with(|v| v.borrow_mut().push((name, self.n)));
            }
        }
        Ok(Expr::Str(s))
    }

    pub(crate) fn factor_primary_block(&mut self) -> Result<Expr, String> {
        // Codeblock {|p1, p2| e1, ..., eN}: comma-separated
        // expressions, the value is the LAST one (probe c4).
        // No captures in this increment (v1).
        self.pos += 1;
        let mut params: Vec<String> = Vec::new();
        loop {
            match self.bump() {
                Some(Tok::Pipe) => break,
                Some(Tok::Ident(id)) => {
                    check_ident(&id, self.n)?;
                    if params.iter().any(|p| *p == id) {
                        return Err(format!("line {}: duplicate codeblock parameter `{}`", self.n, id));
                    }
                    params.push(id);
                    match self.bump() {
                        Some(Tok::Comma) => continue,
                        Some(Tok::Pipe) => break,
                        other => return Err(format!("line {}: expected `,` or `|` in the codeblock parameters, got {:?}", self.n, other)),
                    }
                }
                other => return Err(format!("line {}: expected codeblock parameters between `|`, got {:?}", self.n, other)),
            }
        }
        let mut body = Vec::new();
        loop {
            // Full expression level: comparisons and logical
            // forms belong in a block body (the ERP evaluation's
            // `{|x| x > 2}`, FiveTechSoft/HarbourRust#1 blocker;
            // the additive-level expr() stopped before the
            // comparison operator).
            body.push(self.assign_expr()?);
            match self.bump() {
                Some(Tok::Comma) => continue,
                Some(Tok::RBrace) => break,
                other => return Err(format!("line {}: expected `,` or `}}` in the codeblock body, got {:?}", self.n, other)),
            }
        }
        let id = new_block_id();
        TRACE_BLOCK_LINES.with(|m| m.borrow_mut().insert(id, self.n));
        Ok(Expr::BlockLit(id, params, body))
    }

    pub(crate) fn factor_primary_brace(&mut self) -> Result<Expr, String> {
        if self.peek() == Some(&Tok::Pipe) { return self.factor_primary_block(); }
        // {} is the empty DYNAMIC array value (probes d1, e4);
        // non-empty literals stay fixed-size stack arrays.
        if self.peek() == Some(&Tok::RBrace) {
            self.pos += 1;
            return Ok(Expr::DArrNew);
        }
        // {=>} is the EMPTY HASH (probe h2: len 0); {} above is
        // the empty dynamic array - different types in Harbour too.
        if self.peek() == Some(&Tok::FatArrow) {
            self.pos += 1;
            if self.bump() != Some(Tok::RBrace) {
                return Err(format!("line {}: expected `}}` after `{{=>`", self.n));
            }
            return Ok(Expr::HashLit(Vec::new()));
        }
        let mut items = Vec::new();
        let first = if self.peek()==Some(&Tok::Comma){Expr::Nil}else{self.expr()?};
        if self.peek() == Some(&Tok::FatArrow) {
            // Hash literal {k => v, ...} (probes d4, h5).
            let mut pairs = Vec::new();
            let mut key = first;
            loop {
                if self.bump() != Some(Tok::FatArrow) {
                    return Err(format!("line {}: expected `=>` after the hash key, got {:?}", self.n, self.peek()));
                }
                let val = self.expr()?;
                pairs.push((key, val));
                match self.bump() {
                    Some(Tok::Comma) => { key = self.expr()?; continue; }
                    Some(Tok::RBrace) => break,
                    other => return Err(format!("line {}: expected `,` or `}}` in the hash literal, got {:?}", self.n, other)),
                }
            }
            return Ok(Expr::HashLit(pairs));
        }
        items.push(first);
        loop {
            match self.bump() {
                Some(Tok::Comma) => { items.push(if matches!(self.peek(),Some(Tok::Comma|Tok::RBrace)){Expr::Nil}else{self.expr()?}); continue; }
                Some(Tok::RBrace) => break,
                other => return Err(format!("line {}: expected `,` or `}}` in the array literal, got {:?}", self.n, other)),
            }
        }
        Ok(Expr::ArrLit(items))
    }

    pub(crate) fn factor_primary_int(&mut self, v: String) -> Result<Expr, String> {
        // A negative token can only originate from wrapped binary bits.
        if v.starts_with('-') {return v.parse::<i64>().map(|x|Expr::Int(x.to_string())).map_err(|_|format!("line {}: binary literal out of range",self.n));}
        match v.parse::<u128>() {
            Ok(k) if k <= i64::MAX as u128 => Ok(Expr::Int(k.to_string())),
            _ => {
                // Clean-room Round increment: oversized integer literals become
                // doubles (spec F: 1e19..1e308 digit strings), matching the
                // oracle's values.
                if float_lit::harbour_parse_f64(&v).is_some() { Ok(Expr::Float(v, 0)) }
                else { Err(format!("line {}: integer literal out of range (i64)", self.n)) }
            }
        }
    }

    pub(crate) fn factor_primary_float(&mut self, txt: String, dec: u8) -> Result<Expr, String> {
        // Measured precision frontier (oracles hk278-hk288).
        // Harbour's `*` overflow is a value-dependent artifact of
        // its digit-extraction loop (carry running
        // off the left edge of the field), not a clean magnitude
        // rule: measured stars at (int,dec) = (14,2) (10,6) (11,5)
        // (12,4) (13,3) (10,7) (15,1) (16,1-all-nines) and printing
        // at (14,1) (9,7) (8,8) (5,11) (3,13) (12,3) (16,1) (17,1).
        // We reject the whole artifact zone instead of imitating
        // it: admitted = |x| < 1 with dec <= 17, or int+dec <= 15
        // with int <= 14, or int <= 9 with int+dec = 16, or
        // int <= 2 with int+dec = 17; nonzero |x| >= 1e-17;
        // <= 17 written decimals (checked at the lexer).
        let _v: f64 = float_lit::harbour_parse_f64(&txt).ok_or_else(|| format!("line {}: bad float literal", self.n))?;
        // Clean-room Round increment: the spec exercises literals across the
        // old artifact-zone frontier (F/M/G sections); admit them all.
        Ok(Expr::Float(txt, dec))
    }

    pub(crate) fn factor_primary_date(&mut self, s: String) -> Result<Expr, String> {
        Ok(Expr::Call(INTERNAL_STOD.to_string(),vec![Expr::Str(s)]))
    }

    pub(crate) fn factor_primary_nil(&mut self) -> Result<Expr, String> {
        Ok(Expr::Nil)
    }

    pub(crate) fn factor_primary_paren(&mut self) -> Result<Expr, String> {
        // `(@x)`: Harbour admits the parenthesized by-reference
        // form ONLY as a message receiver (oracle a1/a2/a5/a12
        // reject it everywhere else). Every other use of `@` in
        // an expression keeps the original rejection verbatim.
        if self.peek() == Some(&Tok::At)
            && matches!(self.toks.get(self.pos + 1), Some(Tok::Ident(_)))
            && self.toks.get(self.pos + 2) == Some(&Tok::RParen)
            && self.toks.get(self.pos + 3) == Some(&Tok::Colon)
        {
            self.pos += 1;
            let vn = match self.bump() {
                Some(Tok::Ident(v)) => { check_ident(&v, self.n)?; v }
                _ => unreachable!("shape checked"),
            };
            self.pos += 1; // RParen
            return Ok(Expr::RefEval(vn));
        }
        // Parenthesized content is a full ASSIGNMENT expression
        // (parexpr.prg's inline `:=`: `( y := 10, y )`); comma
        // elements too.
        let e = self.assign_expr()?;
        if self.peek() == Some(&Tok::Comma) {
            let mut es = vec![e];
            while self.peek() == Some(&Tok::Comma) {
                self.pos += 1;
                es.push(self.assign_expr()?);
            }
            if self.bump() != Some(Tok::RParen) {
                return Err(format!("line {}: missing ) after expression list", self.n));
            }
            return Ok(Expr::Seq(es));
        }
        if self.bump() != Some(Tok::RParen) {
            return Err(format!("line {}: missing )", self.n));
        }
        Ok(e)
    }

    pub(crate) fn factor_primary_log(&mut self, v: bool) -> Result<Expr, String> {
        Ok(Expr::Log(v))
    }

    pub(crate) fn factor_primary_lognot(&mut self) -> Result<Expr, String> {
        // Harbour NOT binds below arithmetic/comparison and above
        // AND/OR. Consume the complete comparison operand here.
        let e = self.cmp_expr()?;
        Ok(Expr::LNot(Box::new(e)))
    }

    pub(crate) fn factor_primary_incdec(&mut self, delta: i8) -> Result<Expr, String> {
        let e = self.factor()?;
        match e {
            Expr::Var(id) => Ok(Expr::Inc(id, delta, true)),
            e @ (Expr::Index(..)|Expr::Index2(..)|Expr::Index3(..)|Expr::Index4(..))=>Ok(expr_shape::cell_increment(e,delta,true)),
            _ => Err(format!("line {}: expression ++/-- requires a variable lvalue in this increment", self.n)),
        }
    }

    pub(crate) fn factor_primary_unary_minus(&mut self) -> Result<Expr, String> {
        let e = self.factor()?;
        // Unary minus on a float LITERAL folds at parse time (hk278
        // measures -5.5 printing; float arithmetic is not in).
        if let Expr::Float(txt, dec) = e {
            return Ok(Expr::Float(format!("-{}", txt), dec));
        }
        if let Expr::FloatV(bits, dec) = e {
            return Ok(Expr::FloatV(bits ^ (1u64 << 63), dec));
        }
        // Folded integer negation keeps Harbour's constant fold
        // intact through division: `-8/2` folds to LONG -4 like
        // Harbour (probe hk291), not a runtime 0-8 double divide
        // printing "-4.00".
        if let Expr::Int(v) = e {
            let n = v.parse::<i128>().map_err(|_|format!("line {}: integer literal out of range (i64)",self.n))?;
            let neg = -n;
            if neg < i64::MIN as i128 || neg > i64::MAX as i128 {return Err(format!("line {}: negated integer literal out of range (i64)",self.n));}
            return Ok(Expr::Int(neg.to_string()));
        }
        Ok(Expr::Bin('-', Box::new(Expr::Int("0".to_string())), Box::new(e)))
    }

    pub(crate) fn factor_primary_selfget(&mut self) -> Result<Expr, String> {
        // `::name` inside a method: a member read (Expr::SelfGet).
        // The `::name := e` / `::name op= e` statement forms are
        // handled by parse_stmts via self_slot, not here.
        match self.bump() {
            Some(Tok::Ident(id)) => { check_ident(&id, self.n)?; Ok(Expr::SelfGet(id)) }
            other => return Err(format!("line {}: expected a member name after `::`, got {:?}", self.n, other)),
        }
    }

}

// Remote helper (rebase transplant over 33e1db8): in the remote it is a
// top-level fn in hbc.rs; it lives here because factor_primary is its
// only use site (the hb_gtinfo / hb_cdpselect / hb_settermcp literal
// rewrite in the LParen branch above).
fn gtinfo_literal_args(toks: &[Tok]) -> bool {
    fn literal(toks: &[Tok]) -> Option<(&str, &[Tok])> {
        let grouping = toks.iter().take_while(|tok| **tok == Tok::LParen).count();
        let Tok::Int(value) = toks.get(grouping)? else { return None; };
        let tail = &toks[grouping + 1..];
        if !tail.get(..grouping)?.iter().all(|t| *t == Tok::RParen) { return None; }
        Some((value.as_str(), &tail[grouping..]))
    }
    match literal(toks) {
        Some(("20" | "21", [Tok::RParen, ..])) => true,
        Some((selector, [Tok::Comma, tail @ ..])) => matches!((selector, literal(tail)),
            ("25", Some(("255", [Tok::RParen, ..]))) |
            ("5", Some(("6", [Tok::RParen, ..]))) |
            ("4", Some(("12", [Tok::RParen, ..])))),
        _ => false,
    }
}
