PROC Main()
   ? Exercise()
RETURN
STATIC FUNCTION Exercise()
   LOCAL cycle, caught := 0
   PRIVATE label := "old"
   FOR cycle := 1 TO 100
      BEGIN SEQUENCE
         M->label := Asc(SubStr(Replicate("q", 30), AbortCount()))
      RECOVER
         caught++
      END SEQUENCE
   NEXT
   ? M->label
RETURN caught
STATIC FUNCTION AbortCount()
   Break(23)
RETURN 1
