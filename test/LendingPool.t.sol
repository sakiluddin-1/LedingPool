// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {MockCollateralToken} from "../src/MockCollateralToken.sol";
import {StableCoin} from "../src/StableCoin.sol";
import {LendingPool} from "../src/LendingPool.sol";

contract LendingPoolTest is Test {
    MockCollateralToken collateral;
    StableCoin stable;
    LendingPool pool;

    address owner = address(this);
    address user = address(0x1);
    address liquidator = address(0x2);

    function setUp() public {
        collateral = new MockCollateralToken();

        stable = new StableCoin(owner);

        pool = new LendingPool(
            address(collateral),
            address(stable),
            owner
        );

        // Transfer stablecoin ownership to pool
        stable.transferOwnership(address(pool));

        // Give user collateral
        collateral.mint(user, 1_000 ether);
    }

    function testDeposit() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 500 ether);
        pool.deposit(500 ether);
        vm.stopPrank();

        assertEq(pool.collateral(user), 500 ether);
    }

    function testBorrow() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 600 ether);
        pool.deposit(600 ether);
        pool.borrow(300 ether);
        vm.stopPrank();

        assertEq(stable.balanceOf(user), 300 ether);
        assertEq(pool.debt(user), 300 ether);
    }

    function testBorrowAboveLTVReverts() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 300 ether);
        pool.deposit(300 ether);

        vm.expectRevert();
        pool.borrow(250 ether);
        vm.stopPrank();
    }

    function testRepay() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 500 ether);
        pool.deposit(500 ether);
        pool.borrow(200 ether);
        pool.repay(200 ether);
        vm.stopPrank();

        assertEq(pool.debt(user), 0);
    }

    function testInterestAccrual() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 500 ether);
        pool.deposit(500 ether);
        pool.borrow(200 ether);
        vm.stopPrank();

        // move time forward 30 days
        vm.warp(block.timestamp + 30 days);

        vm.startPrank(user);
        pool.repay(1 ether);
        vm.stopPrank();

        assertGt(pool.debt(user), 0);
    }

    function testLiquidation() public {
        vm.startPrank(user);
        collateral.approve(address(pool), 300 ether);
        pool.deposit(300 ether);
        pool.borrow(190 ether);
        vm.stopPrank();

        // Give liquidator stablecoin
        vm.startPrank(owner);
        stable.mint(liquidator, 500 ether);
        vm.stopPrank();

        vm.startPrank(liquidator);
        pool.liquidate(user);
        vm.stopPrank();

        assertEq(pool.debt(user), 0);
    }
}
