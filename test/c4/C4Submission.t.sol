// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "forge-std/Test.sol";
import {SimulatorBase} from "../simulator/SimulatorBase.sol";

contract C4Submission is SimulatorBase {
    function setUp() public {
        setUpSimulator();
    }

    function test_submissionValidity() public {
        vm.startPrank(user1);
        usdc.mint(user1, 10_000e6);
        usdc.approve(address(vault), 10_000e6);
        vault.deposit(10_000e6);

        usdm.approve(address(susdm), 10_000e6);
        susdm.deposit(10_000e6, user1);
        vm.stopPrank();

        // 1. Simulate yield injection.
        // We bypass the complicated settle/distribute flow and directly call the onlyVault injectYield
        vm.startPrank(address(vault));
        usdm.mint(address(vault), 100_000e6);
        usdm.approve(address(susdm), 100_000e6);
        susdm.injectYield(100_000e6);
        vm.stopPrank();

        // 2. We use cooldownAssets to withdraw 10 assets.
        vm.startPrank(user1);
        susdm.cooldownAssets(10);
        vm.stopPrank();

        // Check user balance is strictly fewer shares than doing normal division due to rounding UP.
        // And the user loses precision.
        assertEq(susdm.balanceOf(user1), 9999999999090909);
    }
}
