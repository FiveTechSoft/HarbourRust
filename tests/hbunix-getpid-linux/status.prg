procedure MAIN ( )
 local first := posix_getpid()
 ? first + posix_getpid(), posix_getpid() - first, ValType(first)
 return
