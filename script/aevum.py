#!/usr/bin/env python3
"""Read-only Aevum preflight; explicit, locally signed deploy and two-phase demo.

No faucet automation. No secrets in arguments, logs, outputs, or subprocesses.
"""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import uuid

from eth_account import Account
from web3 import Web3
from web3.exceptions import ContractLogicError, Web3RPCError
from web3.logs import DISCARD

ROOT = Path(__file__).resolve().parents[1]
CHAIN_ID = 44005
RPC = "https://rpc-test.qday.info"
TOKEN = "0x456569838f1d43009A91ebA4263147Afd7233483"
ARTIFACT = ROOT / "contracts/out/PayeeLatch.sol/PayeeLatch.json"
TOKEN_ABI = [
    {"type": "function", "name": "decimals", "inputs": [], "outputs": [{"type": "uint8"}], "stateMutability": "view"},
    {"type": "function", "name": "balanceOf", "inputs": [{"name": "account", "type": "address"}], "outputs": [{"type": "uint256"}], "stateMutability": "view"},
    {"type": "function", "name": "transfer", "inputs": [{"name": "to", "type": "address"}, {"name": "amount", "type": "uint256"}], "outputs": [], "stateMutability": "nonpayable"},
]


def require_broadcast(broadcast, chain_id):
    if not broadcast or chain_id != CHAIN_ID:
        raise ValueError("writes require --broadcast --chain-id 44005")


