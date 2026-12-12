STATIC text
PROCEDURE Main() // Inline storage must not bypass the statement checker.
   STATIC written
   text := "saved"
   ? ( written := ReadText() )
   RETURN
FUNCTION ReadText()
   RETURN text
