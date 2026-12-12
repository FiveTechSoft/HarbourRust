#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import argparse
from pathlib import Path
import subprocess

p = argparse.ArgumentParser()
for a in ('compiler', 'baseline', 'hbmk2', 'core', 'output'):
    p.add_argument('--'+a,type=Path,required=True)
a = p.parse_args()
cc, base, hb, core, w = (getattr(a,k).resolve() for k in ('compiler','baseline','hbmk2','core','output'))
w.mkdir()
count = 0
modes = (('elf',()),('gas',('--external-as',)))


def run(tag, *args):
    x = subprocess.run(args,cwd=w,capture_output=True,timeout=10)
    for ext, data in [('out', x.stdout), ('err', x.stderr), ('rc', str(x.returncode).encode())]:
        (w/(tag+'.'+ext)).write_bytes(data)
    return x.returncode,x.stdout,x.stderr


def write(name, text):
    f=w/(name+'.prg')
    f.write_text(text)
    return f


shell = '''PROCEDURE Exercise()
  LOCAL selector := INPUT
  SWITCH selector
  CASE LABEL
    ? "match"
    EXIT
  OTHERWISE
    ? "fallback"
  ENDSWITCH
  RETURN
'''
positives = {
    'macro-ascii': (43, 'EncodedKey( "+" )', '#define EncodedKey( item ) Asc( item )\n'),
    'empty': (0, 'Asc( "" )', ''),
    'lower': (97, 'aSc( "az" )', ''),
    'digit': (57, "Asc( '9' )", ''),
    'nul': (0, r'Asc( e"\000tail" )', ''),
    'del': (127, r'ASC( e"\177" )', ''),
    'case-miss': (90, 'Asc( "z" )', ''),
}
for name, (sel, label, prefix) in positives.items():
    text=prefix+shell.replace('INPUT',str(sel)).replace('LABEL',label)
    src=write(name,text)
    assert run(name+'-hb-build',hb,'-q0','-gtstd',src,'-o'+name+'-hb')[0] == 0
    want=run(name+'-hb','./'+name+'-hb')
    assert want == (0,b'\n'+(b'fallback' if name=='case-miss' else b'match'),b''), want
    for mode, flags in modes:
        pre=run(name+'-old-'+mode,base,src,'unused',*flags)
        assert pre[:2] == (1,b'') and b'E0055' in pre[2], pre
        exe=name+'-'+mode
        assert run(exe+'-build',cc,src,exe,*flags)[0] == 0
        assert run(exe,'./'+exe) == want
        count += 1

for name, label in [('other','hb_keyCode( "+" )'), ('non-ascii','Asc( "é" )'),
                    ('ampersand','Asc( "&" )'), ('arity','Asc( "+", 1 )'),
                    ('nonliteral','Asc( Chr( 43 ) )')]:
    src=write(name,shell.replace('INPUT','43').replace('LABEL',label))
    for mode, flags in modes:
        a=run(name+'-old-'+mode,base,src,'unused',*flags)
        b=run(name+'-new-'+mode,cc,src,'unused',*flags)
        assert a==b and a[:2]==(1,b'') and b'E0055' in a[2], (name,a,b)
        count += 1
for name, first, second in [('dup-num','Asc( "+" )','43'), ('dup-fold','43','Asc( "+also" )')]:
    src=write(name,shell.replace('INPUT','43').replace('LABEL',first+'\n  CASE '+second))
    o=run(name+'-hb-build',hb,'-q0','-gtstd',src,'-o'+name+'-hb')
    assert o[0] != 0 and b'E0070' in o[2], o
    for mode, flags in modes:
        c=run(name+'-'+mode,cc,src,'unused',*flags)
        assert c[:2] == (1,b'') and b'E0070' in c[2], c
        count += 1
external=write('external-asc','EXTERNAL Asc\n'+shell.replace('INPUT','43').replace('LABEL','Asc( "+" )'))
for mode, flags in modes:
    q=run('external-'+mode,cc,external,'unused',*flags)
    assert q[:2]==(1,b'') and b'cannot fold an EXTERNAL declaration of Asc' in q[2],q
    count += 1
original=core/'tests'/'flock.prg'
assert run('flock-oracle-build',hb,'-q0','-gtstd',original,'-oflock-oracle')[0] == 0
for mode, flags in modes:
    prior=run('flock-old-'+mode,base,original,'unused','-I',core/'include',*flags)
    after=run('flock-new-'+mode,cc,original,'unused','-I',core/'include',*flags)
    assert prior[:2]==after[:2]==(1,b'') and b'E0055' in prior[2] and b'`fopen` supports 1 argument' in after[2], (prior,after)
    count += 1
print('PASS',count)
