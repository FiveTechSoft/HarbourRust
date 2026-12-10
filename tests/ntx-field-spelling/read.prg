PROCEDURE ProbeKeySpellingReopen()
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .T.)
   SET INDEX TO mixedcase
   dbGoTop()
   DO WHILE !Eof()
      OutStd(hb_ntos(RecNo()) + ",")
      dbSkip()
   ENDDO
   OutStd(Chr(10))
   dbCloseArea()
RETURN NIL
