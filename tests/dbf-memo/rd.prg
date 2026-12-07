PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","mm.dbf","MM",.F.,.T.)
   dbGoTop()
   DO WHILE !Eof()
      n := NOTE
      ? RecNo(), ID, Len( n ), hb_StrToHex( Left( n, 6 ) ), hb_StrToHex( Right( n, 3 ) ), TAG, "|"
      dbSkip()
   ENDDO
   n := NOTE
   ? Len( n ), Eof(), "|"
   dbGoTop()
   ? NOTE
   dbCloseArea()
RETURN
