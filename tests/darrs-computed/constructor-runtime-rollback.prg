PROCEDURE Main() // A normal runtime error must run the real RECOVER.
   LOCAL cells := { "old", "keep" }
   LOCAL numbers := { 7 }
   LOCAL beyond := 3
   BEGIN SEQUENCE WITH {| err | Break(err) }
      cells := { Chr(0) + "first", Str(numbers[beyond]), "never" }
   RECOVER
      OutStd("caught;")
   END SEQUENCE
   ? cells[1], cells[2]
   RETURN
