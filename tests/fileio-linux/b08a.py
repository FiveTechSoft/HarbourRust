#!/usr/bin/env python3
"""Standalone Linux x64 gate; no Harbour installation needed."""
import pathlib, subprocess, tempfile, time, sys
root = pathlib.Path(__file__).resolve().parents[2]
cc = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root/'target/release/hbc'
fixtures = root/'tests/fileio-windows'
def run(args, cwd):
    return subprocess.check_output([str(a) for a in args], cwd=cwd, timeout=20, text=True).split()
with tempfile.TemporaryDirectory(prefix='hr_b08a_') as tmp:
    w=pathlib.Path(tmp)
    for name in ('basic','seek','lock_holder','lock_contender'):
        run([cc,fixtures/(name+'.prg'),w/name,'--target=linux'],w)
    assert run([w/'basic'],w)=='.T. 11 .T. .T. .T. .T. .T. .F.'.split()
    assert (w/'fileio_win_probe.bin').read_bytes()==b'HARBOURRUST'
    assert run([w/'seek'],w)=='11 0 .T. 5 .T. 7 .T. 4294967296 4294967296 0 .T.'.split()
    (w/'hr_b07b.bin').write_bytes(bytes(range(1,11)))
    p=subprocess.Popen([w/'lock_holder'],cwd=w,stdout=subprocess.PIPE,text=True)
    try:
        deadline=time.monotonic()+10
        while not (w/'hr_b07b.ready').exists():
            if p.poll() is not None or time.monotonic()>deadline: raise RuntimeError('holder not ready')
            time.sleep(.03)
        assert run([w/'lock_contender'],w)=='.T. BLOCKED .T. .T. .T. .T.'.split()
        (w/'hr_b07b.stop').touch()
        stdout,_=p.communicate(timeout=10)
        assert p.returncode==0 and stdout.split()==['.T.','.T.']
        assert run([w/'lock_contender'],w)=='.T. ACQUIRED .T. .T. .T. .T. .T.'.split()
    finally:
        if p.poll() is None: p.kill(); p.wait()
print('B08A: PASS - basic, seek64, cross-process locks and dynamic mode')
