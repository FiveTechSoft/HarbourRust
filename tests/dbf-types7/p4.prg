PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","u.dbf","U",.F.,.F.)
   ? Transform(TF,"@D"), "|"
   dbCloseArea()
RETURN
