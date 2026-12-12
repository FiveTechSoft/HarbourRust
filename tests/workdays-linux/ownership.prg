PROCEDURE Main() // Check numeric snapshots and reclamation after warm-up.
   LOCAL baseline, i := 0
   LOCAL fromDate := hb_SToD("20261207")
   LOCAL lastDate := hb_SToD("20261211")
   LOCAL nilDate := hb_SToD("")
   LOCAL leftValue, rightValue
   LOCAL nTotal := 0
   ft_Workdays(fromDate, lastDate)
   baseline := hb_memcheck()
   FOR i := 1 TO 1000
      ft_Workdays(fromDate, lastDate)
      leftValue := ft_Workdays(fromDate, lastDate)
      rightValue := leftValue
      leftValue := ft_Workdays(nilDate, nilDate)
      IF rightValue == 5.00 .AND. leftValue == 1
         nTotal++
      ENDIF
      rightValue := NIL
   NEXT
   ? nTotal, hb_memcheck() - baseline
RETURN
