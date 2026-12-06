PROCEDURE Main()
   ? EnsureDay( Date() )
   RETURN
FUNCTION EnsureDay( day )
   LOCAL out := Date()
   IF .NOT. HB_ISDATE( day )
      day := 0
      out := day
   ENDIF
   RETURN out
