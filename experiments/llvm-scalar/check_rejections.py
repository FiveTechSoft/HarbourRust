import pathlib,subprocess,os
os.chdir(pathlib.Path(__file__).resolve().parent)
cases={
 'string-effect-tree': 'function f()\n? 1\nreturn "x"\nprocedure main()\nlocal s := "a"+f()\n? s\nreturn\n',
 'string-chr-high': 'procedure main()\nlocal s := Chr(128)\n? s\nreturn\n',
 'string-chr-dynamic': 'procedure main()\nlocal n := 65\nlocal s := Chr(n)\n? s\nreturn\n',
 'string-dead-escape': 'procedure f(s)\n? s\nreturn\nprocedure main()\nlocal s := "x"\nreturn\nf(s)\n',
 'string-dead-reassign': 'procedure main()\nlocal s := "x"\nreturn\ns := "y"\n',
 'string-capture': 'procedure main()\nlocal s := "x"\nlocal b := {|| s}\nreturn\n',
 # 'string-reassign' retired by the owned-string slice: literal reassign is
 # admitted with slot-based ownership (see check_owned_strings.py).
 'string-return': 'function f()\nlocal s := "x"\nreturn s\nprocedure main()\nf()\nreturn\n',
 'string-escape-arg': 'procedure f(s)\n? s\nreturn\nprocedure main()\nlocal s := "x"\nf(s)\nreturn\n',
 'string-byref': 'procedure f(s)\ns := "y"\nreturn\nprocedure main()\nlocal s := "x"\nf(@s)\nreturn\n',
 'outstd-result': 'procedure main()\n? OutStd(1)\nreturn\n',
 'void-unknown-proof': 'procedure f()\nlocal a := Array(1)\nAAdd(a,1)\nreturn\nprocedure main()\nf()\nreturn\n',
 'void-dyn-parameter': 'procedure f(n)\n? n\nreturn\nprocedure main()\nf(1)\nreturn\n',
 'void-value-sequence-last': 'procedure f()\nreturn\nprocedure main()\n? (1,f())\nreturn\n',
 'void-value-dead-iif': 'procedure f()\nreturn\nprocedure main()\n? IIF(.T.,NIL,f())\nreturn\n',
 'void-value-array': 'procedure f()\nreturn\nprocedure main()\nlocal a := {f()}\nreturn\n',
 'void-nil-local': 'procedure f()\nlocal n\nreturn\nprocedure main()\nf()\nreturn\n',
 'void-value-print': 'procedure f()\nreturn\nprocedure main()\n? f()\nreturn\n',
 'void-value-dead': 'procedure f()\nreturn\nprocedure main()\nreturn\n? f()\n',
 'void-value-branch': 'procedure f()\nreturn\nprocedure main()\nif .F.\n? f()\nendif\nreturn\n',
 'void-value-arg': 'procedure f()\nreturn\nprocedure main()\nQOut(f())\nreturn\n',
 'void-value-local': 'procedure f()\nreturn\nprocedure main()\nlocal n := f()\nreturn\n',
 'void-value-cmp': 'procedure f()\nreturn\nprocedure main()\n? f() = NIL\nreturn\n',
 'void-value-return': 'procedure f()\nreturn\nfunction g()\nreturn f()\nprocedure main()\ng()\nreturn\n',
 'void-mixed-return': 'function f(n)\nif n+0 > 0\nreturn 1\nendif\nreturn nil\nprocedure main()\nf(1)\nreturn\n',
 'void-output-return': 'function f()\nreturn QOut(1)\nprocedure main()\nf()\nreturn\n',
 'void-dead-value-return': 'function f()\nreturn nil\nreturn 1\nprocedure main()\nf()\nreturn\n',
 'sequence-float': 'function main()\nlocal x := 0\n? (x++, 1.5)\nreturn\n',
 'bitindex-dynamic': 'function main()\nlocal n := 1\n? hb_bitSet(0,n)\nreturn\n',
 'bitindex-range': 'function main()\n? hb_bitSet(0,64)\nreturn\n',
 'bitops-float': 'function main()\n? hb_bitAnd(1.0,2.0)\nreturn\n',
 'empty-string': 'function main()\nif Empty(" ")\n? 1\nendif\nreturn\n',
 'empty-nil': 'function main()\nif Empty(NIL)\n? 1\nendif\nreturn\n',
 'bool-byref': 'function f(x)\nx := .NOT. x\nreturn x\nfunction main()\nlocal b := .T.\nif f(@b)\n? 1\nendif\nreturn\n',
 'bool-param-integer': 'function f(x)\nreturn .NOT. x\nfunction main()\nif f(1)\n? 1\nendif\nreturn\n',
 'float': 'function main()\n? 1.2\nreturn\n',
 'array-logical': 'function main()\nlocal a := {.T.,.F.}\n? a[1]\nreturn\n',
 'array-mixed-logical': 'function main()\nlocal a := {1,.T.}\n? a[2]\nreturn\n',
 'array-dead-logical': 'function main()\nwhile .T.\nexit\nlocal a := {.T.,.F.}\nenddo\nreturn\n',
 'dead-scoped-string': 'function main()\nwhile .T.\nexit\nif .T.\nlocal a := {1,2}\nelse\nlocal a := "unsupported"\n? a+1\nendif\nenddo\nreturn\n',
 'local-self-init': 'function main()\nlocal a := {a[1],2}\nreturn\n',
 'for-counter-escape': 'function main()\nfor i := 1 to 2\nnext\n? i\nreturn\n',
 'block-local-escape': 'function main()\nif .T.\nlocal a := {1,2}\nendif\n? a[1]\nreturn\n',
 'for-counter-array': 'function main()\nlocal i := {1,2}\nfor i := 1 to 2\nnext\nreturn\n',
 'print-iif-variable': 'procedure main()\nlocal s := "x"\n? IIF(.T.,s,"y")\nreturn\n',
 'print-iif-storage': 'procedure main()\nlocal s := IIF(.T.,"x","y")\nreturn\n',
 'print-iif-nested-string': 'procedure main()\n? IIF(.T.,IIF(.T.,"a","b"),"c")\nreturn\n',
 'nil-order': 'procedure main()\n? NIL < 1\nreturn\n',
 'nil-exact-bool': 'procedure main()\n? .T. == NIL\nreturn\n',
 'nil-owned-value': 'procedure main()\n? "x" = NIL\nreturn\n',
 'nil-both-values': 'procedure main()\n? NIL = NIL\nreturn\n',
 'nil-output-value': 'procedure main()\n? QOut(1) = NIL\nreturn\n',
 'effect-dead-unsupported': 'procedure main()\nIIF(.T.,QOut(1),OutErr(2))\nreturn\n',
 'effect-after-return': 'procedure main()\nreturn\nOutErr(1)\n',
 'output-result-value': 'procedure main()\n? (QOut(1),QOut(2))\nreturn\n',
 'nil-result-storage': 'procedure main()\nlocal n := IIF(.T.,NIL,NIL)\nreturn\n',
 'output-result-storage': 'procedure main()\nlocal n := QOut(1)\nreturn\n',
 'outerr-effect': 'procedure main()\nOutErr(1)\nreturn\n',
 'bare-local-observed': 'function main()\nlocal i\n? i\nfor i := 1 to 2\nnext\nreturn\n',
 'bare-local-bound': 'function main()\nlocal i\nfor i := 1 to i+2\nnext\nreturn\n',
 'bare-local-nested': 'function main()\nlocal i\nif .T.\nfor i := 1 to 2\nnext\nendif\nreturn\n',
 'array-dynamic': 'function main()\nlocal a := Array(2)\nreturn\n',
 'array-param': 'function f(a)\nreturn a[1]\nfunction main()\nlocal a := {1,2}\n? f(a)\nreturn\n',
 'array-nested': 'function main()\nlocal a := {{1,2},{3,4}}\n? a[1][1]\nreturn\n',
 'array-copy': 'function main()\nlocal a := {1,2}\nlocal b := a\nreturn\n',
 'array-aadd': 'function main()\nlocal a := {1,2}\nAAdd(a,3)\nreturn\n',
 'nil': 'function main()\n? nil\nreturn\n',
 'string-copy': 'function main()\nlocal a := "x"\nlocal b := a\n? b\nreturn\n',
 'byref': 'function f(x)\nreturn x+1\nfunction main()\nlocal a := 1\n? f(@a)\nreturn\n',
 'builtin': 'function main()\n? Abs(1)\nreturn\n',
 'minmax-float': 'function main()\n? Max(1.0,2.0)\nreturn\n',
 'dead-string-return': 'function main()\nif .T.\nreturn\nlocal s := "unsupported"\n? s+1\nendif\nreturn\n',
 'dead-builtin-chain': 'function main()\nwhile .T.\nexit\nloop\n? Abs(1)\nenddo\nreturn\n',
 'dead-string-exit': 'function main()\nwhile .T.\nexit\nlocal s := "unsupported"\n? s+1\nenddo\nreturn\n',
 'dead-division-loop': 'function main()\nlocal x := 4\nwhile .T.\nloop\n? x / 2\nenddo\nreturn\n',
 'dead-string-if': 'function main()\nwhile .T.\nif .T.\nexit\nelse\nloop\nendif\nlocal s := "unsupported"\n? s+1\nenddo\nreturn\n',
 'exit-outside': 'function main()\nexit\nreturn\n',
 'loop-outside': 'function main()\nloop\nreturn\n'
}
for name,source in cases.items():
 p=pathlib.Path('run/reject-'+name+'.prg');p.write_text(source)
 for target in ['linux','windows']:
  r=subprocess.run(['run/hbc',str(p),'run/reject.ll','--experimental-llvm','--target='+target],capture_output=True)
  assert r.returncode==1,(name,target,r.stdout,r.stderr)
  assert b'error:' in r.stderr
  if name in ('array-logical','array-mixed-logical','array-dead-logical'):
   assert b'tagged logical/mixed' in r.stderr, (name,r.stderr)
 print('PASS fail-closed',name)
r=subprocess.run(['run/hbc','corpus.prg','run/reject.ll','--experimental-llvm','--instrument'],capture_output=True)
assert r.returncode==1 and b'--instrument is not supported' in r.stderr
print('PASS fail-closed instrument')
