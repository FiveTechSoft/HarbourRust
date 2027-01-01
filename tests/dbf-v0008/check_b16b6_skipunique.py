"""B16B6 native traversal; read-only synthetic NTX/CDX fixtures."""
import argparse, itertools, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
env=os.environ.copy()
if a.mingw_bin:
 env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
flags=['--target='+('windows' if os.name=='nt' else 'linux')]
if os.name!='nt':flags+=['--external-as']
with tempfile.TemporaryDirectory(prefix='hr-b16b6-') as tmp:
 d=pathlib.Path(tmp)
 for name in ('ntx','cdx','other'):(d/(name+'.dbf')).write_bytes(data())
 # Never overwrite an executable just run: Windows may still hold a
 # transient file handle (OS error 32). Keep all cases in the same fixture
 # directory, but give each compilation its own source/output basename.
 cases=itertools.count(1)
 def run(src,expected=None,opts=(),invalid=False):
  stem='probe_%03d'%next(cases)
  prg=d/(stem+'.prg');prg.write_text('FUNCTION Main()\n'+src+'\nRETURN NIL\n')
  exe=d/(stem+('.exe' if os.name=='nt' else ''))
  r=subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags,*opts],cwd=d,env=env,capture_output=True,text=True,timeout=180)
  if invalid:assert r.returncode!=0,(src,r.stdout,r.stderr);return
  assert r.returncode==0,(src,r.stdout,r.stderr)
  r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
  assert r.returncode==0,(src,r.stdout,r.stderr);print(r.stdout,end='')
  if expected is not None:assert lines(r.stdout)==expected,(lines(r.stdout),expected)
 run('''   dbUseArea(.T.,"DBFNTX","ntx.dbf","W",.F.,.F.)
   INDEX ON KEY TO "alpha.ntx"
   INDEX ON KEY TO "desc.ntx" DESCENDING
   INDEX ON NUM TO "num.ntx"
   INDEX ON KEY TO "uni.ntx" UNIQUE
   dbCloseAll()
   dbUseArea(.T.,"DBFCDX","cdx.dbf","W",.F.,.F.)
   INDEX ON KEY TAG ALPHA
   INDEX ON KEY TAG DESC DESCENDING
   INDEX ON NUM TAG NUM
   INDEX ON KEY TAG UNI UNIQUE
   dbCloseAll()''')
 def snapshot():return {f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.ntx','.cdx')}
 original=snapshot()
 body='''   LOCAL nDir := -1
   ? "CLOSED", OrdSkipUnique()
   {open}
   ? "NATURAL", OrdSkipUnique(), RecNo()
   {bags}
   OrdSetFocus("ALPHA")
   dbGoTop()
   ? "TOP", OrdKeyVal()
   ? "NEXT", OrdSkipUnique(), OrdKeyVal(), RecNo()
   ? "NEXT", OrdSkipUnique(), OrdKeyVal()
   ? "PREV", OrdSkipUnique(nDir), OrdKeyVal()
   ? "PREV", OrdSkipUnique(-1), OrdKeyVal()
   ? "BOF", OrdSkipUnique(-1), Bof(), Eof(), OrdKeyVal()
   ? "ZERO", OrdSkipUnique(0), OrdKeyVal()
   dbGoBottom()
   ? "EOF", OrdSkipUnique(), Bof(), Eof()
   ? "BACK", OrdSkipUnique(-1), OrdKeyVal()
   OrdScope(2,"B")
   dbGoTop()
   ? "SCOPE", OrdKeyVal(), OrdSkipUnique(), OrdKeyVal()
   ? "SCOPE-END", OrdSkipUnique(), Eof()
   OrdScope(2,NIL)
   dbSetFilter({{|| NUM >= 20}}, "NUM >= 20")
   dbGoTop()
   ? "FILTER", OrdKeyVal(), OrdSkipUnique(), OrdKeyVal()
   dbClearFilter()
   OrdSetFocus("DESC")
   dbGoTop()
   ? "DESC", OrdKeyVal(), OrdSkipUnique(), OrdKeyVal(), OrdSkipUnique(), OrdKeyVal()
   OrdSetFocus("NUM")
   dbGoTop()
   ? "NUM", OrdSkipUnique(), OrdKeyVal(), OrdSkipUnique(), OrdKeyVal()
   OrdSetFocus("UNI")
   dbGoto(5)
   ? "GAP", OrdSkipUnique(), OrdKeyVal()
   dbCloseAll()'''
 expected=['CLOSED .F.','NATURAL .F. 1','TOP A','NEXT .T. B 3','NEXT .T. BC','PREV .T. B','PREV .T. A','BOF .F. .T. .F. A','ZERO .F. A','EOF .F. .F. .T.','BACK .T. D','SCOPE B .T. BC','SCOPE-END .F. .T.','FILTER B .T. C','DESC D .T. C .T. BC','NUM .T. 10.50 .T. 20.00','GAP .T. BC']
 for drv in ('NTX','CDX'):
  bags='\n   '.join('OrdListAdd("'+name+'.ntx")' for name in ('alpha','desc','num','uni')) if drv=='NTX' else ''
  run(body.format(open='dbUseArea(.T.,"DBF'+drv+'","'+drv.lower()+'.dbf","W",.F.,.T.)',bags=bags),expected)
 run('''   LOCAL oTable := TDBFTable():New()
   LOCAL nOld := 0
   ? "CLOSED", oTable:SkipUnique(1)
   oTable:cFileName := "ntx.dbf"
   oTable:cAlias := "TBL"
   oTable:cRDD := "DBFNTX"
   ? "TABLE", oTable:Open()
   oTable:AddIndex("alpha.ntx")
   dbUseArea(.T.,"DBFNTX","other.dbf","OTH",.F.,.T.)
   nOld := Select()
   ? "CLASS", oTable:SkipUnique(1), oTable:OrderKeyValue(), Select()==nOld
   dbCloseAll()''',['CLOSED .F.','TABLE .T.','CLASS .T. B .T.'],opts=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
 for call in ('OrdSkipUnique("x")','OrdSkipUnique(1,2)','OrdSkipUnique(.T.)'):run('   '+call,invalid=True)
 assert original==snapshot()
print('PASS B16B6 NTX/CDX distinct-key traversal, scope/filter, EOF/BOF, DESC, class ownership and readonly bytes')
