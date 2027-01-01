PROCEDURE Main()
   dbUseArea(.T.,"DBFCDX","clie.dbf","CLIE",.F.,.T.)
   dbGoTop()
   dbUseArea(.T.,"DBFNTX","clin.dbf","CLIN",.F.,.T.)
   dbGoTo(2)
   ? RecNo(), CLIE->(RecNo()), RecNo(), "|"
   ? CLIE->(CLIN->(RecNo())), RecNo(), "|"
   ? CLIE->NOMBRE, NOMBRE, "|"
   dbCloseArea()
   dbCloseArea()
RETURN
