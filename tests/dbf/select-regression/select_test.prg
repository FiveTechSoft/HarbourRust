/* SELECT() with actual DBF open - exercises alias paths */
PROCEDURE Main()
   LOCAL nSel, nArea

   /* Open existing DBF with alias using dbUseArea */
   IF !dbUseArea(.T., "DBFNTX", "tests/dbf/write-corpus/round.dbf", "ROUND", .F., .F.)
      ? "ERROR: cannot open round.dbf"
      RETURN
   ENDIF
   
   /* 1. SELECT() after USE: should return workarea number */
   nSel = SELECT()
   ? "S1_after_use=", nSel

   /* 2. SELECT(alias): should return same workarea */
   nSel = SELECT("ROUND")
   ? "S2_select_alias=", nSel

   /* 3. SELECT with different case (Harbour is case-insensitive for aliases) */
   nSel = SELECT("round")
   ? "S3_lower_case=", nSel

   /* 4. RecNo() should work (DBF is open) */
   ? "S4_recno=", RecNo()

   ? "DONE"

RETURN