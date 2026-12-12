procedure MAIN ( )
 local initial := _ft_NWKStat(), retryCount := 0
 _ft_NWKStat()
 for retryCount := 1 to 4
  ? initial, ValType( _ft_NWKStat() ), _ft_NWKStat() == 0
 next
 return
