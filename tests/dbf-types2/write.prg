PROCEDURE Main()
   LOCAL a,b
   dbUseArea(.T.,"DBFNTX","it.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE II WITH 1.9, I2 WITH 12.567
   a := II
   b := I2
   ? RecNo(), a, b, "|"
   dbSkip()
   REPLACE II WITH -2147483648, I2 WITH -0.005
   a := II
   b := I2
   ? RecNo(), a, b, "|"
   dbSkip()
   REPLACE II WITH 2147483647, I2 WITH 21474836.47
   a := II
   b := I2
   ? RecNo(), a, b, "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","it.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      a := II
      b := I2
      ? RecNo(), a, b, "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
