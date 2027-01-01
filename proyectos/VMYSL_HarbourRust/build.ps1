param(
    [switch]$SkipCargo,
    [string]$Output = 'vmysl_hr.exe'
)
$ErrorActionPreference = 'Stop'
# Keep paths independent of the caller's current directory.
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Push-Location $root
try {
    if (!$SkipCargo) {
        cargo build --release
        if ($LASTEXITCODE -ne 0) { throw 'Build hbc' }
    }
    $compiler = Join-Path $root 'target/release/hbc.exe'
    if (!(Test-Path -LiteralPath $compiler -PathType Leaf)) { throw 'hbc.exe not found' }
    # HarbourBuilder's HB_BuildHbpIndex format: project stem, forms,
    # optional [modules], all names without .prg. The main stem differs
    # from the IDE's hard-coded Project1 so the existing name is retained.
    $units = @()
    $inc = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../gui')).Path
    $options = @('--target=windows', "-I$inc")
    foreach ($line in (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'vmysl.hbp'))) {
        $entry = $line.Trim()
        if (!$entry -or $entry -ieq '[modules]') { continue }
        if ($entry.StartsWith('[') -or $entry.EndsWith('.prg')) {
            throw "Unsupported project index entry: $entry"
        }
        $units += (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot ($entry + '.prg'))).Path
    }
    if ($units.Count -lt 2) { throw 'Missing project modules' }
    for ($i = 1; $i -lt $units.Count; $i++) { $options += "--with=$($units[$i])" }
    $destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
    $temp = Join-Path ([IO.Path]::GetDirectoryName($destination)) ('.vmysl-build-' + [Guid]::NewGuid().ToString('N') + '.exe')
    try {
        & $compiler $units[0] $temp @options
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $temp -PathType Leaf)) {
            throw 'VMYSL compilation'
        }
        Move-Item -LiteralPath $temp -Destination $destination -Force
        Write-Host "VMYSL compilation: OK ($destination)"
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
    }
} catch {
    Write-Warning 'Compilation failed; do not test an older VMYSL executable.'
    throw
} finally { Pop-Location }
