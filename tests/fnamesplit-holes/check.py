#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
from pathlib import Path
import subprocess

cli=argparse.ArgumentParser()
for a in ('compiler','baseline','hbmk2','core','output'):
    cli.add_argument('--'+a,type=Path,required=True)
a=cli.parse_args()
cc, old, hb, core, w=(getattr(a,k).resolve() for k in ('compiler','baseline','hbmk2','core','output'))
w.mkdir()
count=0
modes=[('direct',()),('gas',('--external-as',))]


def run(tag,*args):
    p=subprocess.run(args,cwd=w,capture_output=True,timeout=10)
    for k,v in [('out',p.stdout),('err',p.stderr),('rc',str(p.returncode).encode())]:
        (w/(tag+'.'+k)).write_bytes(v)
    return p.returncode,p.stdout,p.stderr


def write(tag,lines):
    f=w/(tag+'.prg')
    f.write_text('PROCEDURE ScanPath()\n'+'\n'.join(lines)+'\nRETURN\n')
    return f


# The varying labels make it visible if a later slot is shifted into
# any skipped position. Initialise every slot to detect stray stores.
body=['LOCAL path, name, ext, drv, returned',
      'path := "keep-path"','name := "keep-name"','ext := "keep-ext"','drv := "keep-drv"']
forms={
    'only-name': 'NIL, @name, NIL',
    'only-ext': ', NIL, @ext',
    'first-and-fourth': '@path, , NIL, @drv',
    'name-and-drive': 'NIL, @name, , @drv',
    'all-nil': 'NIL, NIL, NIL, NIL',
    'all-holes': ', , ,',
    'trailing': '@path, @name, @ext,',
    'without-outs': '',
    'existing': '@path, @name, @ext, @drv',
}
for name,shape in forms.items():
    src=write(name,body+['returned := hb_FNameSplit( "dir/file.tar.gz"'+(', '+shape if shape else '')+' )',
                         '? path, name, ext, "[" + drv + "]", ValType( returned )'])
    assert run(name+'-hb-build',hb,'-q0','-gtstd',src,'-o'+name+'-hb')[0]==0
    oracle=run(name+'-hb','./'+name+'-hb')
    assert oracle[0]==0 and not oracle[2] and oracle[1].endswith(b' U'), oracle
    for mode,flags in modes:
        pre=run(name+'-'+mode+'-old',old,src,'old-elf',*flags)
        if name in ('existing','without-outs'):
            assert pre[0]==0 and run(name+'-'+mode+'-run-old','./old-elf')==oracle
        else:
            assert pre[:2]==(1,b'') and b"outputs must be `@` variables" in pre[2], (name,pre)
        exe=name+'-'+mode
        assert run(exe+'-build',cc,src,exe,*flags)[0]==0
        assert run(exe,'./'+exe)==oracle, (name,oracle)
        count+=1

for name,params in [('repeat','@name, @name'),('nonref','name'),('typed','@typed'),('string','"n"'),
                    ('float','1.0'),('too-many','NIL, NIL, NIL, NIL, NIL')]:
    src=write('negative-'+name,['LOCAL name','LOCAL typed := 1','hb_FNameSplit("p.ext", '+params+')'])
    for mode,flags in modes:
        o=run(name+'-'+mode+'-old',old,src,'unused',*flags)
        n=run(name+'-'+mode+'-new',cc,src,'unused',*flags)
        assert o==n and n[:2]==(1,b''),(name,o,n)
        count+=1
for flag in ('--target=windows','--target=macho','--target=macho-arm64','--experimental-llvm'):
    name=flag[2:].replace('=','-')
    o=run(name+'-old',old,w/'only-name.prg','unused',flag)
    n=run(name+'-new',cc,w/'only-name.prg','unused',flag)
    assert o==n and n[:2]==(1,b''),(name,o,n)
    count+=1
print('PASS',count)
