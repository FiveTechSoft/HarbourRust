// SPDX-License-Identifier: MIT
//! Closed two-level arrays. Proof of each index precedes emission; the
//! matrix slots themselves are real stack storage. No array can escape.
use super::{parse_units, real_main_emit, stmt_line, tokenizer, Expr, Stmt, Target, Tok};
use std::{collections::BTreeMap, fmt::Write};

const LIMIT: &str = "outside the closed two-level array subset";
const BOUNDS: &str = "index must be proven in bounds for its specific row or vector";
const MAX_CELLS: usize = 256;

enum Local {
    Nil,
    Scalar(String),
    Vector(Vec<i64>),
    Matrix { base: String, rows: Vec<(usize, usize)> },
}
#[derive(Default)]
struct Emit {
    serial: usize,
    cells: usize,
    text: String,
    ir: String,
    locals: BTreeMap<String, Local>,
}
impl Emit {
    fn temp(&mut self, s: impl std::fmt::Display) -> String {
        self.serial += 1;
        let name = format!("%m{}", self.serial);
        writeln!(self.ir, "  {name} = {s}").unwrap();
        name
    }
    fn bytes(&mut self, s: &str) -> String {
        self.serial += 1;
        let name = format!("@m_data{}", self.serial);
        let escaped: String = s.bytes().map(|b| format!("\\{b:02X}")).collect();
        writeln!(self.text, "{name} = private constant [{} x i8] c\"{escaped}\"", s.len()).unwrap();
        name
    }
    fn index(&self, e: &Expr) -> Result<i64, &'static str> {
        match e {
            Expr::Int(s) => s.parse().map_err(|_| BOUNDS),
            Expr::Call(n, args) if n == "val" => match args.as_slice() {
                [Expr::Str(s)] => {
                    let digits = s.trim_matches(' ');
                    if digits.is_empty() || !digits.bytes().all(|c| c.is_ascii_digit()) {
                        return Err("Val in an index requires an unsigned decimal string literal");
                    }
                    digits.parse().map_err(|_| BOUNDS)
                }
                _ => Err("Val in an index requires an unsigned decimal string literal"),
            },
            Expr::Index(n, i) => match self.locals.get(n) {
                Some(Local::Vector(values)) => Ok(values[checked_index(self.index(i)?, values.len())?]),
                _ => Err("an index lookup requires a closed integer vector"),
            },
            _ => Err(BOUNDS),
        }
    }
    fn at(&mut self, n: &str, row: &Expr, col: &Expr) -> Result<String, &'static str> {
        let Some(Local::Matrix { base, rows }) = self.locals.get(n) else { return Err(LIMIT) };
        let (offset, width) = rows[checked_index(self.index(row)?, rows.len())?];
        let pos = offset + checked_index(self.index(col)?, width)?;
        let base = base.clone();
        Ok(self.temp(format_args!("getelementptr inbounds %matrix_value, ptr {base}, i64 {pos}")))
    }
    fn scalar(&mut self, e: &Expr) -> Result<String, &'static str> {
        match e {
            Expr::Nil => Ok("zeroinitializer".into()),
            Expr::Str(s) => {
                let global = self.bytes(s);
                Ok(format!("{{ptr {global}, i64 {}}}", s.len()))
            }
            Expr::Var(n) => match self.locals.get(n) {
                Some(Local::Nil) => Ok("zeroinitializer".into()),
                Some(Local::Scalar(v)) => Ok(v.clone()),
                _ => Err("only scalar copies may be read from a local"),
            },
            Expr::Index2(n, row, col) => {
                let ptr = self.at(n, row, col)?;
                Ok(self.temp(format_args!("load %matrix_value, ptr {ptr}")))
            }
            _ => Err(LIMIT),
        }
    }
    fn collection(&mut self, values: &[Expr]) -> Result<Local, &'static str> {
        if values.is_empty() || values.len() > MAX_CELLS { return Err(LIMIT) }
        if values.iter().all(|v| matches!(v, Expr::Int(_))) {
            self.reserve(values.len())?;
            return Ok(Local::Vector(values.iter().map(|v| self.index(v)).collect::<Result<_, _>>()?));
        }
        let mut rows = Vec::new();
        let mut entries = Vec::new();
        for row in values {
            let Expr::ArrLit(items) = row else { return Err(LIMIT) };
            if items.is_empty() || items.len() > MAX_CELLS - entries.len() { return Err(LIMIT) }
            if !items.iter().all(|v| matches!(v, Expr::Nil | Expr::Str(_))) { return Err(LIMIT) }
            rows.push((entries.len(), items.len()));
            entries.extend(items.iter());
        }
        self.reserve(entries.len())?;
        let base = self.temp(format_args!("alloca %matrix_value, i64 {}, align 8", entries.len()));
        for (i, e) in entries.into_iter().enumerate() {
            let value = self.scalar(e)?;
            let ptr = self.temp(format_args!("getelementptr inbounds %matrix_value, ptr {base}, i64 {i}"));
            writeln!(self.ir, "  store %matrix_value {value}, ptr {ptr}").unwrap();
        }
        Ok(Local::Matrix { base, rows })
    }
    fn reserve(&mut self, count: usize) -> Result<(), &'static str> {
        self.cells += count;
        if self.cells > MAX_CELLS { return Err("closed arrays exceed the cell budget") }
        Ok(())
    }
    fn statement(&mut self, stmt: &Stmt) -> Result<(), &'static str> {
        match stmt {
            Stmt::Local(_, n, Expr::Nil) if !self.locals.contains_key(n) => {
                self.locals.insert(n.clone(), Local::Nil);
            }
            Stmt::Assign(_, n, e) => {
                let old = self.locals.get(n).ok_or(LIMIT)?;
                let next = match e {
                    Expr::ArrLit(values) if matches!(old, Local::Nil) => self.collection(values)?,
                    _ if matches!(old, Local::Nil | Local::Scalar(_)) => Local::Scalar(self.scalar(e)?),
                    _ => return Err("array roots cannot be rebound or copied"),
                };
                self.locals.insert(n.clone(), next);
            }
            Stmt::ArrSet2(_, n, row, col, e @ (Expr::Str(_) | Expr::Nil)) => {
                let ptr = self.at(n, row, col)?;
                let value = self.scalar(e)?;
                writeln!(self.ir, "  store %matrix_value {value}, ptr {ptr}").unwrap();
            }
            Stmt::Print(_, items, false) => {
                let values = items.iter().map(|e| self.scalar(e)).collect::<Result<Vec<_>, _>>()?;
                self.ir.push_str("  call void @rt_console_begin()\n  call void @rt_nl()\n");
                for (i, value) in values.iter().enumerate() {
                    if i != 0 { self.ir.push_str("  call void @rt_sep()\n"); }
                    writeln!(self.ir, "  call void @matrix_print(%matrix_value {value})").unwrap();
                }
                self.ir.push_str("  call void @rt_console_end()\n");
            }
            _ => return Err(LIMIT),
        }
        Ok(())
    }
}
fn checked_index(n: i64, len: usize) -> Result<usize, &'static str> {
    if n < 1 || n as u64 > len as u64 { return Err(BOUNDS) }
    Ok(n as usize - 1)
}

