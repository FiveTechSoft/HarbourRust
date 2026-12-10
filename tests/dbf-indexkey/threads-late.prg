PROCEDURE ProbeIndexKeyBeforeThread()
   OutStd(IndexKey())
   StartWorker()
RETURN

PROCEDURE StartWorker()
   hb_threadJoin(hb_threadStart({|| NIL}))
RETURN
