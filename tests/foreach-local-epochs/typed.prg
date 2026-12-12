#include "hbclass.ch"
PROCEDURE Main()
   LOCAL item := One():New()
   LOCAL val
   FOR EACH val IN item
      ? val:__enumIndex(), val
   NEXT
   item := Two():New()
   FOR EACH val IN item
      ? val:__enumIndex(), val
   NEXT
   RETURN
CREATE CLASS One
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS One
   ::a := 17
   RETURN Self
CREATE CLASS Two
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS Two
   ::a := 29
   RETURN Self
