PROCEDURE Main()
   LOCAL lOk := .T.

   dbCreate("t1994_tc.dbf", {{"FC","C",10,0}})
   dbUseArea(.T.,"DBFNTX","t1994_tc.dbf","TC",.F.,.F.)

   dbAppend()
   FieldPut(1,"zorro")
   dbAppend()
   FieldPut(1,"alfa")
   dbAppend()
   FieldPut(1,"Beta")

   INDEX ON UPPER(FC) TO t1994_ix

   dbGoTop()
   lOk := lOk .AND. RecNo() == 2

   lOk := dbSeek("BETA") .AND. lOk
   lOk := lOk .AND. RecNo() == 3

   dbCloseArea()

   dbUseArea(.T.,"DBFNTX","t1994_tc.dbf","TC",.F.,.F.)
   dbSetIndex("t1994_ix.ntx")

   lOk := dbSeek("ALFA") .AND. lOk
   lOk := lOk .AND. RecNo() == 2

   dbCloseArea()

   FErase("t1994_ix.ntx")
   FErase("t1994_tc.dbf")

   IF lOk
      ? "INDEX_UPPER_OK"
   ELSE
      ? "INDEX_UPPER_FAIL"
   ENDIF
RETURN