def read_key(path):
    """Only current-user-owned mode 0600 regular, non-symlink, gitignored files."""
    path = Path(path).absolute()
    try:
        relative = path.relative_to(ROOT)
    except ValueError:
        raise ValueError("key file must be inside repository and gitignored") from None
    if path.is_symlink():
        raise ValueError("key file may not be a symlink")
    # Reject symlinked parents too: gitignore must protect the actual target.
    if path.resolve() != path:
        raise ValueError("key path may not contain symlinks")
    checked = subprocess.run(["git", "check-ignore", "-q", "--", str(relative)], cwd=ROOT,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if checked.returncode:
        raise ValueError("key file must be gitignored (use .secrets/)")
    tracked = subprocess.run(["git", "ls-files", "--error-unmatch", "--", str(relative)], cwd=ROOT,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if tracked.returncode == 0:
        raise ValueError("refusing tracked key file")
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    try:
        info = os.fstat(fd)
        if not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid() or stat.S_IMODE(info.st_mode) != 0o600:
            raise ValueError("key file must be owner-owned regular file with chmod 600")
        if info.st_size > 256:
            raise ValueError("key file has invalid size")
        raw = os.read(fd, 257).decode().strip()
        try:
            return Account.from_key(raw)
        except Exception:
            raise ValueError("invalid private key file") from None
    finally:
        os.close(fd)


def load_artifact():
    data = json.loads(ARTIFACT.read_text())
    bytecode = data["bytecode"]
    if isinstance(bytecode, dict):
        bytecode = bytecode["object"]
    return data["abi"], bytecode if bytecode.startswith("0x") else "0x" + bytecode


def connect(rpc):
    web3 = Web3(Web3.HTTPProvider(rpc, request_kwargs={"timeout": 20}))
    if not web3.is_connected() or web3.eth.chain_id != CHAIN_ID:
        raise ValueError("RPC is unavailable or not chain 44005")
    return web3


def preflight(web3, address=None):
    token = web3.eth.contract(address=TOKEN, abi=TOKEN_ABI)
    code = web3.eth.get_code(TOKEN)
    if not code:
        raise ValueError("official token has no code")
    decimals = token.functions.decimals().call()
    if decimals != 6:
        raise ValueError("official token decimal mismatch")
    result = {"mode": "read-only", "chain_id": web3.eth.chain_id,
              "block": web3.eth.block_number, "gas_price_wei": web3.eth.gas_price,
              "token": TOKEN, "token_decimals": decimals, "token_code_hash": Web3.keccak(code).to_0x_hex()}
    if address:
        address = Web3.to_checksum_address(address)
        result.update({"address": address, "native_balance_wei": web3.eth.get_balance(address),
                       "token_balance_raw": token.functions.balanceOf(address).call()})
    return result


class Sender:
    def __init__(self, web3, max_gas_price):
        self.w3 = web3
        self.max_gas_price = max_gas_price
        self.receipts = []

    def send(self, function, account):
        if self.w3.eth.chain_id != CHAIN_ID:
            raise ValueError("chain changed; refusing broadcast")
        price = self.w3.eth.gas_price
        if price > self.max_gas_price:
            raise ValueError("RPC gas price exceeds --max-gas-price-wei")
        params = {"from": account.address, "nonce": self.w3.eth.get_transaction_count(account.address, "pending"),
                  "chainId": CHAIN_ID, "gasPrice": price}
        gas = function.estimate_gas(params)
        params["gas"] = gas * 12 // 10 + 10000
        if self.w3.eth.get_balance(account.address) < params["gas"] * price:
            raise ValueError("insufficient native balance for transaction")
        transaction = function.build_transaction(params)
        signed = account.sign_transaction(transaction)
        receipt = self.w3.eth.wait_for_transaction_receipt(self.w3.eth.send_raw_transaction(signed.raw_transaction), timeout=180)
        if receipt.status != 1:
            raise ValueError("broadcast transaction reverted")
        recorded = self.w3.eth.get_transaction(receipt.transactionHash)
        if recorded["from"] != account.address or bytes(recorded["input"]) != Web3.to_bytes(hexstr=transaction["data"]):
            raise ValueError("broadcast transaction readback mismatch")
        self.receipts.append(receipt.transactionHash.to_0x_hex())
        return receipt


def write_json(path, result):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(result, indent=2) + "\n")


def rejected_call(function, account):
    try:
        function.call({"from": account.address})
    except (ContractLogicError, Web3RPCError):
        return True
    raise ValueError("expected rejection unexpectedly succeeded")


def paid(web3, sender, latch, token, invoice, operator):
    invoice = Web3.to_bytes(hexstr=invoice) if isinstance(invoice, str) else invoice
    state = latch.functions.invoices(invoice).call()
    recipient = state[1]
    before = (token.functions.balanceOf(latch.address).call(), token.functions.balanceOf(recipient).call(),
              latch.functions.sessions(operator.address).call()[1])
    receipt = sender.send(latch.functions.payInvoice(invoice), operator)
    events = latch.events.InvoicePaid().process_receipt(receipt, errors=DISCARD)
    if len(events) != 1:
        raise ValueError("expected exactly one InvoicePaid")
    event = events[0]["args"]
    session = latch.functions.sessions(operator.address).call()
    expected = {"invoiceId": invoice, "supplierId": state[0], "operator": operator.address,
                "beneficiary": recipient, "amount": state[3], "documentHash": state[5], "generation": session[3]}
    if dict(event) != expected:
        raise ValueError("InvoicePaid fields do not match approved invoice")
    after = (token.functions.balanceOf(latch.address).call(), token.functions.balanceOf(recipient).call(), session[1])
    if not (before[0] - after[0] == after[1] - before[1] == after[2] - before[2] == state[3]):
        raise ValueError("event/ledger/token reconciliation failed")
    if not latch.functions.invoices(invoice).call()[6]:
        raise ValueError("invoice not marked paid")
    return {"invoice_id": Web3.to_hex(invoice), "beneficiary": recipient, "amount": state[3],
            "transaction_hash": receipt.transactionHash.to_0x_hex(), "three_way_audit": True}


def checkpoint(path, result):
    """Atomically persist demo progress so an interrupted batch is recoverable."""
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(result, indent=2) + "\n")
    tmp.replace(path)


def find_payment(latch, invoice):
    """Recover a payment record from chain after an interrupted run."""
    logs = latch.events.InvoicePaid().get_logs(from_block=0, argument_filters={"invoiceId": invoice})
    if not logs:
        return None
    args = logs[-1]["args"]
    return {"invoice_id": Web3.to_hex(invoice), "beneficiary": args["beneficiary"], "amount": args["amount"],
            "transaction_hash": logs[-1]["transactionHash"].to_0x_hex(), "recovered_from_event": True}


