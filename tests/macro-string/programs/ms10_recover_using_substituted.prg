function main()
   begin sequence
      break("zz")
   recover using v
      ? "t &v."
   end sequence
return nil
