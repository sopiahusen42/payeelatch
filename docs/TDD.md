# PayeeLatch — executable TDD evidence

Only local Forge runs; no broadcast, keys, remote writes, or commits.

Compiler: Solidity 0.8.30; via IR; optimizer 200; EVM Paris.
Each RED is executed before its corresponding production behavior is implemented.
CHECK denotes coverage/regression verification, not a claimed first-failing test.

## 01-constructor — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testConstructorPinsImmutableConfiguration`

Exit: `1`. Full log: `contracts/evidence/01-constructor-RED.log`.

```text
Compiling 20 files with Solc 0.8.30
Solc 0.8.30 finished in 1.76s
Compiler run successful!

Ran 1 test for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: vm.getCode: no matching artifact found] testConstructorPinsImmutableConfiguration() (gas: 5645)
Suite result: FAILED. 0 passed; 1 failed; 0 skipped; finished in 1.23ms (406.44µs CPU time)

Ran 1 test suite in 9.33ms (1.23ms CPU time): 0 tests passed, 1 failed, 0 skipped (1 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: vm.getCode: no matching artifact found] testConstructorPinsImmutableConfiguration() (gas: 5645)

Encountered a total of 1 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 01-constructor — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/01-constructor-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 2.03s
Compiler run successful!

Ran 1 test for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testConstructorPinsImmutableConfiguration() (gas: 181212)
Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 417.92µs (128.56µs CPU time)

Ran 1 test suite in 12.88ms (417.92µs CPU time): 1 tests passed, 0 failed, 0 skipped (1 total tests)
```

## 02-token-validation — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testConstructorRejects`

Exit: `1`. Full log: `contracts/evidence/02-token-validation-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 1.65s
Compiler run successful!

Ran 2 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: StdCheats deployCode(string,bytes): Deployment failed.] testConstructorRejectsNonContractToken() (gas: 165683)
[FAIL: StdCheats deployCode(string,bytes): Deployment failed.] testConstructorRejectsZeroToken() (gas: 165461)
Suite result: FAILED. 0 passed; 2 failed; 0 skipped; finished in 991.03µs (583.30µs CPU time)

Ran 1 test suite in 8.83ms (991.03µs CPU time): 0 tests passed, 2 failed, 0 skipped (2 total tests)

Failing tests:
Encountered 2 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: StdCheats deployCode(string,bytes): Deployment failed.] testConstructorRejectsNonContractToken() (gas: 165683)
[FAIL: StdCheats deployCode(string,bytes): Deployment failed.] testConstructorRejectsZeroToken() (gas: 165461)

Encountered a total of 2 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 2 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 02b-token-validation-direct-create — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testConstructorRejects`

Exit: `1`. Full log: `contracts/evidence/02b-token-validation-direct-create-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 1.66s
Compiler run successful!

Ran 2 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testConstructorRejectsNonContractToken() (gas: 162286)
[FAIL: next call did not revert as expected] testConstructorRejectsZeroToken() (gas: 162064)
Suite result: FAILED. 0 passed; 2 failed; 0 skipped; finished in 821.66µs (619.84µs CPU time)

Ran 1 test suite in 9.14ms (821.66µs CPU time): 0 tests passed, 2 failed, 0 skipped (2 total tests)

Failing tests:
Encountered 2 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testConstructorRejectsNonContractToken() (gas: 162286)
[FAIL: next call did not revert as expected] testConstructorRejectsZeroToken() (gas: 162064)

Encountered a total of 2 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 2 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 02-token-validation — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/02-token-validation-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 2.13s
Compiler run successful!

Ran 3 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testConstructorPinsImmutableConfiguration() (gas: 181474)
[PASS] testConstructorRejectsNonContractToken() (gas: 100248)
[PASS] testConstructorRejectsZeroToken() (gas: 97406)
Suite result: ok. 3 passed; 0 failed; 0 skipped; finished in 1.70ms (744.28µs CPU time)

Ran 1 test suite in 17.03ms (1.70ms CPU time): 3 tests passed, 0 failed, 0 skipped (3 total tests)
```

## 03-register-supplier — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testRegistration`

Exit: `1`. Full log: `contracts/evidence/03-register-supplier-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 1.97s
Compiler run successful!

Ran 5 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testRegistrationCannotOverwriteIdentity() (gas: 194805)
[FAIL: EvmError: Revert] testRegistrationCapturesEpochOneAndEmits() (gas: 197407)
[FAIL: call reverted as expected, but without data] testRegistrationOwnerOnly() (gas: 196218)
[FAIL: call reverted as expected, but without data] testRegistrationRejectsZeroBeneficiary() (gas: 195287)
[FAIL: call reverted as expected, but without data] testRegistrationRejectsZeroId() (gas: 194960)
Suite result: FAILED. 0 passed; 5 failed; 0 skipped; finished in 4.84ms (1.58ms CPU time)

Ran 1 test suite in 14.09ms (4.84ms CPU time): 0 tests passed, 5 failed, 0 skipped (5 total tests)

Failing tests:
Encountered 5 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testRegistrationCannotOverwriteIdentity() (gas: 194805)
[FAIL: EvmError: Revert] testRegistrationCapturesEpochOneAndEmits() (gas: 197407)
[FAIL: call reverted as expected, but without data] testRegistrationOwnerOnly() (gas: 196218)
[FAIL: call reverted as expected, but without data] testRegistrationRejectsZeroBeneficiary() (gas: 195287)
[FAIL: call reverted as expected, but without data] testRegistrationRejectsZeroId() (gas: 194960)

Encountered a total of 5 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 5 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 03-register-supplier — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/03-register-supplier-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 2.02s
Compiler run successful!

Ran 8 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testConstructorPinsImmutableConfiguration() (gas: 298429)
[PASS] testConstructorRejectsNonContractToken() (gas: 108433)
[PASS] testConstructorRejectsZeroToken() (gas: 105547)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 369547)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 346761)
[PASS] testRegistrationOwnerOnly() (gas: 313113)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 312220)
[PASS] testRegistrationRejectsZeroId() (gas: 311874)
Suite result: ok. 8 passed; 0 failed; 0 skipped; finished in 1.58ms (2.38ms CPU time)

Ran 1 test suite in 14.56ms (1.58ms CPU time): 8 tests passed, 0 failed, 0 skipped (8 total tests)
```

## 04-schedule-rotation — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testSchedule`

Exit: `1`. Full log: `contracts/evidence/04-schedule-rotation-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 2.24s
Compiler run successful!

Ran 7 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testScheduleOwnerOnly() (gas: 362380)
[FAIL: EvmError: Revert] testScheduleRecordsDeadlineAndEmits() (gas: 363509)
[FAIL: call reverted as expected, but without data] testScheduleRejectsCurrentBeneficiary() (gas: 361945)
[FAIL: call reverted as expected, but without data] testScheduleRejectsMissingSupplier() (gas: 312432)
[FAIL: call reverted as expected, but without data] testScheduleRejectsTimestampTruncation() (gas: 362282)
[FAIL: call reverted as expected, but without data] testScheduleRejectsZeroBeneficiary() (gas: 361745)
[FAIL: EvmError: Revert] testScheduleReplacementRestartsFullDelay() (gas: 360755)
Suite result: FAILED. 0 passed; 7 failed; 0 skipped; finished in 1.58ms (1.99ms CPU time)

Ran 1 test suite in 8.75ms (1.58ms CPU time): 0 tests passed, 7 failed, 0 skipped (7 total tests)

Failing tests:
Encountered 7 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testScheduleOwnerOnly() (gas: 362380)
[FAIL: EvmError: Revert] testScheduleRecordsDeadlineAndEmits() (gas: 363509)
[FAIL: call reverted as expected, but without data] testScheduleRejectsCurrentBeneficiary() (gas: 361945)
[FAIL: call reverted as expected, but without data] testScheduleRejectsMissingSupplier() (gas: 312432)
[FAIL: call reverted as expected, but without data] testScheduleRejectsTimestampTruncation() (gas: 362282)
[FAIL: call reverted as expected, but without data] testScheduleRejectsZeroBeneficiary() (gas: 361745)
[FAIL: EvmError: Revert] testScheduleReplacementRestartsFullDelay() (gas: 360755)

Encountered a total of 7 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 7 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 04-schedule-rotation — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/04-schedule-rotation-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 2.32s
Compiler run successful!

Ran 15 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testConstructorPinsImmutableConfiguration() (gas: 391131)
[PASS] testConstructorRejectsNonContractToken() (gas: 114799)
[PASS] testConstructorRejectsZeroToken() (gas: 111825)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 462311)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 439540)
[PASS] testRegistrationOwnerOnly() (gas: 405859)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 404843)
[PASS] testRegistrationRejectsZeroId() (gas: 404498)
[PASS] testScheduleOwnerOnly() (gas: 455158)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 488503)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 457003)
[PASS] testScheduleRejectsMissingSupplier() (gas: 407368)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 457398)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 456766)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 517995)
Suite result: ok. 15 passed; 0 failed; 0 skipped; finished in 1.93ms (3.50ms CPU time)

Ran 1 test suite in 11.01ms (1.93ms CPU time): 15 tests passed, 0 failed, 0 skipped (15 total tests)
```

## 05-activate-rotation — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testActivation`

Exit: `1`. Full log: `contracts/evidence/05-activate-rotation-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 2.91s
Compiler run successful!

Ran 7 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testActivationCannotRepeat() (gas: 502974)
[FAIL: call reverted as expected, but without data] testActivationOneSecondEarlyFails() (gas: 503754)
[FAIL: EvmError: Revert] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 505913)
[FAIL: call reverted as expected, but without data] testActivationRejectsUnknownSupplier() (gas: 404496)
[FAIL: call reverted as expected, but without data] testActivationReplacementCannotReuseOldDeadline() (gas: 536292)
[FAIL: call reverted as expected, but without data] testActivationRequiresPending() (gas: 453758)
[FAIL: EvmError: Revert] testActivationSupportsExplicitZeroDelay() (gas: 502144)
Suite result: FAILED. 0 passed; 7 failed; 0 skipped; finished in 1.72ms (1.97ms CPU time)

Ran 1 test suite in 9.77ms (1.72ms CPU time): 0 tests passed, 7 failed, 0 skipped (7 total tests)

Failing tests:
Encountered 7 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testActivationCannotRepeat() (gas: 502974)
[FAIL: call reverted as expected, but without data] testActivationOneSecondEarlyFails() (gas: 503754)
[FAIL: EvmError: Revert] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 505913)
[FAIL: call reverted as expected, but without data] testActivationRejectsUnknownSupplier() (gas: 404496)
[FAIL: call reverted as expected, but without data] testActivationReplacementCannotReuseOldDeadline() (gas: 536292)
[FAIL: call reverted as expected, but without data] testActivationRequiresPending() (gas: 453758)
[FAIL: EvmError: Revert] testActivationSupportsExplicitZeroDelay() (gas: 502144)

Encountered a total of 7 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 7 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 05-activate-rotation — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/05-activate-rotation-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 3.11s
Compiler run successful!

Ran 22 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 604883)
[PASS] testActivationOneSecondEarlyFails() (gas: 574649)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 586293)
[PASS] testActivationRejectsUnknownSupplier() (gas: 473110)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 607247)
[PASS] testActivationRequiresPending() (gas: 524551)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 582353)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 457475)
[PASS] testConstructorRejectsNonContractToken() (gas: 119734)
[PASS] testConstructorRejectsZeroToken() (gas: 116650)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 528691)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 506015)
[PASS] testRegistrationOwnerOnly() (gas: 472257)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 471109)
[PASS] testRegistrationRejectsZeroId() (gas: 470786)
[PASS] testScheduleOwnerOnly() (gas: 521580)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 554971)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 523437)
[PASS] testScheduleRejectsMissingSupplier() (gas: 473756)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 523846)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 523178)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 584461)
Suite result: ok. 22 passed; 0 failed; 0 skipped; finished in 2.64ms (4.78ms CPU time)

Ran 1 test suite in 8.97ms (2.64ms CPU time): 22 tests passed, 0 failed, 0 skipped (22 total tests)
```

## 06-cancel-rotation — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testCancelRotation`

Exit: `1`. Full log: `contracts/evidence/06-cancel-rotation-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 3.55s
Compiler run successful!

Ran 4 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 570568)
[FAIL: call reverted as expected, but without data] testCancelRotationOwnerOnly() (gas: 570005)
[FAIL: call reverted as expected, but without data] testCancelRotationRejectsUnknownSupplier() (gas: 470817)
[FAIL: call reverted as expected, but without data] testCancelRotationRequiresPending() (gas: 520707)
Suite result: FAILED. 0 passed; 4 failed; 0 skipped; finished in 1.47ms (1.59ms CPU time)

Ran 1 test suite in 9.29ms (1.47ms CPU time): 0 tests passed, 4 failed, 0 skipped (4 total tests)

Failing tests:
Encountered 4 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 570568)
[FAIL: call reverted as expected, but without data] testCancelRotationOwnerOnly() (gas: 570005)
[FAIL: call reverted as expected, but without data] testCancelRotationRejectsUnknownSupplier() (gas: 470817)
[FAIL: call reverted as expected, but without data] testCancelRotationRequiresPending() (gas: 520707)

Encountered a total of 4 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 4 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 06-cancel-rotation — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/06-cancel-rotation-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 3.23s
Compiler run successful!

Ran 26 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 644435)
[PASS] testActivationOneSecondEarlyFails() (gas: 614187)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 625823)
[PASS] testActivationRejectsUnknownSupplier() (gas: 512546)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 646821)
[PASS] testActivationRequiresPending() (gas: 564009)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 621905)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 654763)
[PASS] testCancelRotationOwnerOnly() (gas: 609534)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 512519)
[PASS] testCancelRotationRequiresPending() (gas: 564574)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 496983)
[PASS] testConstructorRejectsNonContractToken() (gas: 122398)
[PASS] testConstructorRejectsZeroToken() (gas: 119248)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 568209)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 545539)
[PASS] testRegistrationOwnerOnly() (gas: 511783)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 510547)
[PASS] testRegistrationRejectsZeroId() (gas: 510246)
[PASS] testScheduleOwnerOnly() (gas: 561126)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 594509)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 562983)
[PASS] testScheduleRejectsMissingSupplier() (gas: 513258)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 563370)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 562702)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 623969)
Suite result: ok. 26 passed; 0 failed; 0 skipped; finished in 2.50ms (5.15ms CPU time)

Ran 1 test suite in 10.04ms (2.50ms CPU time): 26 tests passed, 0 failed, 0 skipped (26 total tests)
```

## 07-approve-invoice — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testApproval`

