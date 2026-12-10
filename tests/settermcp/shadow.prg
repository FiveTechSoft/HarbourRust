PROCEDURE ProbeLocalTerminalName()
   LOCAL sample := TerminalNameCard():New()
   ? __mvExist("profile_probe_missing")
   ? hb_setTermCP("EN"), sample:Current(), sample:initial
RETURN NIL

STATIC FUNCTION hb_setTermCP(value)
RETURN value + "-local"

CREATE CLASS TerminalNameCard
   DATA initial INIT hb_setTermCP("EN")
   METHOD Current()
ENDCLASS

METHOD Current() CLASS TerminalNameCard
RETURN hb_setTermCP("EN")
