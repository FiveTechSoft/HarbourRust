# Skipping `hb_FNameSplit` outputs

A literal `NIL` or an omitted position means no output for that slot.
Later addresses keep their positions. Existing type, platform, arity,
and no-duplicate guards remain unchanged. An expression that may return
NIL is not a placeholder, and still rejects. The parser already gives a
hole the literal NIL node; the existing emitter already passes a null
address for every non-output position.

The whole original programs using this form still have separate library
or runtime blockers. The gate uses their public call shape without those
dependencies or file effects.
