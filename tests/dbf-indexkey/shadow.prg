PROCEDURE ProbeIndexKeyHomonym()
   OutStd(IndexKey("local") + Chr(10))
RETURN

FUNCTION IndexKey(cText)
RETURN "from " + cText
