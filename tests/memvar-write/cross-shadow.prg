PROC Main()
   PRIVATE token := 10
   ChangeToken()
   ? token
RETURN
STATIC PROC ChangeToken()
   LOCAL token := 20
   M->token := 31
   ? token, M->token
RETURN
