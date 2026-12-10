PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","ft.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE FF WITH 12.567
   n := FF
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE FF WITH 0
   n := FF
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE FF WITH -0.005
   n := FF
   ? RecNo(), n, "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","ft.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := FF
      ? RecNo(), n, "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
