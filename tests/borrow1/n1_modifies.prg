FUNCTION Mut(cS)
cS := cS + "Z"
RETURN cS
PROCEDURE Main()
LOCAL c := "banana"
? Mut(c), c
? Mut(c), c
RETURN
