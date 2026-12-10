PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ti5.dbf","TIORD",.F.,.F.)
   ordListAdd("ti5.ntx")
   SEEK CToD("")
   ? Found(), Eof(), RecNo(), "|"
   SEEK hb_DateTime()
   ? Found(), Eof(), RecNo(), "|"
   dbCloseArea()
RETURN
