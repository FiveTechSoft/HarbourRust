PROC Main()
   LOCAL caught
   PRIVATE holder := 5
   BEGIN SEQUENCE WITH {| issue | Break(issue) }
      MEMVAR->holder := M->missingSource
   RECOVER USING caught
      ? ValType(caught), M->holder
   END SEQUENCE
RETURN
