"""SELECT(alias) regression gate: verifies that SELECT() with and without
arguments works correctly on the Windows target after the fix for the missing
hrdbf_app_* #defines in runtime/hrdbf_embedded_windows.c.

This is a simple regression test (not a differential gate) that verifies:
- SELECT() with no arguments returns the current workarea number
- SELECT("ALIAS") returns the correct workarea for an existing alias
- SELECT("alias") is case-insensitive
- The program exits cleanly (no access violation)

The fix was verified empirically on 2026-12-09: before the fix, SELECT("ROUND")
caused an access violation (exit code -1073741819 = 0xC0000005); after the fix,
all tests pass with exit code 0.
"""
import argparse
import subprocess
import sys
from pathlib import Path


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--compiler', required=True, help='hbc.exe')
    ap.add_argument('--harbour', required=True, help='Harbour 3.2 install dir (for dbusearea support)')
    ap.add_argument('--mingw-bin', required=True, help='MinGW-w64 bin dir (gcc.exe)')
    a = ap.parse_args()
    
    here = Path(__file__).resolve().parent
    prg = here / 'select_test.prg'
    dbf = here.parent / 'write-corpus' / 'round.dbf'
    
    if not prg.exists():
        print(f"[FAIL] Test program not found: {prg}")
        return 1
    
    if not dbf.exists():
        print(f"[FAIL] Test DBF not found: {dbf}")
        return 1
    
    # Compile the test program
    exe = here / 'select_test.exe'
    print(f"Compiling: {prg}")
    print(f"Output exe: {exe}")
    result = subprocess.run(
        [a.compiler, str(prg), '--target=windows'],
        cwd=here,
        capture_output=True,
        text=True
    )
    
    print(f"Compilation returncode: {result.returncode}")
    print(f"Compilation stdout: {result.stdout}")
    print(f"Compilation stderr: {result.stderr}")
    
    if result.returncode != 0:
        print(f"[FAIL] Compilation failed:")
        print(result.stdout)
        print(result.stderr)
        return 1
    
    # Check if exe was created
    if not exe.exists():
        print(f"[FAIL] Executable not created: {exe}")
        return 1
    
    # Run the test program from the repo root (where the relative DBF path works)
    repo_root = here.parent.parent.parent
    result = subprocess.run(
        [str(exe)],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=10
    )
    
    output = result.stdout
    exit_code = result.returncode
    
    # Verify expected output (normalize whitespace for comparison)
    expected_patterns = [
        'S1_after_use=',
        'S2_select_alias=',
        'S3_lower_case=',
        'S4_recno=',
        'DONE'
    ]
    
    print("Test output:")
    print(output)
    print(f"Exit code: {exit_code}")
    
    if exit_code != 0:
        print(f"[FAIL] Program exited with code {exit_code} (expected 0)")
        return 1
    
    # Check that each expected pattern appears in the output
    for pattern in expected_patterns:
        if pattern not in output:
            print(f"[FAIL] Expected pattern not found in output: {pattern}")
            return 1
    
    # Verify the values are 1 (check for "= 1" or "=          1" etc.)
    import re
    for var_name in ['S1_after_use', 'S2_select_alias', 'S3_lower_case', 'S4_recno']:
        match = re.search(rf'{var_name}=\s+(\d+)', output)
        if not match:
            print(f"[FAIL] Could not find {var_name} value in output")
            return 1
        value = int(match.group(1))
        if value != 1:
            print(f"[FAIL] {var_name} = {value} (expected 1)")
            return 1
    
    print("[OK] SELECT() regression test passed")
    return 0


if __name__ == '__main__':
    sys.exit(main())