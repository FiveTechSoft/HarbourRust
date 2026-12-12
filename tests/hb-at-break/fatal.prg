PROCEDURE BareErrorProbe()
 LOCAL zero:=0
 BEGIN SEQUENCE
   ? hb_At(Replicate("X",2), Replicate("X",5), 1, EndWithBadIndex(zero))
 RECOVER
   ? "UNEXPECTED RECOVER"
 END SEQUENCE
 ? "UNEXPECTED RETURN"
 RETURN
FUNCTION EndWithBadIndex(n)
 LOCAL a := {9}
 RETURN a[n]
