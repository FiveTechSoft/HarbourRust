function main()
  local a := {1, 2}
  local h := { "k1" => 100, "k2" => 200 }
  local x, v
  for each x, v in a, h
    v:__enumvalue( v:__enumvalue() + x )
  next
  ? h["k1"], h["k2"]
  return nil
