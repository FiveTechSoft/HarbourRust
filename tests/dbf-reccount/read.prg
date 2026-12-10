PROCEDURE Main()
   ? "sin area:", RecCount(), "|"
   dbUseArea(.T.,"DBFNTX","rc.dbf","W",.F.,.T.)
   ? "tres (1 borrado):", RecCount(), LastRec(), "|"
   dbCloseArea()
   ? "tras cerrar:", RecCount(), "|"
   dbUseArea(.T.,"DBFNTX","vacia.dbf","W",.F.,.T.)
   ? "vacia:", RecCount(), "|"
   dbCloseArea()
RETURN
