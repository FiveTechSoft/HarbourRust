PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","ft.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := FF
      ? RecNo(), NM, n, ValType( FF ), "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
