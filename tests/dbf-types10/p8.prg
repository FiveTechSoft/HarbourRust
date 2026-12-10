PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tc.dbf","TC",.F.,.F.)
   dbGoTo(4)
   INDEX ON FC TO st1
   ? "recno-tras:", RecNo()
   dbGoTop()
   ? "top:", RecNo()
   dbSetOrder(0)
   dbGoTop()
   ? "top-natural:", RecNo()
   dbSetOrder(1)
   dbGoTop()
   ? "top-orden:", RecNo()
   ? "fin|"
   dbCloseArea()
RETURN