Exit: `1`. Full log: `contracts/evidence/07-approve-invoice-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 3.92s
Compiler run successful!

Ran 11 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testApprovalAfterActivationCapturesNewEpoch() (gas: 645692)
[FAIL: EvmError: Revert] testApprovalCannotOverwriteExistingInvoice() (gas: 560806)
[FAIL: call reverted as expected, but without data] testApprovalOwnerOnly() (gas: 562459)
[FAIL: call reverted as expected, but without data] testApprovalRejectsExpiryAtNow() (gas: 561871)
[FAIL: call reverted as expected, but without data] testApprovalRejectsPastExpiry() (gas: 561201)
[FAIL: call reverted as expected, but without data] testApprovalRejectsUnknownSupplier() (gas: 512530)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroAmount() (gas: 561375)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroDocumentHash() (gas: 561322)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroId() (gas: 561554)
[FAIL: EvmError: Revert] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 565139)
[FAIL: EvmError: Revert] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 609617)
Suite result: FAILED. 0 passed; 11 failed; 0 skipped; finished in 2.21ms (1.95ms CPU time)

Ran 1 test suite in 14.96ms (2.21ms CPU time): 0 tests passed, 11 failed, 0 skipped (11 total tests)

Failing tests:
Encountered 11 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testApprovalAfterActivationCapturesNewEpoch() (gas: 645692)
[FAIL: EvmError: Revert] testApprovalCannotOverwriteExistingInvoice() (gas: 560806)
[FAIL: call reverted as expected, but without data] testApprovalOwnerOnly() (gas: 562459)
[FAIL: call reverted as expected, but without data] testApprovalRejectsExpiryAtNow() (gas: 561871)
[FAIL: call reverted as expected, but without data] testApprovalRejectsPastExpiry() (gas: 561201)
[FAIL: call reverted as expected, but without data] testApprovalRejectsUnknownSupplier() (gas: 512530)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroAmount() (gas: 561375)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroDocumentHash() (gas: 561322)
[FAIL: call reverted as expected, but without data] testApprovalRejectsZeroId() (gas: 561554)
[FAIL: EvmError: Revert] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 565139)
[FAIL: EvmError: Revert] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 609617)

Encountered a total of 11 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 11 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 07-approve-invoice — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/07-approve-invoice-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 4.56s
Compiler run successful!

Ran 37 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 820170)
[PASS] testActivationOneSecondEarlyFails() (gas: 789922)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 801536)
[PASS] testActivationRejectsUnknownSupplier() (gas: 688171)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 822578)
[PASS] testActivationRequiresPending() (gas: 739634)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 797640)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 950269)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 896936)
[PASS] testApprovalOwnerOnly() (gas: 738300)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 742179)
[PASS] testApprovalRejectsPastExpiry() (gas: 741509)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 692793)
[PASS] testApprovalRejectsZeroAmount() (gas: 741659)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 741649)
[PASS] testApprovalRejectsZeroId() (gas: 737416)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 874832)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 918972)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 830476)
[PASS] testCancelRotationOwnerOnly() (gas: 785181)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 688122)
[PASS] testCancelRotationRequiresPending() (gas: 740287)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 672674)
[PASS] testConstructorRejectsNonContractToken() (gas: 134954)
[PASS] testConstructorRejectsZeroToken() (gas: 131672)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 743900)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 721274)
[PASS] testRegistrationOwnerOnly() (gas: 687606)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 686150)
[PASS] testRegistrationRejectsZeroId() (gas: 685849)
[PASS] testScheduleOwnerOnly() (gas: 736861)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 770222)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 738806)
[PASS] testScheduleRejectsMissingSupplier() (gas: 688971)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 739083)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 738415)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 799616)
Suite result: ok. 37 passed; 0 failed; 0 skipped; finished in 2.91ms (5.55ms CPU time)

Ran 1 test suite in 9.55ms (2.91ms CPU time): 37 tests passed, 0 failed, 0 skipped (37 total tests)
```

## 08-cancel-invoice — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testCancelInvoice`

Exit: `1`. Full log: `contracts/evidence/08-cancel-invoice-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 4.42s
Compiler run successful!

Ran 3 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testCancelInvoiceOwnerOnly() (gas: 878970)
[FAIL: call reverted as expected, but without data] testCancelInvoiceRejectsUnknownInvoice() (gas: 686746)
[FAIL: EvmError: Revert] testCancelInvoiceTerminalAndEmits() (gas: 880055)
Suite result: FAILED. 0 passed; 3 failed; 0 skipped; finished in 1.95ms (1.56ms CPU time)

Ran 1 test suite in 10.51ms (1.95ms CPU time): 0 tests passed, 3 failed, 0 skipped (3 total tests)

Failing tests:
Encountered 3 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testCancelInvoiceOwnerOnly() (gas: 878970)
[FAIL: call reverted as expected, but without data] testCancelInvoiceRejectsUnknownInvoice() (gas: 686746)
[FAIL: EvmError: Revert] testCancelInvoiceTerminalAndEmits() (gas: 880055)

Encountered a total of 3 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 3 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 08-cancel-invoice — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/08-cancel-invoice-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 4.82s
Compiler run successful!

Ran 40 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 864357)
[PASS] testActivationOneSecondEarlyFails() (gas: 834109)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 845723)
[PASS] testActivationRejectsUnknownSupplier() (gas: 732314)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 866765)
[PASS] testActivationRequiresPending() (gas: 783777)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 841827)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 994712)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 941357)
[PASS] testApprovalOwnerOnly() (gas: 782509)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 786366)
[PASS] testApprovalRejectsPastExpiry() (gas: 785674)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 737002)
[PASS] testApprovalRejectsZeroAmount() (gas: 785824)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 785836)
[PASS] testApprovalRejectsZeroId() (gas: 781625)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 919275)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 963371)
[PASS] testCancelInvoiceOwnerOnly() (gas: 923426)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 733153)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1025753)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 874693)
[PASS] testCancelRotationOwnerOnly() (gas: 829324)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 732243)
[PASS] testCancelRotationRequiresPending() (gas: 784452)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 716861)
[PASS] testConstructorRejectsNonContractToken() (gas: 137866)
[PASS] testConstructorRejectsZeroToken() (gas: 134562)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 788065)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 765461)
[PASS] testRegistrationOwnerOnly() (gas: 731793)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 730271)
[PASS] testRegistrationRejectsZeroId() (gas: 729970)
[PASS] testScheduleOwnerOnly() (gas: 781026)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 814387)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 782993)
[PASS] testScheduleRejectsMissingSupplier() (gas: 733136)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 783248)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 782580)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 843759)
Suite result: ok. 40 passed; 0 failed; 0 skipped; finished in 6.84ms (7.08ms CPU time)

Ran 1 test suite in 12.56ms (6.84ms CPU time): 40 tests passed, 0 failed, 0 skipped (40 total tests)
```

## 09-grant-session — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testSession`

Exit: `1`. Full log: `contracts/evidence/09-grant-session-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 5.29s
Compiler run successful!

Ran 7 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testSessionGrantExactTupleAndEmits() (gas: 732517)
[FAIL: call reverted as expected, but without data] testSessionGrantOwnerOnly() (gas: 731714)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsExpiryAtNow() (gas: 730018)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsPastExpiry() (gas: 730976)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsZeroCap() (gas: 729952)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsZeroOperator() (gas: 730654)
[FAIL: EvmError: Revert] testSessionReplacementIncrementsGeneration() (gas: 730270)
Suite result: FAILED. 0 passed; 7 failed; 0 skipped; finished in 1.46ms (1.38ms CPU time)

Ran 1 test suite in 19.25ms (1.46ms CPU time): 0 tests passed, 7 failed, 0 skipped (7 total tests)

Failing tests:
Encountered 7 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testSessionGrantExactTupleAndEmits() (gas: 732517)
[FAIL: call reverted as expected, but without data] testSessionGrantOwnerOnly() (gas: 731714)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsExpiryAtNow() (gas: 730018)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsPastExpiry() (gas: 730976)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsZeroCap() (gas: 729952)
[FAIL: call reverted as expected, but without data] testSessionGrantRejectsZeroOperator() (gas: 730654)
[FAIL: EvmError: Revert] testSessionReplacementIncrementsGeneration() (gas: 730270)

Encountered a total of 7 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 7 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 09-grant-session — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/09-grant-session-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 5.09s
Compiler run successful!

Ran 47 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1006097)
[PASS] testActivationOneSecondEarlyFails() (gas: 975755)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 987463)
[PASS] testActivationRejectsUnknownSupplier() (gas: 873906)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1008449)
[PASS] testActivationRequiresPending() (gas: 925341)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 983567)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1136527)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1083062)
[PASS] testApprovalOwnerOnly() (gas: 924205)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 928018)
[PASS] testApprovalRejectsPastExpiry() (gas: 927282)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 878704)
[PASS] testApprovalRejectsZeroAmount() (gas: 927432)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 927488)
[PASS] testApprovalRejectsZeroId() (gas: 923321)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1061024)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1105048)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1065087)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 874855)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1167591)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1016361)
[PASS] testCancelRotationOwnerOnly() (gas: 970904)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 873813)
[PASS] testCancelRotationRequiresPending() (gas: 926060)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 858541)
[PASS] testConstructorRejectsNonContractToken() (gas: 148130)
[PASS] testConstructorRejectsZeroToken() (gas: 144782)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 929667)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 907091)
[PASS] testRegistrationOwnerOnly() (gas: 873445)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 871791)
[PASS] testRegistrationRejectsZeroId() (gas: 871534)
[PASS] testScheduleOwnerOnly() (gas: 922650)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 956040)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 924661)
[PASS] testScheduleRejectsMissingSupplier() (gas: 874744)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 924872)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 924204)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 985399)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 931577)
[PASS] testSessionGrantOwnerOnly() (gas: 873466)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 871853)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 872811)
[PASS] testSessionGrantRejectsZeroCap() (gas: 871763)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 872446)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 966975)
Suite result: ok. 47 passed; 0 failed; 0 skipped; finished in 5.88ms (8.98ms CPU time)

Ran 1 test suite in 22.03ms (5.88ms CPU time): 47 tests passed, 0 failed, 0 skipped (47 total tests)
```

## 10-revoke-session — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testRevokeSession`

Exit: `1`. Full log: `contracts/evidence/10-revoke-session-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 5.72s
Compiler run successful!

Ran 4 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 945097)
[FAIL: call reverted as expected, but without data] testRevokeSessionOwnerOnly() (gas: 872481)
[FAIL: call reverted as expected, but without data] testRevokeSessionRejectsZeroOperator() (gas: 871548)
[FAIL: EvmError: Revert] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 871296)
Suite result: FAILED. 0 passed; 4 failed; 0 skipped; finished in 1.13ms (1.42ms CPU time)

Ran 1 test suite in 15.16ms (1.13ms CPU time): 0 tests passed, 4 failed, 0 skipped (4 total tests)

Failing tests:
Encountered 4 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 945097)
[FAIL: call reverted as expected, but without data] testRevokeSessionOwnerOnly() (gas: 872481)
[FAIL: call reverted as expected, but without data] testRevokeSessionRejectsZeroOperator() (gas: 871548)
[FAIL: EvmError: Revert] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 871296)

Encountered a total of 4 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 4 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 10-revoke-session — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/10-revoke-session-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 5.82s
Compiler run successful!

Ran 51 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1060096)
[PASS] testActivationOneSecondEarlyFails() (gas: 1029732)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1041418)
[PASS] testActivationRejectsUnknownSupplier() (gas: 927795)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1062492)
[PASS] testActivationRequiresPending() (gas: 979252)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1037544)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1190548)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1137061)
[PASS] testApprovalOwnerOnly() (gas: 978204)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 982017)
[PASS] testApprovalRejectsPastExpiry() (gas: 981193)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 932681)
[PASS] testApprovalRejectsZeroAmount() (gas: 981365)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 981487)
[PASS] testApprovalRejectsZeroId() (gas: 977320)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1115045)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1159003)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1119020)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 928832)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1221676)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1070380)
[PASS] testCancelRotationOwnerOnly() (gas: 1024859)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 927702)
[PASS] testCancelRotationRequiresPending() (gas: 980059)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 912474)
[PASS] testConstructorRejectsNonContractToken() (gas: 152018)
[PASS] testConstructorRejectsZeroToken() (gas: 148582)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 983600)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 961046)
[PASS] testRegistrationOwnerOnly() (gas: 927422)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 925680)
[PASS] testRegistrationRejectsZeroId() (gas: 925423)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1105614)
[PASS] testRevokeSessionOwnerOnly() (gas: 926362)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 925466)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 957324)
[PASS] testScheduleOwnerOnly() (gas: 976649)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1010017)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 978660)
[PASS] testScheduleRejectsMissingSupplier() (gas: 928677)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 978871)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 978203)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1039354)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 985863)
[PASS] testSessionGrantOwnerOnly() (gas: 927443)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 925742)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 926788)
[PASS] testSessionGrantRejectsZeroCap() (gas: 925652)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 926423)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1021504)
Suite result: ok. 51 passed; 0 failed; 0 skipped; finished in 6.64ms (16.00ms CPU time)

Ran 1 test suite in 10.77ms (6.64ms CPU time): 51 tests passed, 0 failed, 0 skipped (51 total tests)
```

## 11-pay-receipt — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentReconciles`

Exit: `1`. Full log: `contracts/evidence/11-pay-receipt-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 5.54s
Compiler run successful!

Ran 1 test for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1239899)
Suite result: FAILED. 0 passed; 1 failed; 0 skipped; finished in 1.10ms (492.60µs CPU time)

Ran 1 test suite in 10.22ms (1.10ms CPU time): 0 tests passed, 1 failed, 0 skipped (1 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: EvmError: Revert] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1239899)

Encountered a total of 1 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 11-pay-receipt — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/11-pay-receipt-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 6.57s
Compiler run successful!

Ran 52 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1157378)
[PASS] testActivationOneSecondEarlyFails() (gas: 1126992)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1138700)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1024947)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1159838)
[PASS] testActivationRequiresPending() (gas: 1076426)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1134826)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1287852)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1234279)
[PASS] testApprovalOwnerOnly() (gas: 1075400)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1079191)
[PASS] testApprovalRejectsPastExpiry() (gas: 1078367)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1029855)
[PASS] testApprovalRejectsZeroAmount() (gas: 1078539)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1078661)
[PASS] testApprovalRejectsZeroId() (gas: 1074516)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1212296)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1256285)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1216216)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1026006)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1318938)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1167684)
[PASS] testCancelRotationOwnerOnly() (gas: 1122119)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1024854)
[PASS] testCancelRotationRequiresPending() (gas: 1077233)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1009670)
[PASS] testConstructorRejectsNonContractToken() (gas: 158842)
[PASS] testConstructorRejectsZeroToken() (gas: 155406)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1461700)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1080796)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1058220)
[PASS] testRegistrationOwnerOnly() (gas: 1024596)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1022832)
[PASS] testRegistrationRejectsZeroId() (gas: 1022575)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1202854)
[PASS] testRevokeSessionOwnerOnly() (gas: 1023492)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1022596)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1054476)
[PASS] testScheduleOwnerOnly() (gas: 1073823)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1107277)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1075856)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1025829)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1076045)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1075377)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1136700)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1083037)
[PASS] testSessionGrantOwnerOnly() (gas: 1024617)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1022894)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1023962)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1022804)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1023575)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1118699)
Suite result: ok. 52 passed; 0 failed; 0 skipped; finished in 4.53ms (12.05ms CPU time)

Ran 1 test suite in 12.30ms (4.53ms CPU time): 52 tests passed, 0 failed, 0 skipped (52 total tests)
```

## 12-invoice-terminal-state — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentRejects|testPaidInvoice`

Exit: `1`. Full log: `contracts/evidence/12-invoice-terminal-state-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 5.75s
Compiler run successful!

Ran 5 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaidInvoiceCannotBeCancelled() (gas: 1453052)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1449337)
[FAIL: next call did not revert as expected] testPaymentRejectsCancelledInvoice() (gas: 1452730)
[FAIL: next call did not revert as expected] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1479761)
[FAIL: next call did not revert as expected] testPaymentRejectsUnknownInvoice() (gas: 1379952)
Suite result: FAILED. 1 passed; 4 failed; 0 skipped; finished in 3.97ms (3.43ms CPU time)

Ran 1 test suite in 10.90ms (3.97ms CPU time): 1 tests passed, 4 failed, 0 skipped (5 total tests)

Failing tests:
Encountered 4 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaidInvoiceCannotBeCancelled() (gas: 1453052)
[FAIL: next call did not revert as expected] testPaymentRejectsCancelledInvoice() (gas: 1452730)
[FAIL: next call did not revert as expected] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1479761)
[FAIL: next call did not revert as expected] testPaymentRejectsUnknownInvoice() (gas: 1379952)

Encountered a total of 4 failing tests, 1 tests succeeded

Tip: Run `forge test --rerun` to retry only the 4 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 12-invoice-terminal-state — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/12-invoice-terminal-state-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 6.69s
Compiler run successful!

Ran 57 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1168670)
[PASS] testActivationOneSecondEarlyFails() (gas: 1138284)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1149970)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1036173)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1171152)
[PASS] testActivationRequiresPending() (gas: 1087652)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1146118)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1299144)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1245571)
[PASS] testApprovalOwnerOnly() (gas: 1086736)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1090505)
[PASS] testApprovalRejectsPastExpiry() (gas: 1089637)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1041191)
[PASS] testApprovalRejectsZeroAmount() (gas: 1089831)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1089975)
[PASS] testApprovalRejectsZeroId() (gas: 1085852)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1223632)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1267555)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1227486)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1037342)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1330274)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1178954)
[PASS] testCancelRotationOwnerOnly() (gas: 1133411)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1036102)
[PASS] testCancelRotationRequiresPending() (gas: 1088547)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1020962)
[PASS] testConstructorRejectsNonContractToken() (gas: 159750)
[PASS] testConstructorRejectsZeroToken() (gas: 156270)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1460515)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1460735)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1473216)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1399561)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1475920)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1347084)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1092066)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1069512)
[PASS] testRegistrationOwnerOnly() (gas: 1035932)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1034058)
[PASS] testRegistrationRejectsZeroId() (gas: 1033823)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1214146)
[PASS] testRevokeSessionOwnerOnly() (gas: 1034806)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1033888)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1065790)
[PASS] testScheduleOwnerOnly() (gas: 1085137)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1118569)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1087192)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1037121)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1087359)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1086691)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1147948)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1094329)
[PASS] testSessionGrantOwnerOnly() (gas: 1035953)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1034120)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1035298)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1034030)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1034889)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1130035)
Suite result: ok. 57 passed; 0 failed; 0 skipped; finished in 6.94ms (13.95ms CPU time)

Ran 1 test suite in 20.05ms (6.94ms CPU time): 57 tests passed, 0 failed, 0 skipped (57 total tests)
```

