param([string]$Prg = 'tests/android-login/login.prg')
$ErrorActionPreference = 'Stop'
function Check { if ($LASTEXITCODE -ne 0) { throw "External tool failed: $LASTEXITCODE" } }
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
 $sdk = "$env:LOCALAPPDATA\Android\Sdk"
 if ($env:ANDROID_HOME) { $sdk = $env:ANDROID_HOME }
 $java = 'C:\Program Files\Android\Android Studio\jbr'
 if ($env:JAVA_HOME) { $java = $env:JAVA_HOME }
 $env:JAVA_HOME = $java
 $env:Path = "$java\bin;$env:Path"
 $bt = "$sdk\build-tools\36.1.0"
 $jar = "$sdk\platforms\android-36\android.jar"
 $out = "$root\target\android-login"
 New-Item -ItemType Directory -Force "$out\src","$out\classes","$out\dex" | Out-Null
 python tools/android-login.py $Prg "$out\src"; Check
 & "$java\bin\javac.exe" -encoding UTF-8 -source 8 -target 8 -classpath $jar -d "$out\classes" "$out\src\TLogin.java" "$out\src\LoginConfig.java"; Check
 & "$java\bin\jar.exe" cf "$out\classes.jar" -C "$out\classes" .; Check
 & "$bt\d8.bat" --min-api 24 --lib $jar --output "$out\dex" "$out\classes.jar"; Check
 & "$bt\aapt2.exe" link -I $jar --manifest "$root\gui\android\AndroidManifest.xml" -o "$out\unsigned.apk"; Check
 & "$java\bin\jar.exe" uf "$out\unsigned.apk" -C "$out\dex" classes.dex; Check
 & "$bt\zipalign.exe" -f 4 "$out\unsigned.apk" "$out\aligned.apk"; Check
 $key = "$out\debug.keystore"
 if (!(Test-Path $key)) { & "$java\bin\keytool.exe" -genkeypair -keystore $key -storepass android -keypass android -alias androiddebugkey -dname 'CN=Android Debug' -keyalg RSA -keysize 2048 -validity 10000; Check }
 & "$bt\apksigner.bat" sign --ks $key --ks-pass pass:android --key-pass pass:android --out "$out\login.apk" "$out\aligned.apk"; Check
 & "$bt\apksigner.bat" verify "$out\login.apk"; Check
 Write-Host "APK: $out\login.apk"
} finally { Pop-Location }
