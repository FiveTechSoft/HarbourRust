PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ts.dbf","TIORD",.F.,.F.)
   ordListAdd("td1.ntx")
   ? dbSeek(CToD("12/10/2026")), Found(), RecNo(), "|"
   dbCloseArea()
RETURN
