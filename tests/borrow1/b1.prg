FUNCTION Cnt(cS, cT)
RETURN At(cT, cS) + Len(cS) * 100
FUNCTION Mid2(cS, n)
RETURN SubStr(cS, n, 2) + "<" + SubStr(cS, 1, 1)
PROCEDURE Main()
LOCAL c := "banana"
LOCAL t := "na"
LOCAL r := 0
? Cnt(c, t)
? Cnt(c, t)
? Cnt(c, "an")
? Cnt("bandana", t)
? Cnt(c + "xx", t)
? Mid2(c, 2)
? Mid2(c, 4)
r := Cnt(c, t) + Cnt(c, t)
? r
? c, t
RETURN
