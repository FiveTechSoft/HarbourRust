#!/usr/bin/env python3
"""Own MIT canonical padded base64 decode gate with fresh Harbour oracle."""
from pathlib import Path
import argparse,subprocess,sys,json,hashlib,os
p=argparse.ArgumentParser();p.add_argument('--compiler',required=True);p.add_argument('--hbmk2',required=True);p.add_argument('--output',required=True);p.add_argument('--spec-root',required=True);a=p.parse_args();root=Path(__file__).resolve().parents[2];here=Path(__file__).resolve().parent;out=Path(a.output).resolve();out.mkdir(parents=True,exist_ok=False);cc=str(Path(a.compiler).resolve());sys.path.insert(0,str(root/'tests/trycatch-linux'));from memdelta_guard import emit_delta
rows=[]
(out/'oracle.sha256').write_text(hashlib.sha256(Path(a.hbmk2).read_bytes()).hexdigest()+'  hbmk2\n')
def run(cmd,w,label):
 (w/(label+'.command.json')).write_text(json.dumps(dict(argv=list(map(str,cmd)),cwd=str(root)),indent=2)+'\n')
 r=subprocess.run(list(map(str,cmd)),cwd=root,capture_output=True,timeout=60,stdin=subprocess.DEVNULL)
 for k,v in [('stdout',r.stdout),('stderr',r.stderr),('rc',str(r.returncode).encode())]:(w/(label+'.'+k)).write_bytes(v)
 return r
for src in [*sorted(here.glob('*.prg')),Path(a.spec_root)/'tests/base64.prg']:
 w=out/src.stem;w.mkdir();(w/src.name).write_bytes(src.read_bytes());(w/'input.sha256').write_text(hashlib.sha256(src.read_bytes()).hexdigest()+'  '+src.name+'\n')
 if src.stem.startswith('runtime-'):
  if src.stem=='runtime-nil':
   r=run([a.hbmk2,src,'-quiet','-gtstd','-w0','-o'+str(w/'oracle')],w,'oracle-build');assert r.returncode==0,(src,r.stderr)
   r=run([w/'oracle'],w,'oracle-run');assert r.returncode==0 and r.stderr==b'',(src,r.returncode,r.stdout,r.stderr);want=r.stdout;(w/'oracle').unlink()
   for mode,flags in [('native',[]),('external',['--external-as'])]:
    r=run([cc,src,w/mode,*flags],w,mode+'-build');assert r.returncode==0,(src,r.stderr)
    r=run([w/mode],w,mode+'-run');assert (r.returncode,r.stdout,r.stderr)==(0,want,b''),(src,r.returncode,r.stdout,want,r.stderr);(w/mode).unlink();rows.append(dict(name=src.stem,kind='exact-Harbour',mode=mode))
   continue
  for mode,flags in [('native',[]),('external',['--external-as'])]:
   r=run([cc,src,w/mode,*flags],w,mode+'-build');assert r.returncode==0,(src,r.stderr)
   r=run([w/mode],w,mode+'-run');assert r.returncode==1 and not r.stderr and r.stdout==(b'Limit: hb_base64Decode requires canonical padded standard base64 in this increment\n'+('Callstack:\n  at main ('+str(src)+':2)\n').encode()),(src,r.returncode,r.stdout,r.stderr);(w/mode).unlink();rows.append(dict(name=src.stem,kind='explicit-runtime-limit',mode=mode))
  continue
 if src.stem.startswith('limit-'):
  r=run([cc,src,w/'limit'],w,'build');assert r.returncode==1 and ((b'`@`' if src.stem=='limit-byref' else b'iif' if src.stem=='limit-dyn-call' else b'cannot be modified' if src.stem in ['limit-mutate-array','limit-mutate-hash'] else b'inline' if src.stem=='limit-mutate' else b'hb_base64decode') in r.stderr.lower()) and not (w/'limit').exists(),(src,r.stderr);rows.append(dict(name=src.stem,kind='named-rejection'));continue
 r=run([a.hbmk2,src,'-quiet','-gtstd','-w0','-o'+str(w/'oracle')],w,'oracle-build');assert r.returncode==0,(src,r.stderr)
 r=run([w/'oracle'],w,'oracle-run');assert r.returncode==0 and r.stderr==b'',(src,r.stderr);want=r.stdout;(w/'oracle').unlink()
 for mode,flags in [('native',[]),('external',['--external-as']),('flat',['--no-vas-arrays']),('noescape',['--no-escape-analysis']),('noprune',['--no-prune'])]:
  r=run([cc,src,w/mode,'--instrument','-I',str(Path(a.spec_root)/'include'),*flags],w,mode+'-build');assert r.returncode==0,(src,r.stderr)
  r=run([w/mode],w,mode+'-run');assert (r.returncode,r.stdout,r.stderr)==(0,want,b''),(src,r.returncode,r.stdout,want,r.stderr);(w/mode).unlink();rows.append(dict(name=src.stem,kind='exact-Harbour',mode=mode))
 d=w/'delta';d.mkdir()
 shim=w/'compiler-with-include.py';shim.write_text('#!/usr/bin/env python3\nimport os,sys\nos.execv('+repr(cc)+','+repr([cc,'-I',str(Path(a.spec_root)/'include')])+'+sys.argv[1:])\n');shim.chmod(0o755)
 bal=emit_delta(str(shim),os.environ,src,d,want);assert bal['state_ok'] and bal['delta']==0,(src,bal);rows.append(dict(name=src.stem,kind='strict-final-balance',source_sha256=hashlib.sha256(src.read_bytes()).hexdigest(),**bal))
 for target in ['windows','macho','macho-arm64','llvm']:
  r=run([cc,src,w/(target+'.s'),*(['--experimental-llvm'] if target=='llvm' else ['--target='+target])],w,target);assert r.returncode==1,(src,target,r.stderr);rows.append(dict(name=src.stem,kind='profile-rejection',target=target))
(out/'results.json').write_text(json.dumps(dict(compiler_sha256=hashlib.sha256(Path(cc).read_bytes()).hexdigest(),rows=rows),indent=2)+'\n');print('PASS',len(rows))
