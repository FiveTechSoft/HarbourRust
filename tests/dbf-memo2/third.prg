PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoBottom()
   n := NOTE
   ? RecNo(), Len( n )
   REPLACE NOTE WITH "tercero"
   n := NOTE
   ? RecNo(), n + "|"
   dbCloseArea()
RETURN
