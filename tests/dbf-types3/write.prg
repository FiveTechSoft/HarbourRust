PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","yt.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE YY WITH 1.9
   n := YY
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE YY WITH -0.00005
   n := YY
   ? RecNo(), n, "|"
   dbSkip()
   REPLACE YY WITH 99999999999999.9999
   n := YY
   ? RecNo(), n, "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","yt.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := YY
      ? RecNo(), n, "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
