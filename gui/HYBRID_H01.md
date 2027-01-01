# V0022 Hybrid H01 — initial login composition

Experimental, not compiled in delivery environment. Existing Windows UI_* ABI unchanged.
TLogin extends TForm and uses TLabel, TEdit, TPasswordEdit and TButton. The default
Validate denies every request. Run returns 1 only on successful validation, otherwise 0.
The attempt counter is local to the dialog, not a production authentication rate limiter.
Use a fresh instance per activation. Do not store or log passwords. A derived validator
and its dispatch must be verified before production use.

Next: introduce a per-form backend context behind UI_*; preserve Windows handles and
modal behavior. Linux/macOS adapters and HTTP/web sessions are not implemented. Web
must use per-session state, nonblocking events, TLS and server-side authentication;
never share native global GUI state across web requests. The existing compiler guard
for non-Windows GUI remains in force. H01 does not enable hybrid execution yet.

Manual Windows gate: compile existing classes_login and H01 probe; run H01 three times
(cancel, window close, three rejected submissions). All must return 0; password must
be cleared after rejection. Verify the original classes_login separately. No platform
is certified by this delivery.


Fix01: remove object method Validate with unused parameters; use scalar helper with explicit string conversion and Len evidence. Default denies all credentials. Custom authentication deferred. Windows compilation not verified.

Fix02: remove the scalar helper and its call entirely. Submit always rejects, clears the password and enforces the dialog attempt limit. No credential validation or successful login is implemented. Compilation remains unverified.
