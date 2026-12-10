REQUEST DBFCDX
PROCEDURE ReopenGeneratedTag()
dbUseArea(.T., "DBFCDX", "ledger.dbf", "LEDGER", .F., .T.)
? OrdCount(), OrdName(1)
OrdSetFocus("BYNAME")
GO TOP
? RecNo(), NAME
SKIP
? RecNo(), NAME
SKIP
? RecNo(), NAME
CLOSE
RETURN NIL
