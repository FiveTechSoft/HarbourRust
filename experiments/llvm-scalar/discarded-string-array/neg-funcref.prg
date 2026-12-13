PROCEDURE Main()
   LOCAL fn := @PackText()
   PackText()
   HB_SYMBOL_UNUSED( fn )
   RETURN
FUNCTION PackText()
   RETURN { "" }
