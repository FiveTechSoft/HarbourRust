# chain-send-linux: chained receiver in a member assignment (S14)

`recv:name := e` where `recv` is any receiver expression, e.g. `o:Mk(1):x := e`.
Before S14 only a plain variable could precede `:name :=`.

Positive `.expected` files are byte captures from the pinned oracle
(harbour/core 694428e1c12f726675b19324d62167fa77d68185, `hbmk2 -gtstd`):
`chain_order` (receiver call runs before the value, receiver arguments evaluate
first), `chain_ctrl` (inside FOR / IF / DO WHILE), `chain_self` (method returning Self as
receiver, 1M iterations, the live object must survive: no double release) and
`chain_leak` (6M call-result receivers; output is the oracle capture and max RSS must stay
below 64 MB).

Ownership (review C2): a call-result receiver (`o:Mk():x := e`) is an owned temporary
object (tag 13). The SendSet codegen releases it exactly once after the store
(`obj_fresh`, same rule as the Send read path). Before that fix chain_leak peaked at
~517 MB; with it ~9 MB. Variable and Self receivers are borrowed and never released.

The receiver goes through the existing SendSet checker, so the same rules apply:
the receiver must type as an object of a known class, the member must be a DATA
(not a METHOD), and the value follows the DATA value rules. Named rejections:
`chain_rej_nodata`, `chain_rej_dynrecv`, `chain_rej_scalar`, `chain_rej_method`, `chain_rej_selfchain` (`::n:x := e`), `chain_rej_userfn`
(`Keep(o):n := e`, user-function receiver), `chain_rej_block` (assignment inside a codeblock
is rejected for plain and chained forms alike).

Declared limits (oracle accepts, we still reject, measured): `o:arr[i] := e`
(DATA arrays with INIT {..} are not in the subset), `a:b:c := e` where `b` is a
DATA holding an object (objects in DATA are not in this increment), `o:B1:x`
superclass-qualified access, `f()[i]` reads, mid-expression member assignment
and `o:x += e`. `chain_rej_index` pins the unchanged message for `o:m():x[1] := e`.
