// SPDX-License-Identifier: MIT
//! A separate opt-in route for one closed, nonescaping mixed borrow.
use super::{parse_units, real_main_emit, stmt_line, tokenizer, CmpOp, Expr, Func, Stmt, Target, Tok};
use std::{collections::BTreeMap, fmt::Write as _};

const LIMIT: &str = "outside the measured straight-line mixed-borrow subset";
#[derive(Clone, Copy, PartialEq, Eq)]
enum Kind { Number, Text }
impl Kind {
    fn ir(self) -> &'static str {
        match self { Self::Number => "%f1_cell", Self::Text => "%borrow_text" }
    }
}
struct Slot { kind: Kind, ptr: String }
struct Value { kind: Kind, ssa: String }
struct Borrow { callee: String, order: [Kind; 2] }
#[derive(Default)]
struct Emitter {
    ir: String,
    data: String,
    serial: usize,
    slots: BTreeMap<String, Slot>,
}
impl Emitter {
    fn line(&mut self, text: impl std::fmt::Display) { writeln!(self.ir, "  {text}").unwrap(); }
    fn temporary(&mut self, instruction: impl std::fmt::Display) -> String {
        self.serial += 1;
        let name = format!("%b{}", self.serial);
        self.line(format_args!("{name} = {instruction}"));
        name
    }
    fn bytes(&mut self, bytes: &[u8]) -> String {
        self.serial += 1;
        let name = format!("@b_data{}", self.serial);
        let encoded: String = bytes.iter().map(|b| format!("\\{b:02X}")).collect();
        writeln!(self.data, "{name} = private constant [{} x i8] c\"{encoded}\"", bytes.len()).unwrap();
        name
    }
    fn text(&mut self, text: &str) -> String {
        let symbol = self.bytes(text.as_bytes());
        format!("{{ ptr {symbol}, i64 {} }}", text.len())
    }
    fn value(&mut self, e: &Expr) -> Result<Value, &'static str> {
        let (kind, ssa) = match e {
            Expr::Int(s) => {
                let n: i64 = s.parse().map_err(|_| LIMIT)?;
                let len = s.len();
                let width = if n < 0 { if len <= 10 { 10 } else { 20 } } else { 10.max(len + 1) };
                (Kind::Number, format!("{{ i64 {n}, i8 {width}, i1 false }}"))
            }
            // The token gate admits no float literals or operators other than
            // +/-. A folded overflow of two integers can arrive as FloatV.
            Expr::FloatV(bits, 0) if f64::from_bits(*bits).is_finite() =>
                (Kind::Number, format!("{{ i64 {bits}, i8 0, i1 true }}")),
            Expr::Str(s) => (Kind::Text, self.text(s)),
            Expr::Var(n) => {
                let Slot { kind, ptr } = self.slots.get(n).ok_or(LIMIT)?;
                let (kind, ptr) = (*kind, ptr.clone());
                (kind, self.temporary(format_args!("load {}, ptr {ptr}", kind.ir())))
            }
            Expr::Bin(op @ ('+' | '-'), lhs, rhs) => {
                let lhs = self.value(lhs)?;
                let rhs = self.value(rhs)?;
                if lhs.kind != Kind::Number || rhs.kind != Kind::Number { return Err(LIMIT); }
                (Kind::Number, self.temporary(format_args!("call %f1_cell @f1_addsub(%f1_cell {}, %f1_cell {}, i1 {})", lhs.ssa, rhs.ssa, *op == '-')))
            }
            _ => return Err(LIMIT),
        };
        Ok(Value { kind, ssa })
    }
    fn item(&mut self, e: &Expr) -> Result<Value, &'static str> {
        if let Expr::Call(name, args) = e {
            if let ("iif", [Expr::Cmp(CmpOp::EqEq, lhs, rhs), Expr::Str(yes), Expr::Str(no)]) = (name.as_str(), args.as_slice()) {
                let left = self.value(lhs)?;
                let right = self.value(rhs)?;
                if left.kind != right.kind { return Err(LIMIT); }
                let ty = left.kind.ir();
                let op = match left.kind { Kind::Number => "borrow_number_eq", Kind::Text => "borrow_text_eq" };
                let comparison = self.temporary(format_args!("call i1 @{op}({ty} {}, {ty} {})", left.ssa, right.ssa));
                let yes = self.text(yes);
                let no = self.text(no);
                // Only the selected address and length enter the print item.
                let yp = self.temporary(format_args!("extractvalue %borrow_text {yes}, 0"));
                let np = self.temporary(format_args!("extractvalue %borrow_text {no}, 0"));
                let yl = self.temporary(format_args!("extractvalue %borrow_text {yes}, 1"));
                let nl = self.temporary(format_args!("extractvalue %borrow_text {no}, 1"));
                let ptr = self.temporary(format_args!("select i1 {comparison}, ptr {yp}, ptr {np}"));
                let len = self.temporary(format_args!("select i1 {comparison}, i64 {yl}, i64 {nl}"));
                let first = self.temporary(format_args!("insertvalue %borrow_text zeroinitializer, ptr {ptr}, 0"));
                return Ok(Value { kind: Kind::Text, ssa: self.temporary(format_args!("insertvalue %borrow_text {first}, i64 {len}, 1")) });
            }
        }
        self.value(e)
    }
    fn statement(&mut self, s: &Stmt, helper: Option<&str>, borrow: &mut Option<Borrow>) -> Result<(), &'static str> {
        match s {
            Stmt::Local(_, n, e) if helper.is_some() && !self.slots.contains_key(n) => {
                let v = self.value(e)?;
                let ty = v.kind.ir();
                let ptr = self.temporary(format_args!("alloca {ty}, align 8"));
                self.line(format_args!("store {ty} {}, ptr {ptr}", v.ssa));
                self.slots.insert(n.clone(), Slot { kind: v.kind, ptr });
            }
            Stmt::Assign(_, n, e) => {
                let v = self.value(e)?;
                let Slot { kind, ptr } = self.slots.get(n).ok_or(LIMIT)?;
                if *kind != v.kind { return Err(LIMIT); }
                let ptr = ptr.clone();
                self.line(format_args!("store {} {}, ptr {ptr}", v.kind.ir(), v.ssa));
            }
            Stmt::CallStmt(_, Expr::Call(callee, args)) if helper == Some(callee) && borrow.is_none() => {
                let [Expr::ByRef(a), Expr::ByRef(b)] = &args[..] else { return Err(LIMIT) };
                if a == b { return Err("reference arguments must name distinct locals"); }
                let a = self.slots.get(a).ok_or(LIMIT)?;
                let b = self.slots.get(b).ok_or(LIMIT)?;
                if a.kind == b.kind { return Err("the call requires one number reference and one text reference"); }
                *borrow = Some(Borrow { callee: callee.clone(), order: [a.kind, b.kind] });
                let (a, b) = (a.ptr.clone(), b.ptr.clone());
                self.line(format_args!("call void @borrow_leaf(ptr {a}, ptr {b})"));
            }
            Stmt::Print(_, items, false) => {
                let values = items.iter().map(|e| self.item(e)).collect::<Result<Vec<_>, _>>()?;
                self.line("call void @rt_console_begin()");
                self.line("call void @rt_nl()");
                for (i, v) in values.into_iter().enumerate() {
                    if i != 0 { self.line("call void @rt_sep()"); }
                    match v.kind {
                        Kind::Number => self.line(format_args!("call void @f1_print(%f1_cell {})", v.ssa)),
                        Kind::Text => self.line(format_args!("call void @borrow_print_text(%borrow_text {})", v.ssa)),
                    }
                }
                self.line("call void @rt_console_end()");
            }
            _ => return Err(LIMIT),
        }
        Ok(())
    }
    fn function(&mut self, f: &Func, helper: Option<&str>, borrow: &mut Option<Borrow>, origins: &[(String, usize)], traced: bool) -> Result<(), String> {
        self.slots.clear();
        if helper.is_some() {
            self.ir.push_str("define i64 @ll_main() {\nentry:\n");
        } else {
            let signature = borrow.as_ref().filter(|sig| sig.callee == f.name).ok_or("expected one confirmed local borrow call")?;
            self.ir.push_str("define internal void @borrow_leaf(ptr %borrow_a, ptr %borrow_b) {\nentry:\n");
            for ((name, kind), ptr) in f.params.iter().zip(signature.order).zip(["%borrow_a", "%borrow_b"]) {
                self.slots.insert(name.clone(), Slot { kind, ptr: ptr.into() });
            }
        }
        if traced { self.ir.push_str(TRACE_FRAME); }
        let Some((Stmt::Ret(_, None), body)) = f.stmts.split_last() else { return Err("expected final bare or NIL return".into()) };
        for s in body {
            let line = stmt_line(s);
            if traced {
                let (path, source_line) = origins.get(line.saturating_sub(1)).map(|(p, l)| (p.as_str(), *l)).unwrap_or(("<unknown>", line));
                let label = format!("  at {} ({path}:{source_line})\n", f.name);
                let symbol = self.bytes(label.as_bytes());
                self.line(format_args!("store volatile ptr {symbol}, ptr %borrow_trace_text"));
                self.line(format_args!("store volatile i64 {}, ptr %borrow_trace_len", label.len()));
            }
            self.statement(s, helper, borrow).map_err(|e| format!("line {line}: {e}"))?;
        }
        if traced { self.line("store volatile ptr %borrow_trace_prev, ptr @hbc_trace_top"); }
        self.line(if helper.is_some() { "ret i64 0" } else { "ret void" });
        self.ir.push_str("}\n");
        Ok(())
    }
}

