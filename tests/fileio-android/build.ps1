param([string]$Ndk = $env:ANDROID_NDK_HOME)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$Ndk) {
 $sdk = $env:ANDROID_HOME
 if (!$sdk) { $sdk = "$env:LOCALAPPDATA\Android\Sdk" }
 $candidate = Get-ChildItem (Join-Path $sdk 'ndk') -Directory | Sort-Object Name -Descending | Select-Object -First 1
 if (!$candidate) { throw 'Android NDK not found; pass -Ndk with its path' }
 $Ndk = $candidate.FullName
}
$cc = Join-Path $Ndk 'toolchains/llvm/prebuilt/windows-x86_64/bin/aarch64-linux-android24-clang.cmd'
if (!(Test-Path $cc)) { throw "Compiler not found: $cc" }
$out = Join-Path $root 'target/fileio-android'
New-Item -ItemType Directory -Force $out | Out-Null
& $cc -std=c11 -Wall -Wextra -Werror -O2 -fPIE -pie -I "$root/runtime" "$root/runtime/hrfile_android.c" "$root/tests/fileio-android/native.c" -o "$out/hrfa_test"
if ($LASTEXITCODE -ne 0) { throw 'NDK compilation failed' }
Write-Host "ARM64 executable: $out/hrfa_test"
