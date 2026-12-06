// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {AssemblyBasics} from "../../src/AssemblyBasics.sol";
import {AssemblyUtils} from "../../src/AssemblyUtils.sol";
import {AssemblyErrors} from "../../src/AssemblyErrors.sol";

/// @notice Differential fuzz tests: every assembly operation is compared with its Solidity
/// equivalent. Where Solidity 0.8 would revert (overflow, division by zero), the reference
/// uses `unchecked` or an explicit zero branch to reproduce the raw EVM behaviour.
contract AssemblyFuzzTest is Test {
    AssemblyBasics internal basics;
    AssemblyUtils internal utils;
    AssemblyErrors internal errors;

    function setUp() public {
        basics = new AssemblyBasics();
        utils = new AssemblyUtils();
        errors = new AssemblyErrors();
    }

    // ─── Storage ───────────────────────────────────────────────────────────

    function testFuzz_storeThenLoadRoundTrips(uint256 slot, uint256 value) public {
        basics.store(slot, value);
        assertEq(basics.load(slot), value);
        assertEq(uint256(vm.load(address(basics), bytes32(slot))), value, "same word as the cheatcode sees");
    }

    function testFuzz_storeDoesNotTouchOtherSlots(uint256 slot, uint256 other, uint256 value) public {
        vm.assume(slot != other);
        basics.store(slot, value);
        assertEq(basics.load(other), 0);
    }

    // ─── Arithmetic: raw EVM semantics ─────────────────────────────────────

    function testFuzz_addMatchesUncheckedSolidity(uint256 a, uint256 b) public view {
        uint256 expected;
        unchecked {
            expected = a + b;
        }
        assertEq(basics.assemblyAdd(a, b), expected);
    }

    function testFuzz_subMatchesUncheckedSolidity(uint256 a, uint256 b) public view {
        uint256 expected;
        unchecked {
            expected = a - b;
        }
        assertEq(basics.assemblySub(a, b), expected);
    }

    function testFuzz_mulMatchesUncheckedSolidity(uint256 a, uint256 b) public view {
        uint256 expected;
        unchecked {
            expected = a * b;
        }
        assertEq(basics.assemblyMul(a, b), expected);
    }

    function testFuzz_divMatchesSolidityExceptByZero(uint256 a, uint256 b) public view {
        uint256 expected = b == 0 ? 0 : a / b;
        assertEq(basics.assemblyDiv(a, b), expected);
    }

    function testFuzz_modMatchesSolidityExceptByZero(uint256 a, uint256 b) public view {
        uint256 expected = b == 0 ? 0 : a % b;
        assertEq(basics.assemblyMod(a, b), expected);
    }

    // ─── Bitwise ───────────────────────────────────────────────────────────

    function testFuzz_bitwiseMatchesSolidity(uint256 a, uint256 b) public view {
        assertEq(basics.bitwiseAnd(a, b), a & b);
        assertEq(basics.bitwiseOr(a, b), a | b);
        assertEq(basics.bitwiseXor(a, b), a ^ b);
        assertEq(basics.bitwiseNot(a), ~a);
    }

    function testFuzz_xorIsItsOwnInverse(uint256 a, uint256 b) public view {
        assertEq(basics.bitwiseXor(basics.bitwiseXor(a, b), b), a);
    }

    function testFuzz_shiftsMatchSolidity(uint256 value, uint256 bits) public view {
        // Solidity and the EVM agree: shifting by 256 or more yields 0 for unsigned values.
        assertEq(basics.shiftLeft(value, bits), value << bits);
        assertEq(basics.shiftRight(value, bits), value >> bits);
    }

    // ─── Comparisons ───────────────────────────────────────────────────────

    function testFuzz_comparisonsMatchSolidity(uint256 a, uint256 b) public view {
        assertEq(basics.isZero(a), a == 0);
        assertEq(basics.lessThan(a, b), a < b);
        assertEq(basics.greaterThan(a, b), a > b);
        assertEq(basics.equalTo(a, b), a == b);
    }

    // ─── Memory ────────────────────────────────────────────────────────────

    function testFuzz_writeToMemoryRoundTrips(uint256 offset, uint256 value) public view {
        // Bound the offset: memory expansion cost grows quadratically, huge offsets run out of gas.
        offset = bound(offset, 0x80, 0xffff);
        assertEq(basics.writeToMemory(offset, value), value);
    }

    function testFuzz_RevertWhen_writeToMemoryOffsetIsReserved(uint256 offset, uint256 value) public {
        offset = bound(offset, 0, 0x7f);
        vm.expectRevert(abi.encodeWithSelector(AssemblyBasics.InvalidMemoryOffset.selector, offset));
        basics.writeToMemory(offset, value);
    }

    // ─── Utilities ─────────────────────────────────────────────────────────

    function testFuzz_balanceMatchesSolidity(address who, uint256 amount) public {
        vm.deal(who, amount);
        assertEq(utils.getBalance(who), who.balance);
    }

    function testFuzz_isContractMatchesCodeLength(address who, bytes calldata code) public {
        // Do not overwrite the contracts under test, the test itself or Foundry's reserved addresses.
        assumeNotForgeAddress(who);
        assumeNotPrecompile(who);
        vm.assume(who != address(this) && who != address(basics) && who != address(utils) && who != address(errors));
        vm.etch(who, code);
        assertEq(utils.getCodeSize(who), who.code.length);
        assertEq(utils.isContract(who), who.code.length > 0);
    }

    function testFuzz_efficientHashMatchesSolidity(uint256 a, uint256 b) public view {
        assertEq(utils.efficientHash(a, b), keccak256(abi.encode(a, b)));
    }

    function testFuzz_packUnpackRoundTrips(uint128 a, uint128 b) public view {
        uint256 packed = utils.packTwo128(a, b);
        assertEq(packed, (uint256(a) << 128) | uint256(b), "matches the Solidity layout");

        (uint128 outA, uint128 outB) = utils.unpackTwo128(packed);
        assertEq(outA, a);
        assertEq(outB, b);
    }

    function testFuzz_unpackThenPackRoundTrips(uint256 packed) public view {
        (uint128 a, uint128 b) = utils.unpackTwo128(packed);
        assertEq(utils.packTwo128(a, b), packed);
    }

    // ─── Errors: hand-written checks agree with Solidity 0.8 checked math ──

    function testFuzz_safeAddMatchesCheckedAdd(uint256 a, uint256 b) public {
        if (a > type(uint256).max - b) {
            vm.expectRevert(AssemblyErrors.Overflow.selector);
            errors.safeAdd(a, b);
        } else {
            assertEq(errors.safeAdd(a, b), a + b);
        }
    }

    function testFuzz_safeMulMatchesCheckedMul(uint256 a, uint256 b) public {
        bool overflows = a != 0 && b > type(uint256).max / a;
        if (overflows) {
            vm.expectRevert(AssemblyErrors.Overflow.selector);
            errors.safeMul(a, b);
        } else {
            assertEq(errors.safeMul(a, b), a * b);
        }
    }

    function testFuzz_requireInAssembly(bool condition) public {
        if (!condition) vm.expectRevert(AssemblyErrors.ConditionFailed.selector);
        errors.requireInAssembly(condition);
    }
}
