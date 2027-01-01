"""V0060D audit: existing conditional and CUSTOM subset, synthetic data only."""
import argparse, itertools, os, pathlib, subprocess, sys, tempfile
from check_b16b3_scopes import data, lines
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
env=os.environ.copy()
if a.mingw_bin:
 env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
subprocess.run([sys.executable,str(pathlib.Path(__file__).with_name('check_v0052_custom.py')),*sys.argv[1:]],check=True)
flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
with tempfile.TemporaryDirectory(prefix='hr-v0060d-') as tmp:
 d=pathlib.Path(tmp);cases=itertools.count(1)
 def run(body,expected):
  stem='probe_%03d'%next(cases);prg=d/(stem+'.prg');exe=d/(stem+('.exe' if os.name=='nt' else ''))
  prg.write_text('FUNCTION Main()\n'+body+'\n   dbCloseAll()\nRETURN NIL\n')
  subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
  r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
  print(r.stdout,end='');assert r.returncode==0 and lines(r.stdout)==expected,(r.returncode,r.stdout,r.stderr,expected)
 for driver,ext in [('DBFNTX','ntx'),('DBFCDX','cdx')]:
  dbf=d/(ext+'.dbf');dbf.write_bytes(data());original=dbf.read_bytes()
  opening=f'   dbUseArea(.T.,"{driver}","{dbf.name}","T",.F.,.F.)\n'
  bag='alpha.ntx' if ext=='ntx' else '';tag='ALPHA'
  create=f'   OrdCreate("{bag}","{tag}","KEY"'
  attach='   OrdListAdd("alpha.ntx")\n' if ext=='ntx' else '   OrdSetFocus("ALPHA")\n'
  run(opening+'   ? OrdCondSet("NUM >= 20")\n'+create+')\n   dbGoTop()\n   ? OrdKeyCount(),RecNo()',['.T.','3 5'])
  physical=d/('alpha.ntx' if ext=='ntx' else 'cdx.cdx');before=physical.read_bytes()
  run(opening+attach+'   ? OrdCondSet("NUM < 0")\n'+create+',.T.)\n   dbGoTop()\n   ? OrdKeyCount(),RecNo()',['.T.','2 3'])
  run(opening+attach+'   dbGoTop()\n   ? OrdKeyCount(),RecNo()\n   ? OrdKeyAdd(),OrdKeyDel()',['2 3','.F. .F.'])
  expected_dbf = original[:28]+bytes([original[28]|1])+original[29:] if dbf.name=="cdx.dbf" else original; assert dbf.read_bytes()==expected_dbf, "DBF INTEGRITY"; assert physical.read_bytes()!=before, "INDEX INTEGRITY"
  if ext=='ntx':assert (d/'alpha.ntx.hr-last').read_bytes()==before
 print('V0060D PASS')
