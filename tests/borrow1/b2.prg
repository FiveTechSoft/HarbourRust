FUNCTION Inner(cS)
RETURN Asc(cS) + At("n", cS)
FUNCTION Outer(cS, n)
RETURN Inner(cS) * 10 + Inner(cS) + n
PROCEDURE Main()
LOCAL c := "banana"
LOCAL i := 0
LOCAL tot := 0
DO WHILE i < 5
   tot := tot + Outer(c, i)
   i := i + 1
ENDDO
? tot, Outer(c, 1), Outer(c, 2)
? c
RETURN
