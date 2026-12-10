#define KeySpelling lAsT
#command MAKE ORDER <fld> IN <bag> => INDEX ON <fld> TO <bag>

PROCEDURE TraceIndexKeyLifecycle()
   LOCAL cSaved := ""
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .F.)
   OutStd("open:[" + IndexKey() + "]" + Chr(10))
   INDEX ON LaSt TO written
   cSaved := IndexKey()
   OutStd("written:[" + IndexKey() + "]" + Chr(10))
   OutStd("type:[" + ValType(IndexKey()) + "]" + Chr(10))
   SET ORDER TO 0
   OutStd("natural:[" + IndexKey() + "]" + Chr(10))
   SET ORDER TO 1
   OutStd("selected:[" + IndexKey() + "]" + Chr(10))
   dbCloseArea()
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .F.)
   OutStd("reopened-no-bag:[" + IndexKey() + "]" + Chr(10))
   SET INDEX TO written
   OutStd("reopened-bag:[" + IndexKey() + "]" + Chr(10))
   MAKE ORDER KeySpelling IN expanded
   OutStd("pp:[" + IndexKey() + "]" + Chr(10))
   INDEX ON FiRsT TO other
   OutStd("other:[" + IndexKey() + "]" + Chr(10))
   dbCloseArea()
   OutStd("saved:[" + cSaved + "]" + Chr(10))
RETURN
