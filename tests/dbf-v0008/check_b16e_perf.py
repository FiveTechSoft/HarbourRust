"""Repeatable wall-clock DBF baseline, with functional checks; not a speed gate."""
import argparse
import hashlib
import json
import os
import pathlib
import platform
import subprocess
import tempfile
import time
from check_b08_b09_v0013 import fixture

P = pathlib.Path(__file__).resolve().parent

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--compiler', required=True, type=pathlib.Path)
    p.add_argument('--report', required=True, type=pathlib.Path)
    p.add_argument('--mingw-bin', type=pathlib.Path)
    p.add_argument('--external-as', action='store_true')
    a = p.parse_args()
    compiler = a.compiler.resolve()
    env = os.environ.copy()
    target = 'windows' if os.name == 'nt' else 'linux'
    if a.mingw_bin:
        env['PATH'] = str(a.mingw_bin.resolve()) + os.pathsep + env.get('PATH', '')
        env['HBC_GCC'] = str(a.mingw_bin.resolve() / 'gcc.exe')
    flags = ['--target=' + target] + (['--external-as'] if a.external_as else [])
    results = []
    def run(cmd, d):
        start = time.perf_counter()
        r = subprocess.run(cmd, cwd=d, env=env, capture_output=True, text=True, timeout=180)
        seconds = time.perf_counter() - start
        assert r.returncode == 0 and not r.stderr, (cmd, r.returncode, r.stdout, r.stderr)
        return seconds, r.stdout.split()
    with tempfile.TemporaryDirectory(prefix='hr-b16e-bench-') as tmp:
        root = pathlib.Path(tmp)
        for mode in ('NTX', 'CDX'):
            d = root / mode; d.mkdir()
            ext = '.exe' if os.name == 'nt' else ''
            producer, consumer = d / ('producer'+ext), d / ('consumer'+ext)
            defs = ['-DHR_B16E_CDX'] if mode == 'CDX' else []
            # Compilation is intentionally outside the measured operations.
            run([str(compiler), str(P/'b16e_perf.prg'), str(producer), *flags, *defs, '-DHR_B16E_BUILD'], d)
            run([str(compiler), str(P/'b16e_perf.prg'), str(consumer), *flags, *defs], d)
            for size in (1000, 5000):
                s = d / str(size); s.mkdir()
                raw = fixture([('ID','N',8,0)], [(f'{i:8d}'.encode(),) for i in range(size, 0, -1)])
                (s/'work.dbf').write_bytes(raw)
                build, output = run([str(producer)], s)
                assert output == [str(size)], output
                images = {f.name: f.read_bytes() for f in s.iterdir() if f.is_file()}
                times = []
                for _ in range(3):
                    elapsed, output = run([str(consumer)], s)
                    assert output == [str(size), str(size), '100'], (mode, size, output)
                    times.append(round(elapsed, 6))
                    assert images == {f.name: f.read_bytes() for f in s.iterdir() if f.is_file()}, 'readonly changed bytes'
                item = dict(mode=mode, rows=size, index_build_seconds=round(build,6), read_open_count_100_seeks_seconds=times, index_bytes=sum(len(v) for k,v in images.items() if k.endswith(('.ntx','.cdx'))))
                assert item['index_bytes'] > 0
                results.append(item); print(item, flush=True)
    report = dict(host=platform.platform(), compiler_sha256=hashlib.sha256(compiler.read_bytes()).hexdigest(), flags=flags, results=results, limitations=['wall-clock includes process startup and open/close', 'OS cache uncontrolled', 'no CPU/RAM instrumentation', 'no absolute threshold or claim of speedup'])
    with a.report.open('x',encoding='utf-8') as f: json.dump(report, f, indent=2)
    print('PASS B16E functional baseline; timings only')
if __name__ == '__main__': main()
