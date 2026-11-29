FUNCTION Main()
   LOCAL i, v, last := NIL, start := 0
   FOR i := -2 TO 2100
      v := Memory(i)
      IF last == NIL
         last := v; start := i
      ELSEIF v != last
         ? start, i - 1, last
         last := v; start := i
      ENDIF
   NEXT
   ? start, 2100, last
   ? ValType(Memory(0)), ValType(Memory(1001)), Memory(0) + 1
   ? Memory("a")
   ? Memory()
   ? Memory(1.5), Memory(NIL)
RETURN NIL