## 13-session-authority-expiry — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentRequires|testPaymentOwner|testPaymentRejectsSession|testPaymentRejectsRevoked|testPaymentSucceedsOneSecond`

Exit: `1`. Full log: `contracts/evidence/13-session-authority-expiry-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 5.97s
Compiler run successful!

Ran 5 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1433822)
[FAIL: next call did not revert as expected] testPaymentRejectsRevokedSessionImmediately() (gas: 1463552)
[FAIL: next call did not revert as expected] testPaymentRejectsSessionAtExactExpiry() (gas: 1469722)
[FAIL: next call did not revert as expected] testPaymentRequiresActiveOperatorSession() (gas: 1434015)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1472489)
Suite result: FAILED. 1 passed; 4 failed; 0 skipped; finished in 2.41ms (2.38ms CPU time)

Ran 1 test suite in 17.74ms (2.41ms CPU time): 1 tests passed, 4 failed, 0 skipped (5 total tests)

Failing tests:
Encountered 4 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1433822)
[FAIL: next call did not revert as expected] testPaymentRejectsRevokedSessionImmediately() (gas: 1463552)
[FAIL: next call did not revert as expected] testPaymentRejectsSessionAtExactExpiry() (gas: 1469722)
[FAIL: next call did not revert as expected] testPaymentRequiresActiveOperatorSession() (gas: 1434015)

Encountered a total of 4 failing tests, 1 tests succeeded

Tip: Run `forge test --rerun` to retry only the 4 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 13-session-authority-expiry — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/13-session-authority-expiry-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 6.82s
Compiler run successful!

Ran 62 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1182675)
[PASS] testActivationOneSecondEarlyFails() (gas: 1152289)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1163975)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1050178)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1185201)
[PASS] testActivationRequiresPending() (gas: 1101657)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1160123)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1313149)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1259576)
[PASS] testApprovalOwnerOnly() (gas: 1100851)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1104598)
[PASS] testApprovalRejectsPastExpiry() (gas: 1103642)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1055306)
[PASS] testApprovalRejectsZeroAmount() (gas: 1103836)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1104024)
[PASS] testApprovalRejectsZeroId() (gas: 1099967)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1237747)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1281560)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1241491)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1051457)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1344279)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1192959)
[PASS] testCancelRotationOwnerOnly() (gas: 1147416)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1050107)
[PASS] testCancelRotationRequiresPending() (gas: 1102596)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1034967)
[PASS] testConstructorRejectsNonContractToken() (gas: 160786)
[PASS] testConstructorRejectsZeroToken() (gas: 157262)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1474696)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1475004)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1360985)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1487485)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1415748)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1492283)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1390715)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1396924)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1363271)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1361178)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1486670)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1106071)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1083517)
[PASS] testRegistrationOwnerOnly() (gas: 1050047)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1048063)
[PASS] testRegistrationRejectsZeroId() (gas: 1047828)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1228151)
[PASS] testRevokeSessionOwnerOnly() (gas: 1048855)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1047893)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1079839)
[PASS] testScheduleOwnerOnly() (gas: 1099186)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1132574)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1101307)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1051126)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1101408)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1100740)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1161953)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1108334)
[PASS] testSessionGrantOwnerOnly() (gas: 1050068)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1048125)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1049391)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1048035)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1048938)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1144128)
Suite result: ok. 62 passed; 0 failed; 0 skipped; finished in 4.98ms (10.63ms CPU time)

Ran 1 test suite in 9.20ms (4.98ms CPU time): 62 tests passed, 0 failed, 0 skipped (62 total tests)
```

## 14-session-cap-accounting — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentRejectsCap|testPaymentAcceptsExact|testPaymentRevokeRetains|testPaymentOwnerReplacement`

Exit: `1`. Full log: `contracts/evidence/14-session-cap-accounting-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 7.14s
Compiler run successful!

Ran 4 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1677071)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1490875)
[FAIL: next call did not revert as expected] testPaymentRejectsCapExceededAtomically() (gas: 1670380)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1782261)
Suite result: FAILED. 3 passed; 1 failed; 0 skipped; finished in 2.10ms (2.31ms CPU time)

Ran 1 test suite in 13.81ms (2.10ms CPU time): 3 tests passed, 1 failed, 0 skipped (4 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentRejectsCapExceededAtomically() (gas: 1670380)

Encountered a total of 1 failing tests, 3 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 14-session-cap-accounting — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/14-session-cap-accounting-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 7.61s
Compiler run successful!

Ran 66 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1190895)
[PASS] testActivationOneSecondEarlyFails() (gas: 1160509)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1172195)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1058376)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1193443)
[PASS] testActivationRequiresPending() (gas: 1109855)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1168343)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1321369)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1267796)
[PASS] testApprovalOwnerOnly() (gas: 1109115)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1112862)
[PASS] testApprovalRejectsPastExpiry() (gas: 1111840)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1063570)
[PASS] testApprovalRejectsZeroAmount() (gas: 1112056)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1112266)
[PASS] testApprovalRejectsZeroId() (gas: 1108231)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1246010)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1289780)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1249689)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1059721)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1352499)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1201179)
[PASS] testCancelRotationOwnerOnly() (gas: 1155636)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1058305)
[PASS] testCancelRotationRequiresPending() (gas: 1110838)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1043187)
[PASS] testConstructorRejectsNonContractToken() (gas: 161436)
[PASS] testConstructorRejectsZeroToken() (gas: 157846)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1485175)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1485527)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1689787)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1369249)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1501332)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1498064)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1423949)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1670717)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1502744)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1398979)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1405144)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1371491)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1369398)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1794977)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1497193)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1114291)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1091737)
[PASS] testRegistrationOwnerOnly() (gas: 1058311)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1056261)
[PASS] testRegistrationRejectsZeroId() (gas: 1056026)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1236402)
[PASS] testRevokeSessionOwnerOnly() (gas: 1057075)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1056113)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1088081)
[PASS] testScheduleOwnerOnly() (gas: 1107450)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1140794)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1109571)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1059346)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1109650)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1108982)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1170151)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1116554)
[PASS] testSessionGrantOwnerOnly() (gas: 1058354)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1056323)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1057655)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1056233)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1057180)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1152392)
Suite result: ok. 66 passed; 0 failed; 0 skipped; finished in 4.84ms (11.46ms CPU time)

Ran 1 test suite in 15.09ms (4.84ms CPU time): 66 tests passed, 0 failed, 0 skipped (66 total tests)
```

## 15-invoice-expiry — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentRejectsInvoiceAt|testPaymentSucceedsOneSecondBeforeInvoice`

Exit: `1`. Full log: `contracts/evidence/15-invoice-expiry-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 7.08s
Compiler run successful!

Ran 2 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1601728)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1604693)
Suite result: FAILED. 1 passed; 1 failed; 0 skipped; finished in 2.16ms (1.54ms CPU time)

Ran 1 test suite in 17.66ms (2.16ms CPU time): 1 tests passed, 1 failed, 0 skipped (2 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1601728)

Encountered a total of 1 failing tests, 1 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 15-invoice-expiry — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/15-invoice-expiry-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 7.47s
Compiler run successful!

Ran 68 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1199129)
[PASS] testActivationOneSecondEarlyFails() (gas: 1168743)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1180407)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1066588)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1201677)
[PASS] testActivationRequiresPending() (gas: 1118045)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1176577)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1329603)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1276030)
[PASS] testApprovalOwnerOnly() (gas: 1117349)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1121096)
[PASS] testApprovalRejectsPastExpiry() (gas: 1120052)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1071804)
[PASS] testApprovalRejectsZeroAmount() (gas: 1120290)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1120500)
[PASS] testApprovalRejectsZeroId() (gas: 1116465)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1254244)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1297992)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1257901)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1067955)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1360733)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1209391)
[PASS] testCancelRotationOwnerOnly() (gas: 1163870)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1066517)
[PASS] testCancelRotationRequiresPending() (gas: 1119072)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1051399)
[PASS] testConstructorRejectsNonContractToken() (gas: 162064)
[PASS] testConstructorRejectsZeroToken() (gas: 158452)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1495535)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1495909)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1702317)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1377483)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1511692)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1508446)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1432161)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1683247)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1513104)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1527112)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1407213)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1413378)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1379725)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1377632)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1807507)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1615031)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1507575)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1122503)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1099971)
[PASS] testRegistrationOwnerOnly() (gas: 1066545)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1064451)
[PASS] testRegistrationRejectsZeroId() (gas: 1064238)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1244636)
[PASS] testRevokeSessionOwnerOnly() (gas: 1065309)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1064325)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1096315)
[PASS] testScheduleOwnerOnly() (gas: 1115684)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1149028)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1117805)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1067580)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1117884)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1117216)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1178363)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1124788)
[PASS] testSessionGrantOwnerOnly() (gas: 1066588)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1064535)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1065889)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1064445)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1065414)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1160626)
Suite result: ok. 68 passed; 0 failed; 0 skipped; finished in 5.23ms (14.54ms CPU time)

Ran 1 test suite in 16.13ms (5.23ms CPU time): 68 tests passed, 0 failed, 0 skipped (68 total tests)
```

## 16-stale-beneficiary-epochs — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentRejectsStale|testPaymentReturnToOriginal|testPaymentNewApprovalAfter|testPaymentPendingRotation`

Exit: `1`. Full log: `contracts/evidence/16-stale-beneficiary-epochs-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 7.37s
Compiler run successful!

Ran 4 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1700258)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1527268)
[FAIL: next call did not revert as expected] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1554557)
[FAIL: next call did not revert as expected] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1638358)
Suite result: FAILED. 2 passed; 2 failed; 0 skipped; finished in 2.31ms (2.43ms CPU time)

Ran 1 test suite in 9.31ms (2.31ms CPU time): 2 tests passed, 2 failed, 0 skipped (4 total tests)

Failing tests:
Encountered 2 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1554557)
[FAIL: next call did not revert as expected] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1638358)

Encountered a total of 2 failing tests, 2 tests succeeded

Tip: Run `forge test --rerun` to retry only the 2 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 16-stale-beneficiary-epochs — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/16-stale-beneficiary-epochs-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 8.21s
Compiler run successful!

Ran 72 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1222653)
[PASS] testActivationOneSecondEarlyFails() (gas: 1192267)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1203909)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1090090)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1225201)
[PASS] testActivationRequiresPending() (gas: 1141525)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1200079)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1353127)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1299554)
[PASS] testApprovalOwnerOnly() (gas: 1140895)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1144642)
[PASS] testApprovalRejectsPastExpiry() (gas: 1143554)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1095350)
[PASS] testApprovalRejectsZeroAmount() (gas: 1143792)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1144024)
[PASS] testApprovalRejectsZeroId() (gas: 1140033)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1277812)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1321494)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1281403)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1091501)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1384257)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1232893)
[PASS] testCancelRotationOwnerOnly() (gas: 1187372)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1090019)
[PASS] testCancelRotationRequiresPending() (gas: 1142596)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1074901)
[PASS] testConstructorRejectsNonContractToken() (gas: 163768)
[PASS] testConstructorRejectsZeroToken() (gas: 160134)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1521495)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1521913)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1730757)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1726196)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1401029)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1537652)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1553206)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1534450)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1455672)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1713728)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1539073)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1550601)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1430759)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1436902)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1530080)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1403255)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1401156)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1571680)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1835947)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1640991)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1533579)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1146005)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1123495)
[PASS] testRegistrationOwnerOnly() (gas: 1090113)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1087931)
[PASS] testRegistrationRejectsZeroId() (gas: 1087740)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1268160)
[PASS] testRevokeSessionOwnerOnly() (gas: 1088833)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1087827)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1119839)
[PASS] testScheduleOwnerOnly() (gas: 1139208)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1172552)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1141373)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1091104)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1141408)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1140740)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1201885)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1148312)
[PASS] testSessionGrantOwnerOnly() (gas: 1090156)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1088037)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1089435)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1087925)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1088938)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1184172)
Suite result: ok. 72 passed; 0 failed; 0 skipped; finished in 6.55ms (14.21ms CPU time)

Ran 1 test suite in 15.85ms (6.55ms CPU time): 72 tests passed, 0 failed, 0 skipped (72 total tests)
```

## 17-insufficient-balance — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testPaymentInsufficientBalance`

Exit: `1`. Full log: `contracts/evidence/17-insufficient-balance-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 8.36s
Compiler run successful!

Ran 1 test for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: Error != expected error: balance != custom error 0xf4d678b8] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1464014)
Suite result: FAILED. 0 passed; 1 failed; 0 skipped; finished in 2.35ms (1.37ms CPU time)

Ran 1 test suite in 18.79ms (2.35ms CPU time): 0 tests passed, 1 failed, 0 skipped (1 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: Error != expected error: balance != custom error 0xf4d678b8] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1464014)

Encountered a total of 1 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 17-insufficient-balance — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/17-insufficient-balance-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 9.08s
Compiler run successful!

Ran 73 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1244909)
[PASS] testActivationOneSecondEarlyFails() (gas: 1214523)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1226165)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1112346)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1247479)
[PASS] testActivationRequiresPending() (gas: 1163781)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1222335)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1375383)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1321810)
[PASS] testApprovalOwnerOnly() (gas: 1163173)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1166920)
[PASS] testApprovalRejectsPastExpiry() (gas: 1165810)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1117628)
[PASS] testApprovalRejectsZeroAmount() (gas: 1166048)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1166302)
[PASS] testApprovalRejectsZeroId() (gas: 1162311)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1300090)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1343750)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1303659)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1113779)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1406513)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1255149)
[PASS] testCancelRotationOwnerOnly() (gas: 1209628)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1112275)
[PASS] testCancelRotationRequiresPending() (gas: 1164874)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1097157)
[PASS] testConstructorRejectsNonContractToken() (gas: 165426)
[PASS] testConstructorRejectsZeroToken() (gas: 161770)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1544600)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1545040)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1754733)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1643993)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1749301)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1423310)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1560757)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1576333)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1557577)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1477928)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1736852)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1562178)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1572857)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1453040)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1459183)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1552358)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1425514)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1423437)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1593936)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1859923)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1664096)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1556706)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1168261)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1145751)
[PASS] testRegistrationOwnerOnly() (gas: 1112391)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1110187)
[PASS] testRegistrationRejectsZeroId() (gas: 1109996)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1290416)
[PASS] testRevokeSessionOwnerOnly() (gas: 1111111)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1110083)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1142117)
[PASS] testScheduleOwnerOnly() (gas: 1161486)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1194808)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1163651)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1113360)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1163686)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1163018)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1224141)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1170568)
[PASS] testSessionGrantOwnerOnly() (gas: 1112434)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1110293)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1111713)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1110181)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1111216)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1206450)
Suite result: ok. 73 passed; 0 failed; 0 skipped; finished in 5.67ms (15.48ms CPU time)

Ran 1 test suite in 11.33ms (5.67ms CPU time): 73 tests passed, 0 failed, 0 skipped (73 total tests)
```

## 18-safe-token-returns — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testToken`

