PROCEDURE Main()
   LOCAL r, w
   w := 2
   r := SubStr("abcdef", w)
   ? "seed", ValType(r), "[" + r + "]"
   w := 2
   r := SubStr("abcdef", 2, w)
   ? "seed2", ValType(r), "[" + r + "]"
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.7
      r := SubStr("abcdef", w)
      ? "af27", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "af27 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.7
      r := SubStr("abcdef", 2, w)
      ? "bf27", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bf27 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.0
      r := SubStr("abcdef", w)
      ? "af20", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "af20 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 2.0
      r := SubStr("abcdef", 2, w)
      ? "bf20", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bf20 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 0.5
      r := SubStr("abcdef", w)
      ? "af05", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "af05 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 0.5
      r := SubStr("abcdef", 2, w)
      ? "bf05", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bf05 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -1.5
      r := SubStr("abcdef", w)
      ? "afn15", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "afn15 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -1.5
      r := SubStr("abcdef", 2, w)
      ? "bfn15", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bfn15 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -5.9
      r := SubStr("abcdef", w)
      ? "afn59", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "afn59 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := -5.9
      r := SubStr("abcdef", 2, w)
      ? "bfn59", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bfn59 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 100.9
      r := SubStr("abcdef", w)
      ? "af100", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "af100 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := 100.9
      r := SubStr("abcdef", 2, w)
      ? "bf100", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bf100 caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := NIL
      r := SubStr("abcdef", w)
      ? "avnil", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "avnil caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := NIL
      r := SubStr("abcdef", 2, w)
      ? "bvnil", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bvnil caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := "x"
      r := SubStr("abcdef", w)
      ? "avsx", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "avsx caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := "x"
      r := SubStr("abcdef", 2, w)
      ? "bvsx", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bvsx caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := .T.
      r := SubStr("abcdef", w)
      ? "avlog", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "avlog caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      w := .T.
      r := SubStr("abcdef", 2, w)
      ? "bvlog", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "bvlog caught"
   END SEQUENCE
   ? "after"
RETURN
