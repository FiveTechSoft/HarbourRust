# Native Linux hbnf station login fallback

The pinned hbnf implementation prepares a space-filled response. Its Linux
interrupt service does not modify that response, so it reports an empty login
name for the admitted argument shapes. This compiler does not perform a
network query or emulate DOS interrupts.

Accepted: a direct call with omitted argument, literal NIL, or one checked
I64 literal/variable, on native Linux without macros or threads. The variable
is still evaluated. Other expression forms, including side effects, are not
admitted by this slice. User definitions and EXTERNAL symbols take precedence.
If a known dependency is replaced, the fallback is not selected. The original
entry point is compared unchanged against pinned Harbour and original hbnf.
