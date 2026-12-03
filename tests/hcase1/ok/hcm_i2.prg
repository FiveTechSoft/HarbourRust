PROCEDURE Main()
   LOCAL h := {=>}
   hb_HSetCaseMatch(h, 2)
   h["ABC"] := "x"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk caught"
   END SEQUENCE
   hb_HSetCaseMatch(h, -1)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk2[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk2 caught"
   END SEQUENCE
RETURN
