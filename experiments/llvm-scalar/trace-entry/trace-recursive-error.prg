FUNCTION Dive(n)
   IF n < 0
      RETURN 1
   ENDIF
   IF n > 0
      RETURN Dive(n-1) + 1
   ENDIF
   LOCAL a := { 17, 23 }
   RETURN a[n+3]
PROCEDURE Main()
   ?? "prefix", "  "
   OutErr("before")
   ? Dive(3)
   RETURN