Exit: `1`. Full log: `contracts/evidence/18-safe-token-returns-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 9.76s
Compiler run successful!

Ran 5 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testTokenFalseReturnRejectsAndRollsBack() (gas: 1785764)
[FAIL: EvmError: Revert] testTokenNoReturnTransferSupported() (gas: 1805993)
[FAIL: call reverted as expected, but without data] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 1807527)
[FAIL: Error != expected error: malicious transfer revert != custom error 0x045c4b02] testTokenRevertingTransferUsesDescriptiveError() (gas: 1781475)
[FAIL: call reverted as expected, but without data] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 1807431)
Suite result: FAILED. 0 passed; 5 failed; 0 skipped; finished in 1.99ms (2.31ms CPU time)

Ran 1 test suite in 9.09ms (1.99ms CPU time): 0 tests passed, 5 failed, 0 skipped (5 total tests)

Failing tests:
Encountered 5 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testTokenFalseReturnRejectsAndRollsBack() (gas: 1785764)
[FAIL: EvmError: Revert] testTokenNoReturnTransferSupported() (gas: 1805993)
[FAIL: call reverted as expected, but without data] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 1807527)
[FAIL: Error != expected error: malicious transfer revert != custom error 0x045c4b02] testTokenRevertingTransferUsesDescriptiveError() (gas: 1781475)
[FAIL: call reverted as expected, but without data] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 1807431)

Encountered a total of 5 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 5 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 18-safe-token-returns — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/18-safe-token-returns-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 9.75s
Compiler run successful!

Ran 78 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1259806)
[PASS] testActivationOneSecondEarlyFails() (gas: 1229442)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1241062)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1127243)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1262398)
[PASS] testActivationRequiresPending() (gas: 1178656)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1237232)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1390302)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1336707)
[PASS] testApprovalOwnerOnly() (gas: 1178158)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1181883)
[PASS] testApprovalRejectsPastExpiry() (gas: 1180707)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1132613)
[PASS] testApprovalRejectsZeroAmount() (gas: 1180945)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1181221)
[PASS] testApprovalRejectsZeroId() (gas: 1177296)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1315075)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1358647)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1318556)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1128764)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1421432)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1270046)
[PASS] testCancelRotationOwnerOnly() (gas: 1224525)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1127172)
[PASS] testCancelRotationRequiresPending() (gas: 1179793)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1112054)
[PASS] testConstructorRejectsNonContractToken() (gas: 166526)
[PASS] testConstructorRejectsZeroToken() (gas: 162848)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1559732)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1560260)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1770122)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1659153)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1764433)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1438273)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1575889)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1591553)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1572808)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1492828)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1752078)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1577313)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1587735)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1468025)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1474102)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1567302)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1440433)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1438356)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1608836)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1875312)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1679228)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1571882)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1183158)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1160670)
[PASS] testRegistrationOwnerOnly() (gas: 1127376)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1125062)
[PASS] testRegistrationRejectsZeroId() (gas: 1124893)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1305313)
[PASS] testRevokeSessionOwnerOnly() (gas: 1126030)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1124980)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1157036)
[PASS] testScheduleOwnerOnly() (gas: 1176405)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1209705)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1178636)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1128279)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1178605)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1177937)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1239038)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1185487)
[PASS] testSessionGrantOwnerOnly() (gas: 1127419)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1125190)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1126698)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1125056)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1126135)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1221435)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 1830773)
[PASS] testTokenNoReturnTransferSupported() (gas: 1845042)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 1858069)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 1832140)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 1857953)
Suite result: ok. 78 passed; 0 failed; 0 skipped; finished in 6.81ms (18.70ms CPU time)

Ran 1 test suite in 9.54ms (6.81ms CPU time): 78 tests passed, 0 failed, 0 skipped (78 total tests)
```

## 19-exact-token-deltas — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testTokenRecipientFee|testTokenSenderSurcharge|testTokenLying|testTokenExtra|testTokenSelf`

Exit: `1`. Full log: `contracts/evidence/19-exact-token-deltas-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 9.83s
Compiler run successful!

Ran 5 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testTokenExtraRecipientCreditRejectedAtomically() (gas: 1854697)
[FAIL: next call did not revert as expected] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 1829056)
[FAIL: next call did not revert as expected] testTokenRecipientFeeRejectedAtomically() (gas: 1856149)
[FAIL: next call did not revert as expected] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1705080)
[FAIL: next call did not revert as expected] testTokenSenderSurchargeRejectedAtomically() (gas: 1855291)
Suite result: FAILED. 0 passed; 5 failed; 0 skipped; finished in 5.21ms (2.44ms CPU time)

Ran 1 test suite in 14.01ms (5.21ms CPU time): 0 tests passed, 5 failed, 0 skipped (5 total tests)

Failing tests:
Encountered 5 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: next call did not revert as expected] testTokenExtraRecipientCreditRejectedAtomically() (gas: 1854697)
[FAIL: next call did not revert as expected] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 1829056)
[FAIL: next call did not revert as expected] testTokenRecipientFeeRejectedAtomically() (gas: 1856149)
[FAIL: next call did not revert as expected] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1705080)
[FAIL: next call did not revert as expected] testTokenSenderSurchargeRejectedAtomically() (gas: 1855291)

Encountered a total of 5 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 5 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 19-exact-token-deltas — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/19-exact-token-deltas-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 10.82s
Compiler run successful!

Ran 83 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1348668)
[PASS] testActivationOneSecondEarlyFails() (gas: 1318304)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1329880)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1216039)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1351260)
[PASS] testActivationRequiresPending() (gas: 1267452)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1326072)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1479164)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1425569)
[PASS] testApprovalOwnerOnly() (gas: 1267064)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1270745)
[PASS] testApprovalRejectsPastExpiry() (gas: 1269525)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1221519)
[PASS] testApprovalRejectsZeroAmount() (gas: 1269785)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1270083)
[PASS] testApprovalRejectsZeroId() (gas: 1266202)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1403981)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1447465)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1407374)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1217670)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1510294)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1358864)
[PASS] testCancelRotationOwnerOnly() (gas: 1313365)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1215968)
[PASS] testCancelRotationRequiresPending() (gas: 1268655)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1200894)
[PASS] testConstructorRejectsNonContractToken() (gas: 173108)
[PASS] testConstructorRejectsZeroToken() (gas: 169386)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1651362)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1651934)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1864608)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1791261)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1856085)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1527132)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1667519)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1683271)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1664504)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1581621)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1843826)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1668940)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1676528)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1556906)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1562961)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1656161)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1529292)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1527215)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1697629)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1969798)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1770880)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1663556)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1271976)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1249532)
[PASS] testRegistrationOwnerOnly() (gas: 1216282)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1213858)
[PASS] testRegistrationRejectsZeroId() (gas: 1213711)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1394153)
[PASS] testRevokeSessionOwnerOnly() (gas: 1214892)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1213820)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1245898)
[PASS] testScheduleOwnerOnly() (gas: 1265267)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1298545)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1267542)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1217141)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1267467)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1266799)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1327856)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1274349)
[PASS] testSessionGrantOwnerOnly() (gas: 1216325)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1213986)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1215582)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1213852)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1214997)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1310319)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2136954)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 1949858)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2113194)
[PASS] testTokenNoReturnTransferSupported() (gas: 1964674)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 1975672)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2138406)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 1951294)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1791153)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2137429)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 1975556)
Suite result: ok. 83 passed; 0 failed; 0 skipped; finished in 7.64ms (22.52ms CPU time)

Ran 1 test suite in 10.26ms (7.64ms CPU time): 83 tests passed, 0 failed, 0 skipped (83 total tests)
```

## 20-payment-reentrancy — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testReentrancyCannotPaySecond`

Exit: `1`. Full log: `contracts/evidence/20-payment-reentrancy-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 11.24s
Compiler run successful!

Ran 1 test for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: InexactTransfer()] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2688996)
Suite result: FAILED. 0 passed; 1 failed; 0 skipped; finished in 1.68ms (801.74µs CPU time)

Ran 1 test suite in 12.33ms (1.68ms CPU time): 0 tests passed, 1 failed, 0 skipped (1 total tests)

Failing tests:
Encountered 1 failing test in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: InexactTransfer()] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2688996)

Encountered a total of 1 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 1 failed test
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 20-payment-reentrancy — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/20-payment-reentrancy-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 12.03s
Compiler run successful!

Ran 84 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1355971)
[PASS] testActivationOneSecondEarlyFails() (gas: 1325607)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1337183)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1223342)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1358563)
[PASS] testActivationRequiresPending() (gas: 1274755)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1333375)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1486467)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1432872)
[PASS] testApprovalOwnerOnly() (gas: 1274367)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1278048)
[PASS] testApprovalRejectsPastExpiry() (gas: 1276828)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1228822)
[PASS] testApprovalRejectsZeroAmount() (gas: 1277088)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1277386)
[PASS] testApprovalRejectsZeroId() (gas: 1273527)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1411306)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1454768)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1414677)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1224973)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1517597)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1366167)
[PASS] testCancelRotationOwnerOnly() (gas: 1320668)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1223271)
[PASS] testCancelRotationRequiresPending() (gas: 1275958)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1208197)
[PASS] testConstructorRejectsNonContractToken() (gas: 173604)
[PASS] testConstructorRejectsZeroToken() (gas: 169882)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1660993)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1661565)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1876567)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1823014)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1865716)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1556557)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1677150)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1692902)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1674135)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1611046)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1875601)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1700693)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1705953)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1586331)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1592386)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1685586)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1558717)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1556640)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1727054)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1981757)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1780511)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1673187)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2676975)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1279279)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1256835)
[PASS] testRegistrationOwnerOnly() (gas: 1223607)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1221161)
[PASS] testRegistrationRejectsZeroId() (gas: 1221014)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1401456)
[PASS] testRevokeSessionOwnerOnly() (gas: 1222195)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1221123)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1253201)
[PASS] testScheduleOwnerOnly() (gas: 1272570)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1305848)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1274867)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1224444)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1274770)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1274102)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1335159)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1281652)
[PASS] testSessionGrantOwnerOnly() (gas: 1223650)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1221289)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1222885)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1221155)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1222300)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1317622)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2509256)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2314716)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2485496)
[PASS] testTokenNoReturnTransferSupported() (gas: 2312131)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2342791)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2510708)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2316149)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1820578)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2509731)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2342675)
Suite result: ok. 84 passed; 0 failed; 0 skipped; finished in 10.78ms (26.08ms CPU time)

Ran 1 test suite in 22.08ms (10.78ms CPU time): 84 tests passed, 0 failed, 0 skipped (84 total tests)
```

## 21-owner-withdrawal — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testWithdraw`

Exit: `1`. Full log: `contracts/evidence/21-owner-withdrawal-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 11.69s
Compiler run successful!

Ran 10 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testWithdrawOwnerOnly() (gas: 1533194)
[FAIL: EvmError: Revert] testWithdrawReentrancyCannotPayInvoice() (gas: 2351750)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsFalseAndRollsBack() (gas: 2185983)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsFeeAndRollsBack() (gas: 2186154)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsInsufficientBalance() (gas: 1531967)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsSelfRecipient() (gas: 1532743)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsZeroAmount() (gas: 1530909)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsZeroRecipient() (gas: 1532063)
[FAIL: EvmError: Revert] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1532084)
[FAIL: EvmError: Revert] testWithdrawSupportsNoReturnToken() (gas: 2184651)
Suite result: FAILED. 0 passed; 10 failed; 0 skipped; finished in 4.19ms (4.56ms CPU time)

Ran 1 test suite in 13.83ms (4.19ms CPU time): 0 tests passed, 10 failed, 0 skipped (10 total tests)

Failing tests:
Encountered 10 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testWithdrawOwnerOnly() (gas: 1533194)
[FAIL: EvmError: Revert] testWithdrawReentrancyCannotPayInvoice() (gas: 2351750)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsFalseAndRollsBack() (gas: 2185983)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsFeeAndRollsBack() (gas: 2186154)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsInsufficientBalance() (gas: 1531967)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsSelfRecipient() (gas: 1532743)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsZeroAmount() (gas: 1530909)
[FAIL: call reverted as expected, but without data] testWithdrawRejectsZeroRecipient() (gas: 1532063)
[FAIL: EvmError: Revert] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1532084)
[FAIL: EvmError: Revert] testWithdrawSupportsNoReturnToken() (gas: 2184651)

Encountered a total of 10 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 10 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 21-owner-withdrawal — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/21-owner-withdrawal-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 11.76s
Compiler run successful!

Ran 94 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1408561)
[PASS] testActivationOneSecondEarlyFails() (gas: 1378197)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1389795)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1275888)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1411197)
[PASS] testActivationRequiresPending() (gas: 1327279)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1385987)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1539079)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1485484)
[PASS] testApprovalOwnerOnly() (gas: 1327045)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1330726)
[PASS] testApprovalRejectsPastExpiry() (gas: 1329374)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1281500)
[PASS] testApprovalRejectsZeroAmount() (gas: 1329678)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1330020)
[PASS] testApprovalRejectsZeroId() (gas: 1326227)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1464072)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1507336)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1467223)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1277651)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1570209)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1418779)
[PASS] testCancelRotationOwnerOnly() (gas: 1373258)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1275817)
[PASS] testCancelRotationRequiresPending() (gas: 1328592)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1260809)
[PASS] testConstructorRejectsNonContractToken() (gas: 177392)
[PASS] testConstructorRejectsZeroToken() (gas: 173560)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1713641)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1714301)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1929339)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1875735)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1918364)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1609235)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1729754)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1745638)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1726893)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1663592)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1928425)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1753297)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1758477)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1639009)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1644998)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1738286)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1611307)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1609252)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1779578)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2034485)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1833159)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1725923)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2729925)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1331891)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1309447)
[PASS] testRegistrationOwnerOnly() (gas: 1276307)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1273685)
[PASS] testRegistrationRejectsZeroId() (gas: 1273560)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1454046)
[PASS] testRevokeSessionOwnerOnly() (gas: 1274807)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1273713)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1305813)
[PASS] testScheduleOwnerOnly() (gas: 1325226)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1358460)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1327589)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1277034)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1327382)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1326736)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1387727)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1334242)
[PASS] testSessionGrantOwnerOnly() (gas: 1276394)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1273835)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1275563)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1273679)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1274912)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1370300)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2561949)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2367326)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2538234)
[PASS] testTokenNoReturnTransferSupported() (gas: 2364816)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2395562)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2563533)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2368920)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1873306)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2562469)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2395446)
[PASS] testWithdrawOwnerOnly() (gas: 1585958)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2498649)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2281202)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2310070)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1612366)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1607714)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1605899)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1607012)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1645791)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2292630)
Suite result: ok. 94 passed; 0 failed; 0 skipped; finished in 11.90ms (38.04ms CPU time)

Ran 1 test suite in 12.83ms (11.90ms CPU time): 94 tests passed, 0 failed, 0 skipped (94 total tests)
```

## 22-malformed-balance-queries — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testToken.*BalanceQuery`

Exit: `1`. Full log: `contracts/evidence/22-malformed-balance-queries-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 11.30s
Compiler run successful!

Ran 4 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testTokenEmptyBalanceQueryFailsClosed() (gas: 2393008)
[FAIL: Error != expected error: InsufficientBalance() != custom error 0xa8b0ccad] testTokenOversizedBalanceQueryFailsClosed() (gas: 2391537)
[FAIL: Error != expected error: bad balance != custom error 0xa8b0ccad] testTokenRevertingBalanceQueryFailsClosed() (gas: 2392463)
[FAIL: call reverted as expected, but without data] testTokenShortBalanceQueryFailsClosed() (gas: 2392319)
Suite result: FAILED. 0 passed; 4 failed; 0 skipped; finished in 6.59ms (4.65ms CPU time)

Ran 1 test suite in 13.64ms (6.59ms CPU time): 0 tests passed, 4 failed, 0 skipped (4 total tests)

Failing tests:
Encountered 4 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: call reverted as expected, but without data] testTokenEmptyBalanceQueryFailsClosed() (gas: 2393008)
[FAIL: Error != expected error: InsufficientBalance() != custom error 0xa8b0ccad] testTokenOversizedBalanceQueryFailsClosed() (gas: 2391537)
[FAIL: Error != expected error: bad balance != custom error 0xa8b0ccad] testTokenRevertingBalanceQueryFailsClosed() (gas: 2392463)
[FAIL: call reverted as expected, but without data] testTokenShortBalanceQueryFailsClosed() (gas: 2392319)

Encountered a total of 4 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 4 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 22-malformed-balance-queries — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/22-malformed-balance-queries-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 12.98s
Compiler run successful!

Ran 98 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1361227)
[PASS] testActivationOneSecondEarlyFails() (gas: 1330863)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1342461)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1228532)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1363907)
[PASS] testActivationRequiresPending() (gas: 1279923)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1338653)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1491745)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1438150)
[PASS] testApprovalOwnerOnly() (gas: 1279777)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1283436)
[PASS] testApprovalRejectsPastExpiry() (gas: 1282040)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1234232)
[PASS] testApprovalRejectsZeroAmount() (gas: 1282344)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1282730)
[PASS] testApprovalRejectsZeroId() (gas: 1278959)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1416804)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1460002)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1419889)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1230383)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1522875)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1371445)
[PASS] testCancelRotationOwnerOnly() (gas: 1325924)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1228461)
[PASS] testCancelRotationRequiresPending() (gas: 1281302)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1213475)
[PASS] testConstructorRejectsNonContractToken() (gas: 173734)
[PASS] testConstructorRejectsZeroToken() (gas: 169858)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1667534)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1668260)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1884503)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1829930)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1872257)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1561945)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1683647)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1699597)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1680852)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1616236)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1882384)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1707190)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1711121)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1591741)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1597686)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1690996)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1563995)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1561940)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1732222)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1989627)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1787052)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1679860)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2730509)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1284557)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1262113)
[PASS] testRegistrationOwnerOnly() (gas: 1229039)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1226329)
[PASS] testRegistrationRejectsZeroId() (gas: 1226226)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1406712)
[PASS] testRevokeSessionOwnerOnly() (gas: 1227495)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1226379)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1258501)
[PASS] testScheduleOwnerOnly() (gas: 1277936)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1311126)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1280321)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1229722)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1280070)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1279446)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1340371)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1286908)
[PASS] testSessionGrantOwnerOnly() (gas: 1229126)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1226479)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1228295)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1226323)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1227600)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1323032)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2407917)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2571048)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2368985)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2547355)
[PASS] testTokenNoReturnTransferSupported() (gas: 2367542)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2397287)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2406607)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2572720)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2407740)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2370646)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1827261)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2571590)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2407431)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2397171)
[PASS] testWithdrawOwnerOnly() (gas: 1538690)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2501451)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2282905)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2312825)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1565356)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1560446)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1558565)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1559722)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1599416)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2294533)
Suite result: ok. 98 passed; 0 failed; 0 skipped; finished in 14.76ms (46.49ms CPU time)

Ran 1 test suite in 16.14ms (14.76ms CPU time): 98 tests passed, 0 failed, 0 skipped (98 total tests)
```

