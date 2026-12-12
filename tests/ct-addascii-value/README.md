# AddAscii local string by value

In native Linux without macros or threads, the generated AddAscii prelude
copies the first argument if it is a local initialized from a string
literal and the other two arguments are signed i32 literals. The existing
transformation and its return type stay unchanged. Both CSetRef states
return the transformed string and leave the original local intact.

Programs using reference arguments with AddAscii remain on the old path.
The intact upstream example remains rejected. Typed reference consumers
that already agreed with Harbour still agree. An existing mismatched
return type with CSetRef enabled is explicitly preserved, not counted as
parity, and no reference behavior or census is changed.
