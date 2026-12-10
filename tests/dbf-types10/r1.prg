PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tnum.dbf","TN",.F.,.F.)
   INDEX ON FN TO n1
   ? "llega|"
   dbCloseArea()
RETURN
