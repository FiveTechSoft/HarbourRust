PROC Main()
   LOCAL card := 33
   PRIVATE other := 9
   M->card := 17
   MEMVAR->other = 18
   ? card, M->card, other, MEMVAR->other
   ShowCard()
RETURN
STATIC PROC ShowCard()
   ? M->card
RETURN