def demo(args, web3, owner, sender):
    operator = read_key(args.operator_key_file)
    if operator.address == owner.address:
        raise ValueError("owner and operator must be separate accounts")
    abi, _ = load_artifact()
    latch = web3.eth.contract(address=Web3.to_checksum_address(args.latch), abi=abi)
    if not web3.eth.get_code(latch.address) or latch.functions.owner().call() != owner.address:
        raise ValueError("latch is missing or caller is not owner")
    if latch.functions.token().call() != TOKEN:
        raise ValueError("latch uses unexpected token")
    token = web3.eth.contract(address=TOKEN, abi=TOKEN_ABI)
    now = web3.eth.get_block("latest").timestamp
    state_path = Path(args.state)

    def mark(result, stage):
        if stage not in result["stages"]:
            result["stages"].append(stage)
            checkpoint(state_path, result)

    if args.command == "demo-start":
        if state_path.exists():
            result = json.loads(state_path.read_text())
            if result.get("status") != "in-progress-demo-start":
                raise ValueError("state file exists; use a fresh path or demo-finish")
            if (result.get("chain_id") != CHAIN_ID or result.get("latch") != latch.address
                    or result.get("owner") != owner.address or result.get("operator") != operator.address):
                raise ValueError("existing state does not match target/account")
            sid = Web3.to_bytes(hexstr=result["supplier_id"])
            ids = result["invoice_ids"]
            old = Web3.to_checksum_address(result["beneficiary"])
            new = Web3.to_checksum_address(result["new_beneficiary"])
            needed = result["amount_raw"] * 2
            now = web3.eth.get_block("latest").timestamp
        else:
            if args.amount_raw <= 0 or not args.beneficiary or not args.new_beneficiary:
                raise ValueError("positive --amount-raw and two explicit beneficiaries required")
            old = Web3.to_checksum_address(args.beneficiary)
            new = Web3.to_checksum_address(args.new_beneficiary)
            if old == new or int(old, 16) == 0 or int(new, 16) == 0:
                raise ValueError("beneficiaries must be distinct nonzero addresses")
            needed = args.amount_raw * 2
            if token.functions.balanceOf(owner.address).call() < needed:
                raise ValueError("owner needs at least two demo amounts of official tUSD8")
            if not web3.eth.get_balance(operator.address):
                raise ValueError("operator needs separately funded native gas")
            prefix = uuid.uuid4().hex
            sid = Web3.keccak(text="PayeeLatch demo supplier " + prefix)
            ids = {name: Web3.keccak(text=prefix + name).to_0x_hex() for name in ["good", "cap", "revoked", "stale", "fresh"]}
            result = {"mode": "live-testnet", "chain_id": CHAIN_ID, "status": "in-progress-demo-start",
                      "latch": latch.address, "owner": owner.address, "operator": operator.address,
                      "supplier_id": sid.to_0x_hex(), "invoice_ids": ids, "amount_raw": args.amount_raw,
                      "beneficiary": old, "new_beneficiary": new, "stages": [], "payments": [],
                      "transactions": [], "rejections": []}
            checkpoint(state_path, result)

        # Stage 1: fund the latch once. Never re-fund on resume: earlier payments
        # legitimately lower the balance, so a deficit check would double-fund.
        if "fund" not in result["stages"]:
            balance = token.functions.balanceOf(latch.address).call()
            if balance < needed:
                missing = needed - balance
                sender.send(token.functions.transfer(latch.address, missing), owner)
                if token.functions.balanceOf(latch.address).call() - balance != missing:
                    raise ValueError("funding delta mismatch")
            result["funded_raw"] = needed
            mark(result, "fund")

        # Stage 2: register supplier once.
        supplier = latch.functions.suppliers(sid).call()
        if supplier[1] == 0:
            sender.send(latch.functions.registerSupplier(sid, old), owner)
            supplier = latch.functions.suppliers(sid).call()
            if supplier[:2] != [old, 1]:
                raise ValueError("supplier registration readback failed")
        elif supplier[0] != old:
            raise ValueError("supplier already registered with another beneficiary")
        result["supplier_epoch"] = supplier[1]
        mark(result, "register")

        # Stage 3: approve invoices once each.
        for name in ["good", "cap", "revoked", "stale"]:
            amount = args.amount_raw * (2 if name == "cap" else 1)
            invoice = Web3.to_bytes(hexstr=ids[name])
            if latch.functions.invoices(invoice).call()[0] != b"\x00" * 32:
                continue
            doc = Web3.keccak(text="doc" + name)
            expiry = now + 7 * 86400
            sender.send(latch.functions.approveInvoice(invoice, sid, amount, expiry, doc), owner)
            if latch.functions.invoices(invoice).call() != [sid, old, supplier[1], amount, expiry, doc, False, False]:
                raise ValueError("invoice approval readback failed")
        mark(result, "approve")

        # Stage 4: grant the capped session.
        grant = latch.functions.sessions(operator.address).call()
        if not grant[4] or grant[2] <= now:
            sender.send(latch.functions.setSession(operator.address, args.amount_raw * 2, now + 86400), owner)
            grant = latch.functions.sessions(operator.address).call()
            if grant[0] != args.amount_raw * 2 or grant[1] != 0 or not grant[4]:
                raise ValueError("session grant readback failed")
        mark(result, "session")

        # Stage 5: pay the good invoice once.
        good = Web3.to_bytes(hexstr=ids["good"])
        if not latch.functions.invoices(good).call()[6]:
            result["payments"].append(paid(web3, sender, latch, token, ids["good"], operator))
            mark(result, "paid")
        elif not result["payments"]:
            recovered = find_payment(latch, good)
            if not recovered:
                raise ValueError("good invoice is paid but no InvoicePaid event was found")
            result["payments"].append(recovered)

        # Stage 6: read-only rejection proofs.
        rejected_call(latch.functions.payInvoice(good), operator)
        rejected_call(latch.functions.payInvoice(Web3.to_bytes(hexstr=ids["cap"])), operator)
        mark(result, "duplicate-cap-rejections")

        # Stage 7: revoke before the replayed invoice.
        if latch.functions.sessions(operator.address).call()[4]:
            sender.send(latch.functions.revokeSession(operator.address), owner)
            if latch.functions.sessions(operator.address).call()[4]:
                raise ValueError("session revoke readback failed")
        rejected_call(latch.functions.payInvoice(Web3.to_bytes(hexstr=ids["revoked"])), operator)
        for name in ["revoked"]:
            if name not in result["rejections"]:
                result["rejections"].append(name)
        for name in ["duplicate", "cap"]:
            if name not in result["rejections"]:
                result["rejections"].append(name)
        mark(result, "revoke")

        # Stage 8: schedule rotation.
        supplier = latch.functions.suppliers(sid).call()
        if supplier[2] == "0x0000000000000000000000000000000000000000" and supplier[3] == 0:
            sender.send(latch.functions.scheduleBeneficiary(sid, new), owner)
            supplier = latch.functions.suppliers(sid).call()
            if supplier[2] != new or supplier[3] <= now:
                raise ValueError("rotation schedule readback failed")
        elif supplier[2] != new:
            raise ValueError("supplier has a different pending beneficiary")
        result.update({"status": "rotation-pending-not-complete", "activate_after": supplier[3],
                       "transactions": sender.receipts})
    else:
        result = json.loads(state_path.read_text())
        if result["chain_id"] != CHAIN_ID or result["latch"] != latch.address or result["operator"] != operator.address:
            raise ValueError("demo state does not match target/account")
        if result["status"] not in ("rotation-pending-not-complete", "in-progress-demo-finish"):
            raise ValueError("demo is not awaiting rotation")
        sid = Web3.to_bytes(hexstr=result["supplier_id"])
        new = result["new_beneficiary"]
        result.setdefault("stages", [])
        result["status"] = "in-progress-demo-finish"
        checkpoint(state_path, result)

        # Stage 1: activate rotation, tolerating a permissionless early activation.
        supplier = latch.functions.suppliers(sid).call()
        expected_epoch = int(result.get("supplier_epoch", 1)) + 1
        already_active = (supplier[0] == new and supplier[1] == expected_epoch
                          and supplier[2] == "0x0000000000000000000000000000000000000000")
        if not already_active:
            if supplier[2] != new or not supplier[3]:
                raise ValueError("rotation is missing or already replaced")
            if now < supplier[3]:
                raise ValueError("cooling-off not elapsed; no time travel on testnet")
            sender.send(latch.functions.activateBeneficiary(sid), owner)
            supplier = latch.functions.suppliers(sid).call()
            if supplier[0] != new:
                raise ValueError("rotation readback failed")
        mark(result, "activate")

        # Stage 2: renew session.
        grant = latch.functions.sessions(operator.address).call()
        if not grant[4]:
            sender.send(latch.functions.setSession(operator.address, result["amount_raw"] * 2, now + 86400), owner)
            grant = latch.functions.sessions(operator.address).call()
            if grant[0] != result["amount_raw"] * 2 or grant[1] != 0 or not grant[4]:
                raise ValueError("renewed session readback failed")
        mark(result, "renew-session")

        # Stage 3: stale invoice must fail closed.
        rejected_call(latch.functions.payInvoice(Web3.to_bytes(hexstr=result["invoice_ids"]["stale"])), operator)
        if "stale-beneficiary-invoice" not in result["rejections"]:
            result["rejections"].append("stale-beneficiary-invoice")
        mark(result, "stale-rejection")

        # Stage 4: fresh invoice and payment.
        fresh = Web3.to_bytes(hexstr=result["invoice_ids"]["fresh"])
        if latch.functions.invoices(fresh).call()[0] == b"\x00" * 32:
            doc = Web3.keccak(text="post-rotation document")
            sender.send(latch.functions.approveInvoice(fresh, sid, result["amount_raw"], now + 86400, doc), owner)
            state = latch.functions.invoices(fresh).call()
            if state[0] != sid or state[1] != new or state[3] != result["amount_raw"] or state[5] != doc:
                raise ValueError("fresh invoice readback failed")
        mark(result, "fresh-invoice")
        if not latch.functions.invoices(fresh).call()[6]:
            if len(result["payments"]) < 2:
                result["payments"].append(paid(web3, sender, latch, token, fresh, operator))
        elif len(result["payments"]) < 2:
            recovered = find_payment(latch, fresh)
            if not recovered:
                raise ValueError("fresh invoice is paid but no InvoicePaid event was found")
            result["payments"].append(recovered)

        # Stage 5: leave no live operator authority behind.
        if latch.functions.sessions(operator.address).call()[4]:
            sender.send(latch.functions.revokeSession(operator.address), owner)
            if latch.functions.sessions(operator.address).call()[4]:
                raise ValueError("final session revoke readback failed")
        result["transactions"] = sorted(set(result.get("transactions", [])) | set(sender.receipts))
        result["status"] = "completed"
        mark(result, "completed")
    checkpoint(state_path, result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["preflight", "deploy", "demo-start", "demo-finish"])
    parser.add_argument("--rpc-url", default=RPC)
    parser.add_argument("--chain-id", type=int)
    parser.add_argument("--broadcast", action="store_true")
    parser.add_argument("--key-file", type=Path)
    parser.add_argument("--operator-key-file", type=Path)
    parser.add_argument("--address")
    parser.add_argument("--latch")
    parser.add_argument("--rotation-delay", type=int, default=3600)
    parser.add_argument("--max-gas-price-wei", type=int, default=5_000_000_000)
    parser.add_argument("--beneficiary")
    parser.add_argument("--new-beneficiary")
    parser.add_argument("--amount-raw", type=int, default=0)
    parser.add_argument("--state", type=Path, default=ROOT / "docs/E2E_TRANSCRIPT_TESTNET_DEMO.json")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    try:
        if args.command != "preflight":
            require_broadcast(args.broadcast, args.chain_id)
            if not args.key_file:
                raise ValueError("--key-file required; use a gitignored chmod-600 file")
            if args.command.startswith("demo") and (not args.operator_key_file or not args.latch):
                raise ValueError("demo requires --operator-key-file and --latch")
            if args.rotation_delay < 1 or args.rotation_delay >= 2**64:
                raise ValueError("rotation delay must be positive uint64")
        web3 = connect(args.rpc_url)
        info = preflight(web3, args.address)
        if args.command == "preflight":
            result = info
        else:
            owner = read_key(args.key_file)
            sender = Sender(web3, args.max_gas_price_wei)
            if args.command == "deploy":
                abi, bytecode = load_artifact()
                factory = web3.eth.contract(abi=abi, bytecode=bytecode)
                receipt = sender.send(factory.constructor(TOKEN, args.rotation_delay), owner)
                latch = web3.eth.contract(address=receipt.contractAddress, abi=abi)
                if not web3.eth.get_code(latch.address) or latch.functions.owner().call() != owner.address or latch.functions.token().call() != TOKEN or latch.functions.rotationDelay().call() != args.rotation_delay:
                    raise ValueError("deployment readback failed")
                result = {"mode": "live-testnet", "chain_id": CHAIN_ID, "latch": latch.address,
                          "owner": owner.address, "token": TOKEN, "rotation_delay": args.rotation_delay,
                          "transaction_hash": receipt.transactionHash.to_0x_hex(), "verified_readback": True}
            else:
                result = demo(args, web3, owner, sender)
        if args.output:
            write_json(args.output, result)
        print(json.dumps(result, indent=2))
        return 0
    except ValueError as exc:
        # Only our own ValueErrors contain user-facing text; do not dump RPC exceptions.
        if type(exc) is ValueError:
            print("ERROR " + str(exc), file=sys.stderr)
        else:
            print("ERROR invalid input or RPC response", file=sys.stderr)
        return 1
    except Exception as exc:
        print("ERROR " + type(exc).__name__ + ": operation failed; no secret-bearing exception dump", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
