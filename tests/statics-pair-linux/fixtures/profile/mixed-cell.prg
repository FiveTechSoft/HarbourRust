STATIC text
PROCEDURE Main() // Cell stores cannot infer the type behind a getter.
   STATIC history
   text := "saved"
   history := { 7, NIL }
   history[2] := ReadText()
   ? history[2]
   RETURN
FUNCTION ReadText()
   RETURN text
