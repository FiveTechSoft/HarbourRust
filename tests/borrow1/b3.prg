FUNCTION Rd(cS, n)
RETURN At("z", cS) + n + Len(cS)
PROCEDURE Main()
LOCAL c := Replicate("abc", 200000)
LOCAL i := 0
LOCAL t := 0
DO WHILE i < 100000
   t := t + Rd(c, i)
   i := i + 1
ENDDO
? t
? Len(c)
RETURN
