FUNCTION Two(a, b)
RETURN At("n", a) + Len(b)
PROCEDURE Main()
LOCAL c := "banana"
? Two(c, Left(c, 2))
? Two(c, Left(c, 3))
RETURN
