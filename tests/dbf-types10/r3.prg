PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tbig.dbf","TB",.F.,.F.)
   INDEX ON FC TO mp1
   ? "llega|"
   dbCloseArea()
RETURN
