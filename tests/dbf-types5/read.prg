PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","rd.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF, ValType(TF), Empty(TF), "|"
   dbSkip()
   ? TF, ValType(TF), Empty(TF), "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","tdesc.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF, ValType(TF), "|"
   dbCloseArea()
RETURN
