#!/usr/bin/env python3
"""HCASE1: the obsolete --hash-logical-case flag is a no-op. For four root sources and four
targets the assembly and the executable bytes with and without the flag are identical."""
from pathlib import Path
import argparse,subprocess,json,hashlib
p=argparse.ArgumentParser();p.add_argument('--compiler',required=True);p.add_argument('--output',required=True);a=p.parse_args();repo=Path(__file__).resolve().parents[2];out=Path(a.output).resolve();out.mkdir(parents=True,exist_ok=False);rows=[]
def h(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for n in ['t556_casematch_toggle','t560_casematch_clone','t563_casematch_emptyclone','t584_hclear']:
 for tg in ['linux','windows','macho','macho-arm64']:
  w=out/(n+'-'+tg);w.mkdir();row=dict(source='tests/'+n+'.prg',target=tg,source_sha256=h(repo/'tests'/(n+'.prg')),results={})
  for suffix in ['.s','.bin']:
   for label,extra in [('plain',[]),('flag',['--hash-logical-case'])]:
    f=w/(('x0' if label=='plain' else 'x1')+suffix);r=subprocess.run([a.compiler,repo/'tests'/(n+'.prg'),f,'--target='+tg]+extra,capture_output=True,timeout=30)
    assert r.returncode==0,(n,tg,label,r.stderr);row['results'][label+suffix]=h(f)
    assert (label=='flag')==(b'obsolete' in r.stderr),(n,tg,label,r.stderr)
   assert (w/('x0'+suffix)).read_bytes()==(w/('x1'+suffix)).read_bytes(),(n,tg,suffix)
  row['exact']=True;rows.append(row);print(n,tg,'ASM+binary byte-identical with and without the obsolete flag',flush=True)
(out/'results.json').write_text(json.dumps(dict(compiler_sha256=h(Path(a.compiler)),runner_sha256=h(Path(__file__)),scope='Four root sources, four targets, the obsolete flag changes nothing. Cross emission, not native execution outside Linux.',rows=rows),indent=2))
