PROCEDURE Main()
   LOCAL h := {=>}
   h["ABC"] := "x"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? "lk[" + h["abc"] + "]"
   RECOVER USING e
      ? "lk caught"
   END SEQUENCE
RETURN
