PROCEDURE Main()
   LOCAL h := {=>}
   BEGIN SEQUENCE WITH {|e| Break(e)}
      hb_HSetCaseMatch(h, "x")
      ? "str ok"
   RECOVER USING e
      ? "str caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      hb_HSetCaseMatch(h, NIL)
      ? "nil ok"
   RECOVER USING e
      ? "nil caught"
   END SEQUENCE
RETURN
