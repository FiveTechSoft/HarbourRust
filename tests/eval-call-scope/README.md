# Straight-line Eval binding evidence

Ordinary Linux code can reuse a local declared in the initial declaration prefix for successive output-only block literals with the same arity. The checker associates each direct Eval statement with the literal installed at that point. Calls must pass the exact number of literal string arguments. All participating blocks use borrowed string parameters and the existing NIL return pair. A final unread reassignment is accepted only if its literal has the same limited form. No new evidence is generated for declarations after executable statements; preexisting extensions remain as they were. No new code generation, capture, block ownership, callback or indirect-call rules apply. A use that crosses a branch join, escapes, aliases or changes the callable shape falls back to the old checker.

Run with the candidate, its base compiler and a GTSTD build of pinned Harbour (`694428e1c12f726675b19324d62167fa77d68185`):

```
python3 tests/eval-call-scope/check.py ./candidate ./base /path/to/hbmk2
```

The test compares exact stdout, stderr and exit status in both native Linux paths. It covers successive evaluations, an unread replacement, an existing integer control, two functions reusing a local name, multiple statements on one physical line, and the boundary between initial declarations and late declarations. This does not admit the full upstream `codebloc.prg`, whose reused local crosses more kinds of control and value use than the proof allows.
