PROCEDURE ProbeThreadedIndexKey()
   LOCAL pThread
   pThread := hb_threadStart({|| NIL})
   hb_threadJoin(pThread)
   OutStd(IndexKey())
RETURN
