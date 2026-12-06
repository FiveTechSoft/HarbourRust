FUNCTION Id(cS)
RETURN cS
FUNCTION Pass(cS)
LOCAL d := cS
RETURN d + "!"
FUNCTION Keep(cS)
LOCAL d
d := cS
RETURN d
PROCEDURE Main()
LOCAL c := "banana"
LOCAL x
x := Id(c)
? x + "1", Id(c) + "2", c
? Pass(c), Pass(c), c
x := Keep(c)
? x, Keep(c), c
RETURN
