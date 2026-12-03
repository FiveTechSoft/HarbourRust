PROCEDURE Main()
   LOCAL h := {=>}
   hb_HSetCaseMatch(h, .F.)
   h["ABC"] := "x"
   hb_HSetCaseMatch(h, 0)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk caught"
   END SEQUENCE
RETURN
