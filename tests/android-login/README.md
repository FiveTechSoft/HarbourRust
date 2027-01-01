# A05 preview — Android native controls
This is a restricted source generator for the existing TLogin declaration, not the Android HarbourRust compiler backend. Android Activity uses native Android widgets (Java/DEX, not ARM64 ELF, no WebView). It does not execute PRG methods or arbitrary PRG code. The platform adapter duplicates presentation behavior temporarily; general runtime integration remains pending. No credentials accepted, recovery is informational only. No internet permission. Existing Windows/Web paths unchanged except unsupported mode now returns 0 instead of 1 (fail closed). No new PRG class.

From repository root in PowerShell:
```
powershell -ExecutionPolicy Bypass -File .\tools\build-android-login.ps1
adb install -r .\target\android-login\login.apk
adb shell am start -n org.harbourrust.login/.TLogin
```
SDK API 36, Build Tools 36.1.0, Android Studio JBR, Python 3 required. Use debug APK only. The parser supports exactly the example structure, optional SIZE (ignored on Android), NATIVE mode, literal flags and attempt limit. Unsupported statements/properties rejected. No general Harbour code or callbacks supported. Test show/hide, remember username, cancellation, three rejected attempts, recovery notice, rotation. No SDK/ADB available in delivery environment; APK build and physical tests pending. Python generator tested locally.
