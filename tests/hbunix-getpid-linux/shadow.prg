procedure MAIN ( )
 local chosen := posix_getpid()
 ? chosen
 return
function posix_getpid()
 return "local implementation"
