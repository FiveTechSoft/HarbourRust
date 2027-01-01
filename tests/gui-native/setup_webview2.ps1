# Opt-in setup. Fetch only the official Microsoft x64 loader from NuGet,
# not a web browser or full runtime. Execute from the project root.
param([string]$Destination = (Get-Location).Path)
$ErrorActionPreference = "Stop"
$version = "1.0.3650.58"
$dest = Join-Path $Destination "WebView2Loader.dll"
if (Test-Path $dest) {
    Write-Host "Ya existe $dest. No se reemplazara."
    return
}
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hr-wv-" + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $zip = Join-Path $tmp "sdk.zip"
    $sdk = "https://api.nuget.org/v3-flatcontainer/microsoft.web.webview2/$version/microsoft.web.webview2.$version.nupkg"
    Invoke-WebRequest -UseBasicParsing -Uri $sdk -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp "sdk")
    $candidates = @(Get-ChildItem (Join-Path $tmp "sdk") -Filter "WebView2Loader.dll" -Recurse |
        Where-Object { $_.FullName -match '[\\/](x64|win-x64)[\\/]' })
    if ($candidates.Count -eq 0) { throw "No se encontro el loader x64 en el SDK" }
    $loader = $candidates[0].FullName
    $bytes = [System.IO.File]::ReadAllBytes($loader)
    if ($bytes.Length -lt 64 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90) { throw "Archivo PE invalido" }
    $pe = [BitConverter]::ToInt32($bytes, 60)
    if ($pe -lt 0 -or $pe -gt ($bytes.Length-6) -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,$pe+4) -ne 0x8664) { throw "No es AMD64 PE" }
    $sig = Get-AuthenticodeSignature $loader
    if ($sig.Status -ne "Valid" -and $sig.Status -ne "NotSigned") { throw "Firma del loader no valida: $($sig.Status)" }
    if ($sig.Status -eq "NotSigned") { Write-Warning "DLL sin firma Authenticode; obtenida del paquete oficial Microsoft.Web.WebView2 por HTTPS" }
    Copy-Item -LiteralPath $loader -Destination $dest
    Get-Item $dest | Select-Object Name, Length
    Write-Host "El runtime Microsoft Edge WebView2 debe estar instalado aparte."
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
