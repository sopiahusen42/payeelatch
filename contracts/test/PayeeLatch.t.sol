// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {PayeeLatch} from "../src/PayeeLatch.sol";

interface ILatch {
    function owner() external view returns (address);
    function token() external view returns (address);
    function rotationDelay() external view returns (uint64);
    function suppliers(bytes32) external view returns (address, uint64, address, uint64);
    function invoices(bytes32) external view returns (bytes32, address, uint64, uint256, uint64, bytes32, bool, bool);
    function sessions(address) external view returns (uint256, uint256, uint64, uint64, bool);
    function registerSupplier(bytes32, address) external;
    function scheduleBeneficiary(bytes32, address) external;
    function cancelBeneficiary(bytes32) external;
    function activateBeneficiary(bytes32) external;
    function approveInvoice(bytes32, bytes32, uint256, uint64, bytes32) external;
    function cancelInvoice(bytes32) external;
    function setSession(address, uint256, uint64) external;
    function revokeSession(address) external;
    function payInvoice(bytes32) external;
    function withdraw(address, uint256) external;
}

contract TestToken {
    mapping(address => uint256) public balanceOf;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "balance");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

/// @dev Fault-injection ERC20. Configuration changes are test-only.
contract AdversarialToken {
    mapping(address => uint256) internal balances;
    uint256 public balanceMode;

    function setBalanceMode(uint256 mode_) external {
        balanceMode = mode_;
    }

    function balanceOf(address account) external view returns (uint256) {
        if (balanceMode == 1) revert("bad balance");
        if (balanceMode == 2) {
            assembly { return(0, 0) }
        }
        if (balanceMode == 3) {
            assembly {
                mstore(0, 1)
                return(31, 1)
            }
        }
        if (balanceMode == 4) {
            assembly {
                mstore(0, 1)
                mstore(32, 1)
                return(0, 64)
            }
        }
        return balances[account];
    }
    uint256 public mode;
    address public callbackTarget;
    bytes public callbackData;
    bool internal callingBack;
    bool public callbackSucceeded;
    bytes4 public callbackError;

    function setCallback(address target, bytes calldata data) external {
        callbackTarget = target;
        callbackData = data;
    }

    function mint(address to, uint256 amount) external {
        balances[to] += amount;
    }

    function setMode(uint256 mode_) external {
        mode = mode_;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        if (mode == 1) return false;
        if (mode == 2) revert("malicious transfer revert");
        if (callbackTarget != address(0) && !callingBack) {
            callingBack = true;
            (bool success, bytes memory data) = callbackTarget.call(callbackData);
            callbackSucceeded = success;
            if (data.length >= 4) callbackError = bytes4(data);
            callingBack = false;
        }
        require(balances[msg.sender] >= amount, "balance");
        if (mode == 8) return true;
        if (mode == 10) {
            balances[msg.sender] += 1;
            balances[to] += amount;
            return true;
        }
        if (mode == 11) {
            balances[msg.sender] -= amount;
            balances[to] -= 1;
            return true;
        }
        balances[msg.sender] -= amount + (mode == 7 ? 1 : 0);
        balances[to] += amount - (mode == 6 ? 1 : 0) + (mode == 9 ? 1 : 0);
        if (mode == 3) {
            assembly { return(0, 0) }
        }
        if (mode == 4) {
            assembly {
                mstore(0, 1)
                return(31, 1)
            }
        }
        if (mode == 5) {
            assembly {
                mstore(0, 2)
                return(0, 32)
            }
        }
        if (mode == 12) {
            assembly {
                mstore(0, 1)
                mstore(32, 1)
                return(0, 64)
            }
        }
        if (mode == 13) balanceMode = 1;
        return true;
    }
}

contract OwnerCallbackToken is AdversarialToken {
    function deployOwnedLatch(uint64 delay) external returns (address) {
        return address(new PayeeLatch(address(this), delay));
    }

    function execute(address target, bytes calldata data) external {
        (bool success, bytes memory result) = target.call(data);
        if (!success) {
            assembly ("memory-safe") { revert(add(result, 32), mload(result)) }
        }
    }
}

