PROCEDURE Main()
   LOCAL h := {=>}
   h["ABC"] := "x"
   hb_HSetCaseMatch(h, 1)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk caught"
   END SEQUENCE
   ? "exact[" + h["ABC"] + "]"
RETURN
