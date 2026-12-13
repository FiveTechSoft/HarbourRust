FUNCTION First(n)
   RETURN ++n
PROCEDURE Main()
   OutErr("before")
   ? First(9223372036854775807)
   RETURN