## 23-fuzz-and-cross-feature-regressions — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/23-fuzz-and-cross-feature-regressions-CHECK.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 14.55s
Compiler run successful!

Ran 108 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1361378)
[PASS] testActivationOneSecondEarlyFails() (gas: 1331014)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1342461)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1228622)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1364146)
[PASS] testActivationRequiresPending() (gas: 1280013)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1338698)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1851934)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1491859)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1438402)
[PASS] testApprovalOwnerOnly() (gas: 1280130)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1283724)
[PASS] testApprovalRejectsPastExpiry() (gas: 1282130)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1234590)
[PASS] testApprovalRejectsZeroAmount() (gas: 1282504)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1282903)
[PASS] testApprovalRejectsZeroId() (gas: 1279246)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1417150)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1460050)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1420022)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1230693)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1523212)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1371529)
[PASS] testCancelRotationOwnerOnly() (gas: 1326031)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1228551)
[PASS] testCancelRotationRequiresPending() (gas: 1281546)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1213475)
[PASS] testConstructorRejectsNonContractToken() (gas: 174000)
[PASS] testConstructorRejectsZeroToken() (gas: 169948)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1625354, ~: 1652334)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1573564, ~: 1505289)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1493536, ~: 1493588)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1369949, ~: 1370001)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1855821)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1667672)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1668644)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1884753)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1830151)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1872397)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1562259)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1683695)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1699865)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1681098)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1616369)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1882785)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1707323)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1711188)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1592094)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1597841)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1691305)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1564194)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1562161)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1732355)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1989811)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1787100)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1680084)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2730903)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2476791)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1284559)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1262178)
[PASS] testRegistrationOwnerOnly() (gas: 1229344)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1226419)
[PASS] testRegistrationRejectsZeroId() (gas: 1226245)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1406778)
[PASS] testRevokeSessionOwnerOnly() (gas: 1227668)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1226469)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1258589)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1774236)
[PASS] testScheduleOwnerOnly() (gas: 1278197)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1311192)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1280560)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1229878)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1280177)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1279690)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1340403)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 1983306)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1286974)
[PASS] testSessionGrantOwnerOnly() (gas: 1229431)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1226569)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1228605)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1226342)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1227778)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1323230)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2408168)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2571181)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2369118)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2547488)
[PASS] testTokenNoReturnTransferSupported() (gas: 2367656)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2397618)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2406660)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2573051)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2407903)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2370955)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1827614)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2571789)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2407550)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2397480)
[PASS] testWithdrawOwnerOnly() (gas: 1539043)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2501797)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2283109)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2313046)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1565648)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1560804)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1558703)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1560036)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1599464)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2294581)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1736849)
Suite result: ok. 108 passed; 0 failed; 0 skipped; finished in 94.88ms (321.48ms CPU time)

Ran 1 test suite in 97.08ms (94.88ms CPU time): 108 tests passed, 0 failed, 0 skipped (108 total tests)
```

## 24-owner-token-cross-reentrancy — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/24-owner-token-cross-reentrancy-CHECK.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 15.00s
Compiler run successful!

Ran 110 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1361378)
[PASS] testActivationOneSecondEarlyFails() (gas: 1331014)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1342461)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1228622)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1364168)
[PASS] testActivationRequiresPending() (gas: 1280013)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1338698)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1851934)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1491859)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1438402)
[PASS] testApprovalOwnerOnly() (gas: 1280174)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1283768)
[PASS] testApprovalRejectsPastExpiry() (gas: 1282130)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1234634)
[PASS] testApprovalRejectsZeroAmount() (gas: 1282504)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1282925)
[PASS] testApprovalRejectsZeroId() (gas: 1279290)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1417194)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1460050)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1420022)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1230737)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1523212)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1371529)
[PASS] testCancelRotationOwnerOnly() (gas: 1326031)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1228551)
[PASS] testCancelRotationRequiresPending() (gas: 1281568)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1213475)
[PASS] testConstructorRejectsNonContractToken() (gas: 174022)
[PASS] testConstructorRejectsZeroToken() (gas: 169948)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1624739, ~: 1652378)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1558764, ~: 1463501)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1493570, ~: 1493622)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1369959, ~: 1370023)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1855821)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1667672)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1668688)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1884775)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1830151)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1872397)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1562303)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1683695)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1699909)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1681142)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1616369)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1882829)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1707323)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1711188)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1592138)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1597841)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1691349)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1564194)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1562161)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1732355)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 1989811)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1787100)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1680128)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2730947)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2509549)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2167570)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2476791)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1284559)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1262178)
[PASS] testRegistrationOwnerOnly() (gas: 1229388)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1226419)
[PASS] testRegistrationRejectsZeroId() (gas: 1226245)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1406778)
[PASS] testRevokeSessionOwnerOnly() (gas: 1227668)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1226469)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1258589)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1774280)
[PASS] testScheduleOwnerOnly() (gas: 1278219)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1311192)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1280604)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1229878)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1280199)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1279712)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1340403)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 1983306)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1286974)
[PASS] testSessionGrantOwnerOnly() (gas: 1229475)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1226569)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1228649)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1226342)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1227778)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1323274)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2408212)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2571181)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2369118)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2547488)
[PASS] testTokenNoReturnTransferSupported() (gas: 2367656)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2397662)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2406660)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2573095)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2407925)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2370977)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1827658)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2571789)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2407550)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2397524)
[PASS] testWithdrawOwnerOnly() (gas: 1539087)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2501841)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2283109)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2313068)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1565670)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1560848)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1558703)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1560058)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1599464)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2294581)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1736871)
Suite result: ok. 110 passed; 0 failed; 0 skipped; finished in 84.71ms (285.78ms CPU time)

Ran 1 test suite in 85.94ms (84.71ms CPU time): 110 tests passed, 0 failed, 0 skipped (110 total tests)
```

## 25-cross-function-reentrancy — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testReentrancyCannotActivate|testReentrancyCannotReplace`

Exit: `1`. Full log: `contracts/evidence/25-cross-function-reentrancy-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 15.65s
Compiler run successful!

Ran 2 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: assertion failed] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2554300)
[FAIL: assertion failed] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2543403)
Suite result: FAILED. 0 passed; 2 failed; 0 skipped; finished in 1.85ms (1.60ms CPU time)

Ran 1 test suite in 13.74ms (1.85ms CPU time): 0 tests passed, 2 failed, 0 skipped (2 total tests)

Failing tests:
Encountered 2 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: assertion failed] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2554300)
[FAIL: assertion failed] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2543403)

Encountered a total of 2 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 2 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 25-cross-function-reentrancy — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/25-cross-function-reentrancy-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 19.03s
Compiler run successful!

Ran 112 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1406512)
[PASS] testActivationOneSecondEarlyFails() (gas: 1360519)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1365429)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1258083)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1393673)
[PASS] testActivationRequiresPending() (gas: 1309474)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1361666)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1862741)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1514871)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1445785)
[PASS] testApprovalOwnerOnly() (gas: 1287557)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1291151)
[PASS] testApprovalRejectsPastExpiry() (gas: 1289469)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1242017)
[PASS] testApprovalRejectsZeroAmount() (gas: 1289843)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1290308)
[PASS] testApprovalRejectsZeroId() (gas: 1286673)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1424577)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1467389)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1427361)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1238120)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1530595)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1400990)
[PASS] testCancelRotationOwnerOnly() (gas: 1333370)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1235890)
[PASS] testCancelRotationRequiresPending() (gas: 1288951)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1220814)
[PASS] testConstructorRejectsNonContractToken() (gas: 174598)
[PASS] testConstructorRejectsZeroToken() (gas: 170480)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1634269, ~: 1607178)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1542591, ~: 1437741)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1516584, ~: 1516634)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1415098, ~: 1415157)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1866598)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1678479)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1679539)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1895626)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1841002)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1898833)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1573154)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1709050)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1710760)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1691993)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1627176)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1893680)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1718130)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1721995)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1602989)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1619558)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1717829)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1575045)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1573012)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1774420)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2015210)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1797907)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1701845)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2548267)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2745223)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2539608)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2519115)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2174421)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2487598)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1291898)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1269561)
[PASS] testRegistrationOwnerOnly() (gas: 1236771)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1233758)
[PASS] testRegistrationRejectsZeroId() (gas: 1233584)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1427913)
[PASS] testRevokeSessionOwnerOnly() (gas: 1235051)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1233808)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1265972)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1800760)
[PASS] testScheduleOwnerOnly() (gas: 1285602)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1318553)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1287987)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1237261)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1287582)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1287095)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1347742)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 1997605)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1297823)
[PASS] testSessionGrantOwnerOnly() (gas: 1236858)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1256030)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1258154)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1255803)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1257283)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1344431)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2419063)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2581988)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2379925)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2558295)
[PASS] testTokenNoReturnTransferSupported() (gas: 2378507)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2408513)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2417467)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2583946)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2418776)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2381828)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1838509)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2582618)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2418401)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2408375)
[PASS] testWithdrawOwnerOnly() (gas: 1549938)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2516117)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2293960)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2323919)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1576521)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1571699)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1569510)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1570909)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1610271)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2305388)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1747722)
Suite result: ok. 112 passed; 0 failed; 0 skipped; finished in 99.19ms (250.93ms CPU time)

Ran 1 test suite in 100.67ms (99.19ms CPU time): 112 tests passed, 0 failed, 0 skipped (112 total tests)
```

## 26-all-mutators-reentrancy — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test testReentrancyCannotRegister|testReentrancyCannotSchedule|testReentrancyCannotCancel|testReentrancyCannotApprove|testReentrancyCannotRevoke`

Exit: `1`. Full log: `contracts/evidence/26-all-mutators-reentrancy-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 19.36s
Compiler run successful!

Ran 6 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: assertion failed] testReentrancyCannotApproveInvoice() (gas: 2932593)
[FAIL: assertion failed] testReentrancyCannotCancelInvoice() (gas: 2741798)
[FAIL: assertion failed] testReentrancyCannotCancelRotation() (gas: 2723288)
[FAIL: assertion failed] testReentrancyCannotRegisterSupplier() (gas: 2767406)
[FAIL: assertion failed] testReentrancyCannotRevokeSession() (gas: 2720383)
[FAIL: assertion failed] testReentrancyCannotScheduleRotation() (gas: 2748494)
Suite result: FAILED. 0 passed; 6 failed; 0 skipped; finished in 3.08ms (6.12ms CPU time)

Ran 1 test suite in 14.23ms (3.08ms CPU time): 0 tests passed, 6 failed, 0 skipped (6 total tests)

Failing tests:
Encountered 6 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: assertion failed] testReentrancyCannotApproveInvoice() (gas: 2932593)
[FAIL: assertion failed] testReentrancyCannotCancelInvoice() (gas: 2741798)
[FAIL: assertion failed] testReentrancyCannotCancelRotation() (gas: 2723288)
[FAIL: assertion failed] testReentrancyCannotRegisterSupplier() (gas: 2767406)
[FAIL: assertion failed] testReentrancyCannotRevokeSession() (gas: 2720383)
[FAIL: assertion failed] testReentrancyCannotScheduleRotation() (gas: 2748494)

Encountered a total of 6 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 6 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 26-all-mutators-reentrancy — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/26-all-mutators-reentrancy-GREEN.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 21.39s
Compiler run successful!

Ran 118 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1444692)
[PASS] testActivationOneSecondEarlyFails() (gas: 1398699)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1403543)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1280058)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1443363)
[PASS] testActivationRequiresPending() (gas: 1339473)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1399824)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1895156)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1555379)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1500344)
[PASS] testApprovalOwnerOnly() (gas: 1317688)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1343404)
[PASS] testApprovalRejectsPastExpiry() (gas: 1341612)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1286246)
[PASS] testApprovalRejectsZeroAmount() (gas: 1342030)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1342561)
[PASS] testApprovalRejectsZeroId() (gas: 1338926)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1457036)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1507809)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1459688)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1282349)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1615578)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1455627)
[PASS] testCancelRotationOwnerOnly() (gas: 1371506)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1279987)
[PASS] testCancelRotationRequiresPending() (gas: 1341204)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1242855)
[PASS] testConstructorRejectsNonContractToken() (gas: 176278)
[PASS] testConstructorRejectsZeroToken() (gas: 172050)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1667173, ~: 1639664)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1682298, ~: 1542598)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1557101, ~: 1557152)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1453305, ~: 1453405)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1901385)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1732994)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1734120)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1930413)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1873461)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1941647)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1605613)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1741399)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1751290)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1724452)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1667805)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1928467)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1750457)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1756650)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1647534)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1652017)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1758359)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1607482)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1605471)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1822889)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2062083)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1832628)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1734304)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2588775)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2831201)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2732237)
[PASS] testReentrancyCannotCancelRotation() (gas: 2732710)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2780010)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2756581)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2569684)
[PASS] testReentrancyCannotRevokeSession() (gas: 2731296)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2757047)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2549235)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2194980)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2519991)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1344085)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1299670)
[PASS] testRegistrationOwnerOnly() (gas: 1258878)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1277855)
[PASS] testRegistrationRejectsZeroId() (gas: 1277681)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1474170)
[PASS] testRevokeSessionOwnerOnly() (gas: 1257158)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1277971)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1296745)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1849311)
[PASS] testScheduleOwnerOnly() (gas: 1315733)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1356733)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1340240)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1281468)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1339835)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1339348)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1397300)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2032348)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1319908)
[PASS] testSessionGrantOwnerOnly() (gas: 1258965)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1278005)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1280261)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1277778)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1279390)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1366538)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2451522)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2614315)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2412252)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2590688)
[PASS] testTokenNoReturnTransferSupported() (gas: 2410944)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2440972)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2449794)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2616405)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2451235)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2414287)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1881277)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2615055)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2450838)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2440834)
[PASS] testWithdrawOwnerOnly() (gas: 1582397)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2548576)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2326397)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2356378)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1608980)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1604158)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1601859)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1603368)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1642598)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2337759)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1780181)
Suite result: ok. 118 passed; 0 failed; 0 skipped; finished in 87.37ms (296.65ms CPU time)

Ran 1 test suite in 88.80ms (87.37ms CPU time): 118 tests passed, 0 failed, 0 skipped (118 total tests)
```

## 27-stateful-invariants — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/27-stateful-invariants-CHECK.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 23.85s
Compiler run successful!

