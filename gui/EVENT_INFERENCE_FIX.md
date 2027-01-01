# GUI event parameter inference — candidate fix
Apply over V0004 + classes pilot 01 + fix01. No runtime or VMYSL changes.
The native GUI callback argument has an existing fixed ABI Block(0, Int).
Parameter inference now pins a directly forwarded callback parameter to that ABI.
The type checker uses the same callback-position helper. No reference safety
checks are disabled. Captured callbacks remain unsupported by the native runtime.
Run tests/gui-native/run_event_forward.ps1 on Windows. The two probes are compile-only;
then run target/gui-native/classes_login.exe manually. No Rust toolchain was
available in the authoring environment, so compilation and runtime behavior are
unverified. This candidate does not implement GET VAR or object lifetime changes.
