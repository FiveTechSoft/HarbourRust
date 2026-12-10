PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","bt.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := BF
      ? RecNo(), NM, n, ValType( BF ), Empty( BF ), "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
