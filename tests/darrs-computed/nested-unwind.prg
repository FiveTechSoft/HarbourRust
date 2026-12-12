PROCEDURE Main() // Both array constructions must be discarded during unwind.
   Exercise()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE Exercise()
   LOCAL values := { "stable" }
   BEGIN SEQUENCE
      values := { Replicate("x", 50), InnerBuild(), "never" }
   RECOVER
      OutStd("caught;")
   END SEQUENCE
   ? values[1]
   RETURN

STATIC FUNCTION InnerBuild()
   LOCAL items := { Replicate("y", 60), FailHere() }
   RETURN items[1]

STATIC FUNCTION FailHere()
   Break(7)
   RETURN "unused"
