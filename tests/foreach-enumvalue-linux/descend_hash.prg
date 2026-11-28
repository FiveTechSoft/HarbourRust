function main()
  local h := { "aa" => 1, "bb" => 2, "cc" => 3 }
  local v
  for each v in h descend
    ? v
  next
  return nil
