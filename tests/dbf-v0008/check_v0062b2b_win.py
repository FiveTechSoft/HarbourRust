"""Native PRG gate: opt-in C fields, area isolation, raw disk bytes."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture
p=argparse.ArgumentParser(); p.add_argument('--compiler',type=pathlib.Path,required=True); p.add_argument('--mingw-bin',type=pathlib.Path); a=p.parse_args()
env = os.environ.copy()
flags = ['--target=windows'] if os.name == 'nt' else ['--target=linux','--external-as']
if a.mingw_bin:
    env['PATH'] = str(a.mingw_bin.resolve()) + os.pathsep + env.get('PATH','')
    env['HBC_GCC'] = str(a.mingw_bin.resolve() / 'gcc.exe')

with tempfile.TemporaryDirectory(prefix='hr-v0062b2b-') as tmp:
 d=pathlib.Path(tmp)
 for name,mark in [('one',2),('two',0)]:
  data=bytearray(fixture([('NAME','C',1,0)],[(b'\x82',)])); data[29]=mark; (d/(name+'.dbf')).write_bytes(data)
 source='''FUNCTION Main()
 dbUseArea(.T.,"DBFNTX","one.dbf","ONE",.F.,.F.)
 ? HRDbCodepage(-1)
 ? HRDbCodepage(1252)
 ? FieldGet(1)
 FieldPut(1,Chr(225))
 ? FieldGet(1)
 dbUseArea(.T.,"DBFNTX","two.dbf","TWO",.F.,.T.)
 ? HRDbCodepage(1252)
 ? HRDbCodepage(-2)
 ? FieldGet(1)
 dbSelectArea("ONE")
 ? HRDbCodepage(-2)
 ? HRDbCodepage(0)
 ? FieldGet(1)
 dbCloseAll()
RETURN NIL
'''
 prg=d/'probe.prg'; exe=d/'probe.exe'; prg.write_text(source,encoding='ascii')
 subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
 r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,timeout=60)
 assert r.returncode==0,(r.returncode,r.stderr)
 lines=[x.strip() for x in r.stdout.splitlines() if x.strip()]
 assert lines==[b'850',b'1252',b'\xe9',b'\xe1',b'-1',b'0',b'\x82',b'1252',b'0',b'\xa0'],lines
 data=(d/'one.dbf').read_bytes(); header=int.from_bytes(data[8:10],'little'); assert data[29]==2 and data[header+1]==0xa0
 print('V0062B2B PASS')
