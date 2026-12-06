PROCEDURE Main()
   LOCAL hP := { "a" => 2, "b" => 3, "c" => 5, "d" => 7 }, v, nA := 0, nB := 1
   FOR EACH v IN hP
      nA := nA + v * 10 - 1
      nB := nB * v
   NEXT
   ? nA, nB
   RETURN
