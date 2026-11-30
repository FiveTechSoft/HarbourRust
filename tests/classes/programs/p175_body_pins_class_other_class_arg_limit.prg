#include "hbclass.ch"
CREATE CLASS D
   DATA v INIT 11
   METHOD New() CONSTRUCTOR
   METHOD only_d()
ENDCLASS
METHOD New() CLASS D
return Self
METHOD only_d() CLASS D
return ::v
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
      ? x:only_d()
   recover using r
      ? "no method"
   end sequence
return nil
function main()
   f(D():New())
   f(E():New())
return nil
