LOCAL cDir := "files.v1/"
LOCAL cName := "first"
dbCreate(cDir + cName, {{"TAG", "C", 10, 0}})
cName := "second"
dbCreate(cDir + cName + ".dbf", {{"TAG", "C", 12, 0}})
? File("files.v1/first.dbf"), File("files.v1/second.dbf")
RETURN NIL
