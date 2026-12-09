PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   APPEND BLANK
   REPLACE NOTE WITH "nuevo"
   n := NOTE
   ? RecNo(), n + "|"
   dbCloseArea()
RETURN
