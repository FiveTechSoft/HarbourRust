PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ti3.dbf","TIORD",.F.,.F.)
   ordListAdd("ti3.ntx")
   SEEK CToD("12/10/2026")
   ? Found(), Eof(), RecNo(), TF, "|"
   dbCloseArea()
RETURN
