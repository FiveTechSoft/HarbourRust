PROCEDURE Main()
   LOCAL s := "Hello, World", e := "", a := "ab", n := 0, k := 0, t := "", f := "*", z := ""
   FOR n := -3 TO 16
      ? "A", n, "[" + PadL(s, n) + "]", "[" + PadL(e, n) + "]", "[" + PadL(a, n) + "]", "[" + PadL("x", n) + "]"
      ? "B", n, "[" + PadL(s, n, f) + "]", "[" + PadL(a, n, f) + "]", "[" + PadL(a, n, "xy") + "]", "[" + PadL(a, n, z) + "]"
      ? "C", n, "[" + PadR(s, n) + "]", "[" + PadC(s, n) + "]", "[" + PadC(a, n) + "]"
      t := PadL(s, n)
      ? "D", n, Len(t), Asc(Left(t + " ", 1)), Asc(Right(" " + t, 1))
   NEXT
   FOR k := 0 TO 5
      ? "E", k, "[" + PadL(Left(s, k), 3) + "]", "[" + PadL(Right(s, k), 4) + "]", "[" + PadL(SubStr(s, 3, k), 2) + "]"
   NEXT
RETURN
