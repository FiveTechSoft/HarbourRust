PROC Main()
   LOCAL caught
   PRIVATE token := 5
   BEGIN SEQUENCE
      MEMVAR->token := Fork(.T.)
   RECOVER USING caught
      ? caught, M->token
   END SEQUENCE
RETURN
STATIC FUNCTION Fork(shouldThrow)
   ? M->token
   IF shouldThrow
      Break(23)
   ENDIF
RETURN 9
