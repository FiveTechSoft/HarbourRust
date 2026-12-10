PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","bt.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE BF WITH 1.9
   n := BF
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE BF WITH -0.00005
   n := BF
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE BF WITH 12345.6789
   n := BF
   ? RecNo(), n, "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","bt.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := BF
      ? RecNo(), n, "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
