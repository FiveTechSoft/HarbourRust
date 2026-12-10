PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ti4.dbf","TIORD",.F.,.F.)
   ordListAdd("ti4.ntx")
   SEEK hb_DateTime(2026,12,10,7,30,0,122)
   ? Found(), RecNo(), "|"
   FieldPut(1, hb_DateTime(2026,12,9,0,0,0,1))
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,122)), "|"
   ? dbSeek(hb_DateTime(2026,12,9,0,0,0,1)), RecNo(), "|"
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), TF
      dbSkip()
   ENDDO
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","ti4.dbf","TIORQ",.F.,.F.)
   ordListAdd("ti4.ntx")
   ? dbSeek(hb_DateTime(2026,12,9,0,0,0,1)), RecNo(), "|"
   dbCloseArea()
RETURN
