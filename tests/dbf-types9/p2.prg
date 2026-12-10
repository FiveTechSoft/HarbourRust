PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","TIORD",.F.,.F.)
   ordListAdd("td2.ntx")
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,500), .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,9,12,0,0,0), .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,12,0,0,0,0), .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,8,0,0,0,0), .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,10,7,30,0,500), .T., .T.), Found(), Eof(), RecNo(), "|"
   ? dbSeek(hb_DateTime(2026,12,8,0,0,0,0), .T., .T.), Found(), Eof(), RecNo(), "|"
   dbCloseArea()
RETURN
