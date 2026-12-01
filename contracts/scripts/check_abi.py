#!/usr/bin/env python3
"""Verify the authoritative SPEC ABI boundary against real compiler artifacts."""
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
artifact = json.loads((ROOT / 'out/PayeeLatch.sol/PayeeLatch.json').read_text())
abi = artifact['abi']
functions = {x['name']: x for x in abi if x['type'] == 'function'}
expected_inputs = {
    'token': [], 'owner': [], 'rotationDelay': [],
    'suppliers': ['bytes32'], 'invoices': ['bytes32'], 'sessions': ['address'],
    'registerSupplier': ['bytes32', 'address'],
    'scheduleBeneficiary': ['bytes32', 'address'],
    'cancelBeneficiary': ['bytes32'], 'activateBeneficiary': ['bytes32'],
    'approveInvoice': ['bytes32', 'bytes32', 'uint256', 'uint64', 'bytes32'],
    'cancelInvoice': ['bytes32'], 'setSession': ['address', 'uint256', 'uint64'],
    'revokeSession': ['address'], 'payInvoice': ['bytes32'],
    'withdraw': ['address', 'uint256'],
}
expected_getters = {
    'suppliers': [('beneficiary', 'address'), ('epoch', 'uint64'), ('pendingBeneficiary', 'address'), ('activateAfter', 'uint64')],
    'invoices': [('supplierId', 'bytes32'), ('beneficiary', 'address'), ('epoch', 'uint64'), ('amount', 'uint256'), ('expiresAt', 'uint64'), ('documentHash', 'bytes32'), ('paid', 'bool'), ('cancelled', 'bool')],
    'sessions': [('cap', 'uint256'), ('spent', 'uint256'), ('expiresAt', 'uint64'), ('generation', 'uint64'), ('active', 'bool')],
}
assert set(functions) == set(expected_inputs), (set(functions), set(expected_inputs))
for name, inputs in expected_inputs.items():
    item = functions[name]
    assert [x['type'] for x in item['inputs']] == inputs, name
    is_view = name in {'token', 'owner', 'rotationDelay', *expected_getters}
    assert item['stateMutability'] == ('view' if is_view else 'nonpayable'), name
    if name in expected_getters:
        assert [(x['name'], x['type']) for x in item['outputs']] == expected_getters[name], name
    elif not is_view:
        assert item['outputs'] == [], name
for name, kind in [('owner', 'address'), ('token', 'address'), ('rotationDelay', 'uint64')]:
    assert [x['type'] for x in functions[name]['outputs']] == [kind]
constructor = next(x for x in abi if x['type'] == 'constructor')
assert [(x['name'], x['type']) for x in constructor['inputs']] == [('token_', 'address'), ('rotationDelay_', 'uint64')]
assert constructor['stateMutability'] == 'nonpayable'
assert not any(x['type'] in {'fallback', 'receive'} for x in abi)
source = (ROOT / 'src/PayeeLatch.sol').read_text()
for name in ['token', 'owner', 'rotationDelay']:
    assert re.search(r'\bpublic\s+immutable\s+' + name + r'\s*;', source), name
for name in expected_getters:
    assert re.search(r'mapping\([^;]+\)\s+public\s+' + name + r'\s*;', source), name
receipt = next(x for x in abi if x.get('name') == 'InvoicePaid')
assert [(x['name'], x['type'], x['indexed']) for x in receipt['inputs']] == [
    ('invoiceId', 'bytes32', True), ('supplierId', 'bytes32', True), ('operator', 'address', True),
    ('beneficiary', 'address', False), ('amount', 'uint256', False), ('documentHash', 'bytes32', False), ('generation', 'uint64', False),
]
metadata = json.loads(artifact['metadata']) if isinstance(artifact['metadata'], str) else artifact['metadata']
assert metadata['compiler']['version'].startswith('0.8.30+')
settings = metadata['settings']
assert settings['evmVersion'] == 'paris'
assert settings['viaIR'] is True
assert settings['optimizer'] == {'enabled': True, 'runs': 200}
bytecode = artifact['deployedBytecode']['object'].removeprefix('0x')
size = len(bytecode) // 2
assert size < 24576
out = ROOT / 'abi/PayeeLatch.json'
out.parent.mkdir(exist_ok=True)
out.write_text(json.dumps(abi, indent=2) + '\n')
print(json.dumps({
    'result': 'PASS', 'spec_api_differences': [], 'functions': len(functions),
    'events': len([x for x in abi if x['type'] == 'event']),
    'custom_errors': len([x for x in abi if x['type'] == 'error']),
    'getter_tuple_names_types_order': 'exact', 'immutables': ['token', 'owner', 'rotationDelay'],
    'compiler': metadata['compiler']['version'], 'evm_version': settings['evmVersion'],
    'via_ir': settings['viaIR'], 'optimizer_runs': settings['optimizer']['runs'],
    'runtime_bytes': size, 'abi_path': str(out.relative_to(ROOT)),
    'source_sha256': hashlib.sha256(source.encode()).hexdigest(),
}, indent=2))
