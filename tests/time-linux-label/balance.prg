procedure Main()
 local initial := hb_memcheck()
 SampleClock()
 ? hb_memcheck() - initial
 return
procedure SampleClock()
 local i, reading := ""
 for i := 1 to 300
   reading := Time()
   if Len(reading) != 8
      ? "invalid reading"
   endif
 next
 return
