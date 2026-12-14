// SPDX-License-Identifier: MIT
//! A print-only digest route. Bytes are rendered as one GTSTD item, never
//! exposed as a language value, owned string or C string.
use super::{parse_units, real_main_emit, stmt_line, tokenizer, Expr, Stmt, Target, Tok};
use std::fmt::Write;
const LIMIT: &str = "LLVM closed digest requires literal SHA1/HMAC arguments and optional literal output affixes";

struct Item<'a> { digest: Option<(&'a str, &'a [Expr])>, before: Vec<&'a str>, after: Vec<&'a str> }
fn parts<'a>(e: &'a Expr, item: &mut Item<'a>) -> Result<(), &'static str> {
    match e {
        Expr::Str(s) => if item.digest.is_some() { item.after.push(s); } else { item.before.push(s); },
        Expr::Bin('+', l, r) => { parts(l, item)?; parts(r, item)?; }
        Expr::Call(n, a) if (n == "hb_sha1" || n == "hb_hmac_sha1") && item.digest.is_none() => item.digest = Some((n, a)),
        _ => return Err(LIMIT),
    }
    Ok(())
}
#[derive(Default)]
struct Emit { id: usize, globals: String, ir: String }
impl Emit {
    fn text(&mut self, s: &str) -> String {
        self.id += 1;
        let name = format!("@digest_s{}", self.id);
        let bytes: String = s.bytes().map(|b| format!("\\{b:02X}")).collect();
        writeln!(self.globals, "{name} = private constant [{} x i8] c\"{bytes}\"", s.len()).unwrap();
        name
    }
    fn item(&mut self, e: &Expr) -> Result<(String, usize), &'static str> {
        let mut p = Item { digest: None, before: vec![], after: vec![] };
        parts(e, &mut p)?;
        let prefix = p.before.concat(); let suffix = p.after.concat();
        let Some((name, args)) = p.digest else { return Ok((self.text(&prefix), prefix.len())); };
        let hmac = name == "hb_hmac_sha1";
        let nargs = if hmac { 2 } else { 1 };
        if args.len() < nargs || args.len() > nargs + 1 || prefix.len() + suffix.len() > 256 { return Err(LIMIT); }
        let raw = match args.get(nargs) { None | Some(Expr::Log(false)) => false, Some(Expr::Log(true)) => true, _ => return Err(LIMIT) };
        let mut abi = Vec::new();
        for a in &args[..nargs] {
            let Expr::Str(s) = a else { return Err(LIMIT) };
            if s.len() > 4096 { return Err(LIMIT); }
            let ptr = self.text(s);
            abi.push(format!("ptr {ptr}, i64 {}", s.len()));
        }
        let stem = self.id;
        let len = if raw { 20 } else { 40 };
        let size = prefix.len() + len + suffix.len();
        let buf = format!("%item{stem}"); let bin = format!("%bin{stem}");
        let region = format!("%digest{stem}");
        writeln!(self.ir, "  {buf} = alloca i8, i64 {size}, align 8\n  {region} = getelementptr inbounds i8, ptr {buf}, i64 {}", prefix.len()).unwrap();
        let bin = if raw { &region } else { writeln!(self.ir, "  {bin} = alloca [20 x i8], align 8").unwrap(); &bin };
        let routine = if hmac { "hbc_hmac_sha1_digest" } else { "hbc_sha1_digest" };
        writeln!(self.ir, "  call void @{routine}({}, ptr {bin})", abi.join(", ")).unwrap();
        if !raw { writeln!(self.ir, "  call void @hbc_sha1_hex(ptr {bin}, ptr {region})").unwrap(); }
        for (i, (s, offset)) in [(prefix.as_str(), 0), (suffix.as_str(), prefix.len() + len)].into_iter().enumerate() {
            if s.is_empty() { continue; }
            let src = self.text(s); let dest = format!("%affix{stem}_{i}");
            writeln!(self.ir, "  {dest} = getelementptr inbounds i8, ptr {buf}, i64 {offset}\n  call void @digest_copy(ptr {src}, ptr {dest}, i64 {})", s.len()).unwrap();
        }
        Ok((buf, size))
    }
}

fn gate(src: &str) -> Result<(), String> {
    use Tok::*;
    let mut state = 0;
    for (i, line) in src.lines().enumerate() {
        let n = i + 1; let tokens = tokenizer::tokenize(line, n)?;
        if tokens.is_empty() { continue; }
        let valid = match (state, tokens.as_slice()) {
            (0, [KwFunction, Ident(s), LParen, RParen]) if s == "main" => { state = 1; true }
            (1, [KwReturn]) => { state = 2; true }
            (1, [Question | QuestionQ, rest @ ..]) => rest.iter().all(|t| match t {
                Str(s) => s.bytes().all(|b| (b' '..=b'~').contains(&b) && b != b'&'),
                Ident(n) => matches!(n.as_str(), "hb_sha1" | "hb_hmac_sha1"),
                Plus | Comma | LParen | RParen | LogT | LogF => true,
                _ => false,
            }),
            _ => false,
        };
        if !valid { return Err(format!("line {n}: {LIMIT}")); }
    }
    if state != 2 { return Err(LIMIT.into()); }
    Ok(())
}

