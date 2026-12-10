PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tempty.dbf","TE",.F.,.F.)
   INDEX ON FC TO e1
   ? "tras:", RecNo(), Eof(), Bof()
   dbGoTop()
   ? "top:", RecNo(), Eof()
   ? "fin|"
   dbCloseArea()
RETURN
