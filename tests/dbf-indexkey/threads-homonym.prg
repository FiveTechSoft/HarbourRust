PROCEDURE ProbeThreadedHomonym()
   hb_threadJoin(hb_threadStart({|| NIL}))
   OutStd(IndexKey("local") + Chr(10))
RETURN

FUNCTION IndexKey(cText)
RETURN "from " + cText
