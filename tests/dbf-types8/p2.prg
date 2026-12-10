PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ti2.dbf","TIORD",.F.,.F.)
   ordListAdd("ti2.ntx")
   SEEK hb_DateTime(2026,12,10,7,30,0,122)
   ? Found(), Eof(), RecNo(), "|"
   SEEK hb_DateTime(2026,12,10,7,30,0,500)
   ? Found(), Eof(), RecNo(), "|"
   dbCloseArea()
RETURN
