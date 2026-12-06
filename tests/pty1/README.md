# PTY1 step 1: terminal-output oracle gate (infrastructure only)

hbc has no model of Harbour's default terminal driver (gttrm) yet. This directory pins what the oracle does in a pseudo-terminal so a later step has something exact to match. hbc is not involved.

- tools/pty_run.py runs a program in a pty (80x25, TERM=xterm, own session with the pty as controlling terminal, keys typed one byte per 0.4 s starting 2 s after launch) and prints the final screen rendered with pyte, the exit code and the files left in its working directory.
- tests/pty1/ok/*.prg: own fixtures (@ SAY, SET ALTERNATE, WAIT, Inkey, GET/READ, mixed `?`/`@ SAY`/Row/Col, CLS). `.keys` is the typed input (escapes \r \n \t \e \\), `.screen` the capture.
- check.sh recompiles each fixture with the oracle (no -gtstd), runs it twice and requires deterministic output equal to the capture.

Limits: Linux only; pyte is a dependency of this gate only (pyte 0.8.2); the typed keys are part of the test definition; the screen is compared rendered, not as raw bytes (raw bytes carry run-dependent cursor reports). The oracle build of the capture is Harbour 3.2.1dev r2610242111 (commit 694428e1c12f726675b19324d62167fa77d68185, built on this box, no contribs).
