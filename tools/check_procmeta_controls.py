#!/usr/bin/env python3
"""Fail-closed metadata-store proof and LLVM boundaries."""
from pathlib import Path
import subprocess,json,os,hashlib,argparse,platform,sys,tempfile
ap=argparse.ArgumentParser();ap.add_argument('--compiler',required=True);ap.add_argument('--output',required=True);a=ap.parse_args();compiler=Path(a.compiler).resolve();repo=Path(__file__).resolve().parents[1];out=Path(a.output).resolve();out.mkdir(parents=True,exist_ok=True);rows=[]
fixtures={
 'safe':('procedure main()\n? 1\nreturn\n',False),
 'direct':('procedure main()\n? ProcName()\nreturn\n',True),
 'ancestor_callee':('procedure main()\nfoo()\nreturn\nfunction foo()\n? ProcLine(1)\nreturn nil\n',True),
 'dead':('procedure main()\nif .F.\n? ProcLine()\nendif\nreturn\n',True),
 'eval':('procedure main()\nlocal b := {|| 1}\n? Eval(b)\nreturn\n',True),
 'unknownsafe':('procedure main()\n? Date()\nreturn\n',True),
}
for name,(text,want)in fixtures.items():
 src=out/(name+'.prg');src.write_text(text);p=subprocess.run([str(compiler),str(src),str(out/'probe.s')],cwd=repo,capture_output=True,env=dict(os.environ,HBC_META_DUMP='1'));assert not p.returncode,p.stderr;exact=('metadata-lines='+str(want).lower()).encode()in p.stderr;assert exact,(name,p.stderr);rows.append(dict(control=name,expected=want,pass_=exact,stderr=p.stderr.hex()))
# Historical fixture names end in _neg. These remain negatives for the
# Windows target. On Linux x86-64 compare against byte-exact Harbour GTSTD
# output measured at pin 694428e1c12f726675b19324d62167fa77d68185.
llvm_cases = {
    'tests/t1019_procline_ancestor_neg.prg': b'\n         0',
    'tests/t1020_procline_dynamic_neg.prg': b'\n         3',
    'tests/t1022_procline_effect_arg_neg.prg': b'\n         3',
    'tests/t1053_procname_ancestor_neg.prg': b'\n',
    'tests/t1054_procname_effect_arg_neg.prg': b'\nMAIN',
}
llvm_modes = ('--experimental-llvm', '--experimental-llvm-no-trace')
linux_x86_64 = sys.platform == 'linux' and platform.machine() == 'x86_64'
env = dict(os.environ, LC_ALL='C')
if linux_x86_64 and not env.get('HARBOUR_LLVM_LIB'):
    # Use the LLVM C API shipped with the Rust toolchain already installed by
    # Native CI; this gate must not install anything or require Harbour.
    sysroot = Path(subprocess.check_output(
        ['rustup', 'run', '1.100.0', 'rustc', '--print', 'sysroot'], text=True).strip())
    libraries = sorted((sysroot / 'lib').glob('libLLVM.so.*'))
    assert len(libraries) == 1, ('expected rustc LLVM shared library', libraries)
    env['HARBOUR_LLVM_LIB'] = str(libraries[0])


TOOL_TIMEOUT = 30
ELF_TIMEOUT = 5


def run(*cmd, timeout=TOOL_TIMEOUT):
    return subprocess.run(cmd, cwd=repo, env=env, stdin=subprocess.DEVNULL,
                          capture_output=True, timeout=timeout)


def checked(*cmd, timeout=TOOL_TIMEOUT):
    p = run(*cmd, timeout=timeout)
    assert p.returncode == 0, (cmd, p.returncode, p.stderr)
    return p


def reject(src, ir, mode, target, diagnostic):
    p = run(compiler, src, ir, mode, target)
    assert p.returncode == 1 and diagnostic in p.stderr, (src, mode, target, p.returncode, p.stderr)
    assert not ir.exists() and not Path(str(ir) + '.runtime.s').exists(), (src, mode, target, ir)
    rows.append(dict(control='LLVM rejection', source=str(src), flag=mode,
                     target=target, pass_=True, rc=p.returncode, stderr=p.stderr.hex()))


with tempfile.TemporaryDirectory(prefix='procmeta-llvm-', dir=out) as temp:
    work = Path(temp)
    scalar = repo / 'experiments/llvm-scalar'
    for src, want in llvm_cases.items():
        for mode in llvm_modes:
            label = Path(src).stem + mode
            reject(src, work / (label + '-windows.ll'), mode, '--target=windows',
                   b'ancestor or dynamic level is not supported')
            if not linux_x86_64:
                continue
            ir = work / (label + '.ll')
            sidecar = Path(str(ir) + '.runtime.s')
            obj, runtime, exe = (ir.with_suffix(suffix) for suffix in ('.o', '.rt.o', '.elf'))
            checked(compiler, src, ir, mode, '--target=linux')
            checked(sys.executable, scalar / 'llvm_aot.py', ir, obj)
            checked(sys.executable, scalar / 'link_runtime.py', sidecar)
            checked('as', '-o', runtime, sidecar)
            checked('ld', '-o', exe, obj, runtime)
            assert not checked('nm', '-u', exe).stdout, exe
            p = checked(exe, timeout=ELF_TIMEOUT)
            assert (p.stdout, p.stderr) == (want, b''), (src, mode, p.stdout, p.stderr)
            rows.append(dict(control='LLVM GTSTD parity', source=src, flag=mode,
                             target='--target=linux', pass_=True, rc=p.returncode,
                             stdout=p.stdout.hex(), stderr=p.stderr.hex()))
    if linux_x86_64:
        for name, body, diagnostic in (
            ('nonscalar-level', '? ProcLine("x")', b'level must be I64'),
            ('escaping-name', 'local name := ProcName(1)\n? name', b'expression unsupported: Call("procname"'),
            ('block-frame', '? ProcName(1)\nEval({|| 1})', b'stack queries require closed'),
        ):
            src = work / (name + '.prg')
            src.write_text(f'procedure Main()\n{body}\nreturn\n')
            for mode in llvm_modes:
                reject(src, work / (name + mode + '.ll'), mode, '--target=linux', diagnostic)
(out/'results.json').write_text(json.dumps({'compiler_sha256':hashlib.sha256(compiler.read_bytes()).hexdigest(),'rows':rows},indent=2)+'\n');print('CONTROLS',len(rows),'PASS')
for n in ['probe.s','probe.ll']:(out/n).unlink(missing_ok=True)
