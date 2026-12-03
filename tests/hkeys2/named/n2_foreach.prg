PROCEDURE Main()
   LOCAL h := {=>}, k
   h[7] := 1
   FOR EACH k IN hb_HKeys(h)
      ? k
   NEXT
RETURN
