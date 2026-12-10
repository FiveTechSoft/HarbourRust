LOCAL cPath := "files.v1/ledger.tbl"
dbCreate(cPath, {{"ASOF", "D", 8, 0}, {"ACTIVE", "L", 1, 0}})
? File(cPath)
? File("files.v1/ledger.tbl.dbf")
RETURN NIL
