// expect-success
PROCEDURE Main()
   LOCAL cFile := "clie.dbf"
   LOCAL cAlias := "CLIE"
   LOCAL n := 3
   dbUseArea(.T.,"DBFCDX",cFile,cAlias,.F.,.T.)
   ? Alias(), FCount(), FieldName(1), hb_FieldType(1), hb_FieldLen(1), "|"
   ? FieldName(n), hb_FieldType(n), hb_FieldLen(n), hb_FieldDec(n), FieldPos(FieldName(n)), "|"
   ? FieldName(6), hb_FieldType(6), hb_FieldLen(6), "|"
   dbUseArea(.T.,"DBFNTX","clin.dbf",Upper("clin"),.F.,.T.)
   ? Alias(), FCount(), FieldName(4), hb_FieldType(4), hb_FieldLen(4), hb_FieldDec(4), "|"
   dbSelectArea(cAlias)
   ? Alias(), FieldName(5), hb_FieldType(5), hb_FieldLen(5), "|"
   dbCloseAll()
RETURN
