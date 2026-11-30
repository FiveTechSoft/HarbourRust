function main()
  local a := {1, 2, 3}
  local s := "ab"
  local h := { "k1" => 100, "k2" => 200 }
  local x, c, v
  for each x, c in a, s
    ? x, c
  next
  ? "-"
  for each x, v in a, h
    ? x, v
  next
  return nil
