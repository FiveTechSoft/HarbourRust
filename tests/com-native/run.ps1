param([string]$Compiler = ".\target\release\hbc.exe", [switch]$SkipExcel)
$ErrorActionPreference = "Stop"
$Compiler = (Resolve-Path $Compiler).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ("hbc-com-test-" + [guid]::NewGuid())
New-Item -ItemType Directory $work | Out-Null
function Run-Case($name, $patterns) {
    $src = Join-Path $PSScriptRoot "$name.prg"
    $exe = Join-Path $work "$name.exe"
    & $Compiler $src $exe --target=windows
    if ($LASTEXITCODE -ne 0 -or !(Test-Path $exe)) { throw "Compile failed: $name" }
    if (Get-ChildItem $work -Filter "*.dll") { throw "Unexpected auxiliary DLL: $name" }
    $lines = & $exe
    $rc = $LASTEXITCODE
    $result = $lines -join "`n"
    Write-Host $result
    if ($rc -ne 0) { throw "Run failed $name rc=$rc" }
    foreach ($pattern in $patterns) {
        if ($result -notmatch $pattern) { throw "Unexpected $name output, missing $pattern" }
    }
    foreach ($line in $lines) {
        if ($line -match '^\s*(?!EXPECTED_ERROR\b)[A-Z_]+_ERROR\s+\S') {
            throw "COM error: $line"
        }
    }
    Write-Host "PASS $name"
}
$oldPath = $env:Path
try {
    $env:Path = "$env:SystemRoot\System32;$env:SystemRoot"
    Run-Case ordinary @('(?m)^\s*ORDINARY\s+42\s*$')
    Run-Case dictionary @('(?m)^\s*COUNT\s+1\s*$', '(?m)^\s*ITEM\s+42\s*$', '(?m)^\s*EXISTS\s+\.T\.\s*$', '(?m)^\s*COUNT_AFTER\s+0\s*$', 'EXPECTED_ERROR\s+.*(released|Invalid)')
    Run-Case missing @('MISSING\s+NIL', 'EXPECTED_ERROR\s+.*HRESULT')
    Run-Case ado @('(?m)^\s*ADO_VERSION\s+[0-9]+\.[0-9]+', '(?m)^\s*ADO_TIMEOUT\s+5\s*$', '(?m)^\s*ADO_STATE\s+0\s*$')
    if (!$SkipExcel) {
        Run-Case excel @('(?m)^\s*EXCEL_VERSION\s+[0-9]+\.[0-9]+','(?m)^\s*EXCEL_VISIBLE\s+\.F\.\s*$')
    } else { Write-Host "SKIP Excel (explicit)" }
} finally {
    $env:Path = $oldPath
    Remove-Item $work -Recurse -Force
}
