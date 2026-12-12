PROCEDURE ReversePrebound()
   LOCAL mark := 0
   LOCAL needle := GetNeedle(@mark), hay := GetHay(@mark)
   LOCAL lo := GetStart(@mark), hi := GetEnd(@mark)
   LOCAL result := hb_RAt(needle, hay, lo, hi)
   ? mark, result, hb_RAt(needle, hay, hi, lo)
   needle := Chr(0)
   hay := "N" + needle + "N" + needle
   ? hb_RAt(needle, hay)
   needle := Chr(0) + "N"
   ? hb_RAt(needle, hay)
   ? hb_RAt("zz", "zzzz"), hb_RAt("zz", "zzzz", 2, 3)
   hay := "B" + Chr(195) + Chr(169) + "x" + Chr(195) + Chr(169) + "x"
   ? hb_RAt("x", hay)
   RETURN
FUNCTION GetNeedle(mark)
   mark := mark * 10 + 1
   RETURN Replicate("r", 2)
FUNCTION GetHay(mark)
   mark := mark * 10 + 2
   RETURN Replicate("r", 5)
FUNCTION GetStart(mark)
   mark := mark * 10 + 3
   RETURN 2
FUNCTION GetEnd(mark)
   mark := mark * 10 + 4
   RETURN 4
