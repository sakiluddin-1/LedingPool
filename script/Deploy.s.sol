// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import {MockCollateralToken} from "../src/MockCollateralToken.sol";
import {StableCoin} from "../src/StableCoin.sol";
import {LendingPool} from "../src/LendingPool.sol";

contract Deploy is Script {
    function run() external {
        vm.startBroadcast();

        MockCollateralToken collateral = new MockCollateralToken();

        StableCoin stable = new StableCoin(msg.sender);

        LendingPool pool = new LendingPool(
            address(collateral),
            address(stable),
            msg.sender
        );

        stable.transferOwnership(address(pool));

        vm.stopBroadcast();
    }
}
