PROCEDURE Main()
   LOCAL r, w
   w := 2
   r := Right("abcdef", w)
   ? "seed", ValType(r), "[" + r + "]"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.7
      r := Right("abcdef", w)
      ? "f27", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f27 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.0
      r := Right("abcdef", w)
      ? "f20", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f20 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 0.5
      r := Right("abcdef", w)
      ? "f05", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f05 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -1.5
      r := Right("abcdef", w)
      ? "fn15", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "fn15 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 100.9
      r := Right("abcdef", w)
      ? "f100", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f100 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := NIL
      r := Right("abcdef", w)
      ? "vnil", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vnil caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := "x"
      r := Right("abcdef", w)
      ? "vsx", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vsx caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := .T.
      r := Right("abcdef", w)
      ? "vlog", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vlog caught"
   END SEQUENCE
   ? "after"
RETURN
