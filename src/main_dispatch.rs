// main_dispatch, extracted from
// hbc.rs in round 370 (2026-12-18).
// Split of src/hbc.rs, same method as
// rounds 14-369: the code moved
// verbatim, modulo a uniform four-
// space dedent (the span was the
// whole body of main, one level
// shallower here). The inverse check
// in move370.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; its four comment
// lines move with it.
//
// FOURTH round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the round-367/368/369 patch
// (push of batch 357-366 confirmed in
// remote main as e825730 over
// 09467ea). Rounds accumulate locally
// in this batch; push preparation
// comes at batch close: transplant
// onto the then-current remote HEAD
// plus full re-verification, then
// push in chunks.
//
// Re-measured on that tree (hbc.rs
// 9,527 lines; census370.log in
// ~/workspace/hr-gate370/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, and main stands alone at 21,
// the smallest remaining span in this
// sweep. Earlier rounds deferred main
// behind equal-span codegen helpers
// as the wider radius; now it is the
// smallest span outright and its
// radius fits the whole-body pattern:
// hbc.rs keeps the fn main entry
// wrapper with name and signature
// exact, there are no call sites in
// code (the runtime invokes it), and
// the body is one self-contained
// entry judgement. The larger spans
// above write program-wide
// thread-locals (compute_int_only with
// four of them plus unsafe raw
// pointers, data_store_check writes
// DATA_OBJ, alias_prepare writes
// ALIAS_INFO), rewrite the whole
// emitted assembly (finalize_threads
// pair, whose Windows leg is only
// reached on the Windows target), or
// read CLASSES with the ambiguity
// error (receiver_pin_class).
//
// What it does: collect argv, fold
// the argv0 file stem to lowercase,
// and go direct to real_main when
// HBC_BORROW_RETRY is present in the
// environment (any value), the stem
// is hbmk2, or argv1 is --hbmk2.
// Otherwise attempt 1 is the unchanged
// compiler in a child process (same
// executable via current_exe, same
// argv[1..], env mark "", stdin and
// stdout inherited, stderr piped).
// Only a failure whose stderr
// contains "moved" gets exactly one
// second attempt with mark "*" (which
// enables borrow_readonly_args in
// real_main); if that succeeds its
// result replaces the first, if it
// fails too the first error is what
// the user sees. The chosen stderr is
// written out and the process exits
// with the child status code, or 1
// when the child died by signal.
// Measured bounds, kept as they are:
// a moved failure the borrow cannot
// rescue (same variable in two
// arguments, callee writes the
// parameter) still shows the first
// error; a rescue followed by a later
// error shows the moved error, not
// the later one; mark values other
// than exactly "*" (empty, space,
// "**", garbage) are direct without
// borrow; the borrow itself rejects
// array arguments and uninferrable
// return-only parameters under "*",
// which the child path never reaches
// when attempt 1 already succeeds;
// usage exits 2 and hbmk2 mode exits
// 6, forwarded exactly. The
// current_exe failure, child spawn
// failure and signal-code legs are
// audited but not triggered by the
// probes: no measured input reaches
// them on this host.
//
// AUDIT: the return type is (); the
// three early returns (direct leg,
// current_exe error, spawn error)
// return from this dispatch exactly
// as they returned from main, since
// the wrapper is a single tail call.
// There is no break or continue; the
// one closure (the child runner,
// capturing the executable path and
// argv by reference) moves whole. No
// recursion in code: the child is a
// process boundary, re-entering this
// same entry with the env mark set,
// so argv, environment, stdin,
// stdout, stderr and exit code cross
// it unchanged. No thread-local or
// static is read or written and no
// declaration moves. Free names via
// super:: env, process and real_main.
//
// DESIGN (whole body as one helper):
// the direct/child judgement, the
// retry rule and the exit forwarding
// are one entry contract; splitting
// them would publish partial entry
// paths for no gain. The whole-body
// input is already exactly the
// process's: argv and environment
// in, real_main or a child process
// out.
//
// EQUIVALENCE: the same conditions
// choose the same leg, the same
// child runs with the same mark, the
// same stderr is shown and the same
// exit code leaves the process,
// exactly as before.

use super::{env, process, real_main};

pub(crate) fn main_dispatch() {
let a: Vec<String> = env::args().collect();
let stem = a.get(0).map(|s| std::path::Path::new(s).file_stem().map(|x| x.to_string_lossy().to_ascii_lowercase()).unwrap_or_default()).unwrap_or_default();
let direct = env::var("HBC_BORROW_RETRY").is_ok() || stem == "hbmk2" || a.get(1).map(|s| s.as_str()) == Some("--hbmk2");
if direct { real_main(); return; }
// BORROW-1: attempt 1 is the unchanged compiler in a child process. Only a
// failure whose message is moved gets exactly ONE second
// attempt with the read-only argument borrow; if that fails too, the error
// of attempt 1 is what the user sees.
use std::io::Write;
let exe = match env::current_exe() { Ok(e) => e, Err(_) => { real_main(); return; } };
let run = |mark: &str| std::process::Command::new(&exe).args(&a[1..]).env("HBC_BORROW_RETRY", mark)
    .stdin(std::process::Stdio::inherit()).stdout(std::process::Stdio::inherit()).stderr(std::process::Stdio::piped()).output();
let first = match run("") { Ok(o) => o, Err(_) => { real_main(); return; } };
let mut out = first;
if !out.status.success() && String::from_utf8_lossy(&out.stderr).contains("moved") {
    if let Ok(second) = run("*") { if second.status.success() { out = second; } }
}
let _ = std::io::stderr().write_all(&out.stderr);
process::exit(out.status.code().unwrap_or(1));
}
