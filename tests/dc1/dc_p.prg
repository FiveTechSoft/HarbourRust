PROCEDURE Main()
   LOCAL s := "ab", w
   w := 5
   ? "1[" + PadL(s, w) + "]"
   w := 0
   ? "2[" + PadL(s, w) + "]"
   w := -1
   ? "3[" + PadL(s, w) + "]"
   w := 2
   ? "4[" + PadL(s, w) + "]"
RETURN
