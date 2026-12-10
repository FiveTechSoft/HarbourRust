FUNCTION Main()
   BEGIN SEQUENCE
      BEGIN SEQUENCE
         ? "in", Col()
         BREAK 5
      END SEQUENCE
      ? "unreached inner"
   RECOVER USING e
      ? "outer", e
   END SEQUENCE
   RETURN NIL
