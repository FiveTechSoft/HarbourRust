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
   BEGIN SEQUENCE WITH {|reverseFailure| Break(reverseFailure)}
     ? hb_RAt(Replicate("X",2), SubStr(Replicate("X",5), StopSequenceSearch()), 1, 5)
   RECOVER
     count+=1
   END SEQUENCE
 NEXT
 RETURN count
FUNCTION StopSequenceSearch()
 BREAK "stop reverse search"
 RETURN 1
