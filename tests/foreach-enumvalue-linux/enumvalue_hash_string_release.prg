function main()
  local h := { "k1" => 1 }
  local v
  hb_hset( h, "k2", "str" )
  for each v in h
    if v:__enumkey() == "k2"
      v:__enumvalue( 99 )
    endif
  next
  ? h["k1"], h["k2"]
  return nil
