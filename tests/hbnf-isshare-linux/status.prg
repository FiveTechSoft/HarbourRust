procedure MAIN ( )
 local initial := ft_IsShare(), retryCount := 0
 ft_IsShare()
 for retryCount := 1 to 4
  ? initial, ValType( ft_IsShare() ), ft_IsShare() == 0
 next
 return
