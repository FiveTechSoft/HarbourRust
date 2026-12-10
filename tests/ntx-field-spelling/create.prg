PROCEDURE ProbeKeySpelling()
   FIELD LAST
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .F.)
   INDEX ON lAsT TO mixedcase
   INDEX ON last TO lowercase
   INDEX ON LAST TO uppercase
   dbCloseArea()
RETURN NIL