contract PayeeLatchTest is Test {
    ILatch internal latch;
    TestToken internal coin;
    address internal constant OPERATOR = address(0xA11CE);
    address internal constant BENEFICIARY = address(0xB0B);
    address internal constant REPLACEMENT = address(0xCAFE);
    bytes32 internal constant SUPPLIER = keccak256("supplier");
    bytes32 internal constant INVOICE = keccak256("invoice");
    bytes32 internal constant DOCUMENT = keccak256("document");
    uint64 internal constant DELAY = 2 days;
    uint256 internal constant START = 1_800_000_000;

    function setUp() public {
        vm.warp(START);
        coin = new TestToken();
    }

    function _deploy(address tokenAddress, uint64 delay) internal returns (ILatch) {
        return ILatch(address(new PayeeLatch(tokenAddress, delay)));
    }

    function _error(string memory signature) internal pure returns (bytes4) {
        return bytes4(keccak256(bytes(signature)));
    }

    function testConstructorRejectsZeroToken() public {
        vm.expectRevert(_error("InvalidToken()"));
        _deploy(address(0), DELAY);
    }

    function testConstructorRejectsNonContractToken() public {
        vm.expectRevert(_error("InvalidToken()"));
        _deploy(BENEFICIARY, DELAY);
    }

    event SupplierRegistered(bytes32 indexed supplierId, address indexed beneficiary, uint64 epoch);

    function _fresh() internal {
        latch = _deploy(address(coin), DELAY);
    }

    function _registered() internal {
        _fresh();
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
    }

    function testRegistrationCapturesEpochOneAndEmits() public {
        _fresh();
        vm.expectEmit(true, true, false, true, address(latch));
        emit SupplierRegistered(SUPPLIER, BENEFICIARY, 1);
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
        (address beneficiary, uint64 epoch, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
        assertEq(pending, address(0));
        assertEq(after_, 0);
    }

    function testRegistrationOwnerOnly() public {
        _fresh();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
    }

    function testRegistrationRejectsZeroId() public {
        _fresh();
        vm.expectRevert(_error("InvalidSupplierId()"));
        latch.registerSupplier(bytes32(0), BENEFICIARY);
    }

    function testRegistrationRejectsZeroBeneficiary() public {
        _fresh();
        vm.expectRevert(_error("InvalidBeneficiary()"));
        latch.registerSupplier(SUPPLIER, address(0));
    }

    function testRegistrationCannotOverwriteIdentity() public {
        _registered();
        vm.expectRevert(_error("SupplierAlreadyExists()"));
        latch.registerSupplier(SUPPLIER, REPLACEMENT);
        (address beneficiary, uint64 epoch,,) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
    }

    event BeneficiaryScheduled(bytes32 indexed supplierId, address indexed beneficiary, uint64 activateAfter);

    function testScheduleRecordsDeadlineAndEmits() public {
        _registered();
        vm.expectEmit(true, true, false, true, address(latch));
        emit BeneficiaryScheduled(SUPPLIER, REPLACEMENT, uint64(START + DELAY));
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        (address beneficiary, uint64 epoch, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
        assertEq(pending, REPLACEMENT);
        assertEq(after_, START + DELAY);
    }

    function testScheduleReplacementRestartsFullDelay() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY - 1);
        latch.scheduleBeneficiary(SUPPLIER, OPERATOR);
        (,, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(pending, OPERATOR);
        assertEq(after_, START + 2 * DELAY - 1);
    }

    function testScheduleOwnerOnly() public {
        _registered();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
    }

    function testScheduleRejectsMissingSupplier() public {
        _fresh();
        vm.expectRevert(_error("UnknownSupplier()"));
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
    }

    function testScheduleRejectsZeroBeneficiary() public {
        _registered();
        vm.expectRevert(_error("InvalidBeneficiary()"));
        latch.scheduleBeneficiary(SUPPLIER, address(0));
    }

    function testScheduleRejectsCurrentBeneficiary() public {
        _registered();
        vm.expectRevert(_error("UnchangedBeneficiary()"));
        latch.scheduleBeneficiary(SUPPLIER, BENEFICIARY);
    }

    function testScheduleRejectsTimestampTruncation() public {
        _registered();
        vm.warp(type(uint64).max);
        vm.expectRevert(_error("TimestampOverflow()"));
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
    }

    event BeneficiaryActivated(bytes32 indexed supplierId, address indexed beneficiary, uint64 epoch);

    function testActivationPermissionlessAtExactDeadlineClearsPending() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        vm.expectEmit(true, true, false, true, address(latch));
        emit BeneficiaryActivated(SUPPLIER, REPLACEMENT, 2);
        vm.prank(OPERATOR);
        latch.activateBeneficiary(SUPPLIER);
        (address beneficiary, uint64 epoch, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, REPLACEMENT);
        assertEq(epoch, 2);
        assertEq(pending, address(0));
        assertEq(after_, 0);
    }

    function testActivationOneSecondEarlyFails() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY - 1);
        vm.expectRevert(_error("RotationNotReady()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testActivationReplacementCannotReuseOldDeadline() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY - 1);
        latch.scheduleBeneficiary(SUPPLIER, OPERATOR);
        vm.warp(START + DELAY);
        vm.expectRevert(_error("RotationNotReady()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testActivationRequiresPending() public {
        _registered();
        vm.expectRevert(_error("NoPendingBeneficiary()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testActivationRejectsUnknownSupplier() public {
        _fresh();
        vm.expectRevert(_error("UnknownSupplier()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testActivationCannotRepeat() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        vm.expectRevert(_error("NoPendingBeneficiary()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testActivationSupportsExplicitZeroDelay() public {
        latch = _deploy(address(coin), 0);
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        latch.activateBeneficiary(SUPPLIER);
        (address beneficiary, uint64 epoch,,) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, REPLACEMENT);
        assertEq(epoch, 2);
    }

    event BeneficiaryCancelled(bytes32 indexed supplierId);

    function testCancelRotationClearsPendingWithoutChangingEpoch() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.expectEmit(true, false, false, true, address(latch));
        emit BeneficiaryCancelled(SUPPLIER);
        latch.cancelBeneficiary(SUPPLIER);
        (address beneficiary, uint64 epoch, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
        assertEq(pending, address(0));
        assertEq(after_, 0);
        vm.warp(START + DELAY);
        vm.expectRevert(_error("NoPendingBeneficiary()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testCancelRotationOwnerOnly() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.cancelBeneficiary(SUPPLIER);
    }

    function testCancelRotationRequiresPending() public {
        _registered();
        vm.expectRevert(_error("NoPendingBeneficiary()"));
        latch.cancelBeneficiary(SUPPLIER);
    }

    function testCancelRotationRejectsUnknownSupplier() public {
        _fresh();
        vm.expectRevert(_error("UnknownSupplier()"));
        latch.cancelBeneficiary(SUPPLIER);
    }

    event InvoiceApproved(
        bytes32 indexed invoiceId,
        bytes32 indexed supplierId,
        address indexed beneficiary,
        uint64 epoch,
        uint256 amount,
        uint64 expiresAt,
        bytes32 documentHash
    );

    function _approve(bytes32 id, uint256 amount) internal {
        latch.approveInvoice(id, SUPPLIER, amount, uint64(START + 10 days), DOCUMENT);
    }

    function _approved() internal {
        _registered();
        _approve(INVOICE, 100);
    }

    function testApprovalSnapshotsExactGetterTupleAndEmits() public {
        _registered();
        vm.expectEmit(true, true, true, true, address(latch));
        emit InvoiceApproved(INVOICE, SUPPLIER, BENEFICIARY, 1, 100, uint64(START + 10 days), DOCUMENT);
        _approve(INVOICE, 100);
        (
            bytes32 supplierId,
            address beneficiary,
            uint64 epoch,
            uint256 amount,
            uint64 expiresAt,
            bytes32 documentHash,
            bool paid,
            bool cancelled
        ) = latch.invoices(INVOICE);
        assertEq(supplierId, SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
        assertEq(amount, 100);
        assertEq(expiresAt, START + 10 days);
        assertEq(documentHash, DOCUMENT);
        assertFalse(paid);
        assertFalse(cancelled);
    }

    function testApprovalOwnerOnly() public {
        _registered();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        _approve(INVOICE, 100);
    }

    function testApprovalRejectsUnknownSupplier() public {
        _fresh();
        vm.expectRevert(_error("UnknownSupplier()"));
        _approve(INVOICE, 100);
    }

    function testApprovalRejectsZeroId() public {
        _registered();
        vm.expectRevert(_error("InvalidInvoiceId()"));
        _approve(bytes32(0), 100);
    }

    function testApprovalRejectsZeroAmount() public {
        _registered();
        vm.expectRevert(_error("InvalidAmount()"));
        _approve(INVOICE, 0);
    }

    function testApprovalRejectsZeroDocumentHash() public {
        _registered();
        vm.expectRevert(_error("InvalidDocumentHash()"));
        latch.approveInvoice(INVOICE, SUPPLIER, 100, uint64(START + 10 days), bytes32(0));
    }

    function testApprovalRejectsExpiryAtNow() public {
        _registered();
        vm.expectRevert(_error("InvalidExpiry()"));
        latch.approveInvoice(INVOICE, SUPPLIER, 100, uint64(START), DOCUMENT);
    }

    function testApprovalRejectsPastExpiry() public {
        _registered();
        vm.expectRevert(_error("InvalidExpiry()"));
        latch.approveInvoice(INVOICE, SUPPLIER, 100, uint64(START - 1), DOCUMENT);
    }

    function testApprovalCannotOverwriteExistingInvoice() public {
        _approved();
        vm.expectRevert(_error("InvoiceAlreadyExists()"));
        _approve(INVOICE, 1);
        (,,, uint256 amount,,,,) = latch.invoices(INVOICE);
        assertEq(amount, 100);
    }

    function testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        _approve(INVOICE, 100);
        (, address beneficiary, uint64 epoch,,,,,) = latch.invoices(INVOICE);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
    }

    function testApprovalAfterActivationCapturesNewEpoch() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        _approve(INVOICE, 100);
        (, address beneficiary, uint64 epoch,,,,,) = latch.invoices(INVOICE);
        assertEq(beneficiary, REPLACEMENT);
        assertEq(epoch, 2);
    }

    event InvoiceCancelled(bytes32 indexed invoiceId);

    function testCancelInvoiceTerminalAndEmits() public {
        _approved();
        vm.expectEmit(true, false, false, true, address(latch));
        emit InvoiceCancelled(INVOICE);
        latch.cancelInvoice(INVOICE);
        (,,,,,, bool paid, bool cancelled) = latch.invoices(INVOICE);
        assertFalse(paid);
        assertTrue(cancelled);
        vm.expectRevert(_error("InvoiceIsCancelled()"));
        latch.cancelInvoice(INVOICE);
        vm.expectRevert(_error("InvoiceAlreadyExists()"));
        _approve(INVOICE, 1);
    }

    function testCancelInvoiceOwnerOnly() public {
        _approved();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.cancelInvoice(INVOICE);
    }

    function testCancelInvoiceRejectsUnknownInvoice() public {
        _fresh();
        vm.expectRevert(_error("UnknownInvoice()"));
        latch.cancelInvoice(INVOICE);
    }

    event SessionGranted(address indexed operator, uint256 cap, uint64 expiresAt, uint64 generation);

    function testSessionGrantExactTupleAndEmits() public {
        _fresh();
        vm.expectEmit(true, false, false, true, address(latch));
        emit SessionGranted(OPERATOR, 100, uint64(START + 1 days), 1);
        latch.setSession(OPERATOR, 100, uint64(START + 1 days));
        (uint256 cap, uint256 spent, uint64 expiresAt, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 100);
        assertEq(spent, 0);
        assertEq(expiresAt, START + 1 days);
        assertEq(generation, 1);
        assertTrue(active);
    }

    function testSessionReplacementIncrementsGeneration() public {
        _fresh();
        latch.setSession(OPERATOR, 100, uint64(START + 1 days));
        latch.setSession(OPERATOR, 200, uint64(START + 2 days));
        (uint256 cap, uint256 spent, uint64 expiresAt, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 200);
        assertEq(spent, 0);
        assertEq(expiresAt, START + 2 days);
        assertEq(generation, 2);
        assertTrue(active);
    }

    function testSessionGrantOwnerOnly() public {
        _fresh();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.setSession(OPERATOR, 100, uint64(START + 1 days));
    }

    function testSessionGrantRejectsZeroOperator() public {
        _fresh();
        vm.expectRevert(_error("InvalidOperator()"));
        latch.setSession(address(0), 100, uint64(START + 1 days));
    }

    function testSessionGrantRejectsZeroCap() public {
        _fresh();
        vm.expectRevert(_error("InvalidCap()"));
        latch.setSession(OPERATOR, 0, uint64(START + 1 days));
    }

    function testSessionGrantRejectsExpiryAtNow() public {
        _fresh();
        vm.expectRevert(_error("InvalidExpiry()"));
        latch.setSession(OPERATOR, 100, uint64(START));
    }

    function testSessionGrantRejectsPastExpiry() public {
        _fresh();
        vm.expectRevert(_error("InvalidExpiry()"));
        latch.setSession(OPERATOR, 100, uint64(START - 1));
    }

    event SessionRevoked(address indexed operator, uint64 generation);

    function testRevokeSessionImmediateInactiveAndIncrementsGeneration() public {
        _fresh();
        latch.setSession(OPERATOR, 100, uint64(START + 1 days));
        vm.expectEmit(true, false, false, true, address(latch));
        emit SessionRevoked(OPERATOR, 2);
        latch.revokeSession(OPERATOR);
        (uint256 cap, uint256 spent, uint64 expiresAt, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 100);
        assertEq(spent, 0);
        assertEq(expiresAt, START + 1 days);
        assertEq(generation, 2);
        assertFalse(active);
        latch.revokeSession(OPERATOR);
        (,,, generation, active) = latch.sessions(OPERATOR);
        assertEq(generation, 3);
        assertFalse(active);
        latch.setSession(OPERATOR, 200, uint64(START + 2 days));
        (,,, generation, active) = latch.sessions(OPERATOR);
        assertEq(generation, 4);
        assertTrue(active);
    }

    function testRevokeSessionOwnerOnly() public {
        _fresh();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.revokeSession(OPERATOR);
    }

    function testRevokeSessionRejectsZeroOperator() public {
        _fresh();
        vm.expectRevert(_error("InvalidOperator()"));
        latch.revokeSession(address(0));
    }

    function testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() public {
        _fresh();
        latch.revokeSession(OPERATOR);
        (uint256 cap, uint256 spent, uint64 expiresAt, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 0);
        assertEq(spent, 0);
        assertEq(expiresAt, 0);
        assertEq(generation, 1);
        assertFalse(active);
    }

    event InvoicePaid(
        bytes32 indexed invoiceId,
        bytes32 indexed supplierId,
        address indexed operator,
        address beneficiary,
        uint256 amount,
        bytes32 documentHash,
        uint64 generation
    );

    function _ready() internal {
        _approved();
        coin.mint(address(latch), 1_000);
        latch.setSession(OPERATOR, 250, uint64(START + 10 days));
    }

    function _pay(bytes32 invoiceId) internal {
        vm.prank(OPERATOR);
        latch.payInvoice(invoiceId);
    }

    function testPaymentReconcilesEventLedgerAndBothTokenBalances() public {
        _ready();
        vm.expectEmit(true, true, true, true, address(latch));
        emit InvoicePaid(INVOICE, SUPPLIER, OPERATOR, BENEFICIARY, 100, DOCUMENT, 1);
        _pay(INVOICE);
        assertEq(coin.balanceOf(address(latch)), 900);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
        (,,,,,, bool paid, bool cancelled) = latch.invoices(INVOICE);
        assertTrue(paid);
        assertFalse(cancelled);
        (uint256 cap, uint256 spent,, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 250);
        assertEq(spent, 100);
        assertEq(generation, 1);
        assertTrue(active);
    }

    function testPaymentRejectsUnknownInvoice() public {
        _ready();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("UnknownInvoice()"));
        latch.payInvoice(keccak256("missing"));
    }

    function testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() public {
        _ready();
        _pay(INVOICE);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InvoiceAlreadyPaid()"));
        latch.payInvoice(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 100);
    }

    function testPaymentRejectsCancelledInvoice() public {
        _ready();
        latch.cancelInvoice(INVOICE);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InvoiceIsCancelled()"));
        latch.payInvoice(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 0);
    }

    function testPaidInvoiceCannotBeCancelled() public {
        _ready();
        _pay(INVOICE);
        vm.expectRevert(_error("InvoiceAlreadyPaid()"));
        latch.cancelInvoice(INVOICE);
    }

    function testPaidInvoiceIdNeverReusable() public {
        _ready();
        _pay(INVOICE);
        vm.expectRevert(_error("InvoiceAlreadyExists()"));
        _approve(INVOICE, 100);
    }

    function testPaymentRequiresActiveOperatorSession() public {
        _ready();
        vm.prank(REPLACEMENT);
        vm.expectRevert(_error("InactiveSession()"));
        latch.payInvoice(INVOICE);
    }

    function testPaymentOwnerHasNoImplicitSessionBypass() public {
        _ready();
        vm.expectRevert(_error("InactiveSession()"));
        latch.payInvoice(INVOICE);
    }

    function testPaymentRejectsSessionAtExactExpiry() public {
        _ready();
        latch.setSession(OPERATOR, 250, uint64(START + 1 days));
        vm.warp(START + 1 days);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("SessionExpired()"));
        latch.payInvoice(INVOICE);
    }

    function testPaymentRejectsRevokedSessionImmediately() public {
        _ready();
        latch.revokeSession(OPERATOR);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InactiveSession()"));
        latch.payInvoice(INVOICE);
    }

    function testPaymentSucceedsOneSecondBeforeSessionExpiry() public {
        _ready();
        latch.setSession(OPERATOR, 250, uint64(START + 1 days));
        vm.warp(START + 1 days - 1);
        _pay(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
    }

    function testPaymentRejectsCapExceededAtomically() public {
        _ready();
        _approve(keccak256("too-big"), 151);
        _pay(INVOICE);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("CapExceeded()"));
        latch.payInvoice(keccak256("too-big"));
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 100);
        (,,,,,, bool paid,) = latch.invoices(keccak256("too-big"));
        assertFalse(paid);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
    }

    function testPaymentAcceptsExactRemainingCap() public {
        _ready();
        _approve(keccak256("exact"), 150);
        _pay(INVOICE);
        _pay(keccak256("exact"));
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 250);
    }

    function testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() public {
        _ready();
        _pay(INVOICE);
        latch.revokeSession(OPERATOR);
        (, uint256 spent,, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(spent, 100);
        assertEq(generation, 2);
        assertFalse(active);
        latch.setSession(OPERATOR, 100, uint64(START + 10 days));
        (, spent,, generation, active) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
        assertEq(generation, 3);
        assertTrue(active);
        _approve(keccak256("new"), 100);
        vm.expectEmit(true, true, true, true, address(latch));
        emit InvoicePaid(keccak256("new"), SUPPLIER, OPERATOR, BENEFICIARY, 100, DOCUMENT, 3);
        _pay(keccak256("new"));
    }

    function testPaymentOwnerReplacementExplicitlyResetsSpent() public {
        _ready();
        _pay(INVOICE);
        latch.setSession(OPERATOR, 50, uint64(START + 10 days));
        (uint256 cap, uint256 spent,, uint64 generation,) = latch.sessions(OPERATOR);
        assertEq(cap, 50);
        assertEq(spent, 0);
        assertEq(generation, 2);
    }

    function testPaymentRejectsInvoiceAtExactExpiry() public {
        _ready();
        latch.approveInvoice(keccak256("expiring"), SUPPLIER, 100, uint64(START + 1 days), DOCUMENT);
        vm.warp(START + 1 days);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InvoiceExpired()"));
        latch.payInvoice(keccak256("expiring"));
    }

    function testPaymentSucceedsOneSecondBeforeInvoiceExpiry() public {
        _ready();
        latch.approveInvoice(keccak256("expiring"), SUPPLIER, 100, uint64(START + 1 days), DOCUMENT);
        vm.warp(START + 1 days - 1);
        _pay(keccak256("expiring"));
        assertEq(coin.balanceOf(BENEFICIARY), 100);
    }

    function testPaymentRejectsStaleEpochAfterRotationAtomically() public {
        _ready();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("StaleBeneficiary()"));
        latch.payInvoice(INVOICE);
        (,,,,,, bool paid,) = latch.invoices(INVOICE);
        assertFalse(paid);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
        assertEq(coin.balanceOf(BENEFICIARY), 0);
        assertEq(coin.balanceOf(REPLACEMENT), 0);
    }

    function testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() public {
        _ready();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        latch.scheduleBeneficiary(SUPPLIER, BENEFICIARY);
        vm.warp(START + 2 * DELAY);
        latch.activateBeneficiary(SUPPLIER);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("StaleBeneficiary()"));
        latch.payInvoice(INVOICE);
    }

    function testPaymentNewApprovalAfterRotationPaysReplacement() public {
        _ready();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        _approve(keccak256("rotated"), 100);
        _pay(keccak256("rotated"));
        assertEq(coin.balanceOf(REPLACEMENT), 100);
        assertEq(coin.balanceOf(BENEFICIARY), 0);
    }

    function testPaymentPendingRotationDoesNotRedirectInvoice() public {
        _ready();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        _pay(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
        assertEq(coin.balanceOf(REPLACEMENT), 0);
    }

    function testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() public {
        _approved();
        coin.mint(address(latch), 99);
        latch.setSession(OPERATOR, 100, uint64(START + 10 days));
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InsufficientBalance()"));
        latch.payInvoice(INVOICE);
        assertEq(coin.balanceOf(address(latch)), 99);
        assertEq(coin.balanceOf(BENEFICIARY), 0);
        (,,,,,, bool paid,) = latch.invoices(INVOICE);
        assertFalse(paid);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
        coin.mint(address(latch), 1);
        _pay(INVOICE);
        assertEq(coin.balanceOf(address(latch)), 0);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
    }

    function _adversarialReady(uint256 mode) internal returns (AdversarialToken malicious) {
        malicious = new AdversarialToken();
        malicious.setMode(mode);
        latch = _deploy(address(malicious), DELAY);
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
        _approve(INVOICE, 100);
        latch.setSession(OPERATOR, 250, uint64(START + 10 days));
        malicious.mint(address(latch), 1_000);
    }

    function _assertTransferRollback(AdversarialToken malicious) internal view {
        assertEq(malicious.balanceOf(address(latch)), 1_000);
        assertEq(malicious.balanceOf(BENEFICIARY), 0);
        (,,,,,, bool paid,) = latch.invoices(INVOICE);
        assertFalse(paid);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
    }

    function testTokenFalseReturnRejectsAndRollsBack() public {
        AdversarialToken malicious = _adversarialReady(1);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
    }

    function testTokenRevertingTransferUsesDescriptiveError() public {
        AdversarialToken malicious = _adversarialReady(2);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
    }

    function testTokenNoReturnTransferSupported() public {
        AdversarialToken malicious = _adversarialReady(3);
        _pay(INVOICE);
        assertEq(malicious.balanceOf(address(latch)), 900);
        assertEq(malicious.balanceOf(BENEFICIARY), 100);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 100);
    }

    function testTokenShortMalformedReturnRejectsAndRollsBack() public {
        AdversarialToken malicious = _adversarialReady(4);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
    }

    function testTokenNoncanonicalBoolRejectsAndRollsBack() public {
        AdversarialToken malicious = _adversarialReady(5);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
    }

    function _expectExactTransferFailure(uint256 mode) internal {
        AdversarialToken malicious = _adversarialReady(mode);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InexactTransfer()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
        malicious.setMode(0);
        _pay(INVOICE);
        assertEq(malicious.balanceOf(BENEFICIARY), 100);
    }

    function testTokenRecipientFeeRejectedAtomically() public {
        _expectExactTransferFailure(6);
    }

    function testTokenSenderSurchargeRejectedAtomically() public {
        _expectExactTransferFailure(7);
    }

    function testTokenLyingSuccessWithoutMovementRejectedAtomically() public {
        _expectExactTransferFailure(8);
    }

    function testTokenExtraRecipientCreditRejectedAtomically() public {
        _expectExactTransferFailure(9);
    }

    function testTokenSelfBeneficiaryCannotFabricatePaidReceipt() public {
        _ready();
        latch.registerSupplier(keccak256("self"), address(latch));
        latch.approveInvoice(keccak256("self-invoice"), keccak256("self"), 100, uint64(START + 10 days), DOCUMENT);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InexactTransfer()"));
        latch.payInvoice(keccak256("self-invoice"));
    }

    function testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() public {
        AdversarialToken malicious = _adversarialReady(0);
        bytes32 nested = keccak256("nested");
        _approve(nested, 100);
        latch.setSession(address(malicious), 1_000, uint64(START + 10 days));
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.payInvoice, (nested)));
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        assertEq(malicious.balanceOf(BENEFICIARY), 100);
        (,,,,,, bool paid,) = latch.invoices(nested);
        assertFalse(paid);
        (, uint256 spent,,,) = latch.sessions(address(malicious));
        assertEq(spent, 0);
    }

    event Withdrawn(address indexed to, uint256 amount);

    function testWithdrawReturnsExactFullHeldBalanceAndEmits() public {
        _ready();
        vm.expectEmit(true, false, false, true, address(latch));
        emit Withdrawn(REPLACEMENT, 1_000);
        latch.withdraw(REPLACEMENT, 1_000);
        assertEq(coin.balanceOf(address(latch)), 0);
        assertEq(coin.balanceOf(REPLACEMENT), 1_000);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
    }

    function testWithdrawOwnerOnly() public {
        _ready();
        vm.prank(OPERATOR);
        vm.expectRevert(_error("Unauthorized()"));
        latch.withdraw(OPERATOR, 1);
    }

    function testWithdrawRejectsZeroRecipient() public {
        _ready();
        vm.expectRevert(_error("InvalidRecipient()"));
        latch.withdraw(address(0), 1);
    }

    function testWithdrawRejectsSelfRecipient() public {
        _ready();
        vm.expectRevert(_error("InvalidRecipient()"));
        latch.withdraw(address(latch), 1);
    }

    function testWithdrawRejectsZeroAmount() public {
        _ready();
        vm.expectRevert(_error("InvalidAmount()"));
        latch.withdraw(REPLACEMENT, 0);
    }

    function testWithdrawRejectsInsufficientBalance() public {
        _ready();
        vm.expectRevert(_error("InsufficientBalance()"));
        latch.withdraw(REPLACEMENT, 1_001);
    }

    function testWithdrawSupportsNoReturnToken() public {
        AdversarialToken malicious = _adversarialReady(3);
        latch.withdraw(REPLACEMENT, 1_000);
        assertEq(malicious.balanceOf(address(latch)), 0);
        assertEq(malicious.balanceOf(REPLACEMENT), 1_000);
    }

    function testWithdrawRejectsFeeAndRollsBack() public {
        AdversarialToken malicious = _adversarialReady(6);
        vm.expectRevert(_error("InexactTransfer()"));
        latch.withdraw(REPLACEMENT, 100);
        assertEq(malicious.balanceOf(address(latch)), 1_000);
        assertEq(malicious.balanceOf(REPLACEMENT), 0);
    }

    function testWithdrawRejectsFalseAndRollsBack() public {
        AdversarialToken malicious = _adversarialReady(1);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.withdraw(REPLACEMENT, 100);
        assertEq(malicious.balanceOf(address(latch)), 1_000);
        assertEq(malicious.balanceOf(REPLACEMENT), 0);
    }

    function testWithdrawReentrancyCannotPayInvoice() public {
        AdversarialToken malicious = _adversarialReady(0);
        latch.setSession(address(malicious), 1_000, uint64(START + 10 days));
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.payInvoice, (INVOICE)));
        latch.withdraw(REPLACEMENT, 100);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        assertEq(malicious.balanceOf(REPLACEMENT), 100);
        assertEq(malicious.balanceOf(BENEFICIARY), 0);
    }

    function _expectBalanceQueryFailure(uint256 mode) internal {
        AdversarialToken malicious = _adversarialReady(0);
        malicious.setBalanceMode(mode);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenBalanceQueryFailed()"));
        latch.payInvoice(INVOICE);
        malicious.setBalanceMode(0);
        _assertTransferRollback(malicious);
    }

    function testTokenRevertingBalanceQueryFailsClosed() public {
        _expectBalanceQueryFailure(1);
    }

    function testTokenEmptyBalanceQueryFailsClosed() public {
        _expectBalanceQueryFailure(2);
    }

    function testTokenShortBalanceQueryFailsClosed() public {
        _expectBalanceQueryFailure(3);
    }

    function testTokenOversizedBalanceQueryFailsClosed() public {
        _expectBalanceQueryFailure(4);
    }

    function testFuzzCapCannotBeExceeded(uint128 capSeed, uint128 amountSeed) public {
        uint256 cap = bound(uint256(capSeed), 1, type(uint128).max);
        uint256 amount = bound(uint256(amountSeed), 1, type(uint128).max);
        _registered();
        _approve(INVOICE, amount);
        coin.mint(address(latch), amount);
        latch.setSession(OPERATOR, cap, uint64(START + 10 days));
        if (amount > cap) {
            vm.prank(OPERATOR);
            vm.expectRevert(_error("CapExceeded()"));
            latch.payInvoice(INVOICE);
            (, uint256 spent,,,) = latch.sessions(OPERATOR);
            assertEq(spent, 0);
            assertEq(coin.balanceOf(BENEFICIARY), 0);
        } else {
            _pay(INVOICE);
            (, uint256 spent,,,) = latch.sessions(OPERATOR);
            assertEq(spent, amount);
            assertLe(spent, cap);
            assertEq(coin.balanceOf(BENEFICIARY), amount);
        }
    }

    function testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32 delaySeed, uint32 elapsedSeed) public {
        uint64 delay = uint64(bound(uint256(delaySeed), 1, 365 days));
        uint256 elapsed = bound(uint256(elapsedSeed), 0, delay - 1);
        latch = _deploy(address(coin), delay);
        latch.registerSupplier(SUPPLIER, BENEFICIARY);
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + elapsed);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("RotationNotReady()"));
        latch.activateBeneficiary(SUPPLIER);
        vm.warp(START + delay);
        vm.prank(OPERATOR);
        latch.activateBeneficiary(SUPPLIER);
        (address beneficiary, uint64 epoch,,) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, REPLACEMENT);
        assertEq(epoch, 2);
    }

    function testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128 amountSeed, bytes32 document) public {
        vm.assume(document != bytes32(0));
        uint256 amount = bound(uint256(amountSeed), 1, type(uint128).max);
        _registered();
        latch.approveInvoice(INVOICE, SUPPLIER, amount, uint64(START + 10 days), document);
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(SUPPLIER);
        (
            bytes32 supplierId,
            address beneficiary,
            uint64 epoch,
            uint256 actualAmount,,
            bytes32 actualDocument,
            bool paid,
            bool cancelled
        ) = latch.invoices(INVOICE);
        assertEq(supplierId, SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
        assertEq(actualAmount, amount);
        assertEq(actualDocument, document);
        assertFalse(paid);
        assertFalse(cancelled);
    }

    function testFuzzGrantRevokeGenerationsNeverReuse(uint8 countSeed) public {
        uint256 count = bound(uint256(countSeed), 1, 24);
        _fresh();
        for (uint64 i = 1; i <= count; ++i) {
            if (i % 2 == 0) latch.revokeSession(OPERATOR);
            else latch.setSession(OPERATOR, 100, uint64(START + 10 days));
            (,,, uint64 generation, bool active) = latch.sessions(OPERATOR);
            assertEq(generation, i);
            assertEq(active, i % 2 != 0);
        }
    }

    function testMaximumUintAmountPaysWithoutCapArithmeticOverflow() public {
        _registered();
        _approve(INVOICE, type(uint256).max);
        coin.mint(address(latch), type(uint256).max);
        latch.setSession(OPERATOR, type(uint256).max, uint64(START + 10 days));
        _pay(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), type(uint256).max);
        _approve(keccak256("one-more"), 1);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("CapExceeded()"));
        latch.payInvoice(keccak256("one-more"));
    }

    function testSessionCapsAreIsolatedAcrossOperators() public {
        _ready();
        latch.setSession(REPLACEMENT, 100, uint64(START + 10 days));
        _pay(INVOICE);
        _approve(keccak256("isolated"), 100);
        vm.prank(REPLACEMENT);
        latch.payInvoice(keccak256("isolated"));
        (, uint256 firstSpent,,,) = latch.sessions(OPERATOR);
        (, uint256 secondSpent,,,) = latch.sessions(REPLACEMENT);
        assertEq(firstSpent, 100);
        assertEq(secondSpent, 100);
    }

    function testRotationDoesNotInvalidateOtherSupplier() public {
        _ready();
        bytes32 other = keccak256("other");
        latch.registerSupplier(other, REPLACEMENT);
        latch.scheduleBeneficiary(other, OPERATOR);
        vm.warp(START + DELAY);
        latch.activateBeneficiary(other);
        _pay(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
    }

    function testAllMutatingEntryPointsRejectNativeValue() public {
        _ready();
        bytes[] memory calls = new bytes[](11);
        calls[0] = abi.encodeCall(ILatch.registerSupplier, (keccak256("value"), BENEFICIARY));
        calls[1] = abi.encodeCall(ILatch.scheduleBeneficiary, (SUPPLIER, REPLACEMENT));
        calls[2] = abi.encodeCall(ILatch.cancelBeneficiary, (SUPPLIER));
        calls[3] = abi.encodeCall(ILatch.activateBeneficiary, (SUPPLIER));
        calls[4] = abi.encodeCall(
            ILatch.approveInvoice, (keccak256("value"), SUPPLIER, 100, uint64(START + 1 days), DOCUMENT)
        );
        calls[5] = abi.encodeCall(ILatch.cancelInvoice, (INVOICE));
        calls[6] = abi.encodeCall(ILatch.setSession, (OPERATOR, 100, uint64(START + 1 days)));
        calls[7] = abi.encodeCall(ILatch.revokeSession, (OPERATOR));
        calls[8] = abi.encodeCall(ILatch.payInvoice, (INVOICE));
        calls[9] = abi.encodeCall(ILatch.withdraw, (REPLACEMENT, 100));
        calls[10] = bytes("");
        vm.deal(address(this), 1 ether);
        for (uint256 i; i < calls.length; ++i) {
            (bool success,) = address(latch).call{value: 1}(calls[i]);
            assertFalse(success);
        }
        assertEq(address(latch).balance, 0);
        (,,,,,, bool paid, bool cancelled) = latch.invoices(INVOICE);
        assertFalse(paid);
        assertFalse(cancelled);
    }

    function testReentrancySameInvoiceReturnsGuardNotDuplicateError() public {
        AdversarialToken malicious = _adversarialReady(0);
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.payInvoice, (INVOICE)));
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
    }

    function testWithdrawalAfterPaymentDoesNotAlterPaidLedger() public {
        _ready();
        _pay(INVOICE);
        latch.withdraw(REPLACEMENT, 900);
        assertEq(coin.balanceOf(address(latch)), 0);
        (,,,,,, bool paid, bool cancelled) = latch.invoices(INVOICE);
        assertTrue(paid);
        assertFalse(cancelled);
        (, uint256 spent,,,) = latch.sessions(OPERATOR);
        assertEq(spent, 100);
    }

    function testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() public {
        OwnerCallbackToken malicious = new OwnerCallbackToken();
        latch = ILatch(malicious.deployOwnedLatch(DELAY));
        malicious.execute(address(latch), abi.encodeCall(ILatch.registerSupplier, (SUPPLIER, BENEFICIARY)));
        malicious.execute(
            address(latch),
            abi.encodeCall(ILatch.approveInvoice, (INVOICE, SUPPLIER, 100, uint64(START + 10 days), DOCUMENT))
        );
        malicious.execute(address(latch), abi.encodeCall(ILatch.setSession, (OPERATOR, 250, uint64(START + 10 days))));
        malicious.mint(address(latch), 1_000);
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.withdraw, (REPLACEMENT, 100)));
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        assertEq(malicious.balanceOf(BENEFICIARY), 100);
        assertEq(malicious.balanceOf(REPLACEMENT), 0);
    }

    function testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() public {
        OwnerCallbackToken malicious = new OwnerCallbackToken();
        latch = ILatch(malicious.deployOwnedLatch(DELAY));
        malicious.mint(address(latch), 1_000);
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.withdraw, (REPLACEMENT, 100)));
        malicious.execute(address(latch), abi.encodeCall(ILatch.withdraw, (BENEFICIARY, 100)));
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        assertEq(malicious.balanceOf(BENEFICIARY), 100);
        assertEq(malicious.balanceOf(REPLACEMENT), 0);
    }

    function testReentrancyCannotActivateMaturedRotationDuringPayment() public {
        AdversarialToken malicious = _adversarialReady(0);
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY);
        malicious.setCallback(address(latch), abi.encodeCall(ILatch.activateBeneficiary, (SUPPLIER)));
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        (address beneficiary, uint64 epoch,,) = latch.suppliers(SUPPLIER);
        assertEq(beneficiary, BENEFICIARY);
        assertEq(epoch, 1);
    }

    function testReentrancyCannotReplaceSessionFromOwnerTokenCallback() public {
        OwnerCallbackToken malicious = new OwnerCallbackToken();
        latch = ILatch(malicious.deployOwnedLatch(DELAY));
        malicious.execute(address(latch), abi.encodeCall(ILatch.registerSupplier, (SUPPLIER, BENEFICIARY)));
        malicious.execute(
            address(latch),
            abi.encodeCall(ILatch.approveInvoice, (INVOICE, SUPPLIER, 100, uint64(START + 10 days), DOCUMENT))
        );
        malicious.execute(address(latch), abi.encodeCall(ILatch.setSession, (OPERATOR, 250, uint64(START + 10 days))));
        malicious.mint(address(latch), 1_000);
        malicious.setCallback(
            address(latch), abi.encodeCall(ILatch.setSession, (OPERATOR, 1_000, uint64(START + 10 days)))
        );
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        (uint256 cap, uint256 spent,, uint64 generation,) = latch.sessions(OPERATOR);
        assertEq(cap, 250);
        assertEq(spent, 100);
        assertEq(generation, 1);
    }

    function _expectOwnerCallbackBlocked(uint256 action) internal {
        OwnerCallbackToken malicious = new OwnerCallbackToken();
        latch = ILatch(malicious.deployOwnedLatch(DELAY));
        malicious.execute(address(latch), abi.encodeCall(ILatch.registerSupplier, (SUPPLIER, BENEFICIARY)));
        malicious.execute(
            address(latch),
            abi.encodeCall(ILatch.approveInvoice, (INVOICE, SUPPLIER, 100, uint64(START + 10 days), DOCUMENT))
        );
        malicious.execute(
            address(latch),
            abi.encodeCall(
                ILatch.approveInvoice, (keccak256("cancel-target"), SUPPLIER, 100, uint64(START + 10 days), DOCUMENT)
            )
        );
        malicious.execute(address(latch), abi.encodeCall(ILatch.setSession, (OPERATOR, 250, uint64(START + 10 days))));
        malicious.execute(address(latch), abi.encodeCall(ILatch.scheduleBeneficiary, (SUPPLIER, REPLACEMENT)));
        malicious.mint(address(latch), 1_000);
        bytes memory data;
        if (action == 0) data = abi.encodeCall(ILatch.registerSupplier, (keccak256("callback"), BENEFICIARY));
        if (action == 1) data = abi.encodeCall(ILatch.scheduleBeneficiary, (SUPPLIER, OPERATOR));
        if (action == 2) data = abi.encodeCall(ILatch.cancelBeneficiary, (SUPPLIER));
        if (action == 3) {
            data = abi.encodeCall(
                ILatch.approveInvoice, (keccak256("callback"), SUPPLIER, 100, uint64(START + 10 days), DOCUMENT)
            );
        }
        if (action == 4) data = abi.encodeCall(ILatch.cancelInvoice, (keccak256("cancel-target")));
        if (action == 5) data = abi.encodeCall(ILatch.revokeSession, (OPERATOR));
        malicious.setCallback(address(latch), data);
        _pay(INVOICE);
        assertFalse(malicious.callbackSucceeded());
        assertEq(malicious.callbackError(), _error("Reentrancy()"));
        (,,, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(generation, 1);
        assertTrue(active);
    }

    function testReentrancyCannotRegisterSupplier() public {
        _expectOwnerCallbackBlocked(0);
    }

    function testReentrancyCannotScheduleRotation() public {
        _expectOwnerCallbackBlocked(1);
    }

    function testReentrancyCannotCancelRotation() public {
        _expectOwnerCallbackBlocked(2);
    }

    function testReentrancyCannotApproveInvoice() public {
        _expectOwnerCallbackBlocked(3);
    }

    function testReentrancyCannotCancelInvoice() public {
        _expectOwnerCallbackBlocked(4);
    }

    function testReentrancyCannotRevokeSession() public {
        _expectOwnerCallbackBlocked(5);
    }

    function testActivationEpochOverflowFailsClosedWithDescriptiveError() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        // Compiler layout: suppliers mapping slot 0; beneficiary (160 bits), epoch (64 bits).
        bytes32 slot = keccak256(abi.encode(SUPPLIER, uint256(0)));
        vm.store(address(latch), slot, bytes32(uint256(uint160(BENEFICIARY)) | (uint256(type(uint64).max) << 160)));
        vm.warp(START + DELAY);
        vm.expectRevert(_error("EpochOverflow()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function _maxSessionGeneration() internal {
        // Compiler layout: sessions mapping slot 2; packed expiry+generation+active at +2.
        bytes32 slot = bytes32(uint256(keccak256(abi.encode(OPERATOR, uint256(2)))) + 2);
        uint256 value = uint256(vm.load(address(latch), slot));
        value = (value & ~(uint256(type(uint64).max) << 64)) | (uint256(type(uint64).max) << 64);
        vm.store(address(latch), slot, bytes32(value));
    }

    function testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() public {
        _ready();
        _maxSessionGeneration();
        vm.expectRevert(_error("GenerationOverflow()"));
        latch.setSession(OPERATOR, 100, uint64(START + 10 days));
    }

    function testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() public {
        _ready();
        _maxSessionGeneration();
        vm.expectRevert(_error("GenerationOverflow()"));
        latch.revokeSession(OPERATOR);
    }

    function testTokenSenderBalanceIncreaseRejectedAtomically() public {
        _expectExactTransferFailure(10);
    }

    function testTokenRecipientBalanceDecreaseRejectedAtomically() public {
        AdversarialToken malicious = _adversarialReady(11);
        malicious.mint(BENEFICIARY, 10);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("InexactTransfer()"));
        latch.payInvoice(INVOICE);
        assertEq(malicious.balanceOf(address(latch)), 1_000);
        assertEq(malicious.balanceOf(BENEFICIARY), 10);
        (,,,,,, bool paid,) = latch.invoices(INVOICE);
        assertFalse(paid);
    }

    function testTokenOversizedTransferReturnRejectedAtomically() public {
        AdversarialToken malicious = _adversarialReady(12);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenTransferFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
    }

    function testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() public {
        AdversarialToken malicious = _adversarialReady(13);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("TokenBalanceQueryFailed()"));
        latch.payInvoice(INVOICE);
        _assertTransferRollback(malicious);
        assertEq(malicious.balanceMode(), 0);
    }

    function testInvalidSessionReplacementLeavesExistingGrantUntouched() public {
        _ready();
        _pay(INVOICE);
        vm.expectRevert(_error("InvalidCap()"));
        latch.setSession(OPERATOR, 0, uint64(START + 1 days));
        (uint256 cap, uint256 spent, uint64 expiry, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(cap, 250);
        assertEq(spent, 100);
        assertEq(expiry, START + 10 days);
        assertEq(generation, 1);
        assertTrue(active);
    }

    function testInvalidRotationReplacementLeavesExistingPendingUntouched() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + 1 days);
        vm.expectRevert(_error("UnchangedBeneficiary()"));
        latch.scheduleBeneficiary(SUPPLIER, BENEFICIARY);
        (,, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(pending, REPLACEMENT);
        assertEq(after_, START + DELAY);
    }

    function testScheduleSamePendingAddressRestartsDelay() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + 1 days);
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        (,, address pending, uint64 after_) = latch.suppliers(SUPPLIER);
        assertEq(pending, REPLACEMENT);
        assertEq(after_, START + 1 days + DELAY);
        vm.warp(START + DELAY);
        vm.expectRevert(_error("RotationNotReady()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testCancelMaturedRotationPreventsPermissionlessActivation() public {
        _registered();
        latch.scheduleBeneficiary(SUPPLIER, REPLACEMENT);
        vm.warp(START + DELAY + 1);
        latch.cancelBeneficiary(SUPPLIER);
        vm.prank(OPERATOR);
        vm.expectRevert(_error("NoPendingBeneficiary()"));
        latch.activateBeneficiary(SUPPLIER);
    }

    function testTokenPreexistingRecipientBalanceUsesDeltaNotAbsoluteBalance() public {
        _ready();
        coin.mint(BENEFICIARY, 50);
        _pay(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 150);
        assertEq(coin.balanceOf(address(latch)), 900);
    }

    function testRevokeOneOperatorDoesNotDisableOtherSession() public {
        _ready();
        latch.setSession(REPLACEMENT, 100, uint64(START + 10 days));
        latch.revokeSession(OPERATOR);
        vm.prank(REPLACEMENT);
        latch.payInvoice(INVOICE);
        assertEq(coin.balanceOf(BENEFICIARY), 100);
        (, uint256 spent,, uint64 generation, bool active) = latch.sessions(OPERATOR);
        assertEq(spent, 0);
        assertEq(generation, 2);
        assertFalse(active);
    }

    function testConstructorPinsImmutableConfiguration() public {
        latch = _deploy(address(coin), DELAY);
        assertEq(latch.owner(), address(this));
        assertEq(latch.token(), address(coin));
        assertEq(latch.rotationDelay(), DELAY);
    }
}
