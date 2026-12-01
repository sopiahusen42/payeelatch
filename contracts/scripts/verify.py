#!/usr/bin/env python3
"""Run final reproducible verification and append unmodified command output to TDD.md."""
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
from shutil import which
FORGE = which('forge') or 'forge'
steps = [
    ('final-format', [FORGE, 'fmt', '--check', 'src/PayeeLatch.sol', 'test/PayeeLatch.t.sol', 'test/PayeeLatchInvariant.t.sol']),
    ('final-forge-test', [FORGE, 'test', '-vv']),
    ('final-coverage', [FORGE, 'coverage', '--ir-minimum', '--report', 'summary', '--report', 'lcov', '--report-file', 'evidence/coverage.lcov']),
    ('final-production-build', [FORGE, 'build', '--sizes']),
    ('final-abi', [sys.executable, 'scripts/check_abi.py']),
]
summary = {}
report = ROOT.parent / 'docs/TDD.md'
for label, command in steps:
    run = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    (ROOT / 'evidence' / f'{label}.log').write_text(run.stdout)
    with report.open('a') as f:
        f.write(f'## {label} — final verification\n\nCommand: `{" ".join(command)}`\n\nExit: `{run.returncode}`.\n\n```text\n{run.stdout.rstrip()}\n```\n\n')
    print(f'{label}: exit={run.returncode}')
    print(run.stdout[-2000:])
    if run.returncode:
        sys.exit(run.returncode)
    if label == 'final-forge-test':
        totals = re.search(r'(\d+) tests passed, (\d+) failed, (\d+) skipped \((\d+) total tests\)', run.stdout)
        assert totals, 'Forge suite total missing'
        summary['forge_test'] = {k: int(v) for k, v in zip(['passed', 'failed', 'skipped', 'total'], totals.groups())}
        assert summary['forge_test']['passed'] == summary['forge_test']['total']
        invariant = re.search(r'invariants \(runs: (\d+), calls: (\d+), reverts: (\d+)\)', run.stdout)
        assert invariant
        summary['stateful_invariants'] = {k: int(v) for k,v in zip(['runs','calls','reverts'], invariant.groups())}
        summary['stateful_invariants']['properties'] = len(re.findall(r'\[PASS\] invariant\w+', run.stdout))
        fuzz = re.findall(r'\[PASS\] (testFuzz\w+)\(.*?\) \(runs: (\d+),', run.stdout)
        summary['fuzz'] = [{'test': name, 'runs': int(runs)} for name, runs in fuzz]
    if label == 'final-coverage':
        row = next(x for x in run.stdout.splitlines() if '| src/PayeeLatch.sol' in x)
        summary['coverage_row'] = row.strip()
    if label == 'final-abi':
        summary['abi'] = json.loads(run.stdout)
summary['result'] = 'PASS'
(ROOT / 'evidence/verification.json').write_text(json.dumps(summary, indent=2) + '\n')
print('VERIFIED ' + json.dumps(summary))
