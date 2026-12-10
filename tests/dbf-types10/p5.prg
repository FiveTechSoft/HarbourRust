PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","T",.F.,.F.)
   INDEX ON TF TO ts1
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), TF
      dbSkip()
   ENDDO
   ? "fin|"
   dbCloseArea()
RETURN
