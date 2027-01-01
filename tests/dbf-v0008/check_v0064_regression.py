"""Cumulative DBF checks for the host's native hbc. No external data needed."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WIN = os.name == 'nt'
parser = argparse.ArgumentParser()
parser.add_argument('--compiler',type=Path,default=ROOT/'target/release'/('hbc.exe' if WIN else 'hbc'))
parser.add_argument('--mingw-bin',type=Path)
args = parser.parse_args()
compiler = args.compiler.resolve(strict=True)
env = os.environ.copy()
env.pop('PYTHONOPTIMIZE',None)
opts = ['--compiler',str(compiler)]
cc = 'gcc'
if args.mingw_bin:
    bin_dir = args.mingw_bin.resolve(strict=True)
    opts += ['--mingw-bin',str(bin_dir)]
    cc = str(bin_dir/'gcc.exe')
    env['PATH'] = str(bin_dir)+os.pathsep+env.get('PATH','')
    env['HBC_GCC'] = cc

failed = []
results = []
def run(name, cmd):
    print('Running',name,flush=True)
    try:
        subprocess.run(cmd,env=env,cwd=ROOT,check=True,timeout=600)
    except (OSError, subprocess.SubprocessError) as exc:
        failed.append(name)
        print('FAIL', name, exc,flush=True)
        return False
    results.append(name)
    return True

for case in ('0062b2b_win 0062c1_win 0062c2_win 0062c3b_win 0062a_codepage '
             '0061a_fpt 0061b_vfp 0060a_orders 0060b_orders 0060c_orders 0060d_orders '
             '0052_custom 0052b_orders 0055a_csv 0055b_csv 0056a_sdf 0056b_sdf '
             '0057_transfer 0058_transfer 0059_sort_total').split():
    run(case,[sys.executable,'-u',HERE/f'check_v{case}.py',*opts])
with tempfile.TemporaryDirectory(prefix='hr64-') as d:
    for test in ['v0062b_codepage','v0062b2_area','v0062c3a_collation']:
        exe = Path(d)/(test+('.exe' if WIN else ''))
        flags = [ROOT/'runtime/hrdbf.c'] if test=='v0062b2_area' else ['-Wall','-Wextra','-Werror']
        if run(test+' build',[cc,'-std=c99',HERE/(test+'.c'),*flags,'-o',exe]):
            run(test,[exe])
if not WIN:
    for test in ['check_v0062c3b_linux','check_v0059_linux_abi','check_createindex_native']:
        run(test,[sys.executable,HERE/(test+'.py')])
if failed:
    raise SystemExit('V0064 failed: '+', '.join(failed))
print('V0064 PASS',len(results),'steps')