Ran 118 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1444692)
[PASS] testActivationOneSecondEarlyFails() (gas: 1398699)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1403543)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1280058)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1443363)
[PASS] testActivationRequiresPending() (gas: 1339473)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1399824)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1895156)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1555379)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1500344)
[PASS] testApprovalOwnerOnly() (gas: 1317688)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1343404)
[PASS] testApprovalRejectsPastExpiry() (gas: 1341612)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1286246)
[PASS] testApprovalRejectsZeroAmount() (gas: 1342030)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1342561)
[PASS] testApprovalRejectsZeroId() (gas: 1338926)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1457036)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1507809)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1459688)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1282349)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1615578)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1455627)
[PASS] testCancelRotationOwnerOnly() (gas: 1371506)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1279987)
[PASS] testCancelRotationRequiresPending() (gas: 1341204)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1242855)
[PASS] testConstructorRejectsNonContractToken() (gas: 176278)
[PASS] testConstructorRejectsZeroToken() (gas: 172050)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1667356, ~: 1639678)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1638879, ~: 1542598)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1557095, ~: 1557152)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1453291, ~: 1453359)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1901385)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1732994)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1734120)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1930413)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1873461)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1941647)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1605613)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1741399)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1751290)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1724452)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1667805)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1928467)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1750457)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1756650)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1647534)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1652017)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1758359)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1607482)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1605471)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1822889)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2062083)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1832628)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1734304)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2588775)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2831201)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2732237)
[PASS] testReentrancyCannotCancelRotation() (gas: 2732710)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2780010)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2756581)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2569684)
[PASS] testReentrancyCannotRevokeSession() (gas: 2731296)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2757047)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2549235)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2194980)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2519991)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1344085)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1299670)
[PASS] testRegistrationOwnerOnly() (gas: 1258878)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1277855)
[PASS] testRegistrationRejectsZeroId() (gas: 1277681)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1474170)
[PASS] testRevokeSessionOwnerOnly() (gas: 1257158)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1277971)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1296745)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1849311)
[PASS] testScheduleOwnerOnly() (gas: 1315733)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1356733)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1340240)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1281468)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1339835)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1339348)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1397300)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2032348)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1319908)
[PASS] testSessionGrantOwnerOnly() (gas: 1258965)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1278005)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1280261)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1277778)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1279390)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1366538)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2451522)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2614315)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2412252)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2590688)
[PASS] testTokenNoReturnTransferSupported() (gas: 2410944)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2440972)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2449794)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2616405)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2451235)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2414287)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1881277)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2615055)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2450838)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2440834)
[PASS] testWithdrawOwnerOnly() (gas: 1582397)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2548576)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2326397)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2356378)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1608980)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1604158)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1601859)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1603368)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1642598)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2337759)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1780181)
Suite result: ok. 118 passed; 0 failed; 0 skipped; finished in 120.86ms (301.02ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 422   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 423   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 386   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 419   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 429   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 405   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 408   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 400   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 399   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 405   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.14s (1.13s CPU time)

Ran 2 test suites in 1.14s (1.26s CPU time): 119 tests passed, 0 failed, 0 skipped (119 total tests)
```

## 28-counter-overflow-errors — RED

Command: `/home/administrator/.local/bin/forge test -vv --match-test test.*OverflowFailsClosed`

Exit: `1`. Full log: `contracts/evidence/28-counter-overflow-errors-RED.log`.

```text
Compiling 1 files with Solc 0.8.30
Solc 0.8.30 finished in 19.73s
Compiler run successful!

Ran 3 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0x73cde751] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1429676)
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0xee0b85b1] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1658632)
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0xee0b85b1] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1660998)
Suite result: FAILED. 0 passed; 3 failed; 0 skipped; finished in 2.66ms (2.29ms CPU time)

Ran 1 test suite in 14.47ms (2.66ms CPU time): 0 tests passed, 3 failed, 0 skipped (3 total tests)

Failing tests:
Encountered 3 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0x73cde751] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1429676)
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0xee0b85b1] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1658632)
[FAIL: Error != expected error: panic: arithmetic underflow or overflow (0x11) != custom error 0xee0b85b1] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1660998)

Encountered a total of 3 failing tests, 0 tests succeeded

Tip: Run `forge test --rerun` to retry only the 3 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 28-counter-overflow-errors — GREEN

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/28-counter-overflow-errors-GREEN.log`.

```text
Compiling 3 files with Solc 0.8.30
Solc 0.8.30 finished in 26.96s
Compiler run successful!

