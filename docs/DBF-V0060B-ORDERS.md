# V0060B — Explicit native NTX replacement

`OrdCreate(cBag,cTag,cKey,.T.)` replaces an already open, clean NTX in a writable exclusive area. Existing three-argument behavior and CDX path are unchanged. The new image is built and validated in `.hr-new`, then synchronized. The old file is retained as `.hr-last`; collisions are rejected. Linux uses hard link + rename; Windows uses two moves with rollback on a reported second-move failure. Windows is not crash-atomic between moves; recover the retained backup if interrupted. The operation selects the replaced order, retains the physical record, clears its old scopes and leaves other bags intact. Dirty and unopened bags are rejected. No claim of external RDD support or concurrent external index writer safety.

Run `tests/dbf-v0008/check_v0060b_orders.py` after rebuilding. Linux runtime generation and assembly verified; Windows generation, Cargo and end-to-end tests pending.
