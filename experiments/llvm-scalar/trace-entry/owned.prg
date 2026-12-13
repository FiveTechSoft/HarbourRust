PROCEDURE Main()
LOCAL i := 0, s := "abcdefgh", addend := "xyz"
WHILE i < 40000
   s := "abcdefgh"
   s := s + addend
   OutStd(s)
   i++
ENDDO
RETURN
