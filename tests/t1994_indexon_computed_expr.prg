PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tc.dbf","TC",.F.,.F.)
   INDEX ON UPPER(FC) TO ix
   dbCloseArea()
RETURN
