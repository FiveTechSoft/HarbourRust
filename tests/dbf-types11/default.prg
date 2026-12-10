LOCAL cFolder := "files.v1/"
dbCreate(cFolder + "sample", {{"LABEL", "C", 8, 0}, {"AMOUNT", "N", 9, 2}})
? File("files.v1/sample.dbf")
RETURN NIL
