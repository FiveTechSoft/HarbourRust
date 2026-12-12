STATIC text
PROCEDURE Main() // Mixed program with known scalar element writes.
   STATIC history
   text := "saved"
   history := { 7, NIL }
   history[2] := 11
   ? text, history[1], history[2]
   RETURN
