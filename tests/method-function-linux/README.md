# method-function-linux

Own fixture for the two-word METHOD FUNCTION spelling of a method
implementation, S11 (foreach2 line 102).

Harbour (oracle: pinned harbour/core 694428e1c12f726675b19324d62167fa77d68185,
`hbmk2 -gtstd`) accepts `METHOD FUNCTION run() CLASS MFC` as a synonym of
`METHOD run() CLASS MFC` and prints 7 for method_function.prg; hbc is
output-identical (method_function.expected).

- method_function.prg  METHOD FUNCTION implementation returning a DATA

Run: `python3 check.py /path/to/hbc`
