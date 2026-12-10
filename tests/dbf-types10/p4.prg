PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tdat.dbf","TD",.F.,.F.)
   INDEX ON FD TO k4
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), FD
      dbSkip()
   ENDDO
   ? "seeks|"
   ? dbSeek(CToD("12/10/2026")), Found(), RecNo(), "|"
   ? dbSeek(CToD("12/11/2026")), Found(), Eof(), "|"
   ? dbSeek(CToD("12/11/2026"), .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(CToD("01/01/2026"), .T., .T.), Found(), RecNo(), "|"
   ? dbSeek(CToD("")), Found(), RecNo(), "|"
   ? dbSeek(CToD(""), .T.), Found(), RecNo(), Eof(), "|"
   ? "fin|"
   dbCloseArea()
RETURN
