PROCEDURE ProbeUnselectedCdx()
   FIELD Last
   dbUseArea(.T., "DBFCDX", "names.dbf", "NAMES", .F., .F.)
   INDEX ON LaSt TAG ORDERONE
   SET ORDER TO 0
   OutStd("natural:[" + IndexKey() + "]" + Chr(10))
   SET ORDER TO 1
   OutStd(IndexKey())
RETURN