fn gate(src: &str) -> Result<(), String> {
    use Tok::*;
    let mut state = 0;
    let mut locals_closed = false;
    for (i, line) in src.lines().enumerate() {
        let n = i + 1;
        let ts = tokenizer::tokenize(line, n)?;
        if ts.is_empty() { continue }
        let ok = match (state, &ts[..]) {
            (0, [KwFunction, Ident(name), LParen, RParen]) if name == "main" => { state = 1; true }
            (1, [KwReturn]) => { state = 2; true }
            (1, [KwLocal, rest @ ..]) if !locals_closed => !rest.is_empty() && rest.iter().enumerate().all(|(i, t)| {
                if i % 2 == 0 { matches!(t, Ident(_)) } else { *t == Comma }
            }) && rest.len() % 2 == 1,
            (1, [Question | Ident(_), rest @ ..]) => {
                locals_closed = true;
                rest.iter().all(|t| match t {
                    Str(s) => s.bytes().all(|c| (b' '..=b'~').contains(&c)),
                    Int(s) => s.parse::<i64>().is_ok(),
                    Ident(_) | LParen | RParen | LBracket | RBracket | LBrace | RBrace | Comma | Assign | KwNil => true,
                    _ => false,
                })
            }
            _ => false,
        };
        if !ok { return Err(format!("line {n}: {LIMIT}")) }
    }
    if state != 2 { return Err("expected explicit Main and closing bare RETURN".into()) }
    Ok(())
}

