#!/usr/bin/env python3
"""Capture real local Forge output; never synthesize RED/GREEN evidence."""
import argparse
import hashlib
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('phase', choices=['RED', 'GREEN', 'CHECK'])
parser.add_argument('label')
parser.add_argument('--match', default=None)
args = parser.parse_args()
cmd = ['/home/administrator/.local/bin/forge', 'test', '-vv']
if args.match:
    cmd += ['--match-test', args.match]
result = subprocess.run(cmd, cwd=root, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
logdir = root / 'evidence'
logdir.mkdir(exist_ok=True)
slug = ''.join(c if c.isalnum() or c in '-_' else '-' for c in args.label)
logfile = logdir / f'{slug}-{args.phase}.log'
logfile.write_text(result.stdout)
report = root.parent / 'docs' / 'TDD.md'
report.parent.mkdir(exist_ok=True)
if not report.exists():
    report.write_text('# PayeeLatch — executable TDD evidence\n\nOnly local Forge runs; no broadcast, keys, remote writes, or commits.\n\nCompiler: Solidity 0.8.30; via IR; optimizer 200; EVM Paris.\nEach RED is executed before its corresponding production behavior is implemented.\nCHECK denotes coverage/regression verification, not a claimed first-failing test.\n\n')
with report.open('a') as f:
    f.write(f'## {args.label} — {args.phase}\n\nCommand: `{ " ".join(cmd) }`\n\nExit: `{result.returncode}`. Full log: `contracts/evidence/{logfile.name}`.\n\n```text\n{result.stdout.rstrip()}\n```\n\n')
print(result.stdout)
print(f'EVIDENCE {args.phase} exit={result.returncode} sha256={hashlib.sha256(result.stdout.encode()).hexdigest()} path={logfile}')
expected = result.returncode != 0 if args.phase == 'RED' else result.returncode == 0
sys.exit(0 if expected else 1)
