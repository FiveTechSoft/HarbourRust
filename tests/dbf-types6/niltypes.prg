PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","c1.dbf","W",.F.,.T.)
   dbGoTop()
   ? hb_IsTimestamp(TF), hb_IsDateTime(TF), "|"
   ? TF = NIL, NIL = TF, "|"
   dbCloseArea()
RETURN
