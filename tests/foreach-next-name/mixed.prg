PROCEDURE CloseMixedLoopProbe()
 LOCAL outer, tag:=7, ints:={3,4}, counter:=8
 FOR outer:=1 TO 2
   FOR EACH tag IN ints
     ? outer,tag
   NEXT outer
 NEXT tag
 FOR EACH tag IN ints DESCEND
   FOR counter:=1 TO 2
     ? tag,counter
   NEXT tag
 NEXT counter
 ? outer,tag,counter
 RETURN
