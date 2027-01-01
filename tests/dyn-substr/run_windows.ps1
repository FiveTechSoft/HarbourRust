param([string]$Compiler = ".\target\release\hbc.exe")
$ErrorActionPreference = "Stop"
$Compiler = (Resolve-Path $Compiler).Path
$exe = Join-Path ([IO.Path]::GetTempPath()) ("hbc-dyn-substr-" + [guid]::NewGuid() + ".exe")
try {
    & $Compiler (Join-Path $PSScriptRoot "windows.prg") $exe --target=windows
    if ($LASTEXITCODE -ne 0 -or !(Test-Path $exe)) { throw "Compile failed" }
    $result = (& $exe) -join "`n"
    if ($LASTEXITCODE -ne 0) { throw "Execution failed" }
    Write-Host $result
    foreach ($pattern in @('SUBSTR_MIDDLE\s+BCD','SUBSTR_TAIL\s+GH','SUBSTR_EMPTY\s+0','SUBSTR_CAUGHT','SUBSTR_AFTER\s+23')) {
        if ($result -notmatch $pattern) { throw "Missing $pattern" }
    }
    if ($result -match 'UNEXPECTED_NO_ERROR') { throw "Invalid source did not raise error" }
    Write-Host "PASS Windows Dyn SubStr"
} finally {
    Remove-Item $exe -ErrorAction SilentlyContinue
}
