FUNCTION Main()
   dbUseArea(.T., "DBFCDX", "advanced.dbf", "ADV", .F., .F.)
   INDEX ON UPPER(NAME) TAG NAME
   INDEX ON VALUE TAG VALUE
   INDEX ON STAMP TAG DATE
   INDEX ON LOWER(NAME) TAG LOWNAME
   INDEX ON DTOS(STAMP) TAG STAMPSTR
   OrdSetFocus("NAME")
   ? dbSeek("ROW0001"), RecNo()
   OrdSetFocus("VALUE")
   ? dbSeek(-600), RecNo()
   ? dbSeek(599), RecNo()
   FieldPut(2, 900)
   ? dbSeek(900), RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "advanced.dbf", "ADV", .F., .T.)
   OrdSetFocus("VALUE")
   ? dbSeek(900), RecNo()
   OrdSetFocus("DATE")
   ? dbSeek(SToD("20260101")), RecNo()
   ? dbSeek(SToD("20260101"), .F., .T.), RecNo()
   OrdSetFocus("LOWNAME")
   ? dbSeek("row0001"), RecNo()
   OrdSetFocus("STAMPSTR")
   ? dbSeek("20260101", .F., .T.), RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "NTX", .F., .F.)
   INDEX ON NAME TO "desc.ntx" DESCENDING
   dbGoTop()
   ? RecNo()
   dbSkip(1)
   ? RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "compound.dbf", "COMP", .F., .F.)
   INDEX ON NAME + CODE TAG COMPOSITE
   ? dbSeek("ALPHA     B"), RecNo()
   FieldPut(2,"Z")
   ? dbSeek("ALPHA     Z"), RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "compound.dbf", "COMP", .F., .T.)
   // Structural CDX autoopens; select the controlling tag explicitly.
   OrdSetFocus("COMPOSITE")
   ? dbSeek("ALPHA     Z"), RecNo()
   dbCloseArea()
RETURN NIL