pub(super) fn compile(src: &str, origins: &[(String, usize)], output: &str, trace: bool) -> Result<(), String> {
    gate(src)?;
    let prog = parse_units(src, true)?;
    let [f] = &prog.funcs[..] else { return Err(LIMIT.into()) };
    if f.name != "main" || f.init || !f.params.is_empty() || !prog.classes.is_empty() || !prog.methods.is_empty() || !prog.externs.is_empty() {
        return Err(LIMIT.into())
    }
    let Some((Stmt::Ret(_, None), body)) = f.stmts.split_last() else { return Err(LIMIT.into()) };
    let mut m = Emit::default();
    m.ir.push_str("define i64 @ll_main() {\nentry:\n");
    if trace { m.ir.push_str(TRACE); }
    for st in body {
        let line = stmt_line(st);
        if trace {
            let (file, n) = origins.get(line.saturating_sub(1)).map(|(f, n)| (f.as_str(), *n)).unwrap_or(("<unknown>", line));
            let msg = format!("  at main ({file}:{n})\n");
            let label = m.bytes(&msg);
            writeln!(m.ir, "  store volatile ptr {label}, ptr %trace_text\n  store volatile i64 {}, ptr %trace_len", msg.len()).unwrap();
        }
        m.statement(st).map_err(|e| format!("line {line}: {e}"))?;
    }
    if trace { m.ir.push_str("  store volatile ptr %trace_prev, ptr @hbc_trace_top\n"); }
    m.ir.push_str("  ret i64 0\n}\n");
    let ir = format!("{SUPPORT}\n{}\n{}", m.text, m.ir);
    let mut rt = real_main_emit::llvm_runtime(Target::Linux);
    rt.push_str("\n.globl hbc_trace_top\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
    std::fs::write(format!("{output}.runtime.s"), rt).map_err(|e| e.to_string())?;
    std::fs::write(output, ir).map_err(|e| e.to_string())
}

const TRACE: &str = "  %frame = alloca [3 x i64], align 8
  %trace_prev = load ptr, ptr @hbc_trace_top
  %trace_text = getelementptr [3 x i64], ptr %frame, i64 0, i64 1
  %trace_len = getelementptr [3 x i64], ptr %frame, i64 0, i64 2
  store ptr %trace_prev, ptr %frame
  store ptr null, ptr %trace_text
  store i64 0, ptr %trace_len
  store volatile ptr %frame, ptr @hbc_trace_top
";
const SUPPORT: &str = "%matrix_value = type { ptr, i64 }
@hbc_trace_top = external dso_local global ptr
@matrix_nil = private constant [3 x i8] c\"NIL\"
declare void @rt_console_begin()
declare void @rt_console_end()
declare void @rt_nl()
declare void @rt_sep()
declare void @rt_str(ptr, i64)
define internal void @matrix_print(%matrix_value %v) {
entry:
  %data = extractvalue %matrix_value %v, 0
  %size = extractvalue %matrix_value %v, 1
  %is_nil = icmp eq ptr %data, null
  %out = select i1 %is_nil, ptr @matrix_nil, ptr %data
  %len = select i1 %is_nil, i64 3, i64 %size
  call void @rt_str(ptr %out, i64 %len)
  ret void
}
";