pub(super) fn compile(src: &str, origins: &[(String, usize)], output: &str, trace: bool) -> Result<(), String> {
    gate(src)?;
    let p = parse_units(src, true)?;
    let [f] = &p.funcs[..] else { return Err(LIMIT.into()) };
    if f.name != "main" || f.init || !f.params.is_empty() || !p.classes.is_empty() || !p.methods.is_empty() || !p.externs.is_empty() { return Err(LIMIT.into()); }
    let Some((Stmt::Ret(_, None), body)) = f.stmts.split_last() else { return Err(LIMIT.into()) };
    let mut e = Emit::default();
    e.ir.push_str("define i64 @ll_main() {\nentry:\n");
    if trace { e.ir.push_str(TRACE); }
    for st in body {
        let line = stmt_line(st);
        let Stmt::Print(_, items, inline) = st else { return Err(LIMIT.into()) };
        if trace {
            let (file, n) = origins.get(line.saturating_sub(1)).map(|(p,n)|(p.as_str(),*n)).unwrap_or(("<unknown>",line));
            let text = format!("  at main ({file}:{n})\n");
            let mark = e.text(&text);
            writeln!(e.ir, "  store volatile ptr {mark}, ptr %trace_text\n  store volatile i64 {}, ptr %trace_len", text.len()).unwrap();
        }
        let fields = items.iter().map(|i| e.item(i)).collect::<Result<Vec<_>, _>>().map_err(|reason| format!("line {line}: {reason}"))?;
        e.ir.push_str("  call void @rt_console_begin()\n");
        if !inline { e.ir.push_str("  call void @rt_nl()\n"); }
        for (i, (data, size)) in fields.iter().enumerate() {
            if i > 0 { e.ir.push_str("  call void @rt_sep()\n"); }
            writeln!(e.ir, "  call void @rt_str(ptr {data}, i64 {size})").unwrap();
        }
        e.ir.push_str("  call void @rt_console_end()\n");
    }
    if trace { e.ir.push_str("  store volatile ptr %trace_old, ptr @hbc_trace_top\n"); }
    e.ir.push_str("  ret i64 0\n}\n");
    let result = format!("{IR}\n{}\n{}", e.globals, e.ir);
    let mut rt = real_main_emit::llvm_runtime(Target::Linux);
    rt.push_str("\n.globl hbc_trace_top\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
    rt.push_str(lf_str!("../generated/hrsha1.s"));
    std::fs::write(format!("{output}.runtime.s"), rt).map_err(|e| e.to_string())?;
    std::fs::write(output, result).map_err(|e| e.to_string())
}

const TRACE: &str = "  %frame = alloca [3 x i64], align 8
  %trace_old = load ptr, ptr @hbc_trace_top
  %trace_text = getelementptr [3 x i64], ptr %frame, i64 0, i64 1
  %trace_len = getelementptr [3 x i64], ptr %frame, i64 0, i64 2
  store ptr %trace_old, ptr %frame
  store ptr null, ptr %trace_text
  store i64 0, ptr %trace_len
  store volatile ptr %frame, ptr @hbc_trace_top
";
const IR: &str = "@hbc_trace_top = external dso_local global ptr
declare void @rt_console_begin()
declare void @rt_console_end()
declare void @rt_nl()
declare void @rt_sep()
declare void @rt_str(ptr, i64)
declare void @hbc_sha1_digest(ptr, i64, ptr)
declare void @hbc_hmac_sha1_digest(ptr, i64, ptr, i64, ptr)
declare void @hbc_sha1_hex(ptr, ptr)
; Avoid an external memcpy dependency in the freestanding ELF.
define internal void @digest_copy(ptr %src, ptr %dst, i64 %len) {
entry:
  br label %check
check:
  %i = phi i64 [0, %entry], [%next, %copy]
  %done = icmp eq i64 %i, %len
  br i1 %done, label %exit, label %copy
copy:
  %s = getelementptr i8, ptr %src, i64 %i
  %d = getelementptr i8, ptr %dst, i64 %i
  %byte = load i8, ptr %s
  store volatile i8 %byte, ptr %d
  %next = add i64 %i, 1
  br label %check
exit:
  ret void
}
";
