STATIC s_n := 0
PROCEDURE Main()
   s_n := s_n + 1
   ? s_n
   ? Bump()
RETURN
STATIC FUNCTION Bump()
   STATIC t := 5
   t := t + 1
RETURN t
