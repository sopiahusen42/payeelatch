#!/usr/bin/env python3
"""Real ephemeral-chain E2E. No external RPC or persistent private keys."""
from __future__ import annotations

import argparse
import json
import signal
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from eth_account import Account
from web3 import Web3
from web3.exceptions import ContractLogicError, Web3RPCError
from web3.logs import DISCARD

ROOT = Path(__file__).resolve().parents[1]
ARTIFACT = ROOT / "contracts/out/PayeeLatch.sol/PayeeLatch.json"
FIXTURE = ROOT / "script/fixtures"
CHAIN_ID = 44005


def artifact(path):
    data = json.loads(path.read_text())
    code = data["bytecode"]
    if isinstance(code, dict):
        code = code["object"]
    if not code.startswith("0x"):
        code = "0x" + code
    return data["abi"], code


class Driver:
    def __init__(self, web3, report):
        self.w3 = web3
        self.report = report
        # Keys exist only in this Python process; Anvil never receives a production key.
        self.owner, self.operator, self.old, self.new, self.outsider = [Account.create() for _ in range(5)]
        for account in (self.owner, self.operator, self.outsider):
            self.rpc("anvil_setBalance", [account.address, hex(100 * 10**18)])
        self.payments = []
        self.checked_ids = []
        self.sid = Web3.keccak(text="supplier-fixture-no-pii")

    def rpc(self, method, params):
        result = self.w3.provider.make_request(method, params)
        if "error" in result:
            raise RuntimeError(f"local RPC {method} failed")
        return result.get("result")

    def log(self, message):
        self.report["steps"].append(message)
        print(message, flush=True)

    def send(self, function=None, account=None, tx=None, success=True):
        account = account or self.owner
        params = {"from": account.address, "nonce": self.w3.eth.get_transaction_count(account.address),
                  "chainId": CHAIN_ID, "gas": 5_000_000, "gasPrice": self.w3.eth.gas_price}
        if tx:
            params.update(tx)
        if function is not None:
            params = function.build_transaction(params)
        signed = account.sign_transaction(params)
        receipt = self.w3.eth.wait_for_transaction_receipt(
            self.w3.eth.send_raw_transaction(signed.raw_transaction), timeout=30)
        assert receipt.status == int(success), f"unexpected receipt status {receipt.status}"
        return receipt

    def deploy(self, path, args=()):
        abi, bytecode = artifact(path)
        factory = self.w3.eth.contract(abi=abi, bytecode=bytecode)
        receipt = self.send(factory.constructor(*args))
        assert receipt.contractAddress and self.w3.eth.get_code(receipt.contractAddress)
        self.report.setdefault("deployments", []).append({
            "artifact": str(path.relative_to(ROOT)), "address": receipt.contractAddress,
            "transaction_hash": receipt.transactionHash.to_0x_hex(), "block": receipt.blockNumber,
            "runtime_code_hash": Web3.keccak(self.w3.eth.get_code(receipt.contractAddress)).to_0x_hex(),
        })
        return self.w3.eth.contract(address=receipt.contractAddress, abi=abi)

    def now(self):
        return self.w3.eth.get_block("latest").timestamp

    def approve(self, label, amount, expiry=None):
        invoice = Web3.keccak(text=label)
        doc = Web3.keccak(text="fixture-document:" + label)
        self.send(self.latch.functions.approveInvoice(invoice, self.sid, amount, expiry or self.now() + 86400, doc))
        self.checked_ids.append(invoice)
        state = self.latch.functions.invoices(invoice).call()
        assert state[0] == self.sid and state[3] == amount and state[5] == doc
        assert not state[6] and not state[7]
        return invoice

    def snapshot(self):
        # SPEC tuple maps: invoices paid=6/cancelled=7; session cap=0/spent=1/generation=3/active=4.
        return {
            "balances": [self.token.functions.balanceOf(a).call() for a in
                         [self.latch.address, self.old.address, self.new.address, self.owner.address]],
            "invoices": [self.latch.functions.invoices(i).call() for i in self.checked_ids],
            "session": self.latch.functions.sessions(self.operator.address).call(),
            "supplier": self.latch.functions.suppliers(self.sid).call(),
        }

    def reject(self, label, function=None, account=None, tx=None):
        account = account or self.operator
        before = self.snapshot()
        payload = {"from": account.address, "to": self.latch.address}
        if function is not None:
            payload["data"] = function._encode_transaction_data()
        if tx:
            payload.update(tx)
        selector, error_name = "0x", "empty revert"
        try:
            self.w3.eth.call(payload)
        except (ContractLogicError, Web3RPCError) as exc:
            data = getattr(exc, "data", None)
            if isinstance(data, str) and data.startswith("0x"):
                selector = data[:10]
                error_name = self.error_names.get(selector, "unknown selector")
        else:
            raise AssertionError(f"{label}: eth_call unexpectedly succeeded")
        if function is not None:
            assert selector in self.error_names, f"{label}: expected declared custom error, got {selector}"
            expected_errors = {
                "duplicate captured invoice": "InvoiceAlreadyPaid", "remaining session cap": "CapExceeded",
                "revoked session": "InactiveSession", "rotation before cooling-off": "RotationNotReady",
                "stale pre-rotation invoice": "StaleBeneficiary", "cancelled invoice": "InvoiceIsCancelled",
                "expired invoice": "InvoiceExpired", "expired operator session": "SessionExpired",
                "unauthorized owner control": "Unauthorized", "unknown invoice": "UnknownInvoice",
                "zero supplier id": "InvalidSupplierId", "zero invoice amount": "InvalidAmount",
            }
            assert error_name == expected_errors[label], f"{label}: wrong revert {error_name}"
        receipt = self.send(account=account, tx=payload, success=False)
        assert not receipt.logs, f"{label}: reverted tx emitted logs"
        assert self.snapshot() == before, f"{label}: rejected tx changed ledger/token state"
        self.report["rejections"] += 1
        self.log(f"REJECT {label}: {error_name} {selector}; mined status=0; state unchanged; tx={receipt.transactionHash.to_0x_hex()}")

    def pay(self, invoice, beneficiary):
        before = self.snapshot()
        state = self.latch.functions.invoices(invoice).call()
        session = self.latch.functions.sessions(self.operator.address).call()
        recipient_before = self.token.functions.balanceOf(beneficiary).call()
        receipt = self.send(self.latch.functions.payInvoice(invoice), self.operator)
        events = self.latch.events.InvoicePaid().process_receipt(receipt, errors=DISCARD)
        assert len(events) == 1
        event = dict(events[0]["args"])
        expected = {"invoiceId": invoice, "supplierId": self.sid, "operator": self.operator.address,
                    "beneficiary": beneficiary, "amount": state[3], "documentHash": state[5], "generation": session[3]}
        assert event == expected, f"receipt mismatch: {event} != {expected}"
        after = self.snapshot()
        assert before["balances"][0] - after["balances"][0] == state[3]
        assert self.token.functions.balanceOf(beneficiary).call() - recipient_before == state[3]
        assert self.latch.functions.invoices(invoice).call()[6] is True
        assert after["session"][1] - before["session"][1] == state[3]
        self.payments.append({"invoice_id": Web3.to_hex(invoice), "beneficiary": beneficiary,
                              "amount": state[3], "generation": session[3],
                              "transaction_hash": receipt.transactionHash.to_0x_hex()})
        self.report["payments"] = len(self.payments)
        self.report["payment_receipts"] = self.payments
        self.log(f"PAY amount={state[3]} generation={session[3]} beneficiary={beneficiary}; event=ledger=token deltas; tx={receipt.transactionHash.to_0x_hex()}")

    def run(self):
        try:
            data = json.loads(ARTIFACT.read_text())
            self.report["contract_artifact_keccak256"] = Web3.keccak(ARTIFACT.read_bytes()).to_0x_hex()
            self.report["compiler"] = data.get("metadata", {}).get("compiler", {}) if isinstance(data.get("metadata"), dict) else "see artifact"
        except (ValueError, TypeError):
            raise ValueError("invalid contract artifact") from None
        self.token = self.deploy(FIXTURE / "out/HarnessToken.sol/HarnessToken.json")
        delay = 3600
        self.latch = self.deploy(ARTIFACT, (self.token.address, delay))
        self.report.update({"token": self.token.address, "payee_latch": self.latch.address,
                            "owner": self.owner.address, "operator": self.operator.address})
        self.error_names = {}
        for entry in self.latch.abi:
            if entry["type"] == "error":
                signature = entry["name"] + "(" + ",".join(i["type"] for i in entry["inputs"]) + ")"
                self.error_names[Web3.keccak(text=signature)[:4].to_0x_hex()] = entry["name"]
        self.log(f"LOCAL ONLY chain={self.w3.eth.chain_id} token={self.token.address} latch={self.latch.address}")
        assert self.w3.eth.chain_id == CHAIN_ID
        assert self.latch.functions.owner().call() == self.owner.address
        assert self.latch.functions.token().call() == self.token.address
        assert self.latch.functions.rotationDelay().call() == delay
        self.send(self.token.functions.mint(self.latch.address, 1000_000000))
        self.send(self.latch.functions.registerSupplier(self.sid, self.old.address))
        assert self.latch.functions.suppliers(self.sid).call()[:2] == [self.old.address, 1]
        first = self.approve("first", 30_000000)
        over = self.approve("cap", 80_000000)
        revoked = self.approve("revoked", 5_000000)
        stale = self.approve("stale", 10_000000)
        self.send(self.latch.functions.setSession(self.operator.address, 100_000000, self.now() + 86400))
        self.pay(first, self.old.address)
        self.reject("duplicate captured invoice", self.latch.functions.payInvoice(first))
        self.reject("remaining session cap", self.latch.functions.payInvoice(over))
        generation = self.latch.functions.sessions(self.operator.address).call()[3]
        self.send(self.latch.functions.revokeSession(self.operator.address))
        session = self.latch.functions.sessions(self.operator.address).call()
        assert not session[4] and session[3] == generation + 1
        self.reject("revoked session", self.latch.functions.payInvoice(revoked))
        self.send(self.latch.functions.setSession(self.operator.address, 100_000000, self.now() + 86400))
        assert self.latch.functions.sessions(self.operator.address).call()[1] == 0
        self.send(self.latch.functions.scheduleBeneficiary(self.sid, self.new.address))
        self.reject("rotation before cooling-off", self.latch.functions.activateBeneficiary(self.sid), self.outsider)
        self.rpc("evm_increaseTime", [delay + 1])
        self.rpc("evm_mine", [])
        self.send(self.latch.functions.activateBeneficiary(self.sid), self.outsider)
        supplier = self.latch.functions.suppliers(self.sid).call()
        assert supplier == [self.new.address, 2, "0x0000000000000000000000000000000000000000", 0]
        self.reject("stale pre-rotation invoice", self.latch.functions.payInvoice(stale))
        fresh = self.approve("fresh-post-rotation", 12_000000)
        old_balance = self.token.functions.balanceOf(self.old.address).call()
        self.pay(fresh, self.new.address)
        assert self.token.functions.balanceOf(self.old.address).call() == old_balance
        cancelled = self.approve("cancelled", 1_000000)
        self.send(self.latch.functions.cancelInvoice(cancelled))
        self.reject("cancelled invoice", self.latch.functions.payInvoice(cancelled))
        expired = self.approve("expired", 1_000000, self.now() + 5)
        self.rpc("evm_increaseTime", [6]); self.rpc("evm_mine", [])
        self.reject("expired invoice", self.latch.functions.payInvoice(expired))
        self.reject("unauthorized owner control", self.latch.functions.registerSupplier(Web3.keccak(text="unauthorized"), self.new.address))
        self.reject("unknown invoice", self.latch.functions.payInvoice(Web3.keccak(text="missing")))
        self.reject("zero supplier id", self.latch.functions.registerSupplier(bytes(32), self.old.address), self.owner)
        self.reject("zero invoice amount", self.latch.functions.approveInvoice(Web3.keccak(text="bad"), self.sid, 0, self.now()+100, Web3.keccak(text="doc")), self.owner)
        self.reject("unknown selector", tx={"data": "0xdeadbeef"})
        self.reject("truncated payInvoice ABI", tx={"data": Web3.keccak(text="payInvoice(bytes32)")[:4].to_0x_hex()})
        self.reject("nonpayable native value", tx={"data": self.latch.functions.payInvoice(fresh)._encode_transaction_data(), "value": 1})
        expiry = self.now() + 5
        self.send(self.latch.functions.setSession(self.operator.address, 100_000000, expiry))
        pending = self.approve("session-expiry", 1_000000)
        self.rpc("evm_increaseTime", [6]); self.rpc("evm_mine", [])
        self.reject("expired operator session", self.latch.functions.payInvoice(pending))
        events = self.latch.events.InvoicePaid().get_logs(from_block=0, to_block="latest")
        event_sum = sum(e["args"]["amount"] for e in events)
        paid_sum = sum(self.latch.functions.invoices(i).call()[3] for i in self.checked_ids
                       if self.latch.functions.invoices(i).call()[6])
        wallet_debit = 1000_000000 - self.token.functions.balanceOf(self.latch.address).call()
        beneficiary_credit = sum(self.token.functions.balanceOf(a.address).call() for a in [self.old, self.new])
        assert len(events) == len(self.payments) == 2
        assert event_sum == paid_sum == wallet_debit == beneficiary_credit == 42_000000
        self.report.update({"payments": len(self.payments), "payment_receipts": self.payments,
                            "three_way_audit": True, "reconciled_amount": event_sum})
        self.log(f"AUDIT InvoicePaid={event_sum} invoice ledger={paid_sum} wallet debit={wallet_debit} beneficiary credit={beneficiary_credit}")
        self.report["scenario_status"] = "passed"
        self.report["stage"] = "no-return-token-compatibility"
        self.log("CHECK no-return ERC20 compatibility on separate fixture deployment")
        no_return = self.deploy(FIXTURE / "out/HarnessNoReturnToken.sol/HarnessNoReturnToken.json")
        compatible = self.deploy(ARTIFACT, (no_return.address, delay))
        sid = Web3.keccak(text="no-return-supplier")
        iid = Web3.keccak(text="no-return-invoice")
        doc = Web3.keccak(text="no-return-doc")
        self.send(no_return.functions.mint(compatible.address, 7_000000))
        self.send(compatible.functions.registerSupplier(sid, self.new.address))
        self.send(compatible.functions.approveInvoice(iid, sid, 7_000000, self.now()+1000, doc))
        self.send(compatible.functions.setSession(self.operator.address, 7_000000, self.now()+1000))
        # Exercise the same gas-estimate/sign/receipt/readback path as opt-in testnet
        # commands, but only against this process-owned local Anvil and random key.
        sys.path.insert(0, str(ROOT / "script"))
        from aevum import Sender
        local_sender = Sender(self.w3, 10_000_000_000)
        receipt = local_sender.send(compatible.functions.payInvoice(iid), self.operator)
        self.report["testnet_sender_exercised_locally"] = True
        event = compatible.events.InvoicePaid().process_receipt(receipt, errors=DISCARD)
        assert len(event) == 1 and event[0]["args"]["amount"] == 7_000000
        assert no_return.functions.balanceOf(compatible.address).call() == 0
        assert no_return.functions.balanceOf(self.new.address).call() == 7_000000
        assert compatible.functions.invoices(iid).call()[6]
        assert compatible.functions.sessions(self.operator.address).call()[1] == 7_000000
        self.report["no_return_token_verified"] = True
        self.report["no_return_payment_tx"] = receipt.transactionHash.to_0x_hex()
        self.log("NO-RETURN ERC20: event=invoice ledger=session spent=token balance delta 7000000")
        self.exercise_network_demo()
        self.exercise_demo_resilience()

    def exercise_network_demo(self):
        """Run both actual opt-in demo phases on our own Anvil, never testnet."""
        import aevum
        self.report["stage"] = "network-script-local-exercise"
        assert self.w3.provider.endpoint_uri.startswith("http://127.0.0.1:")
        token_address = aevum.TOKEN
        original_read_key = aevum.read_key
        try:
            aevum.TOKEN = self.token.address  # test-only dependency injection, restored below
            aevum.read_key = lambda path: self.operator  # keep E2E keys in process only
            self.send(self.token.functions.mint(self.owner.address, 2_000000))
            abi, bytecode = artifact(ARTIFACT)
            sender = aevum.Sender(self.w3, 10_000_000_000)
            receipt = sender.send(self.w3.eth.contract(abi=abi, bytecode=bytecode).constructor(self.token.address, 30), self.owner)
            latch = receipt.contractAddress
            assert self.w3.eth.get_code(latch)
            with tempfile.TemporaryDirectory(dir=FIXTURE / "cache") as directory:
                operator_path = Path(directory) / "unused-in-process-operator.key"
                args = argparse.Namespace(operator_key_file=operator_path, latch=latch,
                    command="demo-start", amount_raw=1_000000, beneficiary=self.old.address,
                    new_beneficiary=self.new.address, state=Path(directory) / "demo-state.json")
                started = aevum.demo(args, self.w3, self.owner, sender)
                assert started["status"] == "rotation-pending-not-complete"
                assert json.loads(args.state.read_text()) == started
                args.command = "demo-finish"
                before = self.w3.eth.block_number
                try:
                    aevum.demo(args, self.w3, self.owner, sender)
                except ValueError as exc:
                    assert "cooling-off" in str(exc)
                else:
                    raise AssertionError("live demo helper accepted premature rotation")
                assert self.w3.eth.block_number == before
                self.rpc("evm_increaseTime", [31]); self.rpc("evm_mine", [])
                completed = aevum.demo(args, self.w3, self.owner, aevum.Sender(self.w3, 10_000_000_000))
                assert completed["status"] == "completed" and len(completed["payments"]) == 2
                assert json.loads(args.state.read_text()) == completed
                self.report["network_script_local_demo_verified"] = True
                self.report["network_script_local_demo"] = {**completed, "mode": "local-anvil-only"}
                self.log("OPT-IN NETWORK HELPERS: local deploy + demo-start + early-finish rejection + demo-finish passed; no external broadcasts")
        finally:
            aevum.TOKEN = token_address
            aevum.read_key = original_read_key

    def exercise_demo_resilience(self):
        """Prove the demo helpers survive a third-party activation and a mid-run crash."""
        import aevum
        self.report["stage"] = "demo-resilience-local"
        sender = aevum.Sender(self.w3, 10_000_000_000)
        abi, bytecode = artifact(ARTIFACT)
        token_address, original_read_key = aevum.TOKEN, aevum.read_key
        aevum.TOKEN = self.token.address  # test-only dependency injection, restored below
        aevum.read_key = lambda path: self.operator  # keep E2E keys in process only
        try:
            self._resilience_drills(aevum, sender, abi, bytecode)
        finally:
            aevum.TOKEN = token_address
            aevum.read_key = original_read_key

    def _resilience_drills(self, aevum, sender, abi, bytecode):
        def fresh_latch():
            self.send(self.token.functions.mint(self.owner.address, 2_000000))
            receipt = sender.send(
                self.w3.eth.contract(abi=abi, bytecode=bytecode).constructor(self.token.address, 30), self.owner)
            assert self.w3.eth.get_code(receipt.contractAddress)
            return receipt.contractAddress, Path(tempfile.mkdtemp(dir=FIXTURE / "cache"))

        # Drill 1: an outsider activates the pending rotation before demo-finish runs.
        latch_addr, directory = fresh_latch()
        args = argparse.Namespace(operator_key_file=directory / "k", latch=latch_addr, command="demo-start",
            amount_raw=1_000000, beneficiary=self.old.address, new_beneficiary=self.new.address,
            state=directory / "state.json")
        started = aevum.demo(args, self.w3, self.owner, sender)
        assert started["status"] == "rotation-pending-not-complete"
        self.rpc("evm_increaseTime", [31]); self.rpc("evm_mine", [])
        sid = Web3.to_bytes(hexstr=started["supplier_id"])
        latch = self.w3.eth.contract(address=latch_addr, abi=abi)
        self.send(latch.functions.activateBeneficiary(sid), account=self.outsider)
        assert latch.functions.suppliers(sid).call()[0] == Web3.to_checksum_address(self.new.address)
        assert not latch.functions.suppliers(sid).call()[2].strip("0x")
        args.command = "demo-finish"
        finished = aevum.demo(args, self.w3, self.owner, aevum.Sender(self.w3, 10_000_000_000))
        assert finished["status"] == "completed" and len(finished["payments"]) == 2
        self.report["outsider_activation_tolerated"] = True
        self.log("RESILIENCE: permissionless third-party activation did not block demo-finish")

        # Drill 2: crash after payment, before the state file recorded it.
        latch_addr2, directory2 = fresh_latch()
        args2 = argparse.Namespace(operator_key_file=directory2 / "k", latch=latch_addr2, command="demo-start",
            amount_raw=1_000000, beneficiary=self.old.address, new_beneficiary=self.new.address,
            state=directory2 / "state.json")
        first = aevum.demo(args2, self.w3, self.owner, sender)
        assert first["status"] == "rotation-pending-not-complete" and len(first["payments"]) == 1
        latch2 = self.w3.eth.contract(address=latch_addr2, abi=abi)
        paid_invoice = Web3.to_bytes(hexstr=first["invoice_ids"]["good"])
        sid2 = Web3.to_bytes(hexstr=first["supplier_id"])
        beneficiary_balance = self.token.functions.balanceOf(self.old.address).call()
        epoch_before = latch2.functions.suppliers(sid2).call()[1]
        crashed = dict(first, status="in-progress-demo-start", payments=[],
                      stages=["fund", "register", "approve", "session"])
        args2.state.write_text(json.dumps(crashed, indent=2) + "\n")
        resumed = aevum.demo(args2, self.w3, self.owner, aevum.Sender(self.w3, 10_000_000_000))
        assert resumed["status"] == "rotation-pending-not-complete"
        assert len(resumed["payments"]) == 1 and resumed["payments"][0]["recovered_from_event"]
        assert Web3.to_checksum_address(resumed["payments"][0]["beneficiary"]) == self.old.address
        assert self.token.functions.balanceOf(self.old.address).call() == beneficiary_balance, "resume double-paid"
        assert latch2.functions.suppliers(sid2).call()[1] == epoch_before
        assert latch2.functions.invoices(paid_invoice).call()[6]
        self.report["crash_recovery_verified"] = True
        self.log("RESILIENCE: crashed demo-start resumed without duplicate payment or re-registration")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--summary", type=Path, default=ROOT / "docs/E2E_TRANSCRIPT.json")
    parser.add_argument("--transcript", type=Path, default=ROOT / "docs/E2E_TRANSCRIPT.txt")
    args = parser.parse_args()
    report = {"mode": "local-anvil-only", "chain_id": CHAIN_ID, "status": "failed", "steps": [],
              "payments": 0, "rejections": 0, "three_way_audit": False, "anvil_stopped": True}
    process = None
    exit_code = 1
    def interrupted(signum, frame):
        raise KeyboardInterrupt("interrupted")
    signal.signal(signal.SIGTERM, interrupted)
    try:
        if not ARTIFACT.is_file():
            raise FileNotFoundError("build contracts first: forge build --root contracts")
        build = subprocess.run(["forge", "build", "--root", str(FIXTURE), "--no-lint"],
                               capture_output=True, text=True, timeout=120)
        if build.returncode:
            raise RuntimeError("fixture build failed: " + build.stderr + build.stdout)
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        # No stdout/stderr from Anvil: startup output can contain generated test secrets.
        process = subprocess.Popen(["anvil", "--host", "127.0.0.1", "--port", str(port),
                                    "--chain-id", str(CHAIN_ID), "--accounts", "0", "--mnemonic-random", "--quiet"],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        report["anvil_stopped"] = False
        web3 = Web3(Web3.HTTPProvider(f"http://127.0.0.1:{port}", request_kwargs={"timeout": 5}))
        for _ in range(100):
            if process.poll() is not None:
                raise RuntimeError("own Anvil exited during startup")
            if web3.is_connected():
                break
            time.sleep(0.05)
        else:
            raise RuntimeError("Anvil startup timed out")
        Driver(web3, report).run()
        report["stage"] = "complete"
        report["status"] = "passed"
        exit_code = 0
    except (Exception, KeyboardInterrupt) as exc:
        report["error"] = f"{type(exc).__name__}: {exc}"
        print("FAIL " + report["error"], flush=True)
    finally:
        if process is not None:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill(); process.wait(timeout=5)
            report["anvil_stopped"] = process.poll() is not None
        args.summary.parent.mkdir(parents=True, exist_ok=True)
        args.summary.write_text(json.dumps(report, indent=2) + "\n")
        # Public proof alias belongs to the default full run, not interruption probes.
        if args.summary.resolve() == (ROOT / "docs/E2E_TRANSCRIPT.json").resolve():
            (ROOT / "docs/local-e2e.json").write_text(json.dumps(report, indent=2) + "\n")
        summary_line = "E2E SUMMARY " + json.dumps(report, sort_keys=True)
        print(summary_line, flush=True)
        args.transcript.parent.mkdir(parents=True, exist_ok=True)
        args.transcript.write_text("\n".join(report["steps"] + (["FAIL " + report["error"]] if "error" in report else []) + [summary_line]) + "\n")
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
