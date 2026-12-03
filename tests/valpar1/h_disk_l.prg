PROCEDURE Main(c)
   LOCAL r
   c := .T.
   r := hb_DiskSpace(c, 0)
   ? "sel0", ValType(r), r > 0
   r := hb_DiskSpace(c, 1)
   ? "sel1", ValType(r), r > 0
   r := hb_DiskSpace(c, 2)
   ? "sel2", ValType(r), r > 0
   r := hb_DiskSpace(c, 3)
   ? "sel3", ValType(r), r > 0
RETURN
