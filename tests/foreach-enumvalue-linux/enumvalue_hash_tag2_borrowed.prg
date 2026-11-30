function main()
  local sa := {}
  local h := { "k1" => 1 }
  local x, v
  aadd( sa, "str" )
  for each x in sa
    hb_hset( h, "k2", x )
  next
  for each v in h
    if v:__enumkey() == "k2"
      v:__enumvalue( 99 )
    endif
  next
  ? h["k1"], h["k2"], sa[1]
  return nil
