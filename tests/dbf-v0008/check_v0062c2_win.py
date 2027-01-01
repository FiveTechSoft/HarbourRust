"""Codepage-aware scopes, preserving physical byte order and index files."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
env = os.environ.copy()
flags = ['--target=windows'] if os.name == 'nt' else ['--target=linux','--external-as']
if a.mingw_bin:
    env['PATH'] = str(a.mingw_bin.resolve()) + os.pathsep + env.get('PATH','')
    env['HBC_GCC'] = str(a.mingw_bin.resolve() / 'gcc.exe')

with tempfile.TemporaryDirectory(prefix='hr-v0062c2-') as tmp:
 d=pathlib.Path(tmp)
 for driver,ext in [('DBFNTX','ntx'),('DBFCDX','cdx')]:
  dbf=d/(ext+'.dbf');data=bytearray(fixture([('NAME','C',2,0)],[(b'\x82A',),(b'ZA',),(b'\xa4A',),(b'\x82B',)]));data[29]=2;dbf.write_bytes(data)
  opening=f'FUNCTION Main()\n dbUseArea(.T.,"{driver}","{dbf.name}","T",.F.,.F.)\n'
  bag=d/('alpha.ntx' if ext=='ntx' else 'cdx.cdx')
  def run(stage,body,expected):
   prg=d/(ext+stage+'.prg');exe=prg.with_suffix('.exe');prg.write_text(opening+body+'\n dbCloseAll()\nRETURN NIL\n',encoding='ascii')
   subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
   r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,timeout=60)
   actual=[b' '.join(x.split()) for x in r.stdout.splitlines() if x.strip()];assert r.returncode==0 and actual==expected,(r.returncode,actual,r.stderr,expected)
  run('create',f' OrdCreate("{"alpha.ntx" if ext=="ntx" else ""}","ALPHA","NAME")',[])
  before=bag.read_bytes();original=dbf.read_bytes()
  attach=' OrdListAdd("alpha.ntx")\n' if ext=='ntx' else ' OrdSetFocus("ALPHA")\n'
  run('scope',attach+''' ? HRDbCodepage(1252)
 OrdScope(2,Chr(233))
 ? OrdKeyCount()
 ? OrdScope(0)==Chr(233),OrdScope(1)==Chr(233)
 dbGoTop()
 ? RecNo()
 dbGoBottom()
 ? RecNo()
 ? HRDbCodepage(0),HRDbCodepage(-2)
 OrdScope(2,NIL)
 OrdScope(0,Chr(233))
 OrdScope(1,Chr(241))
 ? OrdKeyCount()
 dbGoBottom()
 ? RecNo()
 OrdScope(2,NIL)
 ? HRDbCodepage(0)
 OrdScope(2,Chr(130))
 ? OrdKeyCount()
 OrdScope(2,NIL)
 ? OrdKeyCount()
''',[b'1252',b'2',b'.T. .T.',b'1',b'4',b'-1 1252',b'3',b'3',b'0',b'2',b'4'])
  assert bag.read_bytes()==before and dbf.read_bytes()==original
  print(driver,'PASS')
 print('V0062C2 PASS')
