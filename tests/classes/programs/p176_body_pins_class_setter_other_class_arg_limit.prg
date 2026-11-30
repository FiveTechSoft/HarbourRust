#include "hbclass.ch"
CREATE CLASS D
   DATA v INIT 11
   METHOD New() CONSTRUCTOR
ENDCLASS
METHOD New() CLASS D
return Self
CREATE CLASS E
   DATA pad INIT 99
   DATA w INIT 22
   METHOD New() CONSTRUCTOR
ENDCLASS
METHOD New() CLASS E
return Self
function f(x)
   local r
   begin sequence with {|e| break(e)}
      x:v := 5
      ? x:v
   recover using r
      ? "no setter"
   end sequence
return nil
function main()
   f(E():New())
return nil