Ran 121 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1468723)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1422186)
[PASS] testActivationOneSecondEarlyFails() (gas: 1422698)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1427521)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1304007)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1467362)
[PASS] testActivationRequiresPending() (gas: 1363406)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1423846)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1919318)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1579401)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1524334)
[PASS] testApprovalOwnerOnly() (gas: 1341678)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1367394)
[PASS] testApprovalRejectsPastExpiry() (gas: 1365558)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1310236)
[PASS] testApprovalRejectsZeroAmount() (gas: 1366020)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1366551)
[PASS] testApprovalRejectsZeroId() (gas: 1362916)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1481026)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1531755)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1483634)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1306339)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1639568)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1479582)
[PASS] testCancelRotationOwnerOnly() (gas: 1395496)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1303933)
[PASS] testCancelRotationRequiresPending() (gas: 1365194)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1266845)
[PASS] testConstructorRejectsNonContractToken() (gas: 178048)
[PASS] testConstructorRejectsZeroToken() (gas: 173776)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1687816, ~: 1663746)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1735986, ~: 1620907)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1581129, ~: 1581174)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1477326, ~: 1477390)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1925547)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1757156)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1758282)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1954575)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1897623)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1965841)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1629775)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1765689)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1775452)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1748614)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1691923)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1952629)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1774575)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1780768)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1671742)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1676351)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1782553)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1631644)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1629633)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1847071)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2086463)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1856790)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1758638)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2612937)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2853615)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2754695)
[PASS] testReentrancyCannotCancelRotation() (gas: 2755168)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2804344)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2778995)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2592142)
[PASS] testReentrancyCannotRevokeSession() (gas: 2753710)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2779505)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2571693)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2217266)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2544153)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1368075)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1323660)
[PASS] testRegistrationOwnerOnly() (gas: 1282868)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1301801)
[PASS] testRegistrationRejectsZeroId() (gas: 1301627)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1498596)
[PASS] testRevokeSessionOwnerOnly() (gas: 1281148)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1301961)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1320781)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1873505)
[PASS] testScheduleOwnerOnly() (gas: 1339723)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1380723)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1364230)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1305458)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1363825)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1363338)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1421246)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2056682)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1344070)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629880)
[PASS] testSessionGrantOwnerOnly() (gas: 1282955)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1301951)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1304251)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1301724)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1303380)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1390872)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629328)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2475684)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2638433)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2436370)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2614850)
[PASS] testTokenNoReturnTransferSupported() (gas: 2435106)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2465134)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2473912)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2640567)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2475397)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2438449)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1905439)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2639217)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2475000)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2464996)
[PASS] testWithdrawOwnerOnly() (gas: 1606559)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2572910)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2350559)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2380540)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1633142)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1628320)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1625977)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1627530)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1666716)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2361877)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1804343)
Suite result: ok. 121 passed; 0 failed; 0 skipped; finished in 151.55ms (385.25ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 407   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 404   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 398   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 388   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 406   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 395   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 432   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 415   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 443   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 408   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.20s (1.20s CPU time)

Ran 2 test suites in 1.20s (1.35s CPU time): 122 tests passed, 0 failed, 0 skipped (122 total tests)
```

## 29-adversarial-direction-and-rollback — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `1`. Full log: `contracts/evidence/29-adversarial-direction-and-rollback-CHECK.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 26.73s
Compiler run successful!

Ran 2 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: `testFail*` has been removed. Consider changing to test_Revert[If|When]_Condition and expecting a revert] testFailedRotationReplacementLeavesExistingPendingUntouched() (gas: 0)
[FAIL: `testFail*` has been removed. Consider changing to test_Revert[If|When]_Condition and expecting a revert] testFailedSessionReplacementLeavesExistingGrantUntouched() (gas: 0)
Suite result: FAILED. 0 passed; 2 failed; 0 skipped; finished in 907.69µs (0.00ns CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 416   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 426   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 419   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 386   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 409   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 397   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 402   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 422   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 393   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 426   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.61s (1.60s CPU time)

Ran 2 test suites in 1.61s (1.61s CPU time): 1 tests passed, 2 failed, 0 skipped (3 total tests)

Failing tests:
Encountered 2 failing tests in test/PayeeLatch.t.sol:PayeeLatchTest
[FAIL: `testFail*` has been removed. Consider changing to test_Revert[If|When]_Condition and expecting a revert] testFailedRotationReplacementLeavesExistingPendingUntouched() (gas: 0)
[FAIL: `testFail*` has been removed. Consider changing to test_Revert[If|When]_Condition and expecting a revert] testFailedSessionReplacementLeavesExistingGrantUntouched() (gas: 0)

Encountered a total of 2 failing tests, 1 tests succeeded

Tip: Run `forge test --rerun` to retry only the 2 failed tests
Tip: Run `forge test --debug --match-test <TEST_NAME>` to inspect one failing test in the debugger
```

## 29b-adversarial-direction-and-rollback — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/29b-adversarial-direction-and-rollback-CHECK.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 27.13s
Compiler run successful!

Ran 127 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1468767)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1422186)
[PASS] testActivationOneSecondEarlyFails() (gas: 1422764)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1427543)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1304007)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1467428)
[PASS] testActivationRequiresPending() (gas: 1363406)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1423867)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1919340)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1579467)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1524356)
[PASS] testApprovalOwnerOnly() (gas: 1341810)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1367482)
[PASS] testApprovalRejectsPastExpiry() (gas: 1365580)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1310368)
[PASS] testApprovalRejectsZeroAmount() (gas: 1366042)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1366617)
[PASS] testApprovalRejectsZeroId() (gas: 1363048)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1481199)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1531777)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1483656)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1306471)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1639612)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1479604)
[PASS] testCancelRotationOwnerOnly() (gas: 1395518)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1303955)
[PASS] testCancelRotationRequiresPending() (gas: 1365260)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1266867)
[PASS] testConstructorRejectsNonContractToken() (gas: 178114)
[PASS] testConstructorRejectsZeroToken() (gas: 173798)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1695191, ~: 1719969)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1700190, ~: 1620857)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1581181, ~: 1581240)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1477390, ~: 1477455)
[PASS] testInvalidRotationReplacementLeavesExistingPendingUntouched() (gas: 1427452)
[PASS] testInvalidSessionReplacementLeavesExistingGrantUntouched() (gas: 1762712)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1925613)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1757178)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1758392)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1954641)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1897689)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1965863)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1629863)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1765711)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1775584)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1748746)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1691945)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1952761)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1774597)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1780768)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1671874)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1676417)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1782641)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1631710)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1629699)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1847071)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2086529)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1856812)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1758726)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2654082)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2894749)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2795829)
[PASS] testReentrancyCannotCancelRotation() (gas: 2796346)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2845599)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2820129)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2633276)
[PASS] testReentrancyCannotRevokeSession() (gas: 2794844)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2820639)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2612893)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2258444)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2585298)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1368097)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1323726)
[PASS] testRegistrationOwnerOnly() (gas: 1283000)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1301801)
[PASS] testRegistrationRejectsZeroId() (gas: 1301649)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1498618)
[PASS] testRevokeSessionOwnerOnly() (gas: 1281214)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1301983)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1320847)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1873637)
[PASS] testScheduleOwnerOnly() (gas: 1339811)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1380745)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1364433)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1305524)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1363891)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1363404)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1421268)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2056704)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1344114)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629902)
[PASS] testSessionGrantOwnerOnly() (gas: 1283087)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1301973)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1304383)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1301795)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1303446)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1391004)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629350)
[PASS] testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() (gas: 2532992)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2516697)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2679861)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2477210)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2655992)
[PASS] testTokenNoReturnTransferSupported() (gas: 2476229)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2506304)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2514859)
[PASS] testTokenOversizedTransferReturnRejectedAtomically() (gas: 2505276)
[PASS] testTokenRecipientBalanceDecreaseRejectedAtomically() (gas: 2524664)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2682083)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2516388)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2479377)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1905571)
[PASS] testTokenSenderBalanceIncreaseRejectedAtomically() (gas: 2678691)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2680645)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2515991)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2506163)
[PASS] testWithdrawOwnerOnly() (gas: 1606691)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2614165)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2391465)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2421729)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1633208)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1628452)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1625999)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1627618)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1666716)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2402930)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1804409)
Suite result: ok. 127 passed; 0 failed; 0 skipped; finished in 122.48ms (271.60ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 374   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 387   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 426   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 433   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 408   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 412   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 400   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 429   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 411   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 416   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.00s (997.20ms CPU time)

Ran 2 test suites in 1.01s (1.12s CPU time): 128 tests passed, 0 failed, 0 skipped (128 total tests)
```

## 30-refactor-format-and-documentation — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/30-refactor-format-and-documentation-CHECK.log`.

```text
Compiling 3 files with Solc 0.8.30
Solc 0.8.30 finished in 26.82s
Compiler run successful!

Ran 127 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1468659)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1422078)
[PASS] testActivationOneSecondEarlyFails() (gas: 1422656)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1427435)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1303899)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1467320)
[PASS] testActivationRequiresPending() (gas: 1363298)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1423759)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1919232)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1579359)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1524248)
[PASS] testApprovalOwnerOnly() (gas: 1363824)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1367374)
[PASS] testApprovalRejectsPastExpiry() (gas: 1365472)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1310260)
[PASS] testApprovalRejectsZeroAmount() (gas: 1365934)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1366509)
[PASS] testApprovalRejectsZeroId() (gas: 1362940)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1481091)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1531669)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1505670)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1306363)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1639504)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1479496)
[PASS] testCancelRotationOwnerOnly() (gas: 1417532)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1303847)
[PASS] testCancelRotationRequiresPending() (gas: 1365152)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1266759)
[PASS] testConstructorRejectsNonContractToken() (gas: 178006)
[PASS] testConstructorRejectsZeroToken() (gas: 173690)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1690441, ~: 1663781)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1737533, ~: 1679614)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1581102, ~: 1581144)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1477297, ~: 1477347)
[PASS] testInvalidRotationReplacementLeavesExistingPendingUntouched() (gas: 1427344)
[PASS] testInvalidSessionReplacementLeavesExistingGrantUntouched() (gas: 1762604)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1925505)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1757070)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1758284)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1954533)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1897581)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1965755)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1629755)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1765603)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1775476)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1748638)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1691837)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1952653)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1774489)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1780660)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1671766)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1676309)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1782533)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1631602)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1629591)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1846963)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2086421)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1856704)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1758618)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2653986)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2894698)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2795778)
[PASS] testReentrancyCannotCancelRotation() (gas: 2796295)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2845503)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2820078)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2633225)
[PASS] testReentrancyCannotRevokeSession() (gas: 2794793)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2820588)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2612842)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2258393)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2585202)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1367989)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1323618)
[PASS] testRegistrationOwnerOnly() (gas: 1305014)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1301693)
[PASS] testRegistrationRejectsZeroId() (gas: 1301541)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1498510)
[PASS] testRevokeSessionOwnerOnly() (gas: 1303228)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1301875)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1320739)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1873529)
[PASS] testScheduleOwnerOnly() (gas: 1361825)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1380637)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1364325)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1305416)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1363783)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1363296)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1421160)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2056596)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1344006)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629794)
[PASS] testSessionGrantOwnerOnly() (gas: 1305101)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1301865)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1304275)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1301687)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1303338)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1390896)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629242)
[PASS] testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() (gas: 2532896)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2516601)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2679765)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2477114)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2655896)
[PASS] testTokenNoReturnTransferSupported() (gas: 2476133)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2506208)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2514763)
[PASS] testTokenOversizedTransferReturnRejectedAtomically() (gas: 2505180)
[PASS] testTokenRecipientBalanceDecreaseRejectedAtomically() (gas: 2524568)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2681987)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2516292)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2479281)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1905463)
[PASS] testTokenSenderBalanceIncreaseRejectedAtomically() (gas: 2678595)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2680549)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2515895)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2506067)
[PASS] testWithdrawOwnerOnly() (gas: 1628705)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2614069)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2391369)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2421633)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1633100)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1628344)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1625891)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1627510)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1666608)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2402834)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1804301)
Suite result: ok. 127 passed; 0 failed; 0 skipped; finished in 126.16ms (286.65ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 408   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 425   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 390   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 405   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 420   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 383   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 394   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 442   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 419   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 410   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.17s (1.16s CPU time)

Ran 2 test suites in 1.17s (1.29s CPU time): 128 tests passed, 0 failed, 0 skipped (128 total tests)
```

## 31-final-boundary-regressions — CHECK

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`. Full log: `contracts/evidence/31-final-boundary-regressions-CHECK.log`.

```text
Compiling 2 files with Solc 0.8.30
Solc 0.8.30 finished in 27.39s
Compiler run successful!

Ran 131 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1468725)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1422078)
[PASS] testActivationOneSecondEarlyFails() (gas: 1422722)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1427501)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1303899)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1467386)
[PASS] testActivationRequiresPending() (gas: 1363298)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1423825)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1919298)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1579425)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1524314)
[PASS] testApprovalOwnerOnly() (gas: 1363912)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1367440)
[PASS] testApprovalRejectsPastExpiry() (gas: 1365516)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1310348)
[PASS] testApprovalRejectsZeroAmount() (gas: 1366000)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1366575)
[PASS] testApprovalRejectsZeroId() (gas: 1363028)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1481179)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1531713)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1505714)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1306451)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1639570)
[PASS] testCancelMaturedRotationPreventsPermissionlessActivation() (gas: 1466920)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1479562)
[PASS] testCancelRotationOwnerOnly() (gas: 1417598)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1303869)
[PASS] testCancelRotationRequiresPending() (gas: 1365218)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1266825)
[PASS] testConstructorRejectsNonContractToken() (gas: 178072)
[PASS] testConstructorRejectsZeroToken() (gas: 173734)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1691839, ~: 1691914)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1705486, ~: 1679449)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1581149, ~: 1581210)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1477363, ~: 1477413)
[PASS] testInvalidRotationReplacementLeavesExistingPendingUntouched() (gas: 1427410)
[PASS] testInvalidSessionReplacementLeavesExistingGrantUntouched() (gas: 1762670)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1925571)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1757136)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1758350)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1954599)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1897647)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1965821)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1629821)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1765647)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1775564)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1748726)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1691859)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1952741)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1774533)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1780660)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1671854)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1676375)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1782599)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1631668)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1629657)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1846963)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2086487)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1856770)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1758684)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2654052)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2894754)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2795856)
[PASS] testReentrancyCannotCancelRotation() (gas: 2796373)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2845591)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2820156)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2633303)
[PASS] testReentrancyCannotRevokeSession() (gas: 2794849)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2820666)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2612920)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2258471)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2585268)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1368055)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1323684)
[PASS] testRegistrationOwnerOnly() (gas: 1305102)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1301693)
[PASS] testRegistrationRejectsZeroId() (gas: 1301585)
[PASS] testRevokeOneOperatorDoesNotDisableOtherSession() (gas: 1839263)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1498576)
[PASS] testRevokeSessionOwnerOnly() (gas: 1303294)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1301941)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1320805)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1873617)
[PASS] testScheduleOwnerOnly() (gas: 1361891)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1380703)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1364413)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1305482)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1363849)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1363362)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1421204)
[PASS] testScheduleSamePendingAddressRestartsDelay() (gas: 1478491)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2056662)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1344072)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629860)
[PASS] testSessionGrantOwnerOnly() (gas: 1305189)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1301865)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1304363)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1301687)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1303404)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1390984)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629308)
[PASS] testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() (gas: 2532962)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2516667)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2679809)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2477114)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2655962)
[PASS] testTokenNoReturnTransferSupported() (gas: 2476199)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2506274)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2514807)
[PASS] testTokenOversizedTransferReturnRejectedAtomically() (gas: 2505246)
[PASS] testTokenPreexistingRecipientBalanceUsesDeltaNotAbsoluteBalance() (gas: 1744944)
[PASS] testTokenRecipientBalanceDecreaseRejectedAtomically() (gas: 2524634)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2682053)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2516358)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2479347)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1905551)
[PASS] testTokenSenderBalanceIncreaseRejectedAtomically() (gas: 2678595)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2680615)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2515961)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2506133)
[PASS] testWithdrawOwnerOnly() (gas: 1628793)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2614157)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2391435)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2421699)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1633166)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1628432)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1625935)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1627576)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1666608)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2402900)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1804367)
Suite result: ok. 131 passed; 0 failed; 0 skipped; finished in 183.53ms (408.52ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 379   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 395   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 395   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 446   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 440   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 413   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 423   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 420   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 380   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 405   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.23s (1.23s CPU time)

Ran 2 test suites in 1.24s (1.42s CPU time): 132 tests passed, 0 failed, 0 skipped (132 total tests)
```

## final-format — final verification

Command: `/home/administrator/.local/bin/forge fmt --check src/PayeeLatch.sol test/PayeeLatch.t.sol test/PayeeLatchInvariant.t.sol`

Exit: `0`.

```text

```

## final-forge-test — final verification

Command: `/home/administrator/.local/bin/forge test -vv`

Exit: `0`.

```text
No files changed, compilation skipped

Ran 131 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 1468725)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 1422078)
[PASS] testActivationOneSecondEarlyFails() (gas: 1422722)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 1427501)
[PASS] testActivationRejectsUnknownSupplier() (gas: 1303899)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 1467386)
[PASS] testActivationRequiresPending() (gas: 1363298)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 1423825)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 1919298)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 1579425)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 1524314)
[PASS] testApprovalOwnerOnly() (gas: 1363912)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 1367440)
[PASS] testApprovalRejectsPastExpiry() (gas: 1365516)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 1310348)
[PASS] testApprovalRejectsZeroAmount() (gas: 1366000)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 1366575)
[PASS] testApprovalRejectsZeroId() (gas: 1363028)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 1481179)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 1531713)
[PASS] testCancelInvoiceOwnerOnly() (gas: 1505714)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 1306451)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 1639570)
[PASS] testCancelMaturedRotationPreventsPermissionlessActivation() (gas: 1466920)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 1479562)
[PASS] testCancelRotationOwnerOnly() (gas: 1417598)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 1303869)
[PASS] testCancelRotationRequiresPending() (gas: 1365218)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 1266825)
[PASS] testConstructorRejectsNonContractToken() (gas: 178072)
[PASS] testConstructorRejectsZeroToken() (gas: 173734)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 1693588, ~: 1719917)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 1708241, ~: 1679449)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 1581159, ~: 1581210)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 1477340, ~: 1477413)
[PASS] testInvalidRotationReplacementLeavesExistingPendingUntouched() (gas: 1427410)
[PASS] testInvalidSessionReplacementLeavesExistingGrantUntouched() (gas: 1762670)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 1925571)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 1757136)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 1758350)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 1954599)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 1897647)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 1965821)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 1629821)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 1765647)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 1775564)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 1748726)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 1691859)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 1952741)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 1774533)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 1780660)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 1671854)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 1676375)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 1782599)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 1631668)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 1629657)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 1846963)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 2086487)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 1856770)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 1758684)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 2654052)
[PASS] testReentrancyCannotApproveInvoice() (gas: 2894754)
[PASS] testReentrancyCannotCancelInvoice() (gas: 2795856)
[PASS] testReentrancyCannotCancelRotation() (gas: 2796373)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 2845591)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 2820156)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 2633303)
[PASS] testReentrancyCannotRevokeSession() (gas: 2794849)
[PASS] testReentrancyCannotScheduleRotation() (gas: 2820666)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 2612920)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 2258471)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 2585268)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 1368055)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 1323684)
[PASS] testRegistrationOwnerOnly() (gas: 1305102)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 1301693)
[PASS] testRegistrationRejectsZeroId() (gas: 1301585)
[PASS] testRevokeOneOperatorDoesNotDisableOtherSession() (gas: 1839263)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 1498576)
[PASS] testRevokeSessionOwnerOnly() (gas: 1303294)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 1301941)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 1320805)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 1873617)
[PASS] testScheduleOwnerOnly() (gas: 1361891)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 1380703)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 1364413)
[PASS] testScheduleRejectsMissingSupplier() (gas: 1305482)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 1363849)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 1363362)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 1421204)
[PASS] testScheduleSamePendingAddressRestartsDelay() (gas: 1478491)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 2056662)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 1344072)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629860)
[PASS] testSessionGrantOwnerOnly() (gas: 1305189)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 1301865)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 1304363)
[PASS] testSessionGrantRejectsZeroCap() (gas: 1301687)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 1303404)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 1390984)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 1629308)
[PASS] testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() (gas: 2532962)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 2516667)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 2679809)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 2477114)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 2655962)
[PASS] testTokenNoReturnTransferSupported() (gas: 2476199)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 2506274)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 2514807)
[PASS] testTokenOversizedTransferReturnRejectedAtomically() (gas: 2505246)
[PASS] testTokenPreexistingRecipientBalanceUsesDeltaNotAbsoluteBalance() (gas: 1744944)
[PASS] testTokenRecipientBalanceDecreaseRejectedAtomically() (gas: 2524634)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 2682053)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 2516358)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 2479347)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 1905551)
[PASS] testTokenSenderBalanceIncreaseRejectedAtomically() (gas: 2678595)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 2680615)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 2515961)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 2506133)
[PASS] testWithdrawOwnerOnly() (gas: 1628793)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 2614157)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 2391435)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 2421699)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 1633166)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 1628432)
[PASS] testWithdrawRejectsZeroAmount() (gas: 1625935)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 1627576)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 1666608)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 2402900)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 1804367)
Suite result: ok. 131 passed; 0 failed; 0 skipped; finished in 124.33ms (233.69ms CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 395   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 421   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 408   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 395   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 405   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 437   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 408   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 410   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 407   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 410   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 1.15s (1.14s CPU time)

Ran 2 test suites in 1.15s (1.27s CPU time): 132 tests passed, 0 failed, 0 skipped (132 total tests)
```

## final-coverage — final verification

Command: `/home/administrator/.local/bin/forge coverage --ir-minimum --report summary --report lcov --report-file evidence/coverage.lcov`

Exit: `0`.

```text
Warning: `--ir-minimum` enables `viaIR` with minimum optimization, which can result in inaccurate source mappings.
Only use this flag as a workaround if you are experiencing "stack too deep" errors.
Note that `viaIR` is production ready since Solidity 0.8.13 and above.
See more: https://book.getfoundry.sh/guides/best-practices/stack-too-deep
Compiling 22 files with Solc 0.8.30
Solc 0.8.30 finished in 6.53s
Compiler run successful!
Analysing contracts...
Running tests...

Ran 131 tests for test/PayeeLatch.t.sol:PayeeLatchTest
[PASS] testActivationCannotRepeat() (gas: 3041021)
[PASS] testActivationEpochOverflowFailsClosedWithDescriptiveError() (gas: 2991777)
[PASS] testActivationOneSecondEarlyFails() (gas: 2990240)
[PASS] testActivationPermissionlessAtExactDeadlineClearsPending() (gas: 3001625)
[PASS] testActivationRejectsUnknownSupplier() (gas: 2859111)
[PASS] testActivationReplacementCannotReuseOldDeadline() (gas: 3040030)
[PASS] testActivationRequiresPending() (gas: 2924795)
[PASS] testActivationSupportsExplicitZeroDelay() (gas: 2994547)
[PASS] testAllMutatingEntryPointsRejectNativeValue() (gas: 3519152)
[PASS] testApprovalAfterActivationCapturesNewEpoch() (gas: 3162207)
[PASS] testApprovalCannotOverwriteExistingInvoice() (gas: 3100451)
[PASS] testApprovalOwnerOnly() (gas: 2926604)
[PASS] testApprovalRejectsExpiryAtNow() (gas: 2930627)
[PASS] testApprovalRejectsPastExpiry() (gas: 2928854)
[PASS] testApprovalRejectsUnknownSupplier() (gas: 2867650)
[PASS] testApprovalRejectsZeroAmount() (gas: 2929218)
[PASS] testApprovalRejectsZeroDocumentHash() (gas: 2930233)
[PASS] testApprovalRejectsZeroId() (gas: 2925721)
[PASS] testApprovalSnapshotsExactGetterTupleAndEmits() (gas: 3056135)
[PASS] testApprovalWhileRotationPendingUsesCurrentNotPendingBeneficiary() (gas: 3108030)
[PASS] testCancelInvoiceOwnerOnly() (gas: 3076845)
[PASS] testCancelInvoiceRejectsUnknownInvoice() (gas: 2861974)
[PASS] testCancelInvoiceTerminalAndEmits() (gas: 3222676)
[PASS] testCancelMaturedRotationPreventsPermissionlessActivation() (gas: 3038118)
[PASS] testCancelRotationClearsPendingWithoutChangingEpoch() (gas: 3054384)
[PASS] testCancelRotationOwnerOnly() (gas: 2983491)
[PASS] testCancelRotationRejectsUnknownSupplier() (gas: 2859244)
[PASS] testCancelRotationRequiresPending() (gas: 2926966)
[PASS] testConstructorPinsImmutableConfiguration() (gas: 2826790)
[PASS] testConstructorRejectsNonContractToken() (gas: 303288)
[PASS] testConstructorRejectsZeroToken() (gas: 298702)
[PASS] testFuzzCapCannotBeExceeded(uint128,uint128) (runs: 256, μ: 3287790, ~: 3322135)
[PASS] testFuzzGrantRevokeGenerationsNeverReuse(uint8) (runs: 256, μ: 3338326, ~: 3233474)
[PASS] testFuzzInvoiceSnapshotDoesNotMutateWithSupplier(uint128,bytes32) (runs: 256, μ: 3165168, ~: 3165211)
[PASS] testFuzzRotationNeverActivatesBeforeConfiguredDelay(uint32,uint32) (runs: 256, μ: 3056471, ~: 3057104)
[PASS] testInvalidRotationReplacementLeavesExistingPendingUntouched() (gas: 2998018)
[PASS] testInvalidSessionReplacementLeavesExistingGrantUntouched() (gas: 3367874)
[PASS] testMaximumUintAmountPaysWithoutCapArithmeticOverflow() (gas: 3540301)
[PASS] testPaidInvoiceCannotBeCancelled() (gas: 3357431)
[PASS] testPaidInvoiceIdNeverReusable() (gas: 3360006)
[PASS] testPaymentAcceptsExactRemainingCap() (gas: 3584050)
[PASS] testPaymentInsufficientBalanceFailsAtomicallyWithDescriptiveError() (gas: 3528707)
[PASS] testPaymentNewApprovalAfterRotationPaysReplacement() (gas: 3589177)
[PASS] testPaymentOwnerHasNoImplicitSessionBypass() (gas: 3210287)
[PASS] testPaymentOwnerReplacementExplicitlyResetsSpent() (gas: 3372435)
[PASS] testPaymentPendingRotationDoesNotRedirectInvoice() (gas: 3383868)
[PASS] testPaymentReconcilesEventLedgerAndBothTokenBalances() (gas: 3364743)
[PASS] testPaymentRejectsCancelledInvoice() (gas: 3278409)
[PASS] testPaymentRejectsCapExceededAtomically() (gas: 3576381)
[PASS] testPaymentRejectsDuplicateWithoutChangingBalancesOrSpent() (gas: 3380393)
[PASS] testPaymentRejectsInvoiceAtExactExpiry() (gas: 3373059)
[PASS] testPaymentRejectsRevokedSessionImmediately() (gas: 3256546)
[PASS] testPaymentRejectsSessionAtExactExpiry() (gas: 3264666)
[PASS] testPaymentRejectsStaleEpochAfterRotationAtomically() (gas: 3389854)
[PASS] testPaymentRejectsUnknownInvoice() (gas: 3213196)
[PASS] testPaymentRequiresActiveOperatorSession() (gas: 3210532)
[PASS] testPaymentReturnToOriginalAddressDoesNotReviveStaleInvoice() (gas: 3451233)
[PASS] testPaymentRevokeRetainsSpentAndOnlyOwnerRegrantResetsIt() (gas: 3732078)
[PASS] testPaymentSucceedsOneSecondBeforeInvoiceExpiry() (gas: 3466341)
[PASS] testPaymentSucceedsOneSecondBeforeSessionExpiry() (gas: 3365227)
[PASS] testReentrancyCannotActivateMaturedRotationDuringPayment() (gas: 5035133)
[PASS] testReentrancyCannotApproveInvoice() (gas: 5286303)
[PASS] testReentrancyCannotCancelInvoice() (gas: 5186330)
[PASS] testReentrancyCannotCancelRotation() (gas: 5186825)
[PASS] testReentrancyCannotPaySecondInvoiceEvenWithValidTokenSession() (gas: 5245647)
[PASS] testReentrancyCannotRegisterSupplier() (gas: 5210836)
[PASS] testReentrancyCannotReplaceSessionFromOwnerTokenCallback() (gas: 5008036)
[PASS] testReentrancyCannotRevokeSession() (gas: 5185314)
[PASS] testReentrancyCannotScheduleRotation() (gas: 5211320)
[PASS] testReentrancyCannotWithdrawDuringPaymentEvenWhenTokenIsOwner() (gas: 4989403)
[PASS] testReentrancyCannotWithdrawRecursivelyEvenWhenTokenIsOwner() (gas: 4605059)
[PASS] testReentrancySameInvoiceReturnsGuardNotDuplicateError() (gas: 4957516)
[PASS] testRegistrationCannotOverwriteIdentity() (gas: 2933157)
[PASS] testRegistrationCapturesEpochOneAndEmits() (gas: 2886633)
[PASS] testRegistrationOwnerOnly() (gas: 2861041)
[PASS] testRegistrationRejectsZeroBeneficiary() (gas: 2857535)
[PASS] testRegistrationRejectsZeroId() (gas: 2857359)
[PASS] testRevokeOneOperatorDoesNotDisableOtherSession() (gas: 3451579)
[PASS] testRevokeSessionImmediateInactiveAndIncrementsGeneration() (gas: 3083162)
[PASS] testRevokeSessionOwnerOnly() (gas: 2858785)
[PASS] testRevokeSessionRejectsZeroOperator() (gas: 2857450)
[PASS] testRevokeSessionUnknownOperatorCreatesTombstoneGeneration() (gas: 2880110)
[PASS] testRotationDoesNotInvalidateOtherSupplier() (gas: 3489395)
[PASS] testScheduleOwnerOnly() (gas: 2923633)
[PASS] testScheduleRecordsDeadlineAndEmits() (gas: 2949112)
[PASS] testScheduleRejectsCurrentBeneficiary() (gas: 2926845)
[PASS] testScheduleRejectsMissingSupplier() (gas: 2861332)
[PASS] testScheduleRejectsTimestampTruncation() (gas: 2926921)
[PASS] testScheduleRejectsZeroBeneficiary() (gas: 2925341)
[PASS] testScheduleReplacementRestartsFullDelay() (gas: 2993229)
[PASS] testScheduleSamePendingAddressRestartsDelay() (gas: 3053712)
[PASS] testSessionCapsAreIsolatedAcrossOperators() (gas: 3697543)
[PASS] testSessionGrantExactTupleAndEmits() (gas: 2909116)
[PASS] testSessionGrantGenerationOverflowFailsClosedWithDescriptiveError() (gas: 3215976)
[PASS] testSessionGrantOwnerOnly() (gas: 2861710)
[PASS] testSessionGrantRejectsExpiryAtNow() (gas: 2858393)
[PASS] testSessionGrantRejectsPastExpiry() (gas: 2861243)
[PASS] testSessionGrantRejectsZeroCap() (gas: 2858299)
[PASS] testSessionGrantRejectsZeroOperator() (gas: 2859927)
[PASS] testSessionReplacementIncrementsGeneration() (gas: 2960222)
[PASS] testSessionRevokeGenerationOverflowFailsClosedWithDescriptiveError() (gas: 3214165)
[PASS] testTokenBalanceFailureAfterTransferRollsBackMovementAndLedger() (gas: 4911251)
[PASS] testTokenEmptyBalanceQueryFailsClosed() (gas: 4880973)
[PASS] testTokenExtraRecipientCreditRejectedAtomically() (gas: 5095755)
[PASS] testTokenFalseReturnRejectsAndRollsBack() (gas: 4845455)
[PASS] testTokenLyingSuccessWithoutMovementRejectedAtomically() (gas: 5066047)
[PASS] testTokenNoReturnTransferSupported() (gas: 4851397)
[PASS] testTokenNoncanonicalBoolRejectsAndRollsBack() (gas: 4881036)
[PASS] testTokenOversizedBalanceQueryFailsClosed() (gas: 4879849)
[PASS] testTokenOversizedTransferReturnRejectedAtomically() (gas: 4880146)
[PASS] testTokenPreexistingRecipientBalanceUsesDeltaNotAbsoluteBalance() (gas: 3349612)
[PASS] testTokenRecipientBalanceDecreaseRejectedAtomically() (gas: 4899376)
[PASS] testTokenRecipientFeeRejectedAtomically() (gas: 5098101)
[PASS] testTokenRevertingBalanceQueryFailsClosed() (gas: 4880391)
[PASS] testTokenRevertingTransferUsesDescriptiveError() (gas: 4847646)
[PASS] testTokenSelfBeneficiaryCannotFabricatePaidReceipt() (gas: 3517012)
[PASS] testTokenSenderBalanceIncreaseRejectedAtomically() (gas: 5090564)
[PASS] testTokenSenderSurchargeRejectedAtomically() (gas: 5096416)
[PASS] testTokenShortBalanceQueryFailsClosed() (gas: 4880692)
[PASS] testTokenShortMalformedReturnRejectsAndRollsBack() (gas: 4880351)
[PASS] testWithdrawOwnerOnly() (gas: 3209653)
[PASS] testWithdrawReentrancyCannotPayInvoice() (gas: 4993405)
[PASS] testWithdrawRejectsFalseAndRollsBack() (gas: 4745192)
[PASS] testWithdrawRejectsFeeAndRollsBack() (gas: 4788794)
[PASS] testWithdrawRejectsInsufficientBalance() (gas: 3216381)
[PASS] testWithdrawRejectsSelfRecipient() (gas: 3210000)
[PASS] testWithdrawRejectsZeroAmount() (gas: 3207276)
[PASS] testWithdrawRejectsZeroRecipient() (gas: 3208456)
[PASS] testWithdrawReturnsExactFullHeldBalanceAndEmits() (gas: 3267870)
[PASS] testWithdrawSupportsNoReturnToken() (gas: 4763165)
[PASS] testWithdrawalAfterPaymentDoesNotAlterPaidLedger() (gas: 3425602)
Suite result: ok. 131 passed; 0 failed; 0 skipped; finished in 520.16ms (1.19s CPU time)

Ran 1 test for test/PayeeLatchInvariant.t.sol:PayeeLatchInvariantTest
[PASS]
PayeeLatchInvariantTest invariants:
[PASS] invariantInvoiceLedgerNeverBothPaidAndCancelled
[PASS] invariantSessionSpentAndGenerationMatchModel
[PASS] invariantSupplierEpochMatchesActivations
[PASS] invariantTokenConservationAndExactBeneficiaryReceipts
 PayeeLatchInvariantTest invariants (runs: 128, calls: 4096, reverts: 0)

╭--------------+----------------+-------+---------+----------╮
| Contract     | Selector       | Calls | Reverts | Discards |
+============================================================+
| LatchHandler | activate       | 423   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | advance        | 406   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | approve        | 412   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancel         | 389   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | cancelRotation | 384   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | grant          | 436   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | pay            | 411   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | revoke         | 406   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | schedule       | 421   | 0       | 0        |
|--------------+----------------+-------+---------+----------|
| LatchHandler | withdraw       | 408   | 0       | 0        |
╰--------------+----------------+-------+---------+----------╯

Suite result: ok. 1 passed; 0 failed; 0 skipped; finished in 6.02s (6.02s CPU time)

Ran 2 test suites in 6.03s (6.54s CPU time): 132 tests passed, 0 failed, 0 skipped (132 total tests)

╭--------------------------------+------------------+------------------+-----------------+-----------------╮
| File                           | % Lines          | % Statements     | % Branches      | % Funcs         |
+==========================================================================================================+
| src/PayeeLatch.sol             | 99.17% (120/121) | 99.42% (170/171) | 100.00% (48/48) | 100.00% (16/16) |
|--------------------------------+------------------+------------------+-----------------+-----------------|
| test/PayeeLatch.t.sol          | 76.81% (53/69)   | 76.81% (53/69)   | 81.48% (22/27)  | 100.00% (10/10) |
|--------------------------------+------------------+------------------+-----------------+-----------------|
| test/PayeeLatchInvariant.t.sol | 100.00% (65/65)  | 97.73% (86/88)   | 81.82% (9/11)   | 100.00% (12/12) |
|--------------------------------+------------------+------------------+-----------------+-----------------|
| Total                          | 93.33% (238/255) | 94.21% (309/328) | 91.86% (79/86)  | 100.00% (38/38) |
╰--------------------------------+------------------+------------------+-----------------+-----------------╯
Wrote LCOV report.
```

## final-production-build — final verification

Command: `/home/administrator/.local/bin/forge build --sizes`

Exit: `0`.

```text
No files changed, compilation skipped

╭--------------------+------------------+-------------------+--------------------+---------------------╮
| Contract           | Runtime Size (B) | Initcode Size (B) | Runtime Margin (B) | Initcode Margin (B) |
+======================================================================================================+
| AdversarialToken   | 2,823            | 2,850             | 21,753             | 46,302              |
|--------------------+------------------+-------------------+--------------------+---------------------|
| OwnerCallbackToken | 3,352            | 3,379             | 21,224             | 45,773              |
|--------------------+------------------+-------------------+--------------------+---------------------|
| PayeeLatch         | 5,361            | 5,658             | 19,215             | 43,494              |
|--------------------+------------------+-------------------+--------------------+---------------------|
| TestToken          | 469              | 496               | 24,107             | 48,656              |
╰--------------------+------------------+-------------------+--------------------+---------------------╯

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
   ╭▸ src/PayeeLatch.sol:59:13
   │
59 │         if (block.timestamp > type(uint64).max - uint256(rotationDelay)) revert TimestampOverflow();
   │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   │
   ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
   ╭▸ src/PayeeLatch.sol:78:13
   │
78 │         if (block.timestamp < supplier.activateAfter) revert RotationNotReady();
   │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   │
   ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
    ╭▸ src/PayeeLatch.sol:138:13
    │
138 │         if (expiresAt <= block.timestamp) revert InvalidExpiry();
    │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
    ╭▸ src/PayeeLatch.sol:179:13
    │
179 │         if (expiresAt <= block.timestamp) revert InvalidExpiry();
    │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[reentrancy-no-eth]: external call can be reentered before `entered` is updated
    ╭▸ src/PayeeLatch.sol:268:47
    │
268 │         (bool success, bytes memory result) = token.call(abi.encodeCall(IERC20Latch.transfer, (to, amount)));
    │                                               ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/reentrancy-no-eth

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
    ╭▸ src/PayeeLatch.sol:220:13
    │
220 │         if (block.timestamp >= session.expiresAt) revert SessionExpired();
    │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[block-timestamp]: usage of `block.timestamp` in a comparison may be manipulated by validators
    ╭▸ src/PayeeLatch.sol:224:13
    │
224 │         if (block.timestamp >= invoice.expiresAt) revert InvoiceExpired();
    │             ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/block-timestamp

warning[reentrancy-events]: event emitted after an external call; reentrancy can reorder or fabricate logs that off-chain consumers rely on
    ╭▸ src/PayeeLatch.sol:231:9
    │
231 │ ┏         emit InvoicePaid(
232 │ ┃             invoiceId,
233 │ ┃             invoice.supplierId,
234 │ ┃             msg.sender,
    ‡ ┃
238 │ ┃             session.generation
239 │ ┃         );
    │ ┗━━━━━━━━━━┛
    │
    ╰ help: https://getfoundry.sh/forge/linting/reentrancy-events

warning[reentrancy-events]: event emitted after an external call; reentrancy can reorder or fabricate logs that off-chain consumers rely on
    ╭▸ src/PayeeLatch.sol:296:9
    │
296 │         emit Withdrawn(to, amount);
    │         ━━━━━━━━━━━━━━━━━━━━━━━━━━━
    │
    ╰ help: https://getfoundry.sh/forge/linting/reentrancy-events
```

## final-abi — final verification

Command: `/home/administrator/.hermes/installs/962f51d2924b2181/environments/139d99499b574e449142d3f76a634292/venv/bin/python3 scripts/check_abi.py`

Exit: `0`.

```text
{
  "result": "PASS",
  "spec_api_differences": [],
  "functions": 16,
  "events": 10,
  "custom_errors": 33,
  "getter_tuple_names_types_order": "exact",
  "immutables": [
    "token",
    "owner",
    "rotationDelay"
  ],
  "compiler": "0.8.30+commit.73712a01",
  "evm_version": "paris",
  "via_ir": true,
  "optimizer_runs": 200,
  "runtime_bytes": 5361,
  "abi_path": "abi/PayeeLatch.json",
  "source_sha256": "3a76da670510a4c918781bef706cd5e98f426915c33f90ecebe411eb01744da6"
}
```

## Completion report

### Delivered files
- `contracts/src/PayeeLatch.sol`: original non-upgradeable implementation.
- `contracts/test/PayeeLatch.t.sol`: deterministic security/boundary/event tests and four fuzz properties.
- `contracts/test/PayeeLatchInvariant.t.sol`: stateful model and four invariants.
- `contracts/foundry.toml`, `contracts/bin/solc-0.8.30`, `contracts/lib/forge-std`: pinned local build toolchain and test dependency.
- `contracts/scripts/tdd_run.py`, `contracts/scripts/check_abi.py`, `contracts/scripts/verify.py`: reproducible evidence and API verification.
- `contracts/abi/PayeeLatch.json`, `contracts/evidence/`, `contracts/README.md`: integration ABI, actual logs, LCOV, machine summary, and security semantics.
- `docs/TDD.md`: this execution record.

### Verified results
- Forge: **132 tests passed, 0 failed, 0 skipped** across two suites.
- Deterministic/fuzz suite: 131 tests, including four fuzz properties at 256 runs each.
- Stateful suite: four invariants grouped by Forge into one suite result, 128 runs, 4,096 calls, zero handler reverts.
- Production coverage: 99.17% lines (120/121), 99.42% statements (170/171), 100% branches (48/48), 100% functions (16/16).
- ABI verifier: PASS. Compiler 0.8.30+commit.73712a01, Paris EVM, via IR, optimizer 200. Runtime: 5,361 bytes.
- Source SHA-256: `3a76da670510a4c918781bef706cd5e98f426915c33f90ecebe411eb01744da6`.
- Machine-readable complete summary: `contracts/evidence/verification.json`.

### ABI and integration
No differences from the agreed function signatures, constructor, immutables, public mappings, or getter tuple names/types/order. Sixteen public/external functions, ten structured events, and thirty-three custom errors. `InvoicePaid` order exactly matches SPEC. Concrete schemas for the other named event families are in `contracts/README.md` and the exported ABI.

### Evidence interpretation and issues encountered
- Constructor RED 01 initially proved the deployable artifact was absent. Subsequent runs use direct constructor creation.
- RED 02 exposed a test-harness issue: forge-std deployCode intercepted constructor revert expectations. It was corrected before changing production code; RED 02b shows actual missing validation (`next call did not revert as expected`). Both logs are retained.
- CHECK 29 failed because Foundry reserves the `testFail` prefix, including `testFailed...`. Tests were renamed without production changes; CHECK 29b is green. The failed run remains in this record.
- RED/GREEN production changes were vertical behavior slices. Later fuzz, invariant, and extra boundary tests are honestly labeled CHECK; already-passing regressions are not claimed to have failed first.
- Forge build exits 0 but emits expected timestamp-rule lints and conservative reentrancy/event-order lints at the guarded low-level transfer and post-transfer receipts. All ten mutators share the lock; actual callback tests cover payment/withdrawal, permissionless activation, and owner-token administration. No warning is represented as an audit finding resolved by suppression.
- Coverage uses minimum-IR instrumentation and warns source mappings can be inaccurate. The single uncredited production line is inline assembly loading a transfer return word; successful bool-token tests and malformed-bool tests exercise the surrounding logic. Reported coverage is retained exactly, not rounded to 100%.
- The pinned official compiler was fetched read-only and manifest SHA-256 checked; no network write, broadcast, key access, or Git commit occurred.
- Scope is local unit/fuzz/invariant verification only. No Anvil driver, external deployment, explorer verification, or live-testnet claim is made here; those belong to the separate E2E/deployment workstream.
- A shell-quoting mistake stripped inline code from an initial completion-report append. The affected report section was read and repaired with a targeted patch; all original execution logs above are untouched.

