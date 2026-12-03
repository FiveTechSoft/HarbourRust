PROCEDURE Main()
   LOCAL h := {=>}
   hb_HSetCaseMatch(h, .F.)
   h["ABC"] := "x"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk caught"
   END SEQUENCE
RETURN
