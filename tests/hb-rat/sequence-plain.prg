FUNCTION ReverseSequenceProbe()
 LOCAL i, total:=0, before
 total:=RunSequenceCases()
 before:=hb_memcheck()
 FOR i:=1 TO 100
   total+=RunSequenceCases()
 NEXT
 ? total,hb_memcheck()-before
 RETURN NIL
FUNCTION RunSequenceCases()
 LOCAL i, count:=0
 FOR i:=1 TO 10
   BEGIN SEQUENCE
     ? hb_RAt(Replicate("X",2), Replicate("X",5), 1, StopSequenceSearch())
   RECOVER
     count+=1
   END SEQUENCE
 NEXT
 RETURN count
FUNCTION StopSequenceSearch()
 BREAK "stop reverse search"
 RETURN 1
