// expect-success
PROCEDURE Main()
   ? Select(), Used(), Alias(), RecCount(), FieldPos("NOMBRE"), "|"
   dbUseArea(.T.,"DBFCDX","clie.dbf","CLIE",.F.,.T.)
   dbUseArea(.T.,"DBFNTX","clin.dbf","CLIN",.F.,.T.)
   ? Select(), Select("CLIE"), Select("CLIN"), Select("MISSING"), "|"
   ? Alias(), Alias(1), Alias(2), Used(), RecCount(), "|"
   dbSelectArea("CLIE")
   ? Select(), Alias(), FieldPos("NOMBRE"), FieldPos("MISSING"), "|"
   dbSelectArea(2)
   ? Select(), Alias(), FieldPos("EDAD"), Select(Alias()), "|"
   dbSelectArea(Alias())
   ? Select(), Alias(), Used(), "|"
   SELECT CLIE
   ? Select(), Alias(), RecCount(), "|"
   SELECT 0
   ? Select(), Used(), Alias(), "|"
   CLOSE DATABASES
   ? Used(), Select("CLIE"), Select("CLIN"), Alias(), RecCount(), "|"
RETURN
