# Linux hbnf time-setting fallback

On native Linux the hbnf function reports false, without setting the clock.
An omitted argument, NIL literal, or checked string is supported. String
expressions still run once; only a temporary owned by this evaluation is
released here. Source and EXTERNAL dispatch retain precedence.

The real entry's parameter is also accepted after the initial
NIL-to-Time() default, when the slot is never otherwise written, borrowed
or captured. Other Dyn arguments are outside the slice. No time parsing,
clock adjustment, or change to Time() itself is introduced.

The intact original and pinned hbnf C module are checked against each
process's own wall-clock interval and timezone. This avoids a false
failure when separate runs cross a second or midnight.
