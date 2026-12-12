# Straight-line object collection lifetimes

In ordinary Linux without threads or macro evaluation, an unaliased local
may enumerate fresh objects of different static classes in consecutive
straight-line regions. Each region starts at a zero-argument class call or class/New
constructor and uses the local only as the direct `FOR EACH` collection.
Each object stays in its own typed slot. The old owner is released after the
new constructor returns, as with existing object assignment. Use of the
same object in consecutive loops within one region keeps its identity.

This is not flow-sensitive object dispatch in general. It does not change
branch, alias, by-reference, method-send or nested object-loop rules. It does
not admit IIF with heterogeneous array branches. The intact `foreach2.prg`
merely reaches that later rejection; it is not a passing original.
