PROCEDURE Main()
   LOCAL r, w
   w := 2
   r := PadC("abcdef", w)
   ? "seed", ValType(r), "[" + r + "]"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.7
      r := PadC("abcdef", w)
      ? "f27", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f27 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.0
      r := PadC("abcdef", w)
      ? "f20", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f20 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 0.5
      r := PadC("abcdef", w)
      ? "f05", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f05 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -1.5
      r := PadC("abcdef", w)
      ? "fn15", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "fn15 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 100.9
      r := PadC("abcdef", w)
      ? "f100", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "f100 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := NIL
      r := PadC("abcdef", w)
      ? "vnil", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vnil caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := "x"
      r := PadC("abcdef", w)
      ? "vsx", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vsx caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := .T.
      r := PadC("abcdef", w)
      ? "vlog", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "vlog caught"
   END SEQUENCE
   ? "after"
RETURN
