PROCEDURE Main()
   LOCAL h := FCreate("o2.ntx")
   FWrite(h, "relleno previo")
   FClose(h)
   dbUseArea(.T.,"DBFNTX","tc.dbf","TC",.F.,.F.)
   INDEX ON FC TO o2
   ? "tras:", RecNo()
   dbGoTop()
   ? "top:", RecNo(), "["+FC+"]"
   ? "fin|"
   dbCloseArea()
RETURN
