PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tc.dbf","TC",.F.,.F.)
   INDEX ON FC TO c2 DESCENDING
   ? "tras:", RecNo(), Eof(), Bof()
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), "["+FC+"]"
      dbSkip()
   ENDDO
   ? "fin|"
   dbCloseArea()
RETURN
