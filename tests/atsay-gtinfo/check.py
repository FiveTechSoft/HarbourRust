#!/usr/bin/env python3
"""Check ATSAY's native-Linux hb_gtInfo exception and retained guards."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
STREAMS = ('rc', 'stdout', 'stderr')


def run(directory, *args):
    process = subprocess.run(args, cwd=directory, stdin=subprocess.DEVNULL,
                             capture_output=True, timeout=30,
                             env={**os.environ, 'LC_ALL': 'C'})
    return process.returncode, process.stdout, process.stderr


def equal(label, actual, expected):
    for field, got, want in zip(STREAMS, actual, expected, strict=True):
        if got != want:
            raise SystemExit(f'FAIL {label} {field}: expected {want!r}; got {got!r}')


def built(label, actual, output):
    if actual[0] != 0 or not output.is_file():
        raise SystemExit(f'FAIL {label} build: {actual!r}')


def frozen(item):
    return item['rc'], item['stdout'].encode('ascii'), item['stderr'].encode('ascii')


def check(compiler, hbmk2, directory):
    cases = json.loads((HERE / 'expected.json').read_text())
    for name, item in cases.items():
        source = name + '.prg'
        shutil.copyfile(HERE / source, directory / source)
        native_name = name + '-native'
        native = directory / native_name
        result = run(directory, compiler, source, native_name, '--target=linux')
        if item['phase'] == 'compile':
            equal(name + ' compile', result, frozen(item))
            if native.exists():
                raise SystemExit(f'FAIL {name}: rejected source left a native executable')
            print(f'PASS {name}: full compile result')
            continue
        built(name + ' native', result, native)
        observed = run(directory, native)
        if item['phase'] == 'oracle':
            reference_name = name + '-hb'
            reference = directory / reference_name
            built(name + ' Harbour', run(directory, hbmk2, '-q0', '-gtstd', source,
                                         '-o' + reference_name), reference)
            reference_result = run(directory, reference)
            equal(name + ' Harbour capture', reference_result, frozen(item))
            equal(name + ' native versus Harbour', observed, reference_result)
        else:
            equal(name + ' native versus base capture', observed, frozen(item))
        assembly_name = name + '.s'
        assembly = directory / assembly_name
        built(name + ' assembly', run(directory, compiler, source, assembly_name,
                                      '--target=linux'), assembly)
        text = assembly.read_text()
        unexpected = re.search(r'\b(?:hrmacro_(?:start|enter|leave|frame_mark|unwind_to)|hbc_frame_top)\b', text)
        if unexpected:
            raise SystemExit(f'FAIL {name}: unexpected assembly symbol {unexpected[0]}')
        for symbol in ('hbc_trace_top', 'hbc_str_dyn_fail'):
            if not re.search(r'\b' + symbol + r'\b', text):
                raise SystemExit(f'FAIL {name}: missing assembly symbol {symbol}')
        print(f'PASS {name}: raw runtime result and no ATSAY macro context')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('hbc', type=lambda p: Path(p).resolve(strict=True))
    parser.add_argument('hbmk2', type=lambda p: Path(p).resolve(strict=True))
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='atsay-gtinfo-') as temp:
        check(args.hbc, args.hbmk2, Path(temp))


if __name__ == '__main__':
    main()
