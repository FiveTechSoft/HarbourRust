FUNCTION Main()
   LOCAL aTemplate := {{"CLAVE","C",10,0},{"PRECIO","N",12,2}}
   LOCAL aRows := {{aTemplate[1][1],aTemplate[1][2],aTemplate[1][3],aTemplate[1][4]},{"NOTA","M",10,0}}
   LOCAL aMemo := {{"NOTA","M",4,0}}
   LOCAL cBase := "expr"
   dbCreate(cBase+".dbf",BuildRows())
   USE "expr.dbf"
   ? FCount(),FieldName(1),FieldType(2),FieldDec(2)
   dbCloseArea()
   dbCreate("memo_dbt.dbf",aRows,"DBFNTX")
   dbUseArea(.T.,"DBFNTX","memo_dbt.dbf","MDBT",.F.,.F.)
   dbAppend()
   FieldPut(2,"MEMO DBT")
   dbCommit()
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","memo_dbt.dbf","MDBT",.F.,.T.)
   ? FCount(),FieldType(2),FieldGet(2)
   dbCloseArea()
   dbCreate("memo_fpt.dbf",aMemo,"DBFCDX")
   dbUseArea(.T.,"DBFCDX","memo_fpt.dbf","MFPT",.F.,.F.)
   dbAppend()
   FieldPut(1,"MEMO FPT")
   dbCommit()
   dbCloseArea()
   dbUseArea(.T.,"DBFCDX","memo_fpt.dbf","MFPT",.F.,.T.)
   ? FCount(),FieldType(1),FieldGet(1)
   dbCloseArea()
RETURN NIL

FUNCTION BuildRows()
   LOCAL a := {{"CLAVE","C",10,0},{"PRECIO","N",12,2}}
RETURN a
