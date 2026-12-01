"""Safety regression tests; use unittest so no extra test dependency is needed."""
import importlib.util
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "script"))


class SafetyTests(unittest.TestCase):
    def load_network(self):
        target = ROOT / "script" / "aevum.py"
        self.assertTrue(target.is_file(), "safe network command must exist")
        spec = importlib.util.spec_from_file_location("aevum", target)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_writes_require_explicit_broadcast_and_chain_pin(self):
        module = self.load_network()
        for broadcast, chain in [(False, 44005), (True, 1), (True, None)]:
            with self.subTest(broadcast=broadcast, chain=chain):
                with self.assertRaises(ValueError):
                    module.require_broadcast(broadcast, chain)
        self.assertIsNone(module.require_broadcast(True, 44005))


    def test_private_keys_must_be_gitignored_and_private(self):
        import tempfile
        module = self.load_network()
        with tempfile.TemporaryDirectory(dir=ROOT / "script") as directory:
            path = Path(directory) / "not-ignored.key"
            path.write_text("0x" + "11" * 32)
            path.chmod(0o600)
            with self.assertRaises(ValueError):
                module.read_key(path)
            path.chmod(0o644)
            with self.assertRaises(ValueError):
                module.read_key(path)

    def test_accepts_only_private_gitignored_random_key(self):
        import tempfile
        from eth_account import Account
        module = self.load_network()
        ignored = ROOT / "script/fixtures/cache"
        ignored.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ignored) as directory:
            path = Path(directory) / "ephemeral.key"
            account = Account.create()
            path.write_text(account.key.to_0x_hex())
            path.chmod(0o644)
            with self.assertRaises(ValueError):
                module.read_key(path)
            path.chmod(0o600)
            self.assertEqual(module.read_key(path).address, account.address)
            link = Path(directory) / "symlink.key"
            link.symlink_to(path)
            with self.assertRaises(ValueError):
                module.read_key(link)

    def test_write_cli_rejects_without_broadcast_before_key_read(self):
        import subprocess
        result = subprocess.run([sys.executable, str(ROOT / "script/aevum.py"),
                                 "deploy", "--chain-id", "44005", "--key-file", "/missing"],
                                cwd=ROOT, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("--broadcast", result.stdout + result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def test_sigterm_stops_own_anvil(self):
        import json
        import signal
        import subprocess
        if not (ROOT / "contracts/out/PayeeLatch.sol/PayeeLatch.json").is_file():
            self.skipTest("contract artifact not built yet")
        target = ROOT / "docs/E2E_TRANSCRIPT_INTERRUPT.json"
        process = subprocess.Popen([sys.executable, str(ROOT / "agent/e2e.py"),
                                    "--summary", str(target), "--transcript",
                                    str(ROOT / "docs/E2E_TRANSCRIPT_INTERRUPT.txt")],
                                   cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        try:
            for line in process.stdout:
                if line.startswith("LOCAL ONLY"):
                    process.send_signal(signal.SIGTERM)
                    break
            stdout, stderr = process.communicate(timeout=20)
            self.assertNotEqual(process.returncode, 0, stdout + stderr)
            report = json.loads(target.read_text())
            self.assertTrue(report["anvil_stopped"])
            self.assertIn("KeyboardInterrupt", report["error"])
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()

    def test_local_chain_proof(self):
        import json
        import subprocess
        driver = ROOT / "agent" / "e2e.py"
        self.assertTrue(driver.is_file(), "real local-chain driver must exist")
        if not (ROOT / "contracts/out/PayeeLatch.sol/PayeeLatch.json").is_file():
            self.skipTest("contract artifact not built yet")
        result = subprocess.run([sys.executable, str(driver)], cwd=ROOT,
                                text=True, capture_output=True, timeout=180)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        summary = json.loads((ROOT / "docs/E2E_TRANSCRIPT.json").read_text())
        self.assertEqual(summary["status"], "passed")
        self.assertTrue(summary["anvil_stopped"])
        self.assertEqual(summary["chain_id"], 44005)
        self.assertGreaterEqual(summary["rejections"], 10)
        self.assertEqual(summary["payments"], 2)
        self.assertTrue(summary["three_way_audit"])
        self.assertTrue(summary["no_return_token_verified"])
        self.assertTrue(summary["network_script_local_demo_verified"])
        self.assertEqual(json.loads((ROOT / "docs/local-e2e.json").read_text()), summary)


if __name__ == "__main__":
    unittest.main()
