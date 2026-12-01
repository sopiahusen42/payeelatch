// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {PayeeLatch} from "../src/PayeeLatch.sol";
import {TestToken} from "./PayeeLatch.t.sol";

/// @dev Stateful model. Every successful transfer must reconcile with this ledger.
contract LatchHandler is Test {
    PayeeLatch public latch;
    TestToken public coin;
    bytes32 public constant SUPPLIER = keccak256("invariant supplier");
    address public constant OPERATOR = address(0xA11CE);
    address public constant FIRST = address(0xB0B);
    address public constant SECOND = address(0xCAFE);
    address public constant TREASURY = address(0xF00D);
    uint256 public constant FUNDED = 1e24;
    uint256 public nextInvoice;
    uint256 public paidTotal;
    uint256 public withdrawnTotal;
    uint256 public modelSpent;
    uint64 public modelGeneration;
    uint64 public modelEpoch = 1;
    mapping(bytes32 => bool) public everPaid;

    constructor() {
        coin = new TestToken();
        latch = new PayeeLatch(address(coin), 1 hours);
        latch.registerSupplier(SUPPLIER, FIRST);
        coin.mint(address(latch), FUNDED);
        _grant(1e18);
    }

    function approve(uint96 amountSeed, uint32 lifetimeSeed) external {
        if (nextInvoice >= 128) return;
        uint256 amount = bound(uint256(amountSeed), 1, 1e18);
        uint64 expiry = uint64(block.timestamp + bound(uint256(lifetimeSeed), 1, 30 days));
        bytes32 id = bytes32(++nextInvoice);
        latch.approveInvoice(id, SUPPLIER, amount, expiry, keccak256(abi.encode(id, amount)));
    }

    function pay(uint256 invoiceSeed) external {
        if (nextInvoice == 0) return;
        bytes32 id = bytes32(bound(invoiceSeed, 1, nextInvoice));
        (
            bytes32 supplierId,
            address beneficiary,
            uint64 epoch,
            uint256 amount,
            uint64 expiry,,
            bool paid,
            bool cancelled
        ) = latch.invoices(id);
        (address current, uint64 currentEpoch,,) = latch.suppliers(supplierId);
        (uint256 cap, uint256 spent, uint64 sessionExpiry,, bool active) = latch.sessions(OPERATOR);
        bool expected = active && block.timestamp < sessionExpiry && !paid && !cancelled && block.timestamp < expiry
            && epoch == currentEpoch && beneficiary == current && amount <= cap - spent
            && coin.balanceOf(address(latch)) >= amount;
        vm.prank(OPERATOR);
        (bool success, bytes memory data) = address(latch).call(abi.encodeCall(PayeeLatch.payInvoice, (id)));
        assertEq(success, expected, "model payment eligibility");
        if (success) {
            assertFalse(everPaid[id], "duplicate settled");
            everPaid[id] = true;
            paidTotal += amount;
            modelSpent += amount;
        } else {
            assertGe(data.length, 4, "descriptive custom error");
        }
    }

    function cancel(uint256 invoiceSeed) external {
        if (nextInvoice == 0) return;
        bytes32 id = bytes32(bound(invoiceSeed, 1, nextInvoice));
        (,,,,,, bool paid, bool cancelled) = latch.invoices(id);
        if (!paid && !cancelled) latch.cancelInvoice(id);
    }

    function grant(uint96 capSeed) external {
        _grant(bound(uint256(capSeed), 1, 1e18));
    }

    function _grant(uint256 cap) internal {
        latch.setSession(OPERATOR, cap, uint64(block.timestamp + 7 days));
        modelSpent = 0;
        modelGeneration++;
    }

    function revoke() external {
        latch.revokeSession(OPERATOR);
        modelGeneration++;
    }

    function schedule() external {
        (address beneficiary,,,) = latch.suppliers(SUPPLIER);
        latch.scheduleBeneficiary(SUPPLIER, beneficiary == FIRST ? SECOND : FIRST);
    }

    function cancelRotation() external {
        (,, address pending,) = latch.suppliers(SUPPLIER);
        if (pending != address(0)) latch.cancelBeneficiary(SUPPLIER);
    }

    function activate() external {
        (,, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        if (pending != address(0) && block.timestamp >= after_) {
            vm.prank(OPERATOR);
            latch.activateBeneficiary(SUPPLIER);
            modelEpoch++;
        }
    }

    function advance(uint32 elapsedSeed) external {
        vm.warp(block.timestamp + bound(uint256(elapsedSeed), 1, 2 days));
    }

    function withdraw(uint96 amountSeed) external {
        uint256 balance = coin.balanceOf(address(latch));
        if (balance == 0) return;
        uint256 amount = bound(uint256(amountSeed), 1, balance);
        latch.withdraw(TREASURY, amount);
        withdrawnTotal += amount;
    }
}

contract PayeeLatchInvariantTest is StdInvariant, Test {
    LatchHandler internal handler;
    PayeeLatch internal latch;
    TestToken internal coin;

    function setUp() public {
        vm.warp(1_800_000_000);
        handler = new LatchHandler();
        latch = handler.latch();
        coin = handler.coin();
        bytes4[] memory selectors = new bytes4[](10);
        selectors[0] = LatchHandler.approve.selector;
        selectors[1] = LatchHandler.pay.selector;
        selectors[2] = LatchHandler.cancel.selector;
        selectors[3] = LatchHandler.grant.selector;
        selectors[4] = LatchHandler.revoke.selector;
        selectors[5] = LatchHandler.schedule.selector;
        selectors[6] = LatchHandler.cancelRotation.selector;
        selectors[7] = LatchHandler.activate.selector;
        selectors[8] = LatchHandler.advance.selector;
        selectors[9] = LatchHandler.withdraw.selector;
        targetSelector(FuzzSelector({addr: address(handler), selectors: selectors}));
        targetContract(address(handler));
    }

    function invariantTokenConservationAndExactBeneficiaryReceipts() public view {
        uint256 recipients = coin.balanceOf(handler.FIRST()) + coin.balanceOf(handler.SECOND());
        assertEq(recipients, handler.paidTotal());
        assertEq(coin.balanceOf(handler.TREASURY()), handler.withdrawnTotal());
        assertEq(coin.balanceOf(address(latch)) + recipients + handler.withdrawnTotal(), handler.FUNDED());
    }

    function invariantSessionSpentAndGenerationMatchModel() public view {
        (uint256 cap, uint256 spent,, uint64 generation,) = latch.sessions(handler.OPERATOR());
        assertEq(spent, handler.modelSpent());
        assertLe(spent, cap);
        assertEq(generation, handler.modelGeneration());
    }

    function invariantInvoiceLedgerNeverBothPaidAndCancelled() public view {
        uint256 sum;
        for (uint256 i = 1; i <= handler.nextInvoice(); ++i) {
            bytes32 id = bytes32(i);
            (,,, uint256 amount,,, bool paid, bool cancelled) = latch.invoices(id);
            assertFalse(paid && cancelled);
            assertEq(paid, handler.everPaid(id));
            if (paid) sum += amount;
        }
        assertEq(sum, handler.paidTotal());
    }

    function invariantSupplierEpochMatchesActivations() public view {
        (address beneficiary, uint64 epoch, address pending, uint64 after_) = latch.suppliers(handler.SUPPLIER());
        assertEq(epoch, handler.modelEpoch());
        assertTrue(beneficiary == handler.FIRST() || beneficiary == handler.SECOND());
        if (pending == address(0)) assertEq(after_, 0);
        else assertTrue(pending != beneficiary);
    }
}
