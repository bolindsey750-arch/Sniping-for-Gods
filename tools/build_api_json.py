"""Rebuilds tests/api.json, the list of real Roblox classes and members the simulated engine checks against.

Usage: python3 tools/build_api_json.py tests/.types/globalTypes.d.luau
(tests/check.sh downloads that definitions file the first time it runs.)
"""
import json
import pathlib
import re
import sys

src=pathlib.Path(sys.argv[1]).read_text(encoding='utf-8')
out={}
cur=None
for line in src.split('\n'):
    m=re.match(r'declare (?:extern type|class) (\w+)(?: extends (\w+))?(?: with)?\s*$',line)
    if m:
        cur={'p':m.group(2),'m':{}}; out[m.group(1)]=cur; continue
    if line.startswith('end'): cur=None; continue
    if cur is None: continue
    m=re.match(r'\s+function (\w+)\(',line)
    if m: cur['m'][m.group(1)]='M'; continue
    m=re.match(r'\s+(?:read |write )?(\w+): (.*)$',line)
    if m:
        cur['m'][m.group(1)]='E' if 'RBXScriptSignal' in m.group(2) else 'P:'+m.group(2)
target=pathlib.Path(__file__).resolve().parent.parent/'tests'/'api.json'
target.write_text(json.dumps(out),encoding='utf-8')
print(len(out),'classes written to',target)
