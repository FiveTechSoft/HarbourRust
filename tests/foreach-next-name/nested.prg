PROCEDURE CloseEachProbe()
 LOCAL outer:=70, inner:=80, other:=90, a:={2,4,6}, b:={1,3,5}
 FOR EACH outer IN a DESCEND
   FOR EACH inner IN b
     ? outer,inner
     IF inner==1
       LOOP
     ENDIF
     EXIT
   NEXT outer
 NEXT notDefined
 ? outer,inner,other
 FOR EACH outer, other IN a,b
   ? outer,other
 NEXT bEgin
 ? outer,other
 RETURN
