PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {1}
   ASize(a, 2)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      SWITCH a[2]
      CASE 1
         ? "one"
      OTHERWISE
         ? "oth"
      ENDSWITCH
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
