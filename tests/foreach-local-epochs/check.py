#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Compare typed object-enumeration lifetimes with the pinned oracle."""
import argparse
import hashlib
from pathlib import Path
import subprocess

p = argparse.ArgumentParser(description=__doc__)
for name in ('compiler','baseline','hbmk2','core','output'):
    p.add_argument('--'+name,type=Path,required=True)
a = p.parse_args()
cc,base,hb,core,w = (getattr(a,key).resolve() for key in ('compiler','baseline','hbmk2','core','output'))
w.mkdir()
here = Path(__file__).resolve().parent
count = 0


def run(label,*args):
    p = subprocess.run(list(map(str,args)),cwd=w,capture_output=True,timeout=15)
    for suffix,val in [('rc',str(p.returncode).encode()),('stdout',p.stdout),('stderr',p.stderr)]:
        (w/(label+'.'+suffix)).write_bytes(val)
    return p.returncode,p.stdout,p.stderr


def compile(compiler,label,src,mode=()):
    return run(label+'-compile',compiler,src,label,'-I',core/'include',*mode)


seed = (here/'typed.prg').read_text()
# Set the first object through the enumerator, then read it from the same
# collection on its next iteration. An inner plain array loop remains legal.
identity = seed.replace('   LOCAL val', '   LOCAL val, n, numbers := { 1, 2 }').replace('   item := Two():New()', '''   FOR EACH val IN item
      val:__enumValue( 23 )
   NEXT
   FOR EACH val IN item
      FOR EACH n IN numbers
         ? val, n
      NEXT
   NEXT
   item := Two():New()''')
bare = seed.replace('   LOCAL item := One():New()','   LOCAL item').replace('   LOCAL val','   LOCAL val\n   item := One():New()')
repeated = seed.replace('PROCEDURE Main()', 'PROCEDURE Main()\n   LOCAL i\n   FOR i := 1 TO 140\n      Cycle()\n   NEXT\n   RETURN\nPROCEDURE Cycle()')
branch = seed.replace('   item := Two():New()', '   IF Seconds() > 0\n      item := Two():New()\n   ENDIF')
alias = seed.replace('   LOCAL val','   LOCAL val, alias := item')
borrow = seed.replace('   item := Two():New()', '   Consume(@item)\n   item := Two():New()') + '\nPROCEDURE Consume(p)\n   p := NIL\n   RETURN\n'
nested = seed.replace('   LOCAL val','   LOCAL val, other := One():New(), inner').replace('      ? val:__enumIndex(), val', '      FOR EACH inner IN other\n         ? inner\n      NEXT',1)


def file(name,text):
    src = w/(name+'.prg')
    src.write_text(text)
    return src

for name,src in [('typed',here/'typed.prg'),('identity',file('identity',identity)),('bare',file('bare',bare)),
                 ('repeated',file('repeated',repeated)),('ordinary',here/'ordinary.prg')]:
    assert run(name+'-oracle-build',hb,'-q0','-gtstd',src,'-o'+name+'-oracle')[0] == 0
    oracle = run(name+'-oracle','./'+name+'-oracle')
    assert oracle[0] == 0 and not oracle[2]
    if name == 'identity':
        assert b'        23' in oracle[1]
    for label,flags in [('direct',()),('gas',('--external-as',))]:
        old, new = name+'-'+label+'-old',name+'-'+label+'-new'
        o = compile(base,old,src,flags)
        if name == 'ordinary':
            assert o[0] == 0 and run(old,'./'+old) == oracle
        else:
            assert o[:2] == (1,b'')
        assert compile(cc,new,src,flags)[0] == 0
        assert run(new,'./'+new) == oracle
        count += 1

for name,text in [('branch',branch),('alias',alias),('borrow',borrow),('object-nested',nested)]:
    src = file(name,text)
    for label,flags in [('direct',()),('gas',('--external-as',))]:
        o = compile(base,name+'-old-'+label,src,flags)
        n = compile(cc,name+'-new-'+label,src,flags)
        assert o[:2] == n[:2] == (1,b''), (name,o,n)
        if name == 'object-nested':
            assert b'nested object `for each` is not in this increment' in n[2]
        else:
            assert o == n, (name,o,n)
        count += 1

orig = core/'tests/foreach2.prg'
assert hashlib.sha256(orig.read_bytes()).hexdigest() == 'f25d79223ff72af7b348338b2570aed47c5968e54a5dd8b80a8c7e7929abd4e1'
assert run('intact-oracle-compile',hb,'-q0','-gtstd',orig,'-ointact-oracle')[0] == 0
assert len(run('intact-oracle','./intact-oracle')[1]) == 632
for name,flags in [('direct',()),('gas',('--external-as',))]:
    before = compile(base,'intact-old-'+name,orig,flags)
    after = compile(cc,'intact-new-'+name,orig,flags)
    assert before[:2] == after[:2] == (1,b'') and b'type mismatch in assignment' in before[2]
    assert b'iif' in after[2] and b'DArrS' in after[2], after
    count += 1
# Count logical object instances (not pooled pages). Use the exact emitted
# runtime and count only allocation and the refcount-zero release edge.
# The payloads stay in the normal pool; neither allocator nor refcount is
# swapped out. The process exits with nonzero status if live IDs stay open.
repeat = w/'repeated.prg'
assert run('balance-emit',cc,repeat,'balance.s','-I',core/'include')[0] == 0
asm = (w/'balance.s').read_text()
for old,new in [
    ('movq\t$1, 8(%r14)', 'movq\t$1, 8(%r14)\n    incq live_objects(%rip)\n'
     '    cmpq $2, live_objects(%rip)\n    ja balance_bad\n    incq total_objects(%rip)'),
    ('.Lhrobj_39:', '.Lhrobj_39:\n    decq live_objects(%rip)'),
    ('    call hbc_fn_main\n', '    call hbc_fn_main\n    cmpq $0, live_objects(%rip)\n'
     '    jne balance_bad\n    cmpq $280, total_objects(%rip)\n    jne balance_bad\n'),
]:
    assert asm.count(old) == 1, old
    asm = asm.replace(old,new)
asm += ('\n.text\nbalance_bad:\n    mov $1, %edi\n    mov $60, %eax\n    syscall\n'
        '.data\nlive_objects: .quad 0\ntotal_objects: .quad 0\n')
(w/'balance-probe.s').write_text(asm)
assert run('balance-as','as','--64','balance-probe.s','-o','balance.o')[0] == 0
assert run('balance-ld','ld','-o','balance','balance.o')[0] == 0
want = run('balance-oracle','./repeated-oracle')
assert run('balance','./balance') == want
count += 1
print('PASS',count)
