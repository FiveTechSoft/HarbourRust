PROCEDURE Main()
   ? EnsureDay( 0d20261206 )
   RETURN
FUNCTION EnsureDay( day )
   LOCAL out := 0d20261206
   IF .NOT. HB_ISDATE( day )
      day := 0
      out := day
   ENDIF
   RETURN out
