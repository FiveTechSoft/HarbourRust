PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tc.dbf","TCORD",.F.,.F.)
   ordListAdd("tcd.ntx")
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), FC
      dbSkip()
   ENDDO
   ? "fin", "|"
   ? dbSeek("MANGO"), RecNo(), "|"
   ? dbSeek("MANGO", .F., .T.), RecNo(), "|"
   ? dbSeek("PEAR", .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek("PEAR", .T., .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek("MAN"), Found(), RecNo(), "|"
   ? dbSeek("AAA", .T.), Found(), Eof(), RecNo(), "|"
   dbCloseArea()
RETURN
