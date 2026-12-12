PROC Main()
   PRIV scratch := SubStr(Replicate("k", 22), AbortCount())
RETURN
STATIC FUNCTION AbortCount()
   Break(24)
RETURN 4
