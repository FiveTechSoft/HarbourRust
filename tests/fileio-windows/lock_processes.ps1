$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$compiler = Join-Path $root 'target\release\hbc.exe'
$work = Join-Path ([IO.Path]::GetTempPath()) ('hr_b07b_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
$p = $null
Push-Location $work
try {
    foreach ($name in @('lock_holder','lock_contender')) {
        & $compiler (Join-Path $PSScriptRoot "$name.prg") "$name.exe"
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $name" }
    }
    [IO.File]::WriteAllBytes((Join-Path $work 'hr_b07b.bin'), [byte[]](1,2,3,4,5,6,7,8,9,10))
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo.FileName = Join-Path $work 'lock_holder.exe'
    $p.StartInfo.WorkingDirectory = $work
    $p.StartInfo.UseShellExecute = $false
    $p.StartInfo.RedirectStandardOutput = $true
    $p.StartInfo.CreateNoWindow = $true
    if (!$p.Start()) { throw 'Holder could not start' }
    $holderOutput = $p.StandardOutput.ReadToEndAsync()
    $deadline = [DateTime]::UtcNow.AddSeconds(10)
    while (!(Test-Path 'hr_b07b.ready')) {
        if ($p.HasExited -or [DateTime]::UtcNow -gt $deadline) { throw 'Holder did not acquire lock' }
        Start-Sleep -Milliseconds 30
    }
    $a = @(& .\lock_contender.exe | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($LASTEXITCODE -ne 0 -or ($a -join ',') -ne '.T.,BLOCKED,.T.,.T.,.T.,.T.') { throw "Unexpected contention: $a" }
    New-Item -ItemType File 'hr_b07b.stop' | Out-Null
    if (!$p.WaitForExit(10000)) { throw 'Holder did not exit' }
    $p.WaitForExit()
    [IO.File]::WriteAllText((Join-Path $work 'holder.txt'), $holderOutput.GetAwaiter().GetResult())
    Write-Host "Holder ExitCode: $($p.ExitCode)"
    if ($p.ExitCode -ne 0 -or ((Get-Content holder.txt | ForEach-Object {$_.Trim()} | Where-Object {$_}) -join ',') -ne '.T.,.T.') { throw 'Holder failed' }
    $b = @(& .\lock_contender.exe | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($LASTEXITCODE -ne 0 -or ($b -join ',') -ne '.T.,ACQUIRED,.T.,.T.,.T.,.T.,.T.') { throw "Unexpected release: $b" }
    Write-Host 'B07B: PASS - cross-process contention, release, dynamic mode and invalid mode'
} finally {
    if ($null -ne $p -and !$p.HasExited) { $p.Kill(); $p.WaitForExit() }
    Pop-Location
    Write-Host "Test files: $work"
}
