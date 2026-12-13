PROCEDURE Main()
   PackText()
   IF .F.
      ? Len( PackText() )
   ENDIF
   RETURN
FUNCTION PackText()
   RETURN { "" }