const TRACE_FRAME: &str = "  %borrow_trace_frame = alloca [3 x i64], align 8
  %borrow_trace_prev = load ptr, ptr @hbc_trace_top
  %borrow_trace_text = getelementptr [3 x i64], ptr %borrow_trace_frame, i64 0, i64 1
  %borrow_trace_len = getelementptr [3 x i64], ptr %borrow_trace_frame, i64 0, i64 2
  store ptr %borrow_trace_prev, ptr %borrow_trace_frame
  store ptr null, ptr %borrow_trace_text
  store i64 0, ptr %borrow_trace_len
  store volatile ptr %borrow_trace_frame, ptr @hbc_trace_top
";

fn source_gate(src: &str) -> Result<(), String> {
    use Tok::*;
    let mut section = 0;
    for (i, raw) in src.lines().enumerate() {
        let line = i + 1;
        let ts = tokenizer::tokenize(raw, line)?;
        if ts.is_empty() { continue; }
        let allowed = match (section, &ts[..]) {
            (0, [KwFunction, Ident(n), LParen, RParen]) if n == "main" => { section = 1; true }
            (1, [KwReturn]) => { section = 2; true }
            (2, [KwFunction, Ident(n), LParen, Ident(_), Comma, Ident(_), RParen]) if n != "main" && n != "iif" => { section = 3; true }
            (3, [KwReturn] | [KwReturn, KwNil]) => { section = 4; true }
            (1 | 3, [Question, rest @ ..] | [Ident(_), Assign, rest @ ..]) | (1, [KwLocal, rest @ ..]) =>
                rest.iter().all(|t| match t {
                    // Source must exclude syntax that could otherwise fold away.
                    Int(s) => s.parse::<i64>().is_ok(),
                    Str(s) => s.bytes().all(|b| (b' '..=b'~').contains(&b)),
                    Ident(_) | LParen | RParen | Comma | Assign | Plus | Minus | EqEq => true,
                    _ => false,
                }),
            (1, [Ident(_), LParen, At, Ident(_), Comma, At, Ident(_), RParen]) => true,
            _ => false,
        };
        if !allowed { return Err(format!("line {line}: {LIMIT}")); }
    }
    if section != 4 { return Err("expected Main and its one mixed-borrow helper".into()); }
    Ok(())
}

pub(super) fn compile(src: &str, origins: &[(String, usize)], output: &str, traced: bool) -> Result<(), String> {
    source_gate(src)?;
    let program = parse_units(src, true)?;
    let [main, helper] = &program.funcs[..] else { return Err(LIMIT.into()); };
    if main.name != "main" || !main.params.is_empty() || helper.params.len() != 2
        || main.init || helper.init || !program.classes.is_empty() || !program.methods.is_empty() || !program.externs.is_empty() {
        return Err(LIMIT.into());
    }
    let mut emitter = Emitter::default();
    let mut borrow = None;
    emitter.function(main, Some(&helper.name), &mut borrow, origins, traced)?;
    emitter.function(helper, None, &mut borrow, origins, traced)?;
    let ir = format!("{}\n{}\n{}\n{}", include_str!("llvm_dyn_f1.ll"), include_str!("llvm_dyn_borrow.ll"), emitter.data, emitter.ir);
    let mut runtime = real_main_emit::llvm_runtime(Target::Linux);
    runtime.push_str("\n.globl hbc_trace_top\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
    std::fs::write(format!("{output}.runtime.s"), runtime).map_err(|e| e.to_string())?;
    std::fs::write(output, ir).map_err(|e| e.to_string())
}
