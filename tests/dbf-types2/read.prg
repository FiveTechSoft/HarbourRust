PROCEDURE Main()
   LOCAL a,b
   dbUseArea(.T.,"DBFNTX","it.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      a := II
      b := I2
      ? RecNo(), NM, a, b, ValType( II ), ValType( I2 ), "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
