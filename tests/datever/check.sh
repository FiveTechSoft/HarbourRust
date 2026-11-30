#!/bin/bash
# Date conversions in the normal domain (years 4..9998, valid dates only):
# CToD with SET EPOCH, SET DATE formats, SET CENTURY OFF, Year/Month/Day/
# Dow/CMonth/CDoW, date +/- n and date - date. Byte-compares against a fresh
# oracle capture (datever.oracle, trailing blanks stripped on both sides).
# Usage: tests/datever/check.sh /path/to/hbc
set -u
HBC=$(readlink -f "${1:?usage: check.sh /path/to/hbc}")
cd "$(dirname "$0")"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
"$HBC" datever.prg "$W/x" --target=linux > "$W/b.log" 2>&1 || { echo "FAIL compile"; cat "$W/b.log"; exit 1; }
timeout 20 "$W/x" 2> "$W/err" | tr -d '\r' | sed 's/[[:space:]]*$//' > "$W/out"
[ -s "$W/err" ] && { echo "FAIL stderr not empty"; exit 1; }
if cmp -s "$W/out" datever.oracle; then echo "PASS datever ($(wc -l < datever.oracle) lines identical to oracle)"; echo ALL GREEN; else echo "FAIL datever"; diff "$W/out" datever.oracle | head; exit 1; fi
