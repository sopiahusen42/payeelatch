// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

interface IERC20Latch {
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title PayeeLatch
/// @notice Owner-approved invoices bound to timelocked supplier beneficiaries.
/// @dev Non-upgradeable, single-token wallet. Epochs and session generations never wrap.
///      The token must report honest ERC20 balances; fees, rebases during settlement,
///      noncanonical return values, and observable inexact transfers fail atomically.
///      Every state-changing entry point shares the same reentrancy guard.
contract PayeeLatch {
    address public immutable token;
    address public immutable owner;
    uint64 public immutable rotationDelay;

    struct Supplier {
        address beneficiary;
        uint64 epoch;
        address pendingBeneficiary;
        uint64 activateAfter;
    }

    mapping(bytes32 => Supplier) public suppliers;

    error Unauthorized();
    error InvalidSupplierId();
    error InvalidBeneficiary();
    error SupplierAlreadyExists();
    event SupplierRegistered(bytes32 indexed supplierId, address indexed beneficiary, uint64 epoch);

    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    function registerSupplier(bytes32 supplierId, address beneficiary) external nonReentrant onlyOwner {
        if (supplierId == bytes32(0)) revert InvalidSupplierId();
        if (beneficiary == address(0)) revert InvalidBeneficiary();
        if (suppliers[supplierId].epoch != 0) revert SupplierAlreadyExists();
        suppliers[supplierId] = Supplier(beneficiary, 1, address(0), 0);
        emit SupplierRegistered(supplierId, beneficiary, 1);
    }

    error UnknownSupplier();
    error UnchangedBeneficiary();
    error TimestampOverflow();
    event BeneficiaryScheduled(bytes32 indexed supplierId, address indexed beneficiary, uint64 activateAfter);

    /// @notice Replace any pending beneficiary and restart the full cooling-off period.
    function scheduleBeneficiary(bytes32 supplierId, address beneficiary) external nonReentrant onlyOwner {
        Supplier storage supplier = suppliers[supplierId];
        if (supplier.epoch == 0) revert UnknownSupplier();
        if (beneficiary == address(0)) revert InvalidBeneficiary();
        if (beneficiary == supplier.beneficiary) revert UnchangedBeneficiary();
        if (block.timestamp > type(uint64).max - uint256(rotationDelay)) revert TimestampOverflow();
        // The preceding comparison bounds the sum before narrowing to uint64.
        // forge-lint: disable-next-line(unsafe-typecast)
        uint64 activateAfter = uint64(block.timestamp + rotationDelay);
        supplier.pendingBeneficiary = beneficiary;
        supplier.activateAfter = activateAfter;
        emit BeneficiaryScheduled(supplierId, beneficiary, activateAfter);
    }

    error NoPendingBeneficiary();
    error RotationNotReady();
    error EpochOverflow();
    event BeneficiaryActivated(bytes32 indexed supplierId, address indexed beneficiary, uint64 epoch);

    /// @notice Anyone may activate at or after the deadline; no automatic activation.
    function activateBeneficiary(bytes32 supplierId) external nonReentrant {
        Supplier storage supplier = suppliers[supplierId];
        if (supplier.epoch == 0) revert UnknownSupplier();
        if (supplier.pendingBeneficiary == address(0)) revert NoPendingBeneficiary();
        if (block.timestamp < supplier.activateAfter) revert RotationNotReady();
        if (supplier.epoch == type(uint64).max) revert EpochOverflow();
        supplier.beneficiary = supplier.pendingBeneficiary;
        supplier.epoch += 1;
        supplier.pendingBeneficiary = address(0);
        supplier.activateAfter = 0;
        emit BeneficiaryActivated(supplierId, supplier.beneficiary, supplier.epoch);
    }

    event BeneficiaryCancelled(bytes32 indexed supplierId);

    function cancelBeneficiary(bytes32 supplierId) external nonReentrant onlyOwner {
        Supplier storage supplier = suppliers[supplierId];
        if (supplier.epoch == 0) revert UnknownSupplier();
        if (supplier.pendingBeneficiary == address(0)) revert NoPendingBeneficiary();
        supplier.pendingBeneficiary = address(0);
        supplier.activateAfter = 0;
        emit BeneficiaryCancelled(supplierId);
    }

    struct Invoice {
        bytes32 supplierId;
        address beneficiary;
        uint64 epoch;
        uint256 amount;
        uint64 expiresAt;
        bytes32 documentHash;
        bool paid;
        bool cancelled;
    }

    mapping(bytes32 => Invoice) public invoices;
    error InvalidInvoiceId();
    error InvoiceAlreadyExists();
    error InvalidAmount();
    error InvalidExpiry();
    error InvalidDocumentHash();
    event InvoiceApproved(
        bytes32 indexed invoiceId,
        bytes32 indexed supplierId,
        address indexed beneficiary,
        uint64 epoch,
        uint256 amount,
        uint64 expiresAt,
        bytes32 documentHash
    );

    /// @notice Approve an immutable beneficiary/epoch snapshot; documentHash contains no plaintext PII.
    function approveInvoice(
        bytes32 invoiceId,
        bytes32 supplierId,
        uint256 amount,
        uint64 expiresAt,
        bytes32 documentHash
    ) external nonReentrant onlyOwner {
        if (invoiceId == bytes32(0)) revert InvalidInvoiceId();
        if (invoices[invoiceId].supplierId != bytes32(0)) revert InvoiceAlreadyExists();
        Supplier storage supplier = suppliers[supplierId];
        if (supplier.epoch == 0) revert UnknownSupplier();
        if (amount == 0) revert InvalidAmount();
        if (expiresAt <= block.timestamp) revert InvalidExpiry();
        if (documentHash == bytes32(0)) revert InvalidDocumentHash();
        invoices[invoiceId] =
            Invoice(supplierId, supplier.beneficiary, supplier.epoch, amount, expiresAt, documentHash, false, false);
        emit InvoiceApproved(
            invoiceId, supplierId, supplier.beneficiary, supplier.epoch, amount, expiresAt, documentHash
        );
    }

    error UnknownInvoice();
    error InvoiceIsCancelled();
    error InvoiceAlreadyPaid();
    event InvoiceCancelled(bytes32 indexed invoiceId);

    function cancelInvoice(bytes32 invoiceId) external nonReentrant onlyOwner {
        Invoice storage invoice = invoices[invoiceId];
        if (invoice.supplierId == bytes32(0)) revert UnknownInvoice();
        if (invoice.paid) revert InvoiceAlreadyPaid();
        if (invoice.cancelled) revert InvoiceIsCancelled();
        invoice.cancelled = true;
        emit InvoiceCancelled(invoiceId);
    }

    struct Session {
        uint256 cap;
        uint256 spent;
        uint64 expiresAt;
        uint64 generation;
        bool active;
    }

    mapping(address => Session) public sessions;
    error InvalidOperator();
    error InvalidCap();
    error GenerationOverflow();
    event SessionGranted(address indexed operator, uint256 cap, uint64 expiresAt, uint64 generation);

    /// @notice Explicit owner grant; replacing a session resets spent and advances generation.
    function setSession(address operator, uint256 cap, uint64 expiresAt) external nonReentrant onlyOwner {
        if (operator == address(0)) revert InvalidOperator();
        if (cap == 0) revert InvalidCap();
        if (expiresAt <= block.timestamp) revert InvalidExpiry();
        if (sessions[operator].generation == type(uint64).max) revert GenerationOverflow();
        uint64 generation = sessions[operator].generation + 1;
        sessions[operator] = Session(cap, 0, expiresAt, generation, true);
        emit SessionGranted(operator, cap, expiresAt, generation);
    }

    event SessionRevoked(address indexed operator, uint64 generation);

    /// @notice Revoke immediately while retaining cap, spent, and expiry for auditability.
    function revokeSession(address operator) external nonReentrant onlyOwner {
        if (operator == address(0)) revert InvalidOperator();
        Session storage session = sessions[operator];
        if (session.generation == type(uint64).max) revert GenerationOverflow();
        session.active = false;
        session.generation += 1;
        emit SessionRevoked(operator, session.generation);
    }

    error InactiveSession();
    error SessionExpired();
    error CapExceeded();
    error InvoiceExpired();
    error StaleBeneficiary();
    error InsufficientBalance();
    event InvoicePaid(
        bytes32 indexed invoiceId,
        bytes32 indexed supplierId,
        address indexed operator,
        address beneficiary,
        uint256 amount,
        bytes32 documentHash,
        uint64 generation
    );

    /// @notice Settle only an approved, unexpired, current-epoch invoice within the caller's cap.
    /// @dev Expiry is exclusive. State, token movement, and receipt all revert on transfer failure.
    function payInvoice(bytes32 invoiceId) external nonReentrant {
        Invoice storage invoice = invoices[invoiceId];
        Session storage session = sessions[msg.sender];
        if (!session.active) revert InactiveSession();
        if (block.timestamp >= session.expiresAt) revert SessionExpired();
        if (invoice.supplierId == bytes32(0)) revert UnknownInvoice();
        if (invoice.paid) revert InvoiceAlreadyPaid();
        if (invoice.cancelled) revert InvoiceIsCancelled();
        if (block.timestamp >= invoice.expiresAt) revert InvoiceExpired();
        Supplier storage supplier = suppliers[invoice.supplierId];
        if (invoice.epoch != supplier.epoch || invoice.beneficiary != supplier.beneficiary) revert StaleBeneficiary();
        if (invoice.amount > session.cap - session.spent) revert CapExceeded();
        invoice.paid = true;
        session.spent += invoice.amount;
        _transferExact(invoice.beneficiary, invoice.amount);
        emit InvoicePaid(
            invoiceId,
            invoice.supplierId,
            msg.sender,
            invoice.beneficiary,
            invoice.amount,
            invoice.documentHash,
            session.generation
        );
    }

    error InexactTransfer();

    function _transferExact(address to, uint256 amount) private {
        uint256 senderBefore = _balanceOf(address(this));
        if (senderBefore < amount) revert InsufficientBalance();
        uint256 recipientBefore = _balanceOf(to);
        _safeTransfer(to, amount);
        uint256 senderAfter = _balanceOf(address(this));
        uint256 recipientAfter = _balanceOf(to);
        if (
            senderAfter > senderBefore || senderBefore - senderAfter != amount || recipientAfter < recipientBefore
                || recipientAfter - recipientBefore != amount
        ) revert InexactTransfer();
    }

    error TokenBalanceQueryFailed();

    function _balanceOf(address account) private view returns (uint256) {
        (bool success, bytes memory result) = token.staticcall(abi.encodeCall(IERC20Latch.balanceOf, (account)));
        if (!success || result.length != 32) revert TokenBalanceQueryFailed();
        return abi.decode(result, (uint256));
    }

    error TokenTransferFailed();

    function _safeTransfer(address to, uint256 amount) private {
        (bool success, bytes memory result) = token.call(abi.encodeCall(IERC20Latch.transfer, (to, amount)));
        if (!success) revert TokenTransferFailed();
        if (result.length != 0) {
            if (result.length != 32) revert TokenTransferFailed();
            uint256 returned;
            assembly ("memory-safe") { returned := mload(add(result, 32)) }
            if (returned != 1) revert TokenTransferFailed();
        }
    }

    uint256 private entered;
    error Reentrancy();

    modifier nonReentrant() {
        if (entered != 0) revert Reentrancy();
        entered = 1;
        _;
        entered = 0;
    }

    error InvalidRecipient();
    event Withdrawn(address indexed to, uint256 amount);

    /// @notice Owner recovery, including the full held token balance; never consumes a session cap.
    function withdraw(address to, uint256 amount) external nonReentrant onlyOwner {
        if (to == address(0) || to == address(this)) revert InvalidRecipient();
        if (amount == 0) revert InvalidAmount();
        _transferExact(to, amount);
        emit Withdrawn(to, amount);
    }

    error InvalidToken();

    constructor(address token_, uint64 rotationDelay_) {
        if (token_ == address(0) || token_.code.length == 0) revert InvalidToken();
        token = token_;
        owner = msg.sender;
        rotationDelay = rotationDelay_;
    }
}
