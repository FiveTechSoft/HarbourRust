PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ti1.dbf","TIORD",.F.,.F.)
   ordListAdd("ti1.ntx")
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), TF
      dbSkip()
   ENDDO
   ? "fin", "|"
   dbCloseArea()
RETURN
