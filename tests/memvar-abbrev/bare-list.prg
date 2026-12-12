PROC Main()
   PUBL jar, pail := .T., pack := NIL
   Show()
   ? jar, pail, pack
RETURN
STATIC PROC Show()
   PRIV jar, pail := .F., pack := 24
   ? jar, pail, pack
RETURN
