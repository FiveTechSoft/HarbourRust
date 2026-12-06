// hbc-only memory balance: borrowed read-only string arguments (BORROW-1)
FUNCTION Rd(cS, n)
RETURN At("a", cS) + n + Len(cS)
FUNCTION Chain(cS)
RETURN Rd(cS, 1) + Rd(cS, 2)
FUNCTION Id(cS)
LOCAL d := cS
RETURN d
FUNCTION Round1(nn)
LOCAL i := 0
LOCAL c := "banana"
LOCAL t := 0
LOCAL r
FOR i := 1 TO nn
   t := t + Rd(c, i) + Chain(c) + Rd(c + "x", 1)
   BEGIN SEQUENCE
      t := t + Rd(c, 3)
      IF i % 5 > 2
         Break("stop" + Str(i, 4))
      ENDIF
      t := t + 1
   RECOVER USING r
      t := t + 7 + Len(c)
   END SEQUENCE
NEXT
RETURN t
FUNCTION Main()
LOCAL baseline, h
h := Round1(@N@)
baseline := hb_memcheck()
h := Round1(@N@)
? "t", h
? "pending", hb_memcheck() - baseline
RETURN NIL
