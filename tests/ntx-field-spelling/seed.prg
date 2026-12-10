PROCEDURE ProbeSeedNames()
   LOCAL entry
   dbCreate("names.dbf", {{"LAST", "C", 12, 0}, {"FIRST", "C", 12, 0}}, "DBFNTX")
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .F.)
   FOR EACH entry IN {{"Z", "JO"}, {"ABCD5678Y", "SAMANTHZ"}, {"ABCD5678X", "SAMANTHA"}, {"ABCD5678B", "AAA"}, {"A", "DOE"}, {"", "Q"}, {"ab", "AA"}, {"ABCD5678M", "SAMANTHAZ"}}
      dbAppend()
      FieldPut(1, entry[1])
      FieldPut(2, entry[2])
   NEXT
   dbCloseArea()
RETURN NIL
