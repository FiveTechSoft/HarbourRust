PROC Main()
   LOCAL divisor := 0
   LOCAL numerator := 9007199254740993
   LOCAL raised
   BEGIN SEQUENCE WITH {| fault | Break(fault) }
      ? numerator % divisor
   RECOVER USING raised
      ? ValType(raised)
   END SEQUENCE
RETURN
