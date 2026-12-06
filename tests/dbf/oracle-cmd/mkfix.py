#!/usr/bin/env python3
"""Synthetic dBASE III fixture generator for the command-form oracle probes.
Own code (MIT). Invented names and numbers, fixed content, no Harbour involved,
no customer data. Usage: mkfix.py OUTDIR  -> people.dbf (12 rows), empty.dbf (0 rows)."""
import struct, sys, os, datetime

FIELDS = [("NAME", "C", 10, 0), ("QTY", "N", 6, 0), ("PRICE", "N", 9, 2), ("OK", "L", 1, 0), ("WHEN", "D", 8, 0)]
NAMES = ["alpha", "bravo", "charlie", "delta", "echo", "foxtrot", "golf", "hotel", "india", "juliet", "kilo", "lima"]


def table(rows):
    rec = 1 + sum(f[2] for f in FIELDS)
    hdr = 32 + 32 * len(FIELDS) + 1
    b = bytearray(struct.pack("<BBBBIHH20x", 0x03, 24, 1, 1, len(rows), hdr, rec))
    off = 1
    for n, t, w, d in FIELDS:
        b += struct.pack("<11sc4xBB14x", n.encode(), t.encode(), w, d)
    b += b"\r"
    for i, r in enumerate(rows):
        b += b"*" if r.get("del") else b" "
        b += r["name"].ljust(10).encode()
        b += str(r["qty"]).rjust(6).encode()
        b += ("%.2f" % r["price"]).rjust(9).encode()
        b += b"T" if r["ok"] else b"F"
        b += r["when"].encode() if r["when"] else b" " * 8
    b += b"\x1a"
    return bytes(b)


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    rows = []
    for i, n in enumerate(NAMES):
        rows.append(dict(name=n, qty=(i * 37) % 101, price=round(i * 12.5 + 0.25, 2), ok=(i % 3 != 0),
                         when=(datetime.date(2024, 1, 1) + datetime.timedelta(days=i * 17)).strftime("%Y%m%d") if i % 5 else "",
                         **({"del": True} if i in (3, 8) else {})))
    open(os.path.join(out, "people.dbf"), "wb").write(table(rows))
    open(os.path.join(out, "empty.dbf"), "wb").write(table([]))
    # ordsrc.dbf: eight rows whose NAME order differs from the file order (the index probes need that); row 8 deleted
    unsorted = ["mike", "bravo", "zulu", "alpha", "kilo", "echo", "golf", "delta"]
    orows = [dict(name=n, qty=i * 11, price=round(i + 0.5, 2), ok=(i % 2 == 0), when="", **({"del": True} if i == 7 else {})) for i, n in enumerate(unsorted)]
    open(os.path.join(out, "ordsrc.dbf"), "wb").write(table(orows))
    for extra in ["people%d" % k for k in range(2, 10)]:
        open(os.path.join(out, extra + ".dbf"), "wb").write(table(rows))


main()
