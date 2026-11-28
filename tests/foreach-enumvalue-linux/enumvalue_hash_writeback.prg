function main()
  local h := { "k1" => 1, "k2" => 2 }
  local v
  for each v in h
    v:__enumvalue( v:__enumvalue() + 10 )
  next
  ? h["k1"], h["k2"]
  return nil
