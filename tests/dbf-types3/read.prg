PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","yt.dbf","W",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := YY
      ? RecNo(), NM, n, ValType( YY ), Empty( YY ), "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
