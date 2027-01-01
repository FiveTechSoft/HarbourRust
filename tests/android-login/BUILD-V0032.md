# V0032 A06 — Rust build driver (preview)
Requires V0029 + V0030 + V0031. Replaces hbc.rs from V0029 with a minimal entry hook; if your local hbc.rs differs, merge the hook rather than overwrite. Existing preview Python generator and Java class retained. No BAT or PowerShell subprocess. SDK 36 / Build Tools 36.1.0 / JBR / Python required. Debug signing only; no general PRG compiler, no NDK code or modular PRG support in this increment. Existing manifest used unchanged; custom icon resources not present in supplied ZIPs. ADB must already be connected; use --device SERIAL for multiple devices. Build sequentially (shared debug keystore). Output parent must exist. Failed builds retain temporary files. Existing APK is not overwritten until signature verification succeeds. Rust compiler and Android SDK unavailable in delivery environment; compilation and device tests pending.

PowerShell from repository root:
```
cargo build --release
.\target\release\hbc.exe .\tests\android-login\login.prg .\login.apk --target android --run
```
